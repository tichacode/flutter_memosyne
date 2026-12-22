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
import 'package:memosyne/features/tasks/presentation/widgets/note_picker_page.dart';
import 'package:memosyne/features/tasks/presentation/widgets/notification_dialog.dart';
import 'package:memosyne/features/tasks/presentation/notification_permission_flow.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_dialog.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_summary.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_scope_dialog.dart';
import 'package:memosyne/features/tasks/providers.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:memosyne/shared/widgets/blank_page.dart';


/// Add / edit a task. [taskId] null = new task.
class TaskEditPage extends ConsumerWidget {
  const TaskEditPage({super.key, this.taskId, this.initialDate, this.occurrenceDate});
  
  final int? taskId;
  final DateTime? initialDate;
  final DateTime? occurrenceDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = taskId;
    if (id == null) return _TaskForm(initialDate: initialDate);

    final detailsAsync = ref.watch(taskDetailsProvider(id));
    return detailsAsync.when(
      data: (details) {
        if (details == null) return const BlankPage(showBack: true);
        return _TaskForm(key: ValueKey('task-$id'), details: details, occurrenceDate: occurrenceDate);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) =>
          Scaffold(appBar: AppBar(), body: Center(child: Text('$error'))),
    );
  }
}

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm({super.key, this.details, this.initialDate, this.occurrenceDate});

  /// null = new task.
  final TaskDetails? details;
  final DateTime? initialDate;
  final DateTime? occurrenceDate;

  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  late final TextEditingController _title;
  late final TextEditingController _detail;
  late DateTime _start;
  late DateTime _end;
  late bool _multiDay;
  late List<String> _times;
  late bool _stopWhenDone;
  late Set<int> _noteIds;
  late bool _isDone;
  late final bool _initialDone;
  RepeatSettings? _repeat;
  late final DateTime _originalDay;
  RepeatSettings? _originalRepeat;
  bool _repeatTouched = false;

  bool _dirty = false;
  bool _saving = false;
  bool _titleError = false;
  bool _repeatUntilError = false;

  bool get _isNew => widget.details == null;

  @override
  void initState() {
    super.initState();
    final details = widget.details;
    if (details == null) {
      _title = TextEditingController();
      _detail = TextEditingController();
      _start = dateOnly(widget.initialDate ?? DateTime.now());
      _end = _start;
      _multiDay = false;
      _times = <String>[];
      _stopWhenDone = true;
      _noteIds = <int>{};
      _isDone = false;
    } else {
      final task = details.task;
      final isRepeating = task.recurrenceRule != null;
      _title = TextEditingController(text: task.title);
      _detail = TextEditingController(text: task.detail);
      // A repeating task is edited for the day that was opened.
      _start = isRepeating
          ? dateOnly(widget.occurrenceDate ?? parseDateKey(task.startDate))
          : parseDateKey(task.startDate);
      _end = isRepeating ? _start : parseDateKey(task.endDate);
      _multiDay = !isRepeating && task.endDate != task.startDate;
      _times = List<String>.of(details.notifyTimes);
      _stopWhenDone = task.stopNotifyWhenDone;
      _noteIds = details.noteIds.toSet();
      _isDone = isRepeating
          ? details.completedDates.contains(dateKey(_start))
          : task.completedAt != null;
      _repeat = isRepeating
          ? RepeatSettings.fromRuleString(task.recurrenceRule!)
          : null;
      _originalRepeat = _repeat;
    }
    _originalDay = _start;
    _initialDone = _isDone;
  }

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  // ------------------------------------------------------------------- dates

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _start = dateOnly(picked);
      if (!_multiDay || _end.isBefore(_start)) _end = _start;
      _markDirty();
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: _start,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _end = dateOnly(picked);
      _markDirty();
    });
  }

  void _setOneDay(bool oneDay) {
    setState(() {
      _multiDay = !oneDay;
      _end = _multiDay ? addDays(_start, 1) : _start;
      _markDirty();
    });
  }

  // ----------------------------------------------------------- other fields

  Future<void> _editNotifications() async {
    final result = await showNotificationDialog(
      context,
      times: _times,
      stopWhenDone: _stopWhenDone,
    );
    if (result == null) return;
    setState(() {
      _times = result.times;
      _stopWhenDone = result.stopWhenDone;
      _markDirty();
    });
  }

  Future<void> _pickNotes() async {
    final result = await Navigator.of(context).push<Set<int>>(
      MaterialPageRoute(
        builder: (_) => NotePickerPage(initialSelected: _noteIds),
      ),
    );
    if (result == null) return;
    setState(() {
      _noteIds = result;
      _markDirty();
    });
  }

  Future<void> _editRepeat() async {
    final l10n = AppLocalizations.of(context)!;
    if (_multiDay) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.repeatNeedsOneDay)));
      return;
    }
    final result = await showRepeatDialog(
      context,
      startDate: _start,
      current: _repeat,
    );
    if (result == null) return;
    setState(() {
      _repeat = result.settings;
      _repeatTouched = true;
      if (_repeatUntilError) setState(() => _repeatUntilError = false);
      _markDirty();
    });
  }

  // ----------------------------------------------------------------- saving

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    if (_repeat?.until != null) {
      if (daysBetween(_start, _repeat?.until ?? _start) < 0) {
        setState(() => _repeatUntilError = true);
      return;
      }
    }
    

    final task = widget.details?.task;
    final editingRepeating = task != null && task.recurrenceRule != null;

    // Repeating task: ask which occurrences the changes apply to.
    RepeatScope? scope;
    if (editingRepeating) {
      final repeatChanged = _repeatTouched &&
          (_repeat == null || !_repeat!.sameAs(_originalRepeat));
      scope = await showRepeatScopeDialog(
        context,
        title: l10n.editRepeatScopeTitle,
        allowThisOnly: !repeatChanged,
      );
      if (scope == null || !mounted) return;
    }

    setState(() => _saving = true);

    if (_times.isNotEmpty) {
      await askNotificationPermissionsIfNeeded(context);
      if (!mounted) return;
    }

    final input = TaskInput(
      title: title,
      detail: _detail.text,
      startDate: _start,
      endDate: _multiDay ? _end : _start,
      recurrenceRule: _repeat?.toRuleString(_start),
      stopNotifyWhenDone: _stopWhenDone,
      notifyTimes: _times,
      noteIds: _noteIds.toList(),
    );

    try {
      final repo = ref.read(tasksRepositoryProvider);
      if (editingRepeating) {
        await repo.saveRepeatingEdit(
          taskId: task.id,
          occurrenceDate: _originalDay,
          scope: scope!,
          input: input,
          repeat: _repeat,
          repeatWasEdited: _repeatTouched,
          isDone: _isDone,
        );
      } else {
        final int id;
        if (_isNew) {
          id = await repo.createTask(input);
        } else {
          id = task!.id;
          await repo.updateTask(id, input);
        }
        if (_isDone != _initialDone) {
          await repo.setDone(id, _start, _isDone);
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<bool> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat('dd MMM yyyy', locale);
    final textTheme = Theme.of(context).textTheme;
    final allNotes = ref.watch(notesProvider(null)).value ?? const [];
    final linkedNotes =
        allNotes.where((note) => _noteIds.contains(note.id)).toList();

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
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
                onPressed: _saving ? null : _save,
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            // ---- title (with the done circle when editing an existing task)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  if (!_isNew)
                    GestureDetector(
                      onTap: () => setState(() {
                        _isDone = !_isDone;
                        _markDirty();
                      }),
                      child: Container(
                        width: 32,
                        height: 32,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isDone ? AppColors.green : AppColors.cream,
                          border: Border.all(
                            color: _isDone ? AppColors.green : AppColors.maroon,
                            width: 2,
                          ),
                        ),
                        child: _isDone
                            ? const Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.paper,
                              )
                            : null,
                      ),
                    ),
                  Expanded(
                    child: TextField(
                      controller: _title,
                      autofocus: _isNew,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                        hintText: l10n.taskTitleHint,
                        errorText:
                            _titleError ? l10n.taskTitleRequired : null,
                      ),
                      onChanged: (_) {
                        if (_titleError) setState(() => _titleError = false);
                        _markDirty();
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ---- detail
            _SectionLabel(l10n.detailLabel),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _detail,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: l10n.detailHint,
                ),
                onChanged: (_) => _markDirty(),
              ),
            ),

            // ---- date
            _SectionLabel(
              l10n.dateLabel,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.oneDay),
                  Switch(
                    value: !_multiDay,
                    // A repeating task is always a single day.
                    onChanged: _repeat != null ? null : _setOneDay,
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Box(
                    text: dateFormat.format(_start),
                    onTap: _pickStart,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('~'),
                ),
                Expanded(
                  child: _Box(
                    text: _multiDay ? dateFormat.format(_end) : '-- / -- / --',
                    enabled: _multiDay,
                    onTap: _multiDay ? _pickEnd : null,
                  ),
                ),
              ],
            ),

            // ---- recurrence (popup comes in part 2F)
            _SectionLabel(l10n.recurrenceLabel),
            _ErrorLabel(l10n.repeatUntilError, _repeatUntilError),
            _Box(
              text: _repeat == null
                  ? l10n.doesNotRepeat
                  : describeRepeat(l10n, locale, _repeat!, _start),
              onTap: _editRepeat,
            ),

            // ---- notification
            _SectionLabel(l10n.notificationLabel),
            _Box(
              onTap: _editNotifications,
              child: _times.isEmpty
                  ? Text(l10n.addNotification)
                  : Column(
                      children: [
                        Text(_times.join(', ')),
                        if (_stopWhenDone)
                          Text(
                            l10n.untilTaskDone,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.maroonSoft,
                            ),
                          ),
                      ],
                    ),
            ),

            // ---- linked notes
            _SectionLabel(
              l10n.linkToNoteLabel,
              trailing: IconButton(
                tooltip: l10n.linkToNoteLabel,
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: _pickNotes,
              ),
            ),
            if (linkedNotes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    l10n.noLinkedNote,
                    style: const TextStyle(color: AppColors.maroonSoft),
                  ),
                ),
              )
            else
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
        ),
      ),
    );
  }
}

class _ErrorLabel extends StatelessWidget {
  const _ErrorLabel(this.text, this.isError);

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    if (!isError) return SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Rounded paper box; shows [text] or a custom [child]. Greyed out when disabled.
class _Box extends StatelessWidget {
  const _Box({this.text, this.child, this.onTap, this.enabled = true})
      : assert(text != null || child != null);

  final String? text;
  final Widget? child;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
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
          child: Center(child: child ?? Text(text!)),
        ),
      ),
    );
  }
}
