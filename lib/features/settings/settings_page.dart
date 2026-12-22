import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memosyne/core/theme/app_theme.dart';
import 'package:memosyne/features/settings/backup/export_action.dart';
import 'package:memosyne/features/settings/backup/import_action.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Settings: reminders check, export data, import data.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Icon(icon),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(
            icon: Icons.notifications_active_outlined,
            title: l10n.remindersCheckTitle,
            subtitle: l10n.remindersCheckSubtitle,
            onTap: () => context.push('/settings/reminders'),
          ),
          _tile(
            icon: Icons.ios_share_outlined,
            title: l10n.settingsExportTitle,
            subtitle: l10n.settingsExportSubtitle,
            onTap: () => exportData(context, ref),
          ),
          _tile(
            icon: Icons.file_download_outlined,
            title: l10n.settingsImportTitle,
            subtitle: l10n.settingsImportSubtitle,
            onTap: () => importData(context, ref),
          ),
        ],
      ),
    );
  }
}
