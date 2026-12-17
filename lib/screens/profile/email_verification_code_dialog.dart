import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class EmailVerificationCodeDialog extends StatefulWidget {
  const EmailVerificationCodeDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const EmailVerificationCodeDialog(),
    );
  }

  @override
  State<EmailVerificationCodeDialog> createState() =>
      _EmailVerificationCodeDialogState();
}

class _EmailVerificationCodeDialogState
    extends State<EmailVerificationCodeDialog> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.confirmEmailButton),
      content: TextField(
        controller: _codeController,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.securityCodeLabel,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _codeController.text.trim()),
          child: Text(l10n.confirmEmailButton),
        ),
      ],
    );
  }
}
