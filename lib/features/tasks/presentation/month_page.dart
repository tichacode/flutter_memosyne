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
import 'package:table_calendar/table_calendar.dart';

/// Dot colors on the calendar. Change them here (for color-blind users, etc.).
const Color kDotUnfinished = Color(0xFF8B5A3C); // brown
const Color kDotFinished = AppColors.green;

/// "Calendar 2": month grid with a draggable sheet for the selected day.
class MonthPage extends ConsumerStatefulWidget {
  const MonthPage({super.key});

  @override
  ConsumerState<MonthPage> createState() => _MonthPageState();
}

class _MonthPageState extends ConsumerState<MonthPage> {
  late final TasksRepository _repo;
  late PageController _pageController;

  DateTime _focusedDay = dateOnly(DateTime.now());
  DateTime _selectedDay = dateOnly(DateTime.now());

  /// Deleted tasks waiting out the "Undo" bar (same idea as the Today page).
  // final Set<int> _pendingDeletes = <int>{};
  late final DeleteWithUndo _deleter;

  @override
  void initState() {
    super.initState();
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
    // for (final id in _pendingDeletes.toList()) {
    //   _repo.deleteTask(id);
    // }
    _deleter.flush();
    super.dispose();
  }

  // ----------------------------------------------------------- delete + undo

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

  // ------------------------------------------------------------------- cards

  /// If your TaskCard has different parameters than this, copy what your
  /// Today page (calendar_page.dart) passes to TaskCard and edit only here.
  Widget _taskCard(TaskOccurrence occ) {
    return TaskCard(
      occurrence: occ,
      onToggleDone: () => _repo.setDone(occ.task.id, occ.date, !occ.isDone),
      onOpen: () => context.push('/task/${occ.task.id}?date=${dateKey(occ.date)}'),
      onEdit: () => context.push('/task/${occ.task.id}/edit?date=${dateKey(occ.date)}'),
      onDelete: () => _deleter.start(context, occ),
    );
  }

  // ------------------------------------------------------------------- build

  void _goToToday() {
    final today = dateOnly(DateTime.now());
    setState(() {
      _focusedDay = today;
      _selectedDay = today;
    });
  }

  void _changeMonth(bool next) {
    const duration = Duration(milliseconds: 300);
    if (next) {
      _pageController.nextPage(duration: duration, curve: Curves.easeOut);
    } else {
      _pageController.previousPage(duration: duration, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    final yearData = ref.watch(yearOccurrencesProvider(_focusedDay.year));
    final all = yearData.value ?? const <TaskOccurrence>[];
    final byDay = <String, List<TaskOccurrence>>{};
    for (final occ in all) {
      if (_deleter.hides(occ)) continue;
      byDay.putIfAbsent(dateKey(occ.date), () => <TaskOccurrence>[]).add(occ);
    }
    final dayList = byDay[dateKey(_selectedDay)] ?? const <TaskOccurrence>[];
    final doneCount = dayList.where((o) => o.isDone).length;

    const topBarHeight = 56.0;
    const monthHeaderHeight = 48.0;
    const weekdayRowHeight = 24.0;
    const rowHeight = 48.0;
    const calendarHeight = weekdayRowHeight + rowHeight * 6;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The sheet starts right below the calendar.
            const topContent =
                topBarHeight + monthHeaderHeight + calendarHeight + 8;
            final minSize =
                ((constraints.maxHeight - topContent) / constraints.maxHeight)
                    .clamp(0.2, 0.7)
                    .toDouble();

            return Stack(
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: topBarHeight,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => context.push('/search/tasks'),
                              child: Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.paper,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.searchHint,
                                        style: const TextStyle(
                                          color: AppColors.maroonSoft,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.search, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.maroon,
                              side: const BorderSide(
                                color: AppColors.maroon,
                                width: 1.5,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: _goToToday,
                            child: Text(l10n.todayButton),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: monthHeaderHeight,
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: l10n.previousMonth,
                            icon: const Icon(Icons.chevron_left),
                            onPressed: () => _changeMonth(false),
                          ),
                          Expanded(
                            child: Text(
                              DateFormat('MMMM yyyy', locale)
                                  .format(_focusedDay),
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.nextMonth,
                            icon: const Icon(Icons.chevron_right),
                            onPressed: () => _changeMonth(true),
                          ),
                        ],
                      ),
                    ),
                    TableCalendar<TaskOccurrence>(
                      firstDay: DateTime.utc(2000, 1, 1),
                      lastDay: DateTime.utc(2100, 12, 31),
                      focusedDay: _focusedDay,
                      locale: locale,
                      rowHeight: rowHeight,
                      daysOfWeekHeight: weekdayRowHeight,
                      headerVisible: false,
                      sixWeekMonthsEnforced: true,
                      startingDayOfWeek: StartingDayOfWeek.sunday,
                      calendarFormat: CalendarFormat.month,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },
                      availableGestures: AvailableGestures.horizontalSwipe,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      eventLoader: (day) => byDay[dateKey(day)] ?? const [],
                      onCalendarCreated: (controller) =>
                          _pageController = controller,
                      onDaySelected: (selected, focused) => setState(() {
                        _selectedDay = dateOnly(selected);
                        _focusedDay = dateOnly(focused);
                      }),
                      onPageChanged: (focused) => setState(() {
                        // Keep the selection inside the visible month.
                        _focusedDay = dateOnly(focused);
                        _selectedDay = dateOnly(focused);
                      }),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          color: AppColors.maroon,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        weekendStyle: TextStyle(
                          color: AppColors.maroon,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: true,
                        cellMargin: const EdgeInsets.all(5),
                        defaultTextStyle:
                            const TextStyle(color: AppColors.maroon),
                        weekendTextStyle:
                            const TextStyle(color: AppColors.maroon),
                        outsideTextStyle: TextStyle(
                          color: AppColors.maroonSoft.withValues(alpha: 0.5),
                        ),
                        todayDecoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.maroon,
                            width: 1.5,
                          ),
                        ),
                        todayTextStyle: const TextStyle(
                          color: AppColors.maroon,
                          fontWeight: FontWeight.w700,
                        ),
                        selectedDecoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.yellow,
                          border: Border.all(
                            color: AppColors.maroon,
                            width: 1.5,
                          ),
                        ),
                        selectedTextStyle: const TextStyle(
                          color: AppColors.maroon,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders<TaskOccurrence>(
                        markerBuilder: (context, day, events) {
                          if (events.isEmpty) return null;
                          final hasUnfinished = events.any((o) => !o.isDone);
                          final hasFinished = events.any((o) => o.isDone);
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hasUnfinished) const _Dot(kDotUnfinished),
                              if (hasFinished) const _Dot(kDotFinished),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // ---- day sheet: drag it up to see the list in full
                Positioned.fill(
                  child: DraggableScrollableSheet(
                    initialChildSize: minSize,
                    minChildSize: minSize,
                    maxChildSize: 0.95,
                    snap: true,
                    builder: (context, scrollController) {
                      return Container(
                        decoration: const BoxDecoration(
                          color: AppColors.paper,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(28)),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 10,
                              offset: Offset(0, -2),
                            ),
                          ],
                        ),
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          children: [
                            Center(
                              child: Container(
                                width: 48,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: AppColors.yellow,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    DateFormat('EEEE, d MMMM', locale)
                                        .format(_selectedDay),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                IconButton.outlined(
                                  tooltip: l10n.addTask,
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.yellow,
                                    foregroundColor: AppColors.maroon,
                                    side: const BorderSide(
                                      color: AppColors.maroon,
                                      width: 1.5,
                                    ),
                                  ),
                                  icon: const Icon(Icons.add),
                                  onPressed: () => context.push(
                                    '/task/new?date=${dateKey(_selectedDay)}',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    border: Border.all(
                                      color: AppColors.maroon,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    l10n.taskCountTab(dayList.length),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.green,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    l10n.doneCount(doneCount),
                                    style: const TextStyle(
                                      color: AppColors.paper,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (dayList.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 24),
                                child: Center(child: Text(l10n.noTasksOnDay)),
                              )
                            else
                              for (final occ in dayList)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _taskCard(occ),
                                ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
