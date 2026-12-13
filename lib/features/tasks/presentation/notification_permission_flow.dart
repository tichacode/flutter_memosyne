import 'package:flutter/material.dart';
import 'package:memosyne/core/notifications/notification_service.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _askedNotificationsKey = 'asked_notification_permission';
const String _askedExactAlarmKey = 'asked_exact_alarm_permission';

/// Call when the user saves a task that has notification times.
///
/// Each question is asked only once per install:
/// 1. "Allow notifications" (Android 13+ system dialog).
/// 2. "Alarms & reminders" for exact timing (Android 14+ starts with it off).
///    If the user says no, reminders still work but may arrive a bit late.
Future<void> askNotificationPermissionsIfNeeded(BuildContext context) async {
  final service = NotificationService.instance;
  final prefs = await SharedPreferences.getInstance();

  if (!await service.areNotificationsEnabled()) {
    if (prefs.getBool(_askedNotificationsKey) == true) return;
    await prefs.setBool(_askedNotificationsKey, true);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final go = await _confirm(
      context,
      title: l10n.permNotificationsTitle,
      message: l10n.permNotificationsMessage,
    );
    if (go != true) return;
    await service.requestNotificationsPermission();
    if (!await service.areNotificationsEnabled()) return;
  }

  if (!await service.canScheduleExact()) {
    if (prefs.getBool(_askedExactAlarmKey) == true) return;
    await prefs.setBool(_askedExactAlarmKey, true);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final go = await _confirm(
      context,
      title: l10n.permExactTitle,
      message: l10n.permExactMessage,
    );
    if (go == true) await service.requestExactAlarmsPermission();
  }
}

Future<bool?> _confirm(
  BuildContext context, {
  required String title,
  required String message,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.permNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.permContinue),
        ),
      ],
    ),
  );
}
