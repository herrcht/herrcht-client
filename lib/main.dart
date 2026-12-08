import 'package:flutter/material.dart';
import 'controllers/locale_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/servers_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = LocaleController();
  await localeController.load();
  runApp(HerrchtApp(localeController: localeController));
}

class HerrchtApp extends StatelessWidget {
  final LocaleController localeController;

  const HerrchtApp({super.key, required this.localeController});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Herrcht',
          debugShowCheckedModeBanner: false,
          locale: localeController.selectedLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          localeListResolutionCallback: (locales, supported) {
            final primary = (locales != null && locales.isNotEmpty)
                ? locales.first
                : null;
            return LocaleController.resolveLocale(primary, supported);
          },
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: ServersScreen(localeController: localeController),
        );
      },
    );
  }
}