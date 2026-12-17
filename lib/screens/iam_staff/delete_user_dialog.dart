import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';

class DeleteUserDialog extends StatelessWidget {
  final UserProfile user;

  const DeleteUserDialog({super.key, required this.user});

  static Future<bool?> show(BuildContext context, UserProfile user) {
    return showDialog<bool>(
      context: context,
      builder: (_) => DeleteUserDialog(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.iamDeleteUserTitle(user.nickname)),
      content: Text(l10n.iamDeleteUserConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.iamDeleteAction),
        ),
      ],
    );
  }
}
