import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../widgets/password_fields.dart';

class PasswordSecurityCard extends StatelessWidget {
  final AppLocalizations l10n;
  final UserProfile profile;
  final bool mailEnabled;
  final TextEditingController currentPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmNewPasswordController;
  final TextEditingController codeController;
  final bool busy;
  final bool codeRequired;
  final bool codeAvailable;
  final String? message;
  final String? error;
  final VoidCallback onRequestCode;
  final VoidCallback onChangePassword;

  const PasswordSecurityCard({
    super.key,
    required this.l10n,
    required this.profile,
    required this.mailEnabled,
    required this.currentPasswordController,
    required this.newPasswordController,
    required this.confirmNewPasswordController,
    required this.codeController,
    required this.busy,
    required this.codeRequired,
    required this.codeAvailable,
    required this.message,
    required this.error,
    required this.onRequestCode,
    required this.onChangePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.changePasswordTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (mailEnabled && profile.emailVerified)
              OutlinedButton.icon(
                onPressed: busy ? null : onRequestCode,
                icon: const Icon(Icons.mark_email_read_outlined),
                label: Text(l10n.sendPasswordCodeButton),
              ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!),
            ],
            const SizedBox(height: 12),
            HoldToPeekPasswordField(
              controller: currentPasswordController,
              labelText: l10n.currentPasswordLabel,
              autofillHints: const [AutofillHints.password],
            ),
            const SizedBox(height: 12),
            HoldToPeekPasswordField(
              controller: newPasswordController,
              labelText: l10n.newPasswordLabel,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 12),
            HoldToPeekPasswordField(
              controller: confirmNewPasswordController,
              labelText: l10n.confirmPasswordLabel,
              autofillHints: const [AutofillHints.newPassword],
            ),
            if (codeRequired || (profile.emailVerified && codeAvailable)) ...[
              const SizedBox(height: 12),
              TextField(
                controller: codeController,
                enabled: !busy,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.securityCodeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy ? null : onChangePassword,
              child: Text(l10n.changePasswordButton),
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(
                error!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
