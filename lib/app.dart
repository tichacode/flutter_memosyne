import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart' show FlutterQuillLocalizations;
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:memosyne/router.dart';
import 'package:memosyne/features/tasks/notification_sync.dart';

class MemosyneApp extends StatelessWidget {
  const MemosyneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light(),
      routerConfig: appRouter,
      localizationsDelegates: [
        AppLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => NotificationSyncHost(child: child ?? const SizedBox.shrink()),
    );
  }
}
