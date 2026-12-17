import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../widgets/password_fields.dart';

class EmailSecurityCard extends StatelessWidget {
  final AppLocalizations l10n;
  final UserProfile profile;
  final TextEditingController emailController;
  final TextEditingController currentPasswordController;
  final TextEditingController codeController;
  final TextEditingController removePasswordController;
  final bool busy;
  final bool codeAvailable;
  final String? message;
  final String? error;
  final VoidCallback onRequestEmailChange;
  final VoidCallback onResendCode;
  final VoidCallback onConfirmEmail;
  final VoidCallback onUnlinkEmail;

  const EmailSecurityCard({
    super.key,
    required this.l10n,
    required this.profile,
    required this.emailController,
    required this.currentPasswordController,
    required this.codeController,
    required this.removePasswordController,
    required this.busy,
    required this.codeAvailable,
    required this.message,
    required this.error,
    required this.onRequestEmailChange,
    required this.onResendCode,
    required this.onConfirmEmail,
    required this.onUnlinkEmail,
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
              l10n.emailAccountSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              profile.email.isEmpty
                  ? l10n.emailNotProvidedLabel
                  : profile.email,
            ),
            const SizedBox(height: 4),
            Text(
              profile.emailVerified
                  ? l10n.emailVerifiedStatus
                  : l10n.emailNotVerifiedStatus,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                hintText: l10n.newEmailHint,
                border: const OutlineInputBorder(),
              ),
            ),
            if (profile.emailVerified) ...[
              const SizedBox(height: 12),
              HoldToPeekPasswordField(
                controller: currentPasswordController,
                labelText: l10n.currentPasswordLabel,
                autofillHints: const [AutofillHints.password],
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy ? null : onRequestEmailChange,
              child: Text(
                profile.emailVerified
                    ? l10n.requestEmailChangeButton
                    : l10n.linkEmailButton,
              ),
            ),
            if (codeAvailable || profile.emailVerified) ...[
              const Divider(height: 28),
              TextField(
                controller: codeController,
                enabled: !busy,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.securityCodeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: busy ? null : onResendCode,
                    child: Text(l10n.resendCodeButton),
                  ),
                  FilledButton(
                    onPressed: busy ? null : onConfirmEmail,
                    child: Text(l10n.confirmEmailButton),
                  ),
                ],
              ),
            ],
            if (profile.email.isNotEmpty) ...[
              const Divider(height: 28),
              if (profile.emailVerified)
                HoldToPeekPasswordField(
                  controller: removePasswordController,
                  labelText: l10n.currentPasswordLabel,
                  autofillHints: const [AutofillHints.password],
                ),
              OutlinedButton.icon(
                onPressed: busy ? null : onUnlinkEmail,
                icon: const Icon(Icons.link_off),
                label: Text(l10n.unlinkEmailButton),
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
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
