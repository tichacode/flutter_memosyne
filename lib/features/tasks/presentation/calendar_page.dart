import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/tasks_repository.dart';
import 'package:memosyne/features/tasks/presentation/widgets/task_card.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_dialog.dart';
import 'package:memosyne/features/tasks/presentation/delete_with_undo.dart';
import 'package:memosyne/features/tasks/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:memosyne/shared/widgets/search_pill.dart';

/// Calendar tab, "Calendar 1": today's tasks.
class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage>
    with WidgetsBindingObserver {
  late final TasksRepository _repo;

  /// Tasks the user just deleted. They are hidden at once and removed from the
  /// database when the "Undo" bar goes away (or when this page closes).
  // final Set<int> _pendingDeletes = <int>{};
  late final DeleteWithUndo _deleter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repo = ref.read(tasksRepositoryProvider);

    _deleter = DeleteWithUndo(
      repo: _repo,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // for (final id in _pendingDeletes.toList()) {
    //   _repo.deleteTask(id);
    // }
    _deleter.flush();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The date may have changed while the phone was asleep.
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayProvider);
    }
  }

  // Future<void> _deleteWithUndo(TaskOccurrence occurrence) async {
  //   if (occurrence.isRecurring) {
  //     final ok = await confirmDeleteAllRepeats(context);
  //     if (!ok || !mounted) return;
  //   }
  //   final l10n = AppLocalizations.of(context)!;
  //   final id = occurrence.task.id;
  //   final messenger = ScaffoldMessenger.of(context);

  //   setState(() => _pendingDeletes.add(id));
  //   messenger.clearSnackBars();
  //   messenger
  //       .showSnackBar(
  //         SnackBar(
  //           content: Text(l10n.taskDeleted),
  //           duration: const Duration(seconds: 4),
  //           persist: false,
  //           action: SnackBarAction(
  //             label: l10n.undo,
  //             onPressed: () {
  //               if (mounted) setState(() => _pendingDeletes.remove(id));
  //             },
  //           ),
  //         ),
  //       )
  //       .closed
  //       .then((_) => _commitDelete(id));
  // }

  // Future<void> _commitDelete(int id) async {
  //   if (!_pendingDeletes.contains(id)) return; // user pressed Undo
  //   await _repo.deleteTask(id);
  //   if (mounted) setState(() => _pendingDeletes.remove(id));
  // }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final today =
        ref.watch(todayProvider).value ?? dateOnly(DateTime.now());
    final occurrences = ref.watch(dayOccurrencesProvider(dateKey(today)));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(
              title: DateFormat('EEEE, d MMMM', locale).format(today),
              addLabel: l10n.addTask,
              monthTooltip: l10n.openMonthView,
              onAdd: () => context.push('/task/new'),
              onOpenMonth: () => context.push('/month'),
            ),
            _TabStrip(labels: [l10n.tabTask]), // 'Habit' tab comes later
            SearchPill(
              hint: l10n.searchHint,
              onTap: () => context.push('/search/tasks'),
            ),
            Expanded(
              child: occurrences.when(
                data: (all) {
                  final list = all
                      .where((o) => !_deleter.hides(o)) //!_pendingDeletes.contains(o.task.id))
                      .toList();
                  if (list.isEmpty) {
                    return Center(child: Text(l10n.noTasksToday));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final occ = list[index];
                      return TaskCard(
                        occurrence: occ,
                        onToggleDone: () =>
                            _repo.setDone(occ.task.id, occ.date, !occ.isDone),
                        onOpen: () => context.push('/task/${occ.task.id}?date=${dateKey(occ.date)}'),
                        onEdit: () => context.push('/task/${occ.task.id}/edit?date=${dateKey(occ.date)}'),
                        onDelete: () => _deleter.start(context, occ),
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
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.addLabel,
    required this.monthTooltip,
    required this.onAdd,
    required this.onOpenMonth,
  });

  final String title;
  final String addLabel;
  final String monthTooltip;
  final VoidCallback onAdd;
  final VoidCallback onOpenMonth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.yellow,
              foregroundColor: AppColors.maroon,
              side: const BorderSide(color: AppColors.maroon, width: 1.5),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 20),
            label: Text(addLabel),
          ),
          IconButton(
            tooltip: monthTooltip,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: onOpenMonth,
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}

/// Tabs under the header. Only "Task" for now; the "Habit" tab will be added
/// to this list later.
class _TabStrip extends StatelessWidget {
  const _TabStrip({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(left: 20),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.maroon, width: 1.5),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: i == 0 ? AppColors.paper : Colors.transparent,
                border: const Border(
                  top: BorderSide(color: AppColors.maroon, width: 1.5),
                  left: BorderSide(color: AppColors.maroon, width: 1.5),
                  right: BorderSide(color: AppColors.maroon, width: 1.5),
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Text(
                labels[i],
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
