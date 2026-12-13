import 'package:memosyne/core/database/app_database.dart';

/// Everything the add/edit screen can change on a task.
/// Dates are date-only (the time part is ignored).
class TaskInput {
  const TaskInput({
    required this.title,
    this.detail = '',
    required this.startDate,
    required this.endDate,
    this.recurrenceRule,
    this.stopNotifyWhenDone = true,
    this.notifyTimes = const [],
    this.noteIds = const [],
  });

  final String title;
  final String detail;
  final DateTime startDate;

  /// Same as [startDate] for a single-day task.
  final DateTime endDate;

  /// RRULE text, or null = does not repeat. Multi-day tasks cannot repeat.
  final String? recurrenceRule;
  final bool stopNotifyWhenDone;

  /// 'HH:MM' strings (24 hour). Duplicates are removed, result is sorted.
  final List<String> notifyTimes;
  final List<int> noteIds;
}

/// A task with its notification times and linked notes (for the edit screen).
class TaskDetails {
  const TaskDetails({
    required this.task,
    required this.notifyTimes,
    required this.noteIds,
    this.completedDates = const {},
  });

  final Task task;
  final List<String> notifyTimes;
  final List<int> noteIds;

  /// Repeating tasks only: the days ('YYYY-MM-DD') that were marked done.
  final Set<String> completedDates;
}

/// One task on one day, with its done status for that day.
///
/// This is THE shared concept of Phase 2: the Today list, the month calendar
/// (dots) and the notification scheduler all read occurrences.
class TaskOccurrence {
  const TaskOccurrence({
    required this.task,
    required this.date,
    required this.isDone,
    required this.notifyTimes,
  });

  final Task task;

  /// The day this occurrence belongs to (date-only, local).
  final DateTime date;
  final bool isDone;

  /// Sorted 'HH:MM' times; empty = the user set no notification.
  final List<String> notifyTimes;

  bool get hasNotification => notifyTimes.isNotEmpty;
  bool get isMultiDay => task.startDate != task.endDate;
  bool get isRecurring => task.recurrenceRule != null;
}

/// Result of a task search (3A).
class TaskSearchResult {
  const TaskSearchResult({this.tasks = const [], this.repeating = const []});

  /// Tasks that do not repeat: one entry per task, dated on its start date.
  final List<TaskOccurrence> tasks;

  /// Repeating tasks: one entry per task, dated on its next day
  /// (or its last day when the series has ended).
  final List<TaskOccurrence> repeating;
}
