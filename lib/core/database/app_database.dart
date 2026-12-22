import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// v1: notes tables.   v2: task tables (Phase 2).
// Timestamps are Unix epoch milliseconds (UTC); dates are 'YYYY-MM-DD' text.
// See memosyne_schema_draft.sql for the design notes.
// ---------------------------------------------------------------------------

class Folders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50).unique()();
  IntColumn get createdAt => integer()();
}

@TableIndex(name: 'idx_notes_folder', columns: {#folderId})
@TableIndex(name: 'idx_notes_updated', columns: {#updatedAt})
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// null = not in any folder ("Others"). Deleting a folder sets this to null.
  IntColumn get folderId => integer()
      .nullable()
      .references(Folders, #id, onDelete: KeyAction.setNull)();

  TextColumn get title => text().withDefault(const Constant(''))();

  /// flutter_quill Delta JSON. An empty document is '[{"insert":"\n"}]'.
  TextColumn get contentJson =>
      text().withDefault(const Constant('[{"insert":"\\n"}]'))();

  /// Plain-text copy used for card previews and (later) search.
  TextColumn get contentText => text().withDefault(const Constant(''))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@TableIndex(name: 'idx_note_images_note', columns: {#noteId})
class NoteImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId =>
      integer().references(Notes, #id, onDelete: KeyAction.cascade)();

  /// Path relative to the app documents directory, e.g. 'images/123.jpg'.
  TextColumn get filePath => text()();
  IntColumn get createdAt => integer()();
}

// ------------------------------- Phase 2 (v2): tasks -----------------------

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get detail => text().withDefault(const Constant(''))();

  /// Single-day task: start = end. Multi-day task: end > start.
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();

  /// null = does not repeat. Otherwise an RRULE string without DTSTART
  /// (DTSTART = startDate), e.g. 'FREQ=MONTHLY;BYMONTHDAY=25'. Used from part 2F.
  TextColumn get recurrenceRule => text().nullable()();

  BoolColumn get stopNotifyWhenDone =>
      boolean().withDefault(const Constant(true))();

  /// Done state of NON-recurring tasks (multi-day: done on every day).
  /// Recurring tasks keep per-day done state in task_completions.
  IntColumn get completedAt => integer().nullable()();

  /// Only for an edited single occurrence of a recurring task (part 2G).
  IntColumn get detachedFromId => integer()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get detachedFromDate => text().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  List<String> get customConstraints => [
        'CHECK (length(trim(title)) > 0)',
        "CHECK (start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        "CHECK (end_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        'CHECK (end_date >= start_date)',
        'CHECK (recurrence_rule IS NULL OR start_date = end_date)',
        'CHECK (recurrence_rule IS NULL OR completed_at IS NULL)',
        'CHECK ((detached_from_id IS NULL) = (detached_from_date IS NULL))',
        'CHECK (detached_from_id IS NULL OR recurrence_rule IS NULL)',
      ];
}

/// Notification times (time of day) of a task. They apply to every day the
/// task is active.
class TaskNotifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get notifyTime => text()(); // 'HH:MM'

  @override
  List<Set<Column>> get uniqueKeys => [
        {taskId, notifyTime},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK (notify_time GLOB '[0-1][0-9]:[0-5][0-9]' OR notify_time GLOB '2[0-3]:[0-5][0-9]')",
      ];
}

/// Occurrences of a recurring task that were deleted or replaced (part 2G).
class TaskExceptions extends Table {
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get occurrenceDate => text()();

  @override
  Set<Column> get primaryKey => {taskId, occurrenceDate};

  @override
  bool get withoutRowId => true;
}

/// Done state per day of a RECURRING task (a row = done that day).
class TaskCompletions extends Table {
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get occurrenceDate => text()();
  IntColumn get completedAt => integer()();

  @override
  Set<Column> get primaryKey => {taskId, occurrenceDate};

  @override
  bool get withoutRowId => true;
}

/// Link between tasks and notes (many-to-many).
class TaskNotes extends Table {
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get noteId =>
      integer().references(Notes, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {taskId, noteId};

  @override
  bool get withoutRowId => true;
}

@DriftDatabase(
  tables: [
    Folders,
    Notes,
    NoteImages,
    Tasks,
    TaskNotifications,
    TaskExceptions,
    TaskCompletions,
    TaskNotes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'memosyne'));

  /// Opens another database file (used to read a backup).
  AppDatabase.fromExecutor(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createTaskIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(tasks);
            await m.createTable(taskNotifications);
            await m.createTable(taskExceptions);
            await m.createTable(taskCompletions);
            await m.createTable(taskNotes);
            await _createTaskIndexes();
          }
        },
        beforeOpen: (details) async {
          // Must run on every connection, otherwise ON DELETE rules do nothing.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createTaskIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tasks_dates ON tasks(start_date, end_date)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tasks_recurring ON tasks(start_date) '
      'WHERE recurrence_rule IS NOT NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tasks_detached ON tasks(detached_from_id) '
      'WHERE detached_from_id IS NOT NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_task_notes_note ON task_notes(note_id)',
    );
  }
}
