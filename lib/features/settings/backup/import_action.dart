import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memosyne/core/database/database_provider.dart';
import 'package:memosyne/features/settings/backup/backup_service.dart';
import 'package:memosyne/features/settings/backup/progress_dialog.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Settings > Import data: pick a backup zip, show what it contains, ask,
/// then ADD it to this phone as new copies.
Future<void> importData(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final service = BackupService(ref.read(databaseProvider));

  const typeGroup = XTypeGroup(
    label: 'Memosyne backup',
    extensions: <String>['zip'],
  );
  final picked = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);
  if (picked == null || !context.mounted) return;

  // ---- read the backup
  showProgressDialog(context, l10n.importReading);
  BackupImportSession? session;
  try {
    session = await service.openBackup(File(picked.path));
  } on BackupException catch (e) {
    if (!context.mounted) return;
    hideProgressDialog(context);
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: e.problem == BackupProblem.newerVersion
          ? l10n.importErrNewer
          : l10n.importErrInvalid,
      okLabel: l10n.ok,
    );
    return;
  } catch (_) {
    if (!context.mounted) return;
    hideProgressDialog(context);
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: l10n.importErrInvalid,
      okLabel: l10n.ok,
    );
    return;
  }
  if (!context.mounted) {
    await service.closeBackup(session);
    return;
  }
  hideProgressDialog(context);

  // ---- ask
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.importConfirmTitle),
      content: Text(
        l10n.importConfirmMessage(session!.notes, session.tasks, session.folders),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.importButton),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    await service.closeBackup(session);
    return;
  }

  // ---- import
  showProgressDialog(context, l10n.importWorking);
  ImportResult? result;
  try {
    result = await service.importFrom(session);
  } catch (_) {
    result = null;
  } finally {
    await service.closeBackup(session);
  }
  if (!context.mounted) return;
  hideProgressDialog(context);

  if (result == null) {
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: l10n.importErrFailed,
      okLabel: l10n.ok,
    );
    return;
  }

  final openReminders = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.importDoneTitle),
      content: Text(
        result!.hasReminders
            ? '${l10n.importDoneMessage(result.notes, result.tasks)}\n\n${l10n.importRemindersHint}'
            : l10n.importDoneMessage(result.notes, result.tasks),
      ),
      actions: [
        if (result.hasReminders)
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.importOpenReminders),
          ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.ok),
        ),
      ],
    ),
  );
  if (openReminders == true && context.mounted) {
    context.push('/settings/reminders');
  }
}
