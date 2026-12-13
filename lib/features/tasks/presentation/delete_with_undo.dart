import 'package:flutter/material.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/data/tasks_repository.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_scope_dialog.dart';
import 'package:memosyne/l10n/app_localizations.dart';

class _PendingDelete {
  _PendingDelete(this.taskId, this.date, this.scope);

  final int taskId;
  final DateTime date;
  final RepeatScope scope;

  bool hides(TaskOccurrence occ) {
    if (occ.task.id != taskId) return false;
    switch (scope) {
      case RepeatScope.all:
        return true;
      case RepeatScope.thisOnly:
        return dateKey(occ.date) == dateKey(date);
      case RepeatScope.thisAndFollowing:
        return !occ.date.isBefore(date);
    }
  }
}

/// Swipe-Delete with an Undo bar, shared by the Today page and the month page.
///
/// For a repeating task it first asks which occurrences to delete. The deleted
/// occurrences are hidden at once ([hides]) and removed from the database when
/// the Undo bar goes away (or when [flush] is called).
class DeleteWithUndo {
  DeleteWithUndo({required this.repo, required this.onChanged});

  final TasksRepository repo;

  /// Called when the hidden set changes (call setState inside it).
  final VoidCallback onChanged;

  final List<_PendingDelete> _pending = <_PendingDelete>[];

  /// True when [occ] was just deleted and is waiting for the Undo time.
  bool hides(TaskOccurrence occ) => _pending.any((p) => p.hides(occ));

  Future<void> start(BuildContext context, TaskOccurrence occ) async {
    var scope = RepeatScope.all;
    if (occ.isRecurring) {
      final l10n = AppLocalizations.of(context)!;
      final chosen = await showRepeatScopeDialog(
        context,
        title: l10n.deleteRepeatScopeTitle,
        allowThisOnly: true,
      );
      if (chosen == null || !context.mounted) return;
      scope = chosen;
    }

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final pending = _PendingDelete(occ.task.id, occ.date, scope);
    _pending.add(pending);
    onChanged();

    messenger.clearSnackBars();
    messenger
        .showSnackBar(
          SnackBar(
            content: Text(l10n.taskDeleted),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () {
                _pending.remove(pending);
                onChanged();
              },
            ),
          ),
        )
        .closed
        .then((_) => _commit(pending));
  }

  Future<void> _commit(_PendingDelete pending) async {
    if (!_pending.contains(pending)) return; // the user pressed Undo
    await _delete(pending);
    _pending.remove(pending);
    onChanged();
  }

  Future<void> _delete(_PendingDelete p) {
    if (p.scope == RepeatScope.all) return repo.deleteTask(p.taskId);
    return repo.deleteRepeating(p.taskId, p.date, p.scope);
  }

  /// Deletes everything still waiting (call from dispose).
  void flush() {
    for (final p in List<_PendingDelete>.of(_pending)) {
      _delete(p);
    }
    _pending.clear();
  }
}
