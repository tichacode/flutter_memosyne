import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/core/database/database_provider.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/tasks_repository.dart';


final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepository(ref.watch(databaseProvider)),
);

/// Today's date (date-only). Emits again after midnight.
/// The Calendar page also refreshes it when the app comes back to the screen,
/// because timers can stop while the phone sleeps.
final todayProvider = StreamProvider<DateTime>((ref) async* {
  while (true) {
    final now = DateTime.now();
    final today = dateOnly(now);
    yield today;
    final nextMidnight = addDays(today, 1);
    await Future<void>.delayed(
      nextMidnight.difference(now) + const Duration(seconds: 1),
    );
  }
});

/// Occurrences of one day. The argument is a date key, e.g. '2026-12-03'.
final dayOccurrencesProvider =
    StreamProvider.autoDispose.family<List<TaskOccurrence>, String>(
  (ref, key) {
    final day = parseDateKey(key);
    return ref.watch(tasksRepositoryProvider).watchOccurrences(day, day);
  },
);

final taskDetailsProvider =
    FutureProvider.autoDispose.family<TaskDetails?, int>(
  (ref, id) => ref.watch(tasksRepositoryProvider).getTaskDetails(id),
);

/// A whole year plus one month on each side (for the month calendar).
final yearOccurrencesProvider =
    StreamProvider.autoDispose.family<List<TaskOccurrence>, int>(
  (ref, year) => ref.watch(tasksRepositoryProvider).watchOccurrences(
        DateTime(year - 1, 12, 1),
        DateTime(year + 1, 1, 31),
      ),
);

final taskSearchProvider =
    StreamProvider.autoDispose.family<TaskSearchResult, String>(
  (ref, query) => ref.watch(tasksRepositoryProvider).watchSearch(query),
);
