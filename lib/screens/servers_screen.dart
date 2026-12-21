import 'package:flutter/material.dart';

import '../controllers/locale_controller.dart';
import '../controllers/servers_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/directory_server.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/metaserver_service.dart';
import '../services/server_storage.dart';
import '../utils/directory_l10n.dart';
import '../utils/server_compatibility.dart';
import '../widgets/discovered_server_card.dart';
import 'auth_screen.dart';
import 'colony_screen.dart';
import 'server_doc_screen.dart';
import 'servers/add_server_dialog.dart';
import 'servers/my_server_card.dart';
import 'servers/server_details_sheet.dart';
import 'servers/server_version_chip.dart';
import 'settings_screen.dart';

class ServersScreen extends StatefulWidget {
  final LocaleController? localeController;
  final HerrchtApiClient? apiClient;
  final MetaserverService? metaserverService;
  final String? appVersionLabel;

  const ServersScreen({
    super.key,
    this.localeController,
    this.apiClient,
    this.metaserverService,
    this.appVersionLabel,
  });

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  Locale get _activeLocale {
    return widget.localeController?.selectedLocale ??
        Localizations.localeOf(context);
  }

  String get _activeLanguageCode => _activeLocale.toLanguageTag();

  final _storage = ServerStorage();
  late final HerrchtApiClient _api = widget.apiClient ?? HerrchtApiClient();
  late final MetaserverService _metaserver =
      widget.metaserverService ?? MetaserverService();
  late final ServersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ServersController(
      apiClient: _api,
      metaserverService: _metaserver,
      serverStorage: _storage,
      localeResolver: () => _activeLocale,
      languageCodeResolver: () => _activeLanguageCode,
    )..addListener(_onControllerChanged);
    _controller.start();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _saveDiscoveredToMyServers(DirectoryServerEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final result = await _controller.saveDiscoveredToMyServers(entry);
    if (!mounted) return;

    if (result == SaveDiscoveredResult.duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.duplicateServerError)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.savedToMyServersSnack(entry.name))),
    );
  }

  bool _ensureServerCompatible(ServerCompatibilityResult? compat) {
    if (compat != null && compat.isAllowed) return true;

    final l10n = AppLocalizations.of(context);
    final String message;
    switch (compat?.status) {
      case ServerCompatibilityStatus.outdatedServer:
        message = l10n.serverOutdatedBody(
          compat!.serverVersion ?? '?',
          compat.minVersion,
        );
      case ServerCompatibilityStatus.outdatedClient:
        message = l10n.clientOutdatedBody(
          compat!.serverVersion ?? '?',
          compat.maxVersion,
        );
      default:
        message = l10n.serverVersionUnknownBody(
          compat?.minVersion ??
              ServerCompatibilityPolicy.minSupportedServerVersion,
          compat?.maxVersion ??
              ServerCompatibilityPolicy.maxSupportedServerVersion,
        );
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.block, color: Colors.redAccent),
        title: Text(l10n.serverIncompatibleTitle),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return false;
  }

  Future<void> _showSessionExpiredModalAndRedirect(
    ServerEntry server,
    ServerStatus status,
  ) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final clearedServer = await _controller.clearAuthAndReload(server);
    if (!mounted || clearedServer == null) return;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        icon: const Icon(Icons.lock_clock_outlined, color: Colors.amber),
        title: Text(l10n.sessionExpiredTitle),
        content: Text(l10n.sessionExpiredBody(status.serverName)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.signInTabLabel),
          ),
        ],
      ),
    );

    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          server: clearedServer,
          status: status,
          onServerUpdated: (updated) async {
            await _controller.upsertAndReload(updated);
          },
        ),
      ),
    );
  }

  Future<void> _enterServerFlow(
    ServerEntry server,
    ServerStatus status,
    ServerCompatibilityResult? compat,
  ) async {
    if (!_ensureServerCompatible(compat)) return;

    if (server.isAuthenticated) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ColonyScreen(
            server: server,
            onServerUpdated: (updated) async {
              await _controller.upsertAndReload(updated);
            },
            onSessionExpired: () {
              _showSessionExpiredModalAndRedirect(server, status);
            },
          ),
        ),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AuthScreen(
            server: server,
            status: status,
            onServerUpdated: (updated) async {
              await _controller.upsertAndReload(updated);
            },
          ),
        ),
      );
    }
  }

  Future<void> _connectToPublicServer(DirectoryServerEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await _controller.preparePublicConnection(entry);
    if (!mounted) return;

    switch (outcome.status) {
      case PublicConnectStatus.cancelled:
        return;
      case PublicConnectStatus.offline:
        final status = outcome.serverStatus!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.serverUnavailableConnectSnack(status.serverName)),
          ),
        );
        return;
      case PublicConnectStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.connectFailedSnack(entry.name, outcome.error.toString()),
            ),
          ),
        );
        return;
      case PublicConnectStatus.ready:
        try {
          await _enterServerFlow(
            outcome.server!,
            outcome.serverStatus!,
            outcome.compatibility,
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.connectFailedSnack(entry.name, e.toString())),
            ),
          );
        }
        return;
    }
  }

  Future<void> _promptAddServer() async {
    final l10n = AppLocalizations.of(context);
    final rawUrl = await AddServerDialog.show(context);
    if (rawUrl == null || rawUrl.trim().isEmpty) return;

    final result = await _controller.addServerUrl(rawUrl);
    if (!mounted) return;
    if (result == AddServerResult.duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.duplicateServerError)),
      );
    }
  }

  void _openDocScreen(String serverName, String title, String markdown) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServerDocScreen(
          serverName: serverName,
          docTitle: title,
          rawMarkdown: markdown,
        ),
      ),
    );
  }

  void _showServerDetails(
    ServerEntry server,
    ServerStatus status,
    ServerCompatibilityResult? compat,
  ) {
    showServerDetailsSheet(
      context,
      server: server,
      status: status,
      compatibility: compat,
      onEnterServer: () {
        _enterServerFlow(server, status, compat);
      },
      onOpenDoc: (title, markdown) {
        _openDocScreen(status.serverName, title, markdown);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myServers = _controller.myServers;
    final filteredPublic = _controller.filteredDiscoveredServers(_activeLocale);
    final availableRegions = _controller.availableRegions;
    final availableLanguages = _controller.availableLanguages;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(l10n.serversScreenTitle)),
            if (widget.appVersionLabel != null &&
                widget.appVersionLabel!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.appVersionLabel!,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: _controller.autoRefreshEnabled
                ? l10n.pauseAutoRefreshTooltip
                : l10n.enableAutoRefreshTooltip,
            icon: Icon(
              _controller.autoRefreshEnabled
                  ? Icons.sync
                  : Icons.sync_disabled,
            ),
            onPressed: _controller.toggleAutoRefresh,
          ),
          IconButton(
            tooltip: l10n.refreshAllTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _controller.refreshAllMyServersStatus();
              _controller.loadPublicDirectory();
            },
          ),
          if (widget.localeController != null)
            IconButton(
              tooltip: l10n.settingsTooltip,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      localeController: widget.localeController!,
                    ),
                  ),
                );
                if (!mounted) return;
                _controller.refreshAllMyServersStatus();
                _controller.loadPublicDirectory();
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _promptAddServer,
        icon: const Icon(Icons.add),
        label: Text(l10n.addServerButton),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.thirdPartyDisclaimer,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadAll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                children: [
                  // Seção 1: Meus Servidores
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.myServersSection(myServers.length),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: _promptAddServer,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addUrlButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (_controller.loadingMyServers)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (myServers.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          l10n.noSavedServersMessage,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...myServers.map(_buildMyServerCard),

                  const Divider(height: 32),

                  // Seção 2: Descoberta de Servidores Públicos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.publicServersSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      IconButton(
                        tooltip: l10n.reloadPublicDirectoryTooltip,
                        icon: const Icon(Icons.refresh, size: 20),
                        onPressed: _controller.loadPublicDirectory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DropdownButton<String?>(
                        value: _controller.selectedRegion,
                        hint: Text(l10n.filterRegionAll),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.filterRegionAll),
                          ),
                          ...availableRegions.map(
                            (r) => DropdownMenuItem<String?>(
                              value: r,
                              child: Text(
                                l10n.filterRegionLabel(
                                  DirectoryLocalizationHelper.regionLabel(
                                    l10n,
                                    r,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        onChanged: _controller.setSelectedRegion,
                      ),
                      DropdownButton<String?>(
                        value: _controller.selectedLanguage,
                        hint: Text(l10n.filterLanguageAll),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.filterLanguageAll),
                          ),
                          ...availableLanguages.map(
                            (lang) => DropdownMenuItem<String?>(
                              value: lang,
                              child: Text(l10n.filterLanguageLabel(lang)),
                            ),
                          ),
                        ],
                        onChanged: _controller.setSelectedLanguage,
                      ),
                      SegmentedButton<ServerSortOption>(
                        segments: [
                          ButtonSegment(
                            value: ServerSortOption.ping,
                            label: Text(l10n.sortPing),
                          ),
                          ButtonSegment(
                            value: ServerSortOption.alphabetical,
                            label: Text(l10n.sortAlphabetical),
                          ),
                        ],
                        selected: {_controller.sortBy},
                        onSelectionChanged: (sel) =>
                            _controller.setSortBy(sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_controller.loadingDirectory)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_controller.directoryError != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              l10n.directoryLoadError(
                                _controller.directoryError!,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: _controller.loadPublicDirectory,
                              child: Text(l10n.retryButton),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filteredPublic.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          l10n.noPublicServersFiltered,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...filteredPublic.map(
                      (item) => _buildDiscoveredServerCard(l10n, item),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyServerCard(ServerEntry server) {
    final status = _controller.statusFor(server.id);
    final myCompat = _controller.compatibilityFor(server.id);
    return MyServerCard(
      server: server,
      status: status,
      compatibility: myCompat,
      isChecking: _controller.isChecking(server.id),
      onEnter: () => _enterServerFlow(server, status!, myCompat),
      onCheck: () => _controller.checkMyServerStatus(server),
      onShowDetails: () => _showServerDetails(server, status!, myCompat),
      onRemove: () => _controller.removeMyServer(server),
    );
  }

  Widget _buildDiscoveredServerCard(
    AppLocalizations l10n,
    DiscoveredServerItem item,
  ) {
    final entry = item.entry;
    final publicStatus = _controller.publicStatusFor(entry.id);
    final compat = _controller.publicCompatibilityFor(entry.id);
    final normalizedUrl = ServersController.safeNormalizeUrl(entry.baseUrl);
    return DiscoveredServerCard(
      item: item,
      publicStatus: publicStatus,
      compatibility: compat,
      normalizedUrl: normalizedUrl,
      versionChip:
          compat != null ? ServerVersionChip(l10n: l10n, compat: compat) : null,
      onShowDetails: () => _showServerDetails(
        ServerEntry(
          id: 'public_${entry.id}',
          baseUrl: normalizedUrl,
          cachedName: entry.name,
        ),
        publicStatus!,
        compat,
      ),
      onSaveToMyServers: () => _saveDiscoveredToMyServers(entry),
      onConnect: () => _connectToPublicServer(entry),
    );
  }
}
