import 'package:flutter/material.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// "This occurrence only / This and following / All occurrences".
/// Returns null when the user closes it without choosing.
/// [allowThisOnly] false hides the first option (e.g. when the repeat
/// pattern itself was changed, which a single day cannot do).
Future<RepeatScope?> showRepeatScopeDialog(
  BuildContext context, {
  required String title,
  required bool allowThisOnly,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<RepeatScope>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(title),
      children: [
        if (allowThisOnly)
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(dialogContext).pop(RepeatScope.thisOnly),
            child: Text(l10n.scopeThisOnly),
          ),
        SimpleDialogOption(
          onPressed: () =>
              Navigator.of(dialogContext).pop(RepeatScope.thisAndFollowing),
          child: Text(l10n.scopeThisAndFollowing),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(dialogContext).pop(RepeatScope.all),
          child: Text(l10n.scopeAll),
        ),
      ],
    ),
  );
}
