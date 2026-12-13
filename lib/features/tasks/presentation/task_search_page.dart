import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/tasks_repository.dart';
import 'package:memosyne/features/tasks/presentation/delete_with_undo.dart';
import 'package:memosyne/features/tasks/presentation/widgets/task_card.dart';
import 'package:memosyne/features/tasks/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Search all tasks by title or detail.
/// Tab 1: tasks that do not repeat, grouped by date (collapsible).
/// Tab 2: repeating tasks, one result each, labelled with their next date.
class TaskSearchPage extends ConsumerStatefulWidget {
  const TaskSearchPage({super.key});

  @override
  ConsumerState<TaskSearchPage> createState() => _TaskSearchPageState();
}

class _TaskSearchPageState extends ConsumerState<TaskSearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  late final TasksRepository _repo;
  late final DeleteWithUndo _deleter;

  /// Date keys of the groups the user collapsed.
  final Set<String> _collapsed = <String>{};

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
    _debounce?.cancel();
    _controller.dispose();
    _deleter.flush();
    super.dispose();
  }

  void _onChanged(String text) {
    setState(() {}); // shows / hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  // ------------------------------------------------------------------- cards

  /// Same as the card builder on your month page: if your TaskCard has other
  /// parameters, copy the `_taskCard` function from month_page.dart here.
  Widget _taskCard(TaskOccurrence occ) {
    final key = dateKey(occ.date);
    return TaskCard(
      occurrence: occ,
      onToggleDone: () => _repo.setDone(occ.task.id, occ.date, !occ.isDone),
      onOpen: () => context.push('/task/${occ.task.id}?date=$key'),
      onEdit: () => context.push('/task/${occ.task.id}/edit?date=$key'),
      onDelete: () => _deleter.start(context, occ),
    );
  }

  // ---------------------------------------------------------------- grouping

  /// Date groups: today and upcoming first (soonest first), then past dates
  /// (most recent first). Inside a group: unfinished first.
  List<MapEntry<String, List<TaskOccurrence>>> _groups(
    List<TaskOccurrence> list,
  ) {
    final byDate = <String, List<TaskOccurrence>>{};
    for (final occ in list) {
      byDate.putIfAbsent(dateKey(occ.date), () => <TaskOccurrence>[]).add(occ);
    }
    for (final items in byDate.values) {
      items.sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return a.task.createdAt.compareTo(b.task.createdAt);
      });
    }
    final todayKey = dateKey(DateTime.now());
    final keys = byDate.keys.toList();
    final upcoming = keys.where((k) => k.compareTo(todayKey) >= 0).toList()
      ..sort();
    final past = keys.where((k) => k.compareTo(todayKey) < 0).toList()
      ..sort((a, b) => b.compareTo(a));
    return [for (final k in [...upcoming, ...past]) MapEntry(k, byDate[k]!)];
  }

  // ------------------------------------------------------------------- tabs

  Widget _tasksTab(List<TaskOccurrence> list, String locale) {
    final l10n = AppLocalizations.of(context)!;
    if (list.isEmpty) return Center(child: Text(l10n.noResults));

    final format = DateFormat('d MMM yyyy', locale);
    final children = <Widget>[];
    for (final group in _groups(list)) {
      final collapsed = _collapsed.contains(group.key);
      children.add(
        InkWell(
          onTap: () => setState(() {
            if (!_collapsed.remove(group.key)) _collapsed.add(group.key);
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(collapsed ? Icons.arrow_right : Icons.arrow_drop_down),
                const SizedBox(width: 4),
                Text(
                  '${format.format(parseDateKey(group.key))} (${group.value.length})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      );
      if (!collapsed) {
        for (final occ in group.value) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _taskCard(occ),
            ),
          );
        }
      }
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: children,
    );
  }

  Widget _repeatingTab(List<TaskOccurrence> list, String locale) {
    final l10n = AppLocalizations.of(context)!;
    if (list.isEmpty) return Center(child: Text(l10n.noResults));

    final format = DateFormat('EEE d MMM yyyy', locale);
    final todayKey = dateKey(DateTime.now());
    final ordered = [for (final g in _groups(list)) ...g.value];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        for (final occ in ordered)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    dateKey(occ.date).compareTo(todayKey) >= 0
                        ? l10n.searchNextDate(format.format(occ.date))
                        : l10n.searchLastDate(format.format(occ.date)),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.maroonSoft),
                  ),
                ),
                _taskCard(occ),
              ],
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();

    final search =
        _query.isEmpty ? null : ref.watch(taskSearchProvider(_query));
    final data = search?.value ?? const TaskSearchResult();
    final tasks = data.tasks.where((o) => !_deleter.hides(o)).toList();
    final repeating = data.repeating.where((o) => !_deleter.hides(o)).toList();

    Widget body;
    if (search == null) {
      body = Center(child: Text(l10n.searchTypeHint));
    } else {
      body = search.when(
        data: (_) => TabBarView(
          children: [
            _tasksTab(tasks, locale),
            _repeatingTab(repeating, locale),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: l10n.searchHint,
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
            ),
          ),
          bottom: TabBar(
            labelColor: AppColors.maroon,
            unselectedLabelColor: AppColors.maroonSoft,
            indicatorColor: AppColors.maroon,
            tabs: [
              Tab(text: l10n.searchTabTasks(tasks.length)),
              Tab(text: l10n.searchTabRepeating(repeating.length)),
            ],
          ),
        ),
        body: body,
      ),
    );
  }
}
