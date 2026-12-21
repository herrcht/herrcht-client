import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/user_profile.dart';
import '../../utils/naming_and_password_validator.dart';

typedef ResetPasswordCallback = Future<void> Function({
  required String newPassword,
});

class AdminResetPasswordDialog extends StatefulWidget {
  final UserProfile user;
  final ResetPasswordCallback onReset;

  const AdminResetPasswordDialog({
    super.key,
    required this.user,
    required this.onReset,
  });

  @override
  State<AdminResetPasswordDialog> createState() =>
      _AdminResetPasswordDialogState();
}

class _AdminResetPasswordDialogState extends State<AdminResetPasswordDialog> {
  final _ctrl = TextEditingController();
  String? _dialogError;
  bool _saving = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onReset(newPassword: _ctrl.text);
      if (mounted) Navigator.pop(context, true);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = e.displayMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = InputValidators.isValidPassword(_ctrl.text);
    return AlertDialog(
      title: Text(l10n.iamResetPasswordTitle(widget.user.nickname)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            enabled: !_saving,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.iamNewPasswordLabel,
              border: const OutlineInputBorder(),
              errorText: _ctrl.text.isNotEmpty && !valid
                  ? l10n.passwordInvalidError
                  : null,
            ),
            onChanged: (_) => setState(() => _dialogError = null),
          ),
          if (_dialogError != null) ...[
            const SizedBox(height: 10),
            Text(
              _dialogError!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: valid && !_saving ? _submit : null,
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
