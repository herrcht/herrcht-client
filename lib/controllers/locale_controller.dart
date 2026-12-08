import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';

class LocaleController extends ChangeNotifier {
  static const String _prefKey = 'herrcht.settings.locale.v1';

  Locale? _selectedLocale;
  Locale? get selectedLocale => _selectedLocale;

  /// `'system'` ou a tag do idioma (ex.: `'en'`, `'pt'`, `'es'`).
  String get selectedCode => _selectedLocale?.toLanguageTag() ?? 'system';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == null || saved == 'system') {
      _selectedLocale = null;
    } else {
      final match = AppLocalizations.supportedLocales.where(
        (l) => l.toLanguageTag().toLowerCase() == saved.toLowerCase(),
      );
      _selectedLocale = match.isNotEmpty ? match.first : null;
    }
    notifyListeners();
  }

  Future<void> setLocaleCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == 'system') {
      _selectedLocale = null;
      await prefs.setString(_prefKey, 'system');
    } else {
      final match = AppLocalizations.supportedLocales.where(
        (l) => l.toLanguageTag().toLowerCase() == code.toLowerCase(),
      );
      if (match.isNotEmpty) {
        _selectedLocale = match.first;
        await prefs.setString(_prefKey, match.first.toLanguageTag());
      }
    }
    notifyListeners();
  }

  /// Resolve o idioma do dispositivo contra `supportedLocales`,
  /// garantindo fallback para English (`en`) quando não suportado.
  static Locale resolveLocale(
    Locale? deviceLocale,
    Iterable<Locale> supported,
  ) {
    if (deviceLocale != null) {
      for (final locale in supported) {
        if (locale.languageCode.toLowerCase() ==
                deviceLocale.languageCode.toLowerCase() &&
            (locale.countryCode ?? '').toLowerCase() ==
                (deviceLocale.countryCode ?? '').toLowerCase()) {
          return locale;
        }
      }
      for (final locale in supported) {
        if (locale.languageCode.toLowerCase() ==
            deviceLocale.languageCode.toLowerCase()) {
          return locale;
        }
      }
    }
    return supported.firstWhere(
      (l) => l.languageCode == 'en',
      orElse: () => supported.first,
    );
  }

  /// Obtém dinamicamente o nome nativo definido na chave `languageNativeName` do `.arb`.
  static String nativeDisplayName(Locale locale) {
    try {
      final loc = lookupAppLocalizations(locale);
      final name = loc.languageNativeName.trim();
      // Se o .arb estiver vazio/não traduzido, `gen-l10n` retorna 'English' do template;
      // se o locale não for 'en', exibe a tag junto para clareza.
      if (locale.languageCode != 'en' && name == 'English') {
        return locale.toLanguageTag();
      }
      return name;
    } catch (_) {
      return locale.toLanguageTag();
    }
  }
}