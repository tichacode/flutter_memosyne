import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// One task on the Today list.
/// Tap the circle = done / not done. Tap the card = open the task.
/// Swipe left = edit and delete buttons.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.occurrence,
    required this.onToggleDone,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskOccurrence occurrence;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final task = occurrence.task;
    final done = occurrence.isDone;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();

    String? rangeLabel;
    if (occurrence.isMultiDay) {
      final format = DateFormat('d MMM', locale);
      rangeLabel =
          '${format.format(parseDateKey(task.startDate))} - ${format.format(parseDateKey(task.endDate))}';
    }

    return Slidable(
      key: ValueKey('task-${task.id}-${occurrence.date.millisecondsSinceEpoch}'),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.4,
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: AppColors.yellow,
            foregroundColor: AppColors.maroon,
            icon: Icons.edit_outlined,
            label: l10n.editTask,
            borderRadius: const BorderRadius.all(
              Radius.circular(16),
            ),
          ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.maroon,
            foregroundColor: AppColors.paper,
            icon: Icons.delete_outline,
            label: l10n.delete,
            borderRadius: const BorderRadius.all(
              Radius.circular(16),
            ),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onOpen,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(6, 8, 14, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CheckCircle(done: done, onTap: onToggleDone),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Opacity(
                    opacity: done ? 0.6 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (rangeLabel != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              rangeLabel,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.maroonSoft,
                              ),
                            ),
                          ),
                        if (task.detail.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              task.detail,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.maroonSoft,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (occurrence.isRecurring)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 8),
                  child: Icon(Icons.repeat, size: 20, color: AppColors.maroonSoft),
                ),
              if (occurrence.hasNotification)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 8),
                  child: Icon(
                    Icons.notifications_none,
                    size: 20,
                    color: AppColors.maroonSoft,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done, required this.onTap});

  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.green : AppColors.cream,
              border: Border.all(
                color: done ? AppColors.green : AppColors.maroon,
                width: 2,
              ),
            ),
            child: done
                ? const Icon(Icons.check, size: 20, color: AppColors.paper)
                : null,
          ),
        ),
      ),
    );
  }
}
