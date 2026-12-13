import 'package:app_settings/app_settings.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:memosyne/core/notifications/notification_service.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Shows whether reminders can work on this phone, lets the user fix what is
/// off, sends a test reminder, and explains the battery settings of the brand.
class RemindersCheckPage extends StatefulWidget {
  const RemindersCheckPage({super.key});

  @override
  State<RemindersCheckPage> createState() => _RemindersCheckPageState();
}

enum _Brand { samsung, xiaomi, oppo, vivo, huawei, other }

class _RemindersCheckPageState extends State<RemindersCheckPage>
    with WidgetsBindingObserver {
  bool _loading = true;
  bool _notificationsOn = false;
  bool _exactOn = false;
  int _pending = 0;
  String _phone = '';
  _Brand _brand = _Brand.other;
  bool _testRunning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have changed a setting in the phone's settings.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  static _Brand _brandOf(String manufacturer) {
    final m = manufacturer.toLowerCase();
    if (m.contains('samsung')) return _Brand.samsung;
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return _Brand.xiaomi;
    }
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) {
      return _Brand.oppo;
    }
    if (m.contains('vivo') || m.contains('iqoo')) return _Brand.vivo;
    if (m.contains('huawei') || m.contains('honor')) return _Brand.huawei;
    return _Brand.other;
  }

  Future<void> _refresh() async {
    final service = NotificationService.instance;
    var phone = '';
    var brand = _Brand.other;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      phone = '${info.manufacturer} ${info.model}'.trim();
      brand = _brandOf(info.manufacturer);
    } catch (_) {
      // Not an Android phone: keep the generic guidance.
    }
    final notificationsOn = await service.areNotificationsEnabled();
    final exactOn = await service.canScheduleExact();
    final pending = await service.pendingCount();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _notificationsOn = notificationsOn;
      _exactOn = exactOn;
      _pending = pending;
      _phone = phone;
      _brand = brand;
    });
  }

  Future<void> _fixNotifications() async {
    final granted =
        await NotificationService.instance.requestNotificationsPermission();
    if (!granted) {
      // Android will not show its dialog again: open the settings instead.
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    }
    await _refresh();
  }

  Future<void> _fixExactAlarms() async {
    await NotificationService.instance.requestExactAlarmsPermission();
    await _refresh();
  }

  Future<void> _sendTest() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _testRunning = true);
    final result = await NotificationService.instance.scheduleTestReminder(
      title: l10n.testReminderTitle,
      body: l10n.testReminderBody,
    );
    if (!mounted) return;
    setState(() => _testRunning = false);

    final message = switch (result) {
      TestReminderResult.notAllowed => l10n.testNotAllowed,
      TestReminderResult.exact => l10n.testStartedMessage,
      TestReminderResult.inexact =>
        '${l10n.testStartedMessage}\n\n${l10n.testInexactNote}',
    };
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          result == TestReminderResult.notAllowed
              ? l10n.statusOff
              : l10n.testStartedTitle,
        ),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  String _steps(AppLocalizations l10n) {
    switch (_brand) {
      case _Brand.samsung:
        return l10n.brandStepsSamsung;
      case _Brand.xiaomi:
        return l10n.brandStepsXiaomi;
      case _Brand.oppo:
        return l10n.brandStepsOppo;
      case _Brand.vivo:
        return l10n.brandStepsVivo;
      case _Brand.huawei:
        return l10n.brandStepsHuawei;
      case _Brand.other:
        return l10n.brandStepsGeneric;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final steps = _steps(l10n).split('\n');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersCheckTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _StatusCard(
                  title: l10n.checkNotifications,
                  on: _notificationsOn,
                  actionLabel: l10n.actionAllow,
                  onAction: _fixNotifications,
                ),
                const SizedBox(height: 12),
                _StatusCard(
                  title: l10n.checkExactAlarms,
                  hint: _exactOn ? null : l10n.exactHint,
                  on: _exactOn,
                  actionLabel: l10n.actionTurnOn,
                  onAction: _fixExactAlarms,
                ),
                const SizedBox(height: 12),
                Text(l10n.scheduledCount(_pending), style: textTheme.bodyMedium),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.yellow,
                    foregroundColor: AppColors.maroon,
                    side: const BorderSide(color: AppColors.maroon, width: 1.5),
                  ),
                  onPressed: _testRunning ? null : _sendTest,
                  icon: const Icon(Icons.send_outlined),
                  label: Text(l10n.testButton),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.batterySectionTitle,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(l10n.batterySectionIntro),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.brandHeading(
                          _phone.isEmpty ? l10n.brandUnknown : _phone,
                        ),
                        style: textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < steps.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 24,
                                child: Text(
                                  '${i + 1}.',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(child: Text(steps[i])),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.stepsNote,
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.maroonSoft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => AppSettings.openAppSettings(
                        type: AppSettingsType.batteryOptimization,
                      ),
                      child: Text(l10n.openBatterySettings),
                    ),
                    OutlinedButton(
                      onPressed: () => AppSettings.openAppSettings(
                        type: AppSettingsType.settings,
                      ),
                      child: Text(l10n.openAppInfo),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SelectableText(
                  l10n.moreHelp,
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.maroonSoft),
                ),
              ],
            ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.on,
    required this.actionLabel,
    required this.onAction,
    this.hint,
  });

  final String title;
  final bool on;
  final String actionLabel;
  final VoidCallback onAction;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            on ? Icons.check_circle : Icons.error_outline,
            color: on ? AppColors.green : AppColors.danger,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(on ? l10n.statusOn : l10n.statusOff),
                if (hint != null)
                  Text(
                    hint!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.maroonSoft,
                        ),
                  ),
              ],
            ),
          ),
          if (!on)
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }
}
