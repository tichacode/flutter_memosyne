import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/core/notifications/notification_service.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/task_models.dart';
import 'package:memosyne/features/tasks/providers.dart';
import 'package:memosyne/router.dart';

/// Opens the task of a tapped notification in read mode.
/// Payload format: '<taskId>|<YYYY-MM-DD>'.
void handleNotificationPayload(String? payload) {
  if (payload == null) return;
  final parts = payload.split('|');
  final taskId = int.tryParse(parts.first);
  if (taskId == null) return;
  final date = parts.length > 1 ? '?date=${parts[1]}' : '';
  appRouter.push('/task/$taskId$date');
}

/// Keeps the scheduled reminders in step with the database.
/// Wrap the whole app with it (MaterialApp.router builder).
class NotificationSyncHost extends ConsumerStatefulWidget {
  const NotificationSyncHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationSyncHost> createState() =>
      _NotificationSyncHostState();
}

class _NotificationSyncHostState extends ConsumerState<NotificationSyncHost>
    with WidgetsBindingObserver {
  static const int _windowDays = 14;

  StreamSubscription<List<TaskOccurrence>>? _subscription;
  Timer? _debounce;
  List<TaskOccurrence>? _latest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  /// (Re)starts watching the next 14 days. Emits at once, then on every change.
  void _start() {
    _subscription?.cancel();
    final today = dateOnly(DateTime.now());
    _subscription = ref
        .read(tasksRepositoryProvider)
        .watchOccurrences(today, addDays(today, _windowDays - 1))
        .listen((occurrences) {
      _latest = occurrences;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        final latest = _latest;
        if (latest != null) NotificationService.instance.syncSchedule(latest);
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A new day may have started, or the user changed a permission in settings.
    if (state == AppLifecycleState.resumed) _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
