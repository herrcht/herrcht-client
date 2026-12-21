import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'controllers/locale_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/servers_screen.dart';
import 'services/update_check_service.dart';
import 'widgets/external_link_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = LocaleController();
  await localeController.load();
  runApp(HerrchtApp(localeController: localeController));
}

class HerrchtApp extends StatefulWidget {
  final LocaleController localeController;
  final UpdateCheckService? updateCheckService;

  const HerrchtApp({
    super.key,
    required this.localeController,
    this.updateCheckService,
  });

  @override
  State<HerrchtApp> createState() => _HerrchtAppState();
}

class _HerrchtAppState extends State<HerrchtApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final UpdateCheckService _updateChecker;
  bool _showingUpdateDialog = false;
  String? _appVersionLabel;

  @override
  void initState() {
    super.initState();
    _updateChecker = widget.updateCheckService ?? UpdateCheckService();
    _loadAppVersionLabel();
    _updateChecker.start(
      onNativeUpdateAvailable: (remote, currentVersion) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showNativeUpdateModal(remote, currentVersion);
        });
      },
      onWebUpdateAvailable: (remote, currentVersion, triggerReload) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showWebReloadPrompt(remote, currentVersion, triggerReload);
        });
      },
    );
  }

  Future<void> _loadAppVersionLabel() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      final build = info.buildNumber.trim();
      setState(() {
        _appVersionLabel =
            build.isNotEmpty ? 'v${info.version}+$build' : 'v${info.version}';
      });
    } catch (_) {
      // Falha silenciosa em ambientes de teste sem plugin registrado.
    }
  }

  void _showNativeUpdateModal(
    RemoteVersionInfo remote,
    String currentVersion,
  ) {
    final navContext = _navigatorKey.currentContext;
    if (!mounted || navContext == null || _showingUpdateDialog) return;

    _showingUpdateDialog = true;
    final l10n = AppLocalizations.of(navContext);

    showDialog<void>(
      context: navContext,
      builder: (dialogCtx) => AlertDialog(
        icon: const Icon(Icons.system_update_alt, color: Colors.indigoAccent),
        title: Text(l10n.updateAvailableTitle),
        content: Text(
          l10n.updateAvailableBody(remote.version, currentVersion),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.updateIgnoreButton),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogCtx);
              confirmAndLaunchExternalUrl(
                navContext,
                label: 'GitHub Releases',
                rawUrl: UpdateCheckService.releasesUrl,
              );
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.updateDownloadButton),
          ),
        ],
      ),
    ).whenComplete(() {
      _showingUpdateDialog = false;
    });
  }

  @override
  void dispose() {
    _updateChecker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.localeController,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Herrcht',
          debugShowCheckedModeBanner: false,
          locale: widget.localeController.selectedLocale,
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
          home: ServersScreen(
            localeController: widget.localeController,
            appVersionLabel: _appVersionLabel,
          ),
        );
      },
    );
  }

  void _showWebReloadPrompt(
  RemoteVersionInfo remote,
  String currentVersion,
  VoidCallback triggerReload,
) {
  final navContext = _navigatorKey.currentContext;
  if (!mounted || navContext == null || _showingUpdateDialog) return;

  _showingUpdateDialog = true;
  showDialog<void>(
    context: navContext,
    barrierDismissible: false,
    builder: (dialogCtx) => AlertDialog(
      icon: const Icon(Icons.refresh, color: Colors.indigoAccent),
      title: const Text('Nova versão disponível'),
      content: Text(
        'A versão ${remote.fullVersionTag} está disponível (atual: $currentVersion). '
        'Deseja limpar o cache e recarregar agora?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: const Text('Depois'),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(dialogCtx);
            triggerReload();
          },
          icon: const Icon(Icons.sync, size: 18),
          label: const Text('Recarregar'),
        ),
      ],
    ),
  ).whenComplete(() {
    _showingUpdateDialog = false;
  });
}
}