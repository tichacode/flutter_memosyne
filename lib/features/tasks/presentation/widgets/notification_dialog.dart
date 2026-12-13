import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// What the notification popup edits.
class NotificationSettings {
  const NotificationSettings({required this.times, required this.stopWhenDone});

  /// Sorted 'HH:MM' strings (24 hour).
  final List<String> times;
  final bool stopWhenDone;
}

/// Popup with the "Stop when task done" switch and the list of times.
/// Returns null when the user closes it by tapping outside (= no change).
Future<NotificationSettings?> showNotificationDialog(
  BuildContext context, {
  required List<String> times,
  required bool stopWhenDone,
}) {
  return showDialog<NotificationSettings>(
    context: context,
    builder: (_) => _NotificationDialog(
      initialTimes: times,
      initialStopWhenDone: stopWhenDone,
    ),
  );
}

class _NotificationDialog extends StatefulWidget {
  const _NotificationDialog({
    required this.initialTimes,
    required this.initialStopWhenDone,
  });

  final List<String> initialTimes;
  final bool initialStopWhenDone;

  @override
  State<_NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<_NotificationDialog> {
  late List<String> _times;
  late bool _stopWhenDone;

  @override
  void initState() {
    super.initState();
    _times = List<String>.of(widget.initialTimes)..sort();
    _stopWhenDone = widget.initialStopWhenDone;
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    final text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (_times.contains(text)) return;
    setState(() => _times = [..._times, text]..sort());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.maroon, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.notificationsTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.stopWhenDone),
              value: _stopWhenDone,
              onChanged: (value) => setState(() => _stopWhenDone = value),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.timeLabel,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.addTime,
                  icon: const Icon(Icons.add),
                  onPressed: _addTime,
                ),
              ],
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final time in _times)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Slidable(
                        key: ValueKey(time),
                        endActionPane: ActionPane(
                          motion: const BehindMotion(),
                          extentRatio: 0.30,
                          children: [
                            SlidableAction(
                              onPressed: (_) => setState(
                                () => _times = List<String>.of(_times)
                                  ..remove(time),
                              ),
                              backgroundColor: AppColors.maroon,
                              foregroundColor: AppColors.paper,
                              icon: Icons.delete_outline,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12),
                              ),
                            ),
                          ],
                        ),
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          // margin: const EdgeInsets.symmetric(
                          //   horizontal: 25,
                          //   vertical: 12,
                          // ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(time),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.yellow,
                  foregroundColor: AppColors.maroon,
                  side: const BorderSide(color: AppColors.maroon, width: 1.5),
                ),
                onPressed: () => Navigator.of(context).pop(
                  NotificationSettings(
                    times: _times,
                    stopWhenDone: _stopWhenDone,
                  ),
                ),
                child: Text(l10n.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
