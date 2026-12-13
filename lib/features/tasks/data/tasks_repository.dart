import 'package:drift/drift.dart';
import 'package:memosyne/core/database/app_database.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:rrule/rrule.dart' show RecurrenceRule;

class TasksRepository {
  TasksRepository(this._db);

  final AppDatabase _db;

  int _now() => DateTime.now().millisecondsSinceEpoch;

  static final RegExp _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  /// Throws [ArgumentError] when the input breaks a rule.
  void _validate(TaskInput input) {
    if (input.title.trim().isEmpty) {
      throw ArgumentError('Title is required');
    }
    final start = dateOnly(input.startDate);
    final end = dateOnly(input.endDate);
    if (end.isBefore(start)) {
      throw ArgumentError('End date is before start date');
    }
    final rule = input.recurrenceRule;
    if (rule != null) {
      if (end != start) throw ArgumentError('A multi-day task cannot repeat');
      if (_parseRule(rule) == null) {
        throw ArgumentError('Invalid repeat rule: $rule');
      }
    }
    for (final time in input.notifyTimes) {
      if (!_timePattern.hasMatch(time)) {
        throw ArgumentError('Invalid notification time: $time');
      }
    }
  }

  static RecurrenceRule? _parseRule(String text) {
    try {
      return RecurrenceRule.fromString(text);
    } catch (_) {
      return null;
    }
  }

  Future<Task?> _getTask(int id) =>
      (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  static String _shiftKey(String key, int delta) =>
      dateKey(addDays(parseDateKey(key), delta));

  // ------------------------------------------------------------ create / edit

  Future<int> createTask(TaskInput input) async {
    _validate(input);
    return _db.transaction(() => _insertTask(input));
  }

  /// Inserts a task row and its children. Call inside a transaction.
  Future<int> _insertTask(
    TaskInput input, {
    int? detachedFromId,
    String? detachedFromDate,
    bool done = false,
  }) async {
    final now = _now();
    final id = await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            title: input.title.trim(),
            detail: Value(input.detail.trim()),
            startDate: dateKey(input.startDate),
            endDate: dateKey(input.endDate),
            recurrenceRule: Value(input.recurrenceRule),
            stopNotifyWhenDone: Value(input.stopNotifyWhenDone),
            completedAt:
                Value<int?>(done && input.recurrenceRule == null ? now : null),
            detachedFromId: Value<int?>(detachedFromId),
            detachedFromDate: Value<String?>(detachedFromDate),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _replaceChildren(id, input);
    return id;
  }

  Future<void> updateTask(int id, TaskInput input) async {
    _validate(input);
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          title: Value(input.title.trim()),
          detail: Value(input.detail.trim()),
          startDate: Value(dateKey(input.startDate)),
          endDate: Value(dateKey(input.endDate)),
          recurrenceRule: Value(input.recurrenceRule),
          stopNotifyWhenDone: Value(input.stopNotifyWhenDone),
          // A repeating task keeps done state per day, never on the task itself.
          completedAt: input.recurrenceRule != null
              ? const Value<int?>(null)
              : const Value<int?>.absent(),
          updatedAt: Value(_now()),
        ),
      );
      await _replaceChildren(id, input);
    });
  }

  /// Rewrites notification times and note links of a task.
  Future<void> _replaceChildren(int taskId, TaskInput input) async {
    await (_db.delete(_db.taskNotifications)
          ..where((t) => t.taskId.equals(taskId)))
        .go();
    final times = input.notifyTimes.toSet().toList()..sort();
    for (final time in times) {
      await _db.into(_db.taskNotifications).insert(
            TaskNotificationsCompanion.insert(taskId: taskId, notifyTime: time),
          );
    }

    await (_db.delete(_db.taskNotes)..where((t) => t.taskId.equals(taskId)))
        .go();
    for (final noteId in input.noteIds.toSet()) {
      await _db.into(_db.taskNotes).insert(
            TaskNotesCompanion.insert(taskId: taskId, noteId: noteId),
          );
    }
  }

  // ------------------------------------------------------------------ delete

  /// Deletes the task, its notification times, done marks, exceptions, note
  /// links and (for a recurring task) its edited single-occurrence copies.
  Future<void> deleteTask(int id) => _db.transaction(() => _deleteSeries(id));

  Future<void> _deleteSeries(int id) async {
    final copies = await (_db.select(_db.tasks)
          ..where((t) => t.detachedFromId.equals(id)))
        .get();
    for (final copy in copies) {
      await _deleteTaskRows(copy.id);
    }
    await _deleteTaskRows(id);
  }

  Future<void> _deleteTaskRows(int id) async {
    await (_db.delete(_db.taskNotifications)..where((t) => t.taskId.equals(id)))
        .go();
    await (_db.delete(_db.taskExceptions)..where((t) => t.taskId.equals(id)))
        .go();
    await (_db.delete(_db.taskCompletions)..where((t) => t.taskId.equals(id)))
        .go();
    await (_db.delete(_db.taskNotes)..where((t) => t.taskId.equals(id))).go();
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  }

  // -------------------------------------------------------------------- read

  Future<TaskDetails?> getTaskDetails(int id) async {
    final task = await _getTask(id);
    if (task == null) return null;

    final times = await (_db.select(_db.taskNotifications)
          ..where((t) => t.taskId.equals(id))
          ..orderBy([(t) => OrderingTerm.asc(t.notifyTime)]))
        .get();
    final links = await (_db.select(_db.taskNotes)
          ..where((t) => t.taskId.equals(id)))
        .get();

    var completedDates = <String>{};
    if (task.recurrenceRule != null) {
      final done = await (_db.select(_db.taskCompletions)
            ..where((t) => t.taskId.equals(id)))
          .get();
      completedDates = done.map((row) => row.occurrenceDate).toSet();
    }

    return TaskDetails(
      task: task,
      notifyTimes: times.map((r) => r.notifyTime).toList(),
      noteIds: links.map((r) => r.noteId).toList(),
      completedDates: completedDates,
    );
  }

  // -------------------------------------------------------------------- done

  /// Marks one task done / not done.
  /// Non-recurring task (single or multi-day): one flag for the whole task,
  /// [date] is ignored. Recurring task: only that day ([date]) changes.
  Future<void> setDone(int taskId, DateTime date, bool done) {
    return _db.transaction(() async {
      final task = await _getTask(taskId);
      if (task == null) return;

      if (task.recurrenceRule == null) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
          TasksCompanion(completedAt: Value<int?>(done ? _now() : null)),
        );
      } else {
        await _setCompletion(taskId, dateKey(date), done);
      }
    });
  }

  Future<void> _setCompletion(int taskId, String key, bool done) async {
    if (done) {
      await _db.into(_db.taskCompletions).insertOnConflictUpdate(
            TaskCompletionsCompanion.insert(
              taskId: taskId,
              occurrenceDate: key,
              completedAt: _now(),
            ),
          );
    } else {
      await _deleteCompletion(taskId, key);
    }
  }

  Future<void> _deleteCompletion(int taskId, String key) async {
    await (_db.delete(_db.taskCompletions)
          ..where(
            (t) => t.taskId.equals(taskId) & t.occurrenceDate.equals(key),
          ))
        .go();
  }

  // -------------------------------------------- repeating: delete / edit (2G)

  /// Deletes one occurrence, this and the following ones, or the whole series.
  Future<void> deleteRepeating(
    int taskId,
    DateTime occurrenceDate,
    RepeatScope scope,
  ) {
    return _db.transaction(() async {
      final task = await _getTask(taskId);
      if (task == null) return;
      final day = dateOnly(occurrenceDate);

      if (task.recurrenceRule == null || scope == RepeatScope.all) {
        await _deleteSeries(taskId);
        return;
      }

      if (scope == RepeatScope.thisOnly) {
        await _hideOccurrence(taskId, dateKey(day));
        await _deleteCompletion(taskId, dateKey(day));
        return;
      }

      // This and following. From the first day on, that is the whole series.
      if (!day.isAfter(parseDateKey(task.startDate))) {
        await _deleteSeries(taskId);
        return;
      }
      await _removeFollowing(task, day, deleteCopies: true);
      await _truncate(task, addDays(day, -1));
    });
  }

  /// Saves the edit form of a REPEATING task for the chosen [scope].
  ///
  /// [occurrenceDate] = the day that was opened, [input] = the new values
  /// (its start date is the date shown in the form), [repeat] = the repeat
  /// settings in the form (null = "does not repeat"), [repeatWasEdited] =
  /// the user opened the repeat popup, [isDone] = done state of that day.
  Future<void> saveRepeatingEdit({
    required int taskId,
    required DateTime occurrenceDate,
    required RepeatScope scope,
    required TaskInput input,
    required RepeatSettings? repeat,
    required bool repeatWasEdited,
    required bool isDone,
  }) async {
    if (input.title.trim().isEmpty) throw ArgumentError('Title is required');

    await _db.transaction(() async {
      final task = await _getTask(taskId);
      if (task == null) return;
      final oldSettings = task.recurrenceRule == null
          ? null
          : RepeatSettings.fromRuleString(task.recurrenceRule!);

      final day = dateOnly(occurrenceDate);
      final dayKey = dateKey(day);
      final edited = dateOnly(input.startDate);
      final delta = daysBetween(day, edited);
      final startOld = parseDateKey(task.startDate);

      // Without changes to the pattern, the pattern moves along with the date.
      final newSettings = repeat == null
          ? null
          : (repeatWasEdited ? repeat : repeat.shiftedByDays(delta));

      var effective = scope;
      if (effective == RepeatScope.thisAndFollowing && !day.isAfter(startOld)) {
        effective = RepeatScope.all; // the first day: same as the whole series
      }

      // ---- this occurrence only: a separate one-off task + hide the day
      if (effective == RepeatScope.thisOnly) {
        await _hideOccurrence(taskId, dayKey);
        await _deleteCompletion(taskId, dayKey);
        await _insertTask(
          TaskInput(
            title: input.title,
            detail: input.detail,
            startDate: input.startDate,
            endDate: input.endDate,
            recurrenceRule: null,
            stopNotifyWhenDone: input.stopNotifyWhenDone,
            notifyTimes: input.notifyTimes,
            noteIds: input.noteIds,
          ),
          detachedFromId: taskId,
          detachedFromDate: dayKey,
          done: isDone,
        );
        return;
      }

      // ---- this and following: end the old series, start a new one
      if (effective == RepeatScope.thisAndFollowing) {
        var settings = newSettings;
        if (settings != null &&
            settings.endType == RepeatEnd.afterCount &&
            !repeatWasEdited &&
            oldSettings != null &&
            oldSettings.count != null) {
          // "10 times" in total: the new series gets only what is left.
          final left = oldSettings.count! - _occurrencesBefore(task, day);
          settings = settings.withCount(left < 1 ? 1 : left);
        }

        final newId = await _insertTask(
          TaskInput(
            title: input.title,
            detail: input.detail,
            startDate: edited,
            endDate: settings == null ? input.endDate : edited,
            recurrenceRule: settings?.toRuleString(edited),
            stopNotifyWhenDone: input.stopNotifyWhenDone,
            notifyTimes: input.notifyTimes,
            noteIds: input.noteIds,
          ),
          done: isDone,
        );

        if (settings != null) {
          await _moveFollowing(
            fromTaskId: taskId,
            toTaskId: newId,
            fromDay: day,
            delta: delta,
          );
          await _setCompletion(newId, dateKey(edited), isDone);
        } else {
          await _removeFollowing(task, day, deleteCopies: false);
        }
        await _truncate(task, addDays(day, -1));
        return;
      }

      // ---- all occurrences
      if (newSettings == null) {
        // The series becomes one single task on the edited date.
        await (_db.delete(_db.taskCompletions)
              ..where((t) => t.taskId.equals(taskId)))
            .go();
        await (_db.delete(_db.taskExceptions)
              ..where((t) => t.taskId.equals(taskId)))
            .go();
        await (_db.update(_db.tasks)
              ..where((t) => t.detachedFromId.equals(taskId)))
            .write(
          const TasksCompanion(
            detachedFromId: Value<int?>(null),
            detachedFromDate: Value<String?>(null),
          ),
        );
        await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
          TasksCompanion(
            title: Value(input.title.trim()),
            detail: Value(input.detail.trim()),
            startDate: Value(dateKey(edited)),
            endDate: Value(dateKey(dateOnly(input.endDate))),
            recurrenceRule: const Value<String?>(null),
            stopNotifyWhenDone: Value(input.stopNotifyWhenDone),
            completedAt: Value<int?>(isDone ? _now() : null),
            updatedAt: Value(_now()),
          ),
        );
        await _replaceChildren(taskId, input);
        return;
      }

      if (delta != 0) await _shiftChildren(taskId, delta);
      final newStart = addDays(startOld, delta);
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          title: Value(input.title.trim()),
          detail: Value(input.detail.trim()),
          startDate: Value(dateKey(newStart)),
          endDate: Value(dateKey(newStart)),
          recurrenceRule: Value<String?>(newSettings.toRuleString(newStart)),
          stopNotifyWhenDone: Value(input.stopNotifyWhenDone),
          completedAt: const Value<int?>(null),
          updatedAt: Value(_now()),
        ),
      );
      await _replaceChildren(taskId, input);
      await _setCompletion(taskId, dateKey(edited), isDone);
    });
  }

  /// Hides one day of a series (a "deleted" occurrence).
  Future<void> _hideOccurrence(int taskId, String key) async {
    await _db.into(_db.taskExceptions).insert(
          TaskExceptionsCompanion.insert(taskId: taskId, occurrenceDate: key),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Ends the series on [lastDay] (the rule gets an "until" date).
  Future<void> _truncate(Task task, DateTime lastDay) async {
    final settings = RepeatSettings.fromRuleString(task.recurrenceRule!);
    if (settings == null) return;
    final start = parseDateKey(task.startDate);
    await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
      TasksCompanion(
        recurrenceRule:
            Value<String?>(settings.withEndOn(lastDay).toRuleString(start)),
        updatedAt: Value(_now()),
      ),
    );
  }

  /// How many occurrences of the series come before [day].
  int _occurrencesBefore(Task task, DateTime day) {
    final rule = _parseRule(task.recurrenceRule!);
    if (rule == null) return 0;
    final start = parseDateKey(task.startDate);
    final limit = DateTime.utc(day.year, day.month, day.day);
    return rule
        .getInstances(start: DateTime.utc(start.year, start.month, start.day))
        .takeWhile((instance) => instance.isBefore(limit))
        .take(20000)
        .length;
  }

  /// Removes done marks, hidden days and edited copies from [from] on.
  /// Copies are deleted, or only detached from the series ([deleteCopies] false).
  Future<void> _removeFollowing(
    Task task,
    DateTime from, {
    required bool deleteCopies,
  }) async {
    final fromKey = dateKey(from);
    await (_db.delete(_db.taskCompletions)
          ..where(
            (t) =>
                t.taskId.equals(task.id) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .go();
    await (_db.delete(_db.taskExceptions)
          ..where(
            (t) =>
                t.taskId.equals(task.id) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .go();

    final copies = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.detachedFromId.equals(task.id) &
                t.detachedFromDate.isBiggerOrEqualValue(fromKey),
          ))
        .get();
    for (final copy in copies) {
      if (deleteCopies) {
        await _deleteTaskRows(copy.id);
      } else {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(copy.id))).write(
          const TasksCompanion(
            detachedFromId: Value<int?>(null),
            detachedFromDate: Value<String?>(null),
          ),
        );
      }
    }
  }

  /// Moves done marks, hidden days and edited copies from [fromDay] on to
  /// another series, shifting their dates by [delta] days.
  Future<void> _moveFollowing({
    required int fromTaskId,
    required int toTaskId,
    required DateTime fromDay,
    required int delta,
  }) async {
    final fromKey = dateKey(fromDay);

    final done = await (_db.select(_db.taskCompletions)
          ..where(
            (t) =>
                t.taskId.equals(fromTaskId) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .get();
    for (final row in done) {
      await _db.into(_db.taskCompletions).insertOnConflictUpdate(
            TaskCompletionsCompanion.insert(
              taskId: toTaskId,
              occurrenceDate: _shiftKey(row.occurrenceDate, delta),
              completedAt: row.completedAt,
            ),
          );
    }
    await (_db.delete(_db.taskCompletions)
          ..where(
            (t) =>
                t.taskId.equals(fromTaskId) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .go();

    final hidden = await (_db.select(_db.taskExceptions)
          ..where(
            (t) =>
                t.taskId.equals(fromTaskId) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .get();
    for (final row in hidden) {
      await _hideOccurrence(toTaskId, _shiftKey(row.occurrenceDate, delta));
    }
    await (_db.delete(_db.taskExceptions)
          ..where(
            (t) =>
                t.taskId.equals(fromTaskId) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey),
          ))
        .go();

    final copies = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.detachedFromId.equals(fromTaskId) &
                t.detachedFromDate.isBiggerOrEqualValue(fromKey),
          ))
        .get();
    for (final copy in copies) {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(copy.id))).write(
        TasksCompanion(
          detachedFromId: Value<int?>(toTaskId),
          detachedFromDate:
              Value<String?>(_shiftKey(copy.detachedFromDate!, delta)),
        ),
      );
    }
  }

  /// Shifts all done marks, hidden days and copy links of a series by [delta].
  Future<void> _shiftChildren(int taskId, int delta) async {
    final done = await (_db.select(_db.taskCompletions)
          ..where((t) => t.taskId.equals(taskId)))
        .get();
    await (_db.delete(_db.taskCompletions)
          ..where((t) => t.taskId.equals(taskId)))
        .go();
    for (final row in done) {
      await _db.into(_db.taskCompletions).insertOnConflictUpdate(
            TaskCompletionsCompanion.insert(
              taskId: taskId,
              occurrenceDate: _shiftKey(row.occurrenceDate, delta),
              completedAt: row.completedAt,
            ),
          );
    }

    final hidden = await (_db.select(_db.taskExceptions)
          ..where((t) => t.taskId.equals(taskId)))
        .get();
    await (_db.delete(_db.taskExceptions)
          ..where((t) => t.taskId.equals(taskId)))
        .go();
    for (final row in hidden) {
      await _hideOccurrence(taskId, _shiftKey(row.occurrenceDate, delta));
    }

    final copies = await (_db.select(_db.tasks)
          ..where((t) => t.detachedFromId.equals(taskId)))
        .get();
    for (final copy in copies) {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(copy.id))).write(
        TasksCompanion(
          detachedFromDate:
              Value<String?>(_shiftKey(copy.detachedFromDate!, delta)),
        ),
      );
    }
  }

  // ------------------------------------------------------------- occurrences

  /// All occurrences from [from] to [to] (both inclusive, date-only).
  /// Order: by day, unfinished first, then in the order tasks were created.
  Future<List<TaskOccurrence>> occurrencesBetween(
    DateTime from,
    DateTime to,
  ) async {
    final fromDay = dateOnly(from);
    final toDay = dateOnly(to);
    final fromKey = dateKey(fromDay);
    final toKey = dateKey(toDay);

    // Non-recurring tasks whose date range touches [from, to].
    final oneOffs = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.recurrenceRule.isNull() &
                t.startDate.isSmallerOrEqualValue(toKey) &
                t.endDate.isBiggerOrEqualValue(fromKey),
          ))
        .get();

    // Repeating tasks that started on or before [to].
    final repeating = await (_db.select(_db.tasks)
          ..where(
            (t) =>
                t.recurrenceRule.isNotNull() &
                t.startDate.isSmallerOrEqualValue(toKey),
          ))
        .get();

    final timesByTask = await _notifyTimesFor(
      [...oneOffs, ...repeating].map((t) => t.id).toList(),
    );
    final repeatingIds = repeating.map((t) => t.id).toList();
    final exceptions = await _exceptionKeys(repeatingIds, fromKey, toKey);
    final completions = await _completionKeys(repeatingIds, fromKey, toKey);

    final result = <TaskOccurrence>[];

    for (final task in oneOffs) {
      final start = parseDateKey(task.startDate);
      final end = parseDateKey(task.endDate);
      var day = start.isBefore(fromDay) ? fromDay : start;
      final last = end.isAfter(toDay) ? toDay : end;
      while (!day.isAfter(last)) {
        result.add(
          TaskOccurrence(
            task: task,
            date: day,
            isDone: task.completedAt != null,
            notifyTimes: timesByTask[task.id] ?? const [],
          ),
        );
        day = addDays(day, 1);
      }
    }

    // The rrule package works with UTC "calendar days": we give it midnight
    // UTC of the start date and read year/month/day back from the results.
    final fromUtc = DateTime.utc(fromDay.year, fromDay.month, fromDay.day);
    final toUtc = DateTime.utc(toDay.year, toDay.month, toDay.day);
    for (final task in repeating) {
      final rule = _parseRule(task.recurrenceRule!);
      if (rule == null) continue;
      final start = parseDateKey(task.startDate);
      final startUtc = DateTime.utc(start.year, start.month, start.day);

      final instances = rule
          .getInstances(start: startUtc)
          .takeWhile((instance) => !instance.isAfter(toUtc))
          .take(20000); // safety net
      for (final instance in instances) {
        if (instance.isBefore(fromUtc)) continue;
        final day = DateTime(instance.year, instance.month, instance.day);
        final key = '${task.id}|${dateKey(day)}';
        if (exceptions.contains(key)) continue;
        result.add(
          TaskOccurrence(
            task: task,
            date: day,
            isDone: completions.contains(key),
            notifyTimes: timesByTask[task.id] ?? const [],
          ),
        );
      }
    }

    result.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final byCreated = a.task.createdAt.compareTo(b.task.createdAt);
      if (byCreated != 0) return byCreated;
      return a.task.id.compareTo(b.task.id);
    });
    return result;
  }

  Future<Map<int, List<String>>> _notifyTimesFor(List<int> taskIds) async {
    if (taskIds.isEmpty) return {};
    final rows = await (_db.select(_db.taskNotifications)
          ..where((t) => t.taskId.isIn(taskIds))
          ..orderBy([(t) => OrderingTerm.asc(t.notifyTime)]))
        .get();
    final map = <int, List<String>>{};
    for (final row in rows) {
      map.putIfAbsent(row.taskId, () => <String>[]).add(row.notifyTime);
    }
    return map;
  }

  /// '<taskId>|<date>' of deleted occurrences inside the range.
  Future<Set<String>> _exceptionKeys(
    List<int> taskIds,
    String fromKey,
    String toKey,
  ) async {
    if (taskIds.isEmpty) return {};
    final rows = await (_db.select(_db.taskExceptions)
          ..where(
            (t) =>
                t.taskId.isIn(taskIds) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey) &
                t.occurrenceDate.isSmallerOrEqualValue(toKey),
          ))
        .get();
    return rows.map((r) => '${r.taskId}|${r.occurrenceDate}').toSet();
  }

  /// '<taskId>|<date>' of occurrences marked done inside the range.
  Future<Set<String>> _completionKeys(
    List<int> taskIds,
    String fromKey,
    String toKey,
  ) async {
    if (taskIds.isEmpty) return {};
    final rows = await (_db.select(_db.taskCompletions)
          ..where(
            (t) =>
                t.taskId.isIn(taskIds) &
                t.occurrenceDate.isBiggerOrEqualValue(fromKey) &
                t.occurrenceDate.isSmallerOrEqualValue(toKey),
          ))
        .get();
    return rows.map((r) => '${r.taskId}|${r.occurrenceDate}').toSet();
  }

  /// Same as [occurrencesBetween], but emits again whenever a task, a
  /// notification time, a done mark or an exception changes.
  Stream<List<TaskOccurrence>> watchOccurrences(
    DateTime from,
    DateTime to,
  ) async* {
    yield await occurrencesBetween(from, to);
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.tasks,
        _db.taskNotifications,
        _db.taskCompletions,
        _db.taskExceptions,
      ]),
    );
    await for (final _ in changes) {
      yield await occurrencesBetween(from, to);
    }
  }

  // -------------------------------------------------------------- search (3A)

  /// Tasks whose title or detail contains [query].
  /// Non-repeating tasks: one result per task, dated on its start date.
  /// Repeating tasks: one result per task, dated on its next day
  /// (or its last day when the series has already ended).
  Future<TaskSearchResult> searchTasks(String query, {DateTime? today}) async {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return const TaskSearchResult();
    final todayDay = dateOnly(today ?? DateTime.now());

    final all = await _db.select(_db.tasks).get();
    final matches = all
        .where(
          (t) =>
              t.title.toLowerCase().contains(needle) ||
              t.detail.toLowerCase().contains(needle),
        )
        .toList();
    if (matches.isEmpty) return const TaskSearchResult();

    final timesByTask = await _notifyTimesFor(matches.map((t) => t.id).toList());
    final repeatingIds = matches
        .where((t) => t.recurrenceRule != null)
        .map((t) => t.id)
        .toList();
    final hidden = await _allExceptionKeys(repeatingIds);
    final done = await _allCompletionKeys(repeatingIds);

    final oneOffs = <TaskOccurrence>[];
    final repeating = <TaskOccurrence>[];
    for (final task in matches) {
      final times = timesByTask[task.id] ?? const <String>[];
      if (task.recurrenceRule == null) {
        oneOffs.add(
          TaskOccurrence(
            task: task,
            date: parseDateKey(task.startDate),
            isDone: task.completedAt != null,
            notifyTimes: times,
          ),
        );
      } else {
        final day = _nextOrLastDay(task, todayDay, hidden);
        if (day == null) continue;
        repeating.add(
          TaskOccurrence(
            task: task,
            date: day,
            isDone: done.contains('${task.id}|${dateKey(day)}'),
            notifyTimes: times,
          ),
        );
      }
    }
    return TaskSearchResult(tasks: oneOffs, repeating: repeating);
  }

  /// The first day of a repeating task on or after [today]; if the series has
  /// ended, its last day. Hidden (deleted) days are skipped.
  DateTime? _nextOrLastDay(Task task, DateTime today, Set<String> hidden) {
    final rule = _parseRule(task.recurrenceRule!);
    if (rule == null) return null;
    final start = parseDateKey(task.startDate);
    final todayUtc = DateTime.utc(today.year, today.month, today.day);
    DateTime? last;
    final instances = rule
        .getInstances(start: DateTime.utc(start.year, start.month, start.day))
        .take(20000); // safety net
    for (final instance in instances) {
      final day = DateTime(instance.year, instance.month, instance.day);
      if (hidden.contains('${task.id}|${dateKey(day)}')) continue;
      if (!instance.isBefore(todayUtc)) return day;
      last = day;
    }
    return last;
  }

  Future<Set<String>> _allExceptionKeys(List<int> taskIds) async {
    if (taskIds.isEmpty) return {};
    final rows = await (_db.select(_db.taskExceptions)
          ..where((t) => t.taskId.isIn(taskIds)))
        .get();
    return rows.map((r) => '${r.taskId}|${r.occurrenceDate}').toSet();
  }

  Future<Set<String>> _allCompletionKeys(List<int> taskIds) async {
    if (taskIds.isEmpty) return {};
    final rows = await (_db.select(_db.taskCompletions)
          ..where((t) => t.taskId.isIn(taskIds)))
        .get();
    return rows.map((r) => '${r.taskId}|${r.occurrenceDate}').toSet();
  }

  /// Same as [searchTasks], but emits again when tasks change.
  Stream<TaskSearchResult> watchSearch(String query) async* {
    yield await searchTasks(query);
    final changes = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.tasks,
        _db.taskNotifications,
        _db.taskCompletions,
        _db.taskExceptions,
      ]),
    );
    await for (final _ in changes) {
      yield await searchTasks(query);
    }
  }


  // ------------------------------------------------------------------- debug

  /// Number of rows that belong to a task in the child tables.
  Future<int> countChildRows(int taskId) async {
    var total = 0;
    total += (await (_db.select(_db.taskNotifications)
              ..where((t) => t.taskId.equals(taskId)))
            .get())
        .length;
    total += (await (_db.select(_db.taskExceptions)
              ..where((t) => t.taskId.equals(taskId)))
            .get())
        .length;
    total += (await (_db.select(_db.taskCompletions)
              ..where((t) => t.taskId.equals(taskId)))
            .get())
        .length;
    total += (await (_db.select(_db.taskNotes)
              ..where((t) => t.taskId.equals(taskId)))
            .get())
        .length;
    return total;
  }
}
