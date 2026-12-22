import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:memosyne/core/database/app_database.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String _manifestFormat = 'memosyne-backup';

/// Picture paths inside note content: 'images/<name>.<ext>'.
final RegExp _imagePath = RegExp(r'images/[A-Za-z0-9_\-]+\.[A-Za-z0-9]+');

enum BackupProblem { invalid, newerVersion }

class BackupException implements Exception {
  const BackupException(this.problem);

  final BackupProblem problem;
}

/// An opened backup file: its content is readable through [db].
class BackupImportSession {
  BackupImportSession({
    required this.root,
    required this.tempDir,
    required this.db,
    required this.folders,
    required this.notes,
    required this.tasks,
  });

  final Directory root; // Folder that holds the backup's files (memosyne.sqlite, images/ ...).
  final Directory tempDir;
  final AppDatabase db;
  final int folders;
  final int notes;
  final int tasks;
}

class ImportResult {
  const ImportResult({
    required this.folders,
    required this.notes,
    required this.tasks,
    required this.hasReminders,
  });

  final int folders;
  final int notes;
  final int tasks;
  final bool hasReminders; // True when at least one imported task has notification times.
}

/// Export = one zip with a clean copy of the database and the note pictures.
/// Import = read such a zip and ADD its content to this phone as new copies
/// (nothing existing is changed or replaced).
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  // ------------------------------------------------------------------ export

  /// Builds the backup zip in the temporary folder and returns it.
  Future<File> createBackupZip() async {
    final temp = await getTemporaryDirectory();
    final docs = await getApplicationDocumentsDirectory();

    // Clean up what an earlier export left behind.
    final staging = Directory(p.join(temp.path, 'memosyne_export'));
    if (await staging.exists()) await staging.delete(recursive: true);
    await staging.create(recursive: true);
    await for (final entity in temp.list()) {
      if (entity is File &&
          p.basename(entity.path).startsWith('memosyne_backup_')) {
        await entity.delete();
      }
    }

    // 1. A consistent copy of the database (safe while the app is running).
    final dbCopy = p.join(staging.path, 'memosyne.sqlite');
    final escaped = dbCopy.replaceAll("'", "''");
    await _db.customStatement("VACUUM INTO '$escaped'");

    // 2. The pictures that notes use.
    final wanted = <String>{};
    for (final row in await _db.select(_db.noteImages).get()) {
      if (_imagePath.hasMatch(row.filePath)) wanted.add(row.filePath);
    }
    for (final note in await _db.select(_db.notes).get()) {
      for (final m in _imagePath.allMatches(note.contentJson)) {
        wanted.add(m.group(0)!);
      }
    }
    for (final path in wanted) {
      final source = File(p.join(docs.path, path));
      if (!await source.exists()) continue;
      final target = File(p.join(staging.path, path));
      await target.parent.create(recursive: true);
      await source.copy(target.path);
    }

    // 3. Info file.
    final manifest = {
      'format': _manifestFormat,
      'app': 'memosyne',
      'schemaVersion': _db.schemaVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'counts': {
        'folders': await _count(_db, 'folders'),
        'notes': await _count(_db, 'notes'),
        'tasks': await _count(_db, 'tasks'),
      },
    };
    await File(p.join(staging.path, 'manifest.json'))
        .writeAsString(jsonEncode(manifest));

    // 4. Zip.
    final zipPath =
        p.join(temp.path, 'memosyne_backup_${dateKey(DateTime.now())}.zip');
    await ZipFileEncoder().zipDirectory(staging, filename: zipPath);
    await staging.delete(recursive: true);
    return File(zipPath);
  }

  static Future<int> _count(AppDatabase db, String table) async {
    final row =
        await db.customSelect('SELECT COUNT(*) AS c FROM $table').getSingle();
    return row.read<int>('c');
  }

  // ------------------------------------------------------------------ import

  /// Unpacks and opens a backup. Throws [BackupException] when it can't be used.
  Future<BackupImportSession> openBackup(File zip) async {
    final temp = await getTemporaryDirectory();
    final tempDir = Directory(p.join(temp.path, 'memosyne_import'));
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    await tempDir.create(recursive: true);

    try {
      try {
        await extractFileToDisk(zip.path, tempDir.path);
      } catch (_) {
        throw const BackupException(BackupProblem.invalid);
      }

      // The files may sit in a sub-folder of the zip: find the info file.
      File? manifestFile;
      await for (final entity in tempDir.list(recursive: true)) {
        if (entity is File && p.basename(entity.path) == 'manifest.json') {
          manifestFile = entity;
          break;
        }
      }
      if (manifestFile == null) {
        throw const BackupException(BackupProblem.invalid);
      }

      final Map<String, dynamic> manifest;
      try {
        manifest = jsonDecode(await manifestFile.readAsString())
            as Map<String, dynamic>;
      } catch (_) {
        throw const BackupException(BackupProblem.invalid);
      }
      if (manifest['format'] != _manifestFormat) {
        throw const BackupException(BackupProblem.invalid);
      }
      final version = manifest['schemaVersion'];
      if (version is! int) throw const BackupException(BackupProblem.invalid);
      if (version > _db.schemaVersion) {
        throw const BackupException(BackupProblem.newerVersion);
      }

      final root = manifestFile.parent;
      final dbFile = File(p.join(root.path, 'memosyne.sqlite'));
      if (!await dbFile.exists()) {
        throw const BackupException(BackupProblem.invalid);
      }

      // Open the backup's database. An older one is upgraded automatically.
      final backupDb = AppDatabase.fromExecutor(NativeDatabase(dbFile));
      try {
        return BackupImportSession(
          root: root,
          tempDir: tempDir,
          db: backupDb,
          folders: await _count(backupDb, 'folders'),
          notes: await _count(backupDb, 'notes'),
          tasks: await _count(backupDb, 'tasks'),
        );
      } catch (_) {
        await backupDb.close();
        throw const BackupException(BackupProblem.invalid);
      }
    } catch (_) {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
      rethrow;
    }
  }

  /// Adds everything of the backup to this phone as NEW items.
  /// Folders with the same name are reused. All or nothing.
  Future<ImportResult> importFrom(BackupImportSession session) async {
    final src = session.db;
    final docs = await getApplicationDocumentsDirectory();

    final folders = await src.select(src.folders).get();
    final notes = await src.select(src.notes).get();
    final tasks = await src.select(src.tasks).get();
    final reminders = await src.select(src.taskNotifications).get();
    final exceptions = await src.select(src.taskExceptions).get();
    final completions = await src.select(src.taskCompletions).get();
    final noteLinks = await src.select(src.taskNotes).get();

    // 1. Copy the pictures under new names.
    final oldPaths = <String>{};
    for (final row in await src.select(src.noteImages).get()) {
      if (_imagePath.hasMatch(row.filePath)) oldPaths.add(row.filePath);
    }
    for (final note in notes) {
      for (final m in _imagePath.allMatches(note.contentJson)) {
        oldPaths.add(m.group(0)!);
      }
    }
    final pathMap = <String, String>{};
    final copied = <File>[];
    final stamp = DateTime.now().microsecondsSinceEpoch;
    var counter = 0;
    try {
      await Directory(p.join(docs.path, 'images')).create(recursive: true);
      for (final old in oldPaths) {
        final source = File(p.join(session.root.path, old));
        if (!await source.exists()) continue;
        final fresh = 'images/imp_${stamp}_${counter++}${p.extension(old)}';
        copied.add(await source.copy(p.join(docs.path, fresh)));
        pathMap[old] = fresh;
      }

      // 2. Insert everything in one transaction.
      await _db.transaction(() async {
        final existing = await _db.select(_db.folders).get();
        final folderMap = <int, int>{};
        for (final folder in folders) {
          final same = existing.where(
            (e) => e.name.toLowerCase() == folder.name.toLowerCase(),
          );
          if (same.isNotEmpty) {
            folderMap[folder.id] = same.first.id;
            continue;
          }
          folderMap[folder.id] = await _db.into(_db.folders).insert(
                FoldersCompanion.insert(
                  name: folder.name,
                  createdAt: folder.createdAt,
                ),
              );
        }

        final noteMap = <int, int>{};
        for (final note in notes) {
          final json = note.contentJson.replaceAllMapped(
            _imagePath,
            (m) => pathMap[m.group(0)!] ?? m.group(0)!,
          );
          final oldFolder = note.folderId;
          final newNoteId = await _db.into(_db.notes).insert(
                NotesCompanion.insert(
                  folderId: Value<int?>(
                    oldFolder == null ? null : folderMap[oldFolder],
                  ),
                  title: Value(note.title),
                  contentJson: Value(json),
                  contentText: Value(note.contentText),
                  createdAt: note.createdAt,
                  updatedAt: note.updatedAt,
                ),
              );
          noteMap[note.id] = newNoteId;
          for (final used
              in _imagePath.allMatches(json).map((m) => m.group(0)!).toSet()) {
            if (!pathMap.containsValue(used)) continue;
            await _db.into(_db.noteImages).insert(
                  NoteImagesCompanion.insert(
                    noteId: newNoteId,
                    filePath: used,
                    createdAt: note.createdAt,
                  ),
                );
          }
        }

        final taskMap = <int, int>{};
        for (final task in tasks) {
          taskMap[task.id] = await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  title: task.title,
                  detail: Value(task.detail),
                  startDate: task.startDate,
                  endDate: task.endDate,
                  recurrenceRule: Value<String?>(task.recurrenceRule),
                  stopNotifyWhenDone: Value(task.stopNotifyWhenDone),
                  completedAt: Value<int?>(task.completedAt),
                  createdAt: task.createdAt,
                  updatedAt: task.updatedAt,
                ),
              );
        }
        // Edited single occurrences point to their series: link them again.
        for (final task in tasks) {
          final parent = task.detachedFromId;
          final day = task.detachedFromDate;
          if (parent == null || day == null) continue;
          final newParent = taskMap[parent];
          final newId = taskMap[task.id];
          if (newParent == null || newId == null) continue;
          await (_db.update(_db.tasks)..where((t) => t.id.equals(newId))).write(
            TasksCompanion(
              detachedFromId: Value<int?>(newParent),
              detachedFromDate: Value<String?>(day),
            ),
          );
        }

        for (final row in reminders) {
          final id = taskMap[row.taskId];
          if (id == null) continue;
          await _db.into(_db.taskNotifications).insert(
                TaskNotificationsCompanion.insert(
                  taskId: id,
                  notifyTime: row.notifyTime,
                ),
              );
        }
        for (final row in exceptions) {
          final id = taskMap[row.taskId];
          if (id == null) continue;
          await _db.into(_db.taskExceptions).insert(
                TaskExceptionsCompanion.insert(
                  taskId: id,
                  occurrenceDate: row.occurrenceDate,
                ),
              );
        }
        for (final row in completions) {
          final id = taskMap[row.taskId];
          if (id == null) continue;
          await _db.into(_db.taskCompletions).insert(
                TaskCompletionsCompanion.insert(
                  taskId: id,
                  occurrenceDate: row.occurrenceDate,
                  completedAt: row.completedAt,
                ),
              );
        }
        for (final row in noteLinks) {
          final taskId = taskMap[row.taskId];
          final noteId = noteMap[row.noteId];
          if (taskId == null || noteId == null) continue;
          await _db.into(_db.taskNotes).insert(
                TaskNotesCompanion.insert(taskId: taskId, noteId: noteId),
              );
        }
      });
    } catch (_) {
      // Nothing was added: remove the pictures that were already copied.
      for (final file in copied) {
        try {
          await file.delete();
        } catch (_) {}
      }
      rethrow;
    }

    return ImportResult(
      folders: folders.length,
      notes: notes.length,
      tasks: tasks.length,
      hasReminders: reminders.isNotEmpty,
    );
  }

  /// Closes the backup database and removes the unpacked files.
  Future<void> closeBackup(BackupImportSession session) async {
    try {
      await session.db.close();
    } finally {
      if (await session.tempDir.exists()) {
        await session.tempDir.delete(recursive: true);
      }
    }
  }
}
