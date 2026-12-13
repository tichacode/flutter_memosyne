import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/notes/data/notes_repository.dart';
import 'package:memosyne/features/notes/providers.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/tasks_repository.dart';
import 'package:memosyne/features/tasks/providers.dart';

/// TEMPORARY screen for checking part 2A on a real phone.
/// It is replaced by the real Calendar page in part 2B.
class DebugTasksPage extends ConsumerWidget {
  const DebugTasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(tasksRepositoryProvider);
    final today = dateOnly(DateTime.now());
    final occurrences = ref.watch(dayOccurrencesProvider(dateKey(today)));

    Future<void> add(
      String title, {
      int offset = 0,
      int extraDays = 0,
      List<String> times = const [],
    }) {
      final stamp = DateTime.now().toIso8601String().substring(11, 19);
      final start = addDays(today, offset);
      return repo.createTask(
        TaskInput(
          title: '$title $stamp',
          startDate: start,
          endDate: addDays(start, extraDays),
          notifyTimes: times,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('DEBUG tasks - ${dateKey(today)}')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => add('Today task'),
                    child: const Text('Add today'),
                  ),
                  FilledButton(
                    onPressed: () =>
                        add('Notify task', times: const ['08:00', '20:00']),
                    child: const Text('Add today + notify'),
                  ),
                  FilledButton(
                    onPressed: () => add('3-day task', extraDays: 2),
                    child: const Text('Add 3 days'),
                  ),
                  FilledButton(
                    onPressed: () => add('Tomorrow task', offset: 1),
                    child: const Text('Add tomorrow'),
                  ),
                  OutlinedButton(
                    onPressed: () => _showChecks(context, ref),
                    child: const Text('Run self-checks'),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "Shows today's tasks only. Unfinished first, finished at the bottom.",
              ),
            ),
            const Divider(),
            Expanded(
              child: occurrences.when(
                data: (list) {
                  if (list.isEmpty) {
                    return const Center(child: Text('No tasks today'));
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final occ = list[index];
                      final task = occ.task;
                      return ListTile(
                        leading: Checkbox(
                          value: occ.isDone,
                          onChanged: (value) =>
                              repo.setDone(task.id, occ.date, value ?? false),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration:
                                occ.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(
                          '${task.startDate} -> ${task.endDate}'
                          '${occ.isMultiDay ? '  (multi-day)' : ''}\n'
                          'notify: ${occ.hasNotification ? occ.notifyTimes.join(', ') : 'none'}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => repo.deleteTask(task.id),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('$error')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showChecks(BuildContext context, WidgetRef ref) async {
    final lines = await runTaskSelfChecks(
      ref.read(tasksRepositoryProvider),
      ref.read(notesRepositoryProvider),
    );
    if (!context.mounted) return;
    final problems = lines.where((l) => !l.startsWith('PASS')).length;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(problems == 0 ? 'All checks passed' : '$problems problem(s)'),
        content: SingleChildScrollView(child: SelectableText(lines.join('\n'))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Runs checks against the real database and cleans up after itself.
/// Every result line starts with PASS, FAIL or ERROR.
Future<List<String>> runTaskSelfChecks(
  TasksRepository tasks,
  NotesRepository notes,
) async {
  final out = <String>[];
  final createdTaskIds = <int>[];
  int? tempNoteId;

  void check(String name, bool ok, [String detail = '']) {
    final extra = (!ok && detail.isNotEmpty) ? '   ($detail)' : '';
    out.add('${ok ? 'PASS' : 'FAIL'}  $name$extra');
  }

  Future<bool> throwsArgumentError(Future<void> Function() action) async {
    try {
      await action();
      return false;
    } on ArgumentError {
      return true;
    } catch (_) {
      return false;
    }
  }

  String keys(Iterable<DateTime> days) => days.map(dateKey).join(',');

  try {
    final today = dateOnly(DateTime.now());

    // 1. Create with unsorted, duplicated notification times.
    final aId = await tasks.createTask(
      TaskInput(
        title: '[selfcheck] A',
        startDate: today,
        endDate: today,
        notifyTimes: const ['20:00', '08:00', '08:00'],
      ),
    );
    createdTaskIds.add(aId);
    final a = await tasks.getTaskDetails(aId);
    check(
      'notification times are sorted and de-duplicated',
      a != null && a.notifyTimes.join(',') == '08:00,20:00',
      '${a?.notifyTimes}',
    );

    // 2. It shows up today, not done.
    var todayList = await tasks.occurrencesBetween(today, today);
    final aOcc = todayList.where((o) => o.task.id == aId).toList();
    check(
      'new task appears today and is not done',
      aOcc.length == 1 && !aOcc.first.isDone,
    );

    // 3. Sorting: unfinished first, finished at the bottom.
    final bId = await tasks.createTask(
      TaskInput(title: '[selfcheck] B', startDate: today, endDate: today),
    );
    createdTaskIds.add(bId);
    await tasks.setDone(aId, today, true);
    todayList = await tasks.occurrencesBetween(today, today);
    final order = todayList
        .where((o) => o.task.id == aId || o.task.id == bId)
        .map((o) => o.task.id)
        .toList();
    check(
      'unfinished first, finished at the bottom',
      order.length == 2 && order.first == bId && order.last == aId,
      '$order',
    );
    await tasks.setDone(aId, today, false);

    // 4. Multi-day task: one entry per day, one shared done flag.
    final mId = await tasks.createTask(
      TaskInput(
        title: '[selfcheck] multi-day',
        startDate: today,
        endDate: addDays(today, 2),
      ),
    );
    createdTaskIds.add(mId);
    var range = (await tasks.occurrencesBetween(today, addDays(today, 5)))
        .where((o) => o.task.id == mId)
        .toList();
    check(
      'multi-day task appears on each of its 3 days',
      keys(range.map((o) => o.date)) ==
          keys([today, addDays(today, 1), addDays(today, 2)]),
      keys(range.map((o) => o.date)),
    );
    await tasks.setDone(mId, addDays(today, 1), true);
    range = (await tasks.occurrencesBetween(today, addDays(today, 5)))
        .where((o) => o.task.id == mId)
        .toList();
    check(
      'finishing a multi-day task marks every day done',
      range.length == 3 && range.every((o) => o.isDone),
    );
    final oneDay = (await tasks.occurrencesBetween(
      addDays(today, 1),
      addDays(today, 1),
    ))
        .where((o) => o.task.id == mId)
        .toList();
    check('asking for one day returns only that day', oneDay.length == 1);

    // 5. Validation rules.
    check(
      'rejects an empty title',
      await throwsArgumentError(
        () => tasks.createTask(
          TaskInput(title: '   ', startDate: today, endDate: today),
        ),
      ),
    );
    check(
      'rejects an end date before the start date',
      await throwsArgumentError(
        () => tasks.createTask(
          TaskInput(
            title: '[selfcheck] bad',
            startDate: today,
            endDate: addDays(today, -1),
          ),
        ),
      ),
    );
    check(
      'rejects a repeating multi-day task',
      await throwsArgumentError(
        () => tasks.createTask(
          TaskInput(
            title: '[selfcheck] bad',
            startDate: today,
            endDate: addDays(today, 1),
            recurrenceRule: 'FREQ=DAILY',
          ),
        ),
      ),
    );
    check(
      'rejects an invalid notification time',
      await throwsArgumentError(
        () => tasks.createTask(
          TaskInput(
            title: '[selfcheck] bad',
            startDate: today,
            endDate: today,
            notifyTimes: const ['25:00'],
          ),
        ),
      ),
    );

    // 6. Update.
    await tasks.updateTask(
      aId,
      TaskInput(
        title: '[selfcheck] A2',
        startDate: today,
        endDate: today,
        notifyTimes: const ['09:30'],
      ),
    );
    final a2 = await tasks.getTaskDetails(aId);
    check(
      'update changes the title and notification times',
      a2 != null &&
          a2.task.title == '[selfcheck] A2' &&
          a2.notifyTimes.join(',') == '09:30',
    );

    // 7. Note links, and foreign keys really switched on.
    final noteId = await notes.createNote(
      title: '[selfcheck] note',
      contentJson: '[{"insert":"\\n"}]',
      contentText: '',
    );
    tempNoteId = noteId;
    await tasks.updateTask(
      aId,
      TaskInput(
        title: '[selfcheck] A2',
        startDate: today,
        endDate: today,
        notifyTimes: const ['09:30'],
        noteIds: [noteId],
      ),
    );
    var a3 = await tasks.getTaskDetails(aId);
    check(
      'a task can be linked to a note',
      a3 != null && a3.noteIds.length == 1 && a3.noteIds.first == noteId,
    );
    await notes.deleteNotes([noteId]);
    tempNoteId = null;
    a3 = await tasks.getTaskDetails(aId);
    check(
      'deleting a note removes its link (foreign keys are on)',
      a3 != null && a3.noteIds.isEmpty,
    );

    // 8. Delete removes the task and everything that belongs to it.
    final before = await tasks.countChildRows(aId);
    await tasks.deleteTask(aId);
    createdTaskIds.remove(aId);
    final gone = await tasks.getTaskDetails(aId) == null;
    final left = await tasks.countChildRows(aId);
    check(
      'deleting a task removes it and its child rows',
      gone && left == 0,
      'child rows before: $before, after: $left',
    );
  } catch (e) {
    out.add('ERROR  $e');
  } finally {
    for (final id in createdTaskIds) {
      await tasks.deleteTask(id);
    }
    if (tempNoteId != null) {
      await notes.deleteNotes([tempNoteId]);
    }
  }
  return out;
}
