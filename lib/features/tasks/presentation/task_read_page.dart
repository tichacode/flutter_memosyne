import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/notes/presentation/widgets/note_card.dart';
import 'package:memosyne/features/notes/providers.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_summary.dart';
import 'package:memosyne/features/tasks/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:memosyne/shared/widgets/blank_page.dart';

/// Read mode of a task: read everything, change done / not done, open linked
/// notes. The Edit button (where Save is on the edit page) opens the edit page.
///
/// [occurrenceDate] is the day the user came from (used for done status of
/// repeating tasks in part 2F). Notifications will open this page too (2D).
class TaskReadPage extends ConsumerWidget {
  const TaskReadPage({super.key, required this.taskId, this.occurrenceDate});

  final int taskId;
  final DateTime? occurrenceDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(taskDetailsProvider(taskId));
    return detailsAsync.when(
      data: (details) {
        if (details == null) return const BlankPage(showBack: true);
        return _ReadView(details: details, occurrenceDate: occurrenceDate);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) =>
          Scaffold(appBar: AppBar(), body: Center(child: Text('$error'))),
    );
  }
}

class _ReadView extends ConsumerWidget {
  const _ReadView({required this.details, this.occurrenceDate});

  final TaskDetails details;
  final DateTime? occurrenceDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final textTheme = Theme.of(context).textTheme;

    final task = details.task;
    final day = occurrenceDate ?? parseDateKey(task.startDate);
    final isDone = task.recurrenceRule == null
        ? task.completedAt != null
        : details.completedDates.contains(dateKey(day));
    final start = parseDateKey(task.startDate);
    final end = parseDateKey(task.endDate);
    final multiDay = task.startDate != task.endDate;

    final dateText = multiDay
        ? '${DateFormat('d MMM yyyy', locale).format(start)} - ${DateFormat('d MMM yyyy', locale).format(end)}'
        : DateFormat('EEEE, d MMMM yyyy', locale).format(task.recurrenceRule != null ? day : start);

    final allNotes = ref.watch(notesProvider(null)).value ?? const [];
    final linkedNotes =
        allNotes.where((note) => details.noteIds.contains(note.id)).toList();

    Future<void> toggleDone() async {
      await ref.read(tasksRepositoryProvider).setDone(task.id, day, !isDone);
      if (!context.mounted) return;
      ref.invalidate(taskDetailsProvider(task.id));
    }

    Future<void> openEdit() async {
      await context.push('/task/${task.id}/edit?date=${dateKey(day)}');
      if (!context.mounted) return;
      ref.invalidate(taskDetailsProvider(task.id)); // show the saved changes
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.yellow,
                foregroundColor: AppColors.maroon,
                side: const BorderSide(color: AppColors.maroon, width: 1.5),
              ),
              onPressed: openEdit,
              child: Text(l10n.editTask),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          // ---- title + done circle
          Container(
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: toggleDone,
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone ? AppColors.green : AppColors.cream,
                          border: Border.all(
                            color: isDone ? AppColors.green : AppColors.maroon,
                            width: 2,
                          ),
                        ),
                        child: isDone
                            ? const Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.paper,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      task.title,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---- detail (only when there is one)
          if (task.detail.isNotEmpty) ...[
            _SectionLabel(l10n.detailLabel),
            _PaperBox(
              child: SelectableText(
                task.detail,
                textAlign: TextAlign.start,
              ),
            ),
          ],

          // ---- date
          _SectionLabel(l10n.dateLabel),
          _PaperBox(child: Text(dateText)),

          // ---- recurrence
          if (task.recurrenceRule != null) ...[
            _SectionLabel(l10n.recurrenceLabel),
            _PaperBox(
              child: Text(
                () {
                  final repeat = RepeatSettings.fromRuleString(task.recurrenceRule!);
                  return repeat == null
                      ? ''
                      : describeRepeat(l10n, locale, repeat, start);
                }(),
              ),
            ),
          ],

          // ---- notification
          _SectionLabel(l10n.notificationLabel),
          _PaperBox(
            child: details.notifyTimes.isEmpty
                ? Text(
                    l10n.noNotification,
                    style: const TextStyle(color: AppColors.maroonSoft),
                  )
                : Column(
                    children: [
                      Text(details.notifyTimes.join(', ')),
                      if (task.stopNotifyWhenDone)
                        Text(
                          l10n.untilTaskDone,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.maroonSoft,
                          ),
                        ),
                    ],
                  ),
          ),

          // ---- linked notes (only when there are some)
          if (linkedNotes.isNotEmpty) ...[
            _SectionLabel(l10n.linkToNoteLabel),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.82,
              children: [
                for (final note in linkedNotes)
                  NoteCard(
                    note: note,
                    selecting: false,
                    selected: false,
                    onTap: () => context.push('/note/${note.id}'),
                    onLongPress: () {},
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _PaperBox extends StatelessWidget {
  const _PaperBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}
