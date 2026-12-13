import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Result of [NotificationService.scheduleTestReminder].
enum TestReminderResult { notAllowed, exact, inexact }

/// Schedules task reminders with Android's alarm system.
///
/// Approach: "reschedule everything". Whenever tasks change (and when the app
/// opens), [syncSchedule] replaces all pending reminders with the ones in the
/// next 14 days. Simple, and it can never leave stale reminders.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  Future<void> _queue = Future<void>.value();

  /// White bell in android/app/src/main/res/drawable/ic_stat_memosyne.xml.
  static const String _icon = 'ic_stat_memosyne';

  /// Id of the "test reminder" (never touched by [syncSchedule]).
  static const int _testId = 2147483000;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'Task reminders',
      channelDescription: 'Reminders for your tasks',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Call once before runApp. [onTap] receives the payload of the tapped
  /// notification while the app is running.
  Future<void> init({required void Function(String? payload) onTap}) async {
    // We always schedule absolute moments (converted to UTC), so the device
    // time zone does not need to be known here.
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
    _ready = true;
  }

  /// Payload of the notification that started the app, if any.
  Future<String?> getLaunchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }

  // ------------------------------------------------------------ permissions

  Future<bool> areNotificationsEnabled() async =>
      (await _android?.areNotificationsEnabled()) ?? false;

  /// Shows the Android 13+ permission dialog. Returns true when allowed.
  Future<bool> requestNotificationsPermission() async =>
      (await _android?.requestNotificationsPermission()) ?? false;

  /// True when exact alarms are allowed (always true below Android 12).
  Future<bool> canScheduleExact() async =>
      (await _android?.canScheduleExactNotifications()) ?? false;

  /// Opens the "Alarms & reminders" settings screen for this app.
  Future<void> requestExactAlarmsPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  // --------------------------------------------------------------- schedule

  /// How many task reminders are waiting (the test reminder is not counted).
  Future<int> pendingCount() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.where((p) => p.id != _testId).length;
  }

  /// Replaces all pending reminders with those of [occurrences]
  /// (the next 14 days). Calls are queued so they never overlap.
  Future<void> syncSchedule(List<TaskOccurrence> occurrences) {
    _queue = _queue.then((_) => _sync(occurrences)).catchError((Object _) {});
    return _queue;
  }

  Future<void> _sync(List<TaskOccurrence> occurrences) async {
    if (!_ready) return;

    // Clear every pending reminder except the test reminder.
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id != _testId) await _plugin.cancel(id: request.id);
    }
    if (!await areNotificationsEnabled()) return;

    final mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    final usedIds = <int>{};

    for (final occ in occurrences) {
      if (!occ.hasNotification) continue;
      // "Stop when task done": a finished task sends nothing more
      // (and a reminder already in the tray is removed).
      final stopped = occ.isDone && occ.task.stopNotifyWhenDone;

      for (final time in occ.notifyTimes) {
        final id = _idFor(occ.task.id, occ.date, time);
        if (stopped) {
          await _plugin.cancel(id: id);
          continue;
        }
        final moment = _momentOf(occ.date, time);
        if (!moment.isAfter(now)) continue; // in the past
        if (!usedIds.add(id)) continue;

        await _schedule(
          id: id,
          title: occ.task.title,
          body: _firstLine(occ.task.detail),
          moment: moment,
          payload: '${occ.task.id}|${dateKey(occ.date)}',
          mode: mode,
        );
      }
    }
  }

  /// Schedules a test reminder [seconds] from now, to check that reminders
  /// reach the user on this phone (also when the app is closed).
  Future<TestReminderResult> scheduleTestReminder({
    required String title,
    required String body,
    int seconds = 10,
  }) async {
    if (!_ready || !await areNotificationsEnabled()) {
      return TestReminderResult.notAllowed;
    }
    final exact = await canScheduleExact();
    await _schedule(
      id: _testId,
      title: title,
      body: body,
      moment: DateTime.now().add(Duration(seconds: seconds)),
      payload: 'test',
      mode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return exact ? TestReminderResult.exact : TestReminderResult.inexact;
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String? body,
    required DateTime moment,
    required String payload,
    required AndroidScheduleMode mode,
  }) async {
    Future<void> attempt(AndroidScheduleMode m) => _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: _toTz(moment),
          notificationDetails: _details,
          androidScheduleMode: m,
          payload: payload,
        );

    try {
      await attempt(mode);
    } on PlatformException {
      // Exact alarms may have been switched off a moment ago: fall back.
      if (mode == AndroidScheduleMode.inexactAllowWhileIdle) return;
      try {
        await attempt(AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {
        // Give up on this one reminder; the others still get scheduled.
      }
    }
  }

  // ---------------------------------------------------------------- helpers

  /// The first non-empty line of the task detail, or null.
  static String? _firstLine(String detail) {
    for (final line in detail.split('\n')) {
      final text = line.trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  /// Local date + 'HH:MM' -> local DateTime.
  static DateTime _momentOf(DateTime date, String time) {
    final parts = time.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  /// Same moment expressed in UTC (works on any device time zone).
  static tz.TZDateTime _toTz(DateTime local) {
    final u = local.toUtc();
    return tz.TZDateTime.utc(u.year, u.month, u.day, u.hour, u.minute, u.second);
  }

  /// Stable id for one reminder (task + day + time), so it can be cancelled
  /// again later. FNV-1a hash, kept inside the positive 31-bit range.
  static int _idFor(int taskId, DateTime date, String time) {
    final text = '$taskId|${dateKey(date)}|$time';
    var hash = 0x811C9DC5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final id = hash & 0x7FFFFFFF;
    return id == _testId ? id - 1 : id; // never collide with the test id
  }
}
