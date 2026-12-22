import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memosyne/core/database/database_provider.dart';
import 'package:memosyne/features/settings/backup/backup_service.dart';
import 'package:memosyne/features/settings/backup/progress_dialog.dart';
import 'package:memosyne/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Settings > Export data: builds the backup zip and opens the share sheet
/// (Google Drive, LINE, email, save to Files ...).
Future<void> exportData(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final service = BackupService(ref.read(databaseProvider));

  showProgressDialog(context, l10n.exportWorking);
  try {
    final zip = await service.createBackupZip();
    if (!context.mounted) return;
    hideProgressDialog(context);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(zip.path)],
        title: l10n.exportShareTitle,
        text: l10n.exportShareTitle,
      ),
    );
  } catch (_) {
    if (!context.mounted) return;
    hideProgressDialog(context);
    await showMessageDialog(
      context,
      title: l10n.exportFailedTitle,
      message: l10n.exportFailedMessage,
      okLabel: l10n.ok,
    );
  }
}
