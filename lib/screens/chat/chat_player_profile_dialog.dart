import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class ChatPlayerProfileDialog extends StatelessWidget {
  final String nickname;

  const ChatPlayerProfileDialog({super.key, required this.nickname});

  static Future<bool?> show(BuildContext context, String nickname) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ChatPlayerProfileDialog(nickname: nickname),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.chatPlayerProfileTitle(nickname)),
      content: Text(nickname),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.flag_outlined),
          label: Text(l10n.chatActionReportPlayer),
        ),
      ],
    );
  }
}
