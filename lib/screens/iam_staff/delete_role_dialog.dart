import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/role_info.dart';

class DeleteRoleDialog extends StatelessWidget {
  final RoleInfo role;

  const DeleteRoleDialog({super.key, required this.role});

  static Future<bool?> show(BuildContext context, RoleInfo role) {
    return showDialog<bool>(
      context: context,
      builder: (_) => DeleteRoleDialog(role: role),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.iamDeleteRoleTitle(role.code)),
      content: Text(l10n.iamDeleteRoleConfirm),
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
