import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/app.dart';
import 'package:memosyne/core/storage/image_storage.dart';
import 'package:memosyne/core/notifications/notification_service.dart';
import 'package:memosyne/features/tasks/notification_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ImageStorage.init();
  await NotificationService.instance.init(onTap: handleNotificationPayload);
  final launchPayload = await NotificationService.instance.getLaunchPayload();
  runApp(const ProviderScope(child: MemosyneApp()));
  if (launchPayload != null) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => handleNotificationPayload(launchPayload),
    );
  }
}
