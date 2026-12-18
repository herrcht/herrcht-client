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
    final theme = Theme.of(context);
    final statusColor = profile.emailVerified
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.emailAccountSectionTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.email.isEmpty
                        ? l10n.emailNotProvidedLabel
                        : profile.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.emailVerified
                        ? l10n.emailVerifiedStatus
                        : l10n.emailNotVerifiedStatus,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
              const SizedBox(height: 14),
              HoldToPeekPasswordField(
                controller: currentPasswordController,
                labelText: l10n.currentPasswordLabel,
                autofillHints: const [AutofillHints.password],
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: busy ? null : onRequestEmailChange,
                child: Text(
                  profile.emailVerified
                      ? l10n.requestEmailChangeButton
                      : l10n.linkEmailButton,
                ),
              ),
            ),
            if (codeAvailable || profile.emailVerified) ...[
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),
              TextField(
                controller: codeController,
                enabled: !busy,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.securityCodeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                runAlignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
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
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),
              if (profile.emailVerified) ...[
                HoldToPeekPasswordField(
                  controller: removePasswordController,
                  labelText: l10n.currentPasswordLabel,
                  autofillHints: const [AutofillHints.password],
                ),
                const SizedBox(height: 14),
              ],
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onUnlinkEmail,
                  icon: const Icon(Icons.link_off),
                  label: Text(l10n.unlinkEmailButton),
                ),
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.redAccent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}