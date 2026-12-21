import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class EmailVerificationBanner extends StatelessWidget {
  final AppLocalizations l10n;
  final bool busy;
  final VoidCallback onSendEmail;
  final VoidCallback onConfirmEmail;

  const EmailVerificationBanner({
    super.key,
    required this.l10n,
    required this.busy,
    required this.onSendEmail,
    required this.onConfirmEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.emailVerificationWarningMessage),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.tonal(
                  onPressed: busy ? null : onSendEmail,
                  child: Text(l10n.sendVerificationEmailButton),
                ),
                OutlinedButton(
                  onPressed: busy ? null : onConfirmEmail,
                  child: Text(l10n.confirmEmailButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
