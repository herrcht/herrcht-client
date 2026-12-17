import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class UnlinkEmailConfirmDialog extends StatelessWidget {
  const UnlinkEmailConfirmDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const UnlinkEmailConfirmDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.unlinkEmailConfirmTitle),
      content: Text(l10n.unlinkEmailConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.unlinkEmailButton),
        ),
      ],
    );
  }
}
