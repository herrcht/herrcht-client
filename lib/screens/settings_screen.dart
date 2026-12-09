import 'package:flutter/material.dart';
import '../controllers/locale_controller.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  final LocaleController localeController;

  const SettingsScreen({super.key, required this.localeController});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final supportedLocales = AppLocalizations.supportedLocales;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListenableBuilder(
            listenable: localeController,
            builder: (context, _) {
              final current = localeController.selectedCode;

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    l10n.languageSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.languageSectionSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: RadioGroup<String>(
                      groupValue: current,
                      onChanged: (value) {
                        if (value != null) {
                          localeController.setLocaleCode(value);
                        }
                      },
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: 'system',
                            title: Text(l10n.languageSystemDefault),
                            subtitle: Text(l10n.languageSystemDefaultSubtitle),
                          ),
                          for (final locale in supportedLocales) ...[
                            const Divider(height: 1),
                            RadioListTile<String>(
                              value: locale.toLanguageTag(),
                              title: Text(
                                LocaleController.nativeDisplayName(locale),
                              ),
                              subtitle: Text(locale.toLanguageTag()),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}