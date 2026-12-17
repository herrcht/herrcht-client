import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class AccountLanguageCard extends StatelessWidget {
  final AppLocalizations l10n;
  final String language;
  final bool busy;
  final ValueChanged<String?> onChanged;

  const AccountLanguageCard({
    super.key,
    required this.l10n,
    required this.language,
    required this.busy,
    required this.onChanged,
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
              l10n.accountLanguageTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.accountLanguageSubtitle),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: language,
              decoration: InputDecoration(
                labelText: l10n.accountLanguageTitle,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'en',
                  child: Text(l10n.languageEnglish),
                ),
                DropdownMenuItem(
                  value: 'pt',
                  child: Text(l10n.languagePortuguese),
                ),
              ],
              onChanged: busy ? null : onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
