import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/locale_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/directory_server.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/metaserver_service.dart';
import '../services/server_storage.dart';
import '../utils/server_url_policy.dart';
import '../widgets/external_link_dialog.dart';
import 'auth_screen.dart';
import 'profile_screen.dart';
import 'server_doc_screen.dart';
import 'settings_screen.dart';

class ServersScreen extends StatefulWidget {
  final LocaleController localeController;
  final MetaserverService? metaserverService;

  const ServersScreen({
    super.key,
    required this.localeController,
    this.metaserverService,
  });

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen>
    with WidgetsBindingObserver {
  static const Duration _pollingInterval = Duration(seconds: 15);
  static const List<String> _regions = ['SA', 'NA', 'EU', 'AS', 'OC', 'GLOBAL'];

  final _storage = ServerStorage();
  final _api = HerrchtApiClient();
  late final MetaserverService _metaserver;

  List<ServerEntry> _myServers = [];
  final Map<String, ServerStatus?> _myStatuses = {};
  final Map<String, String?> _myErrors = {};
  final Map<String, bool> _myChecking = {};

  List<DiscoveredServerItem> _discoveredServers = [];
  bool _loadingDirectory = true;
  String? _directoryError;
  String? _selectedRegion;
  String? _selectedLanguage;
  ServerSortOption _sortOption = ServerSortOption.ping;

  bool _initialLoading = true;
  bool _autoRefreshEnabled = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _metaserver = widget.metaserverService ?? MetaserverService();
    WidgetsBinding.instance.addObserver(this);
    _initAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _autoRefreshEnabled) {
      _refreshMyServers();
      _startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopPolling();
    }
  }

  Future<void> _initAll() async {
    final loaded = await _storage.loadServers();
    if (!mounted) return;
    setState(() {
      _myServers = loaded;
      _initialLoading = false;
    });

    await Future.wait([
      _refreshMyServers(),
      _loadPublicDirectory(),
    ]);
    _startPolling();
  }

  void _startPolling() {
    _stopPolling();
    if (!_autoRefreshEnabled) return;
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      if (mounted && _myServers.isNotEmpty) {
        _refreshMyServers(silent: true);
      }
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _refreshMyServers({bool silent = false}) async {
    if (_myServers.isEmpty) return;
    await Future.wait(
      _myServers.map((server) => _checkMyServerStatus(server, silent: silent)),
    );
  }

  Future<void> _checkMyServerStatus(
    ServerEntry server, {
    bool silent = false,
  }) async {
    if (_myChecking[server.id] == true) return;
    if (!silent && mounted) {
      setState(() => _myChecking[server.id] = true);
    }

    try {
      final status = await _api.fetchServerStatus(server.baseUrl);
      if (!mounted) return;
      setState(() {
        _myStatuses[server.id] = status;
        _myErrors[server.id] = null;
        _myChecking[server.id] = false;
      });

      if (server.cachedName != status.serverName) {
        final updated = server.copyWith(cachedName: status.serverName);
        await _storage.upsertServer(updated);
        if (!mounted) return;
        setState(() {
          final idx = _myServers.indexWhere((s) => s.id == server.id);
          if (idx >= 0) _myServers[idx] = updated;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _myStatuses[server.id] = null;
        _myErrors[server.id] = e.toString();
        _myChecking[server.id] = false;
      });
    }
  }

  String _safeNormalizeUrl(String url) {
    try {
      return HerrchtApiClient.normalizeBaseUrl(url);
    } catch (_) {
      return url.trim();
    }
  }

  bool _isUrlSavedManually(String baseUrl) {
    final normalized = _safeNormalizeUrl(baseUrl);
    return _myServers.any((s) => s.baseUrl == normalized);
  }

  Future<void> _loadPublicDirectory() async {
    setState(() {
      _loadingDirectory = true;
      _directoryError = null;
    });

    try {
      final entries = await _metaserver.fetchPublicDirectory();
      if (!mounted) return;

      final items = entries
          .map(
            (e) => DiscoveredServerItem(
              entry: e,
              isChecking: true,
              isSavedManually: _isUrlSavedManually(e.baseUrl),
            ),
          )
          .toList();

      setState(() {
        _discoveredServers = items;
        _loadingDirectory = false;
      });

      await Future.wait(items.map((item) => _pingDiscoveredServer(item.entry)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDirectory = false;
        _directoryError = e.toString();
      });
    }
  }

  Future<void> _pingDiscoveredServer(DirectoryServerEntry entry) async {
    final latency = await _metaserver.measurePingMs(entry.baseUrl);
    if (!mounted) return;
    setState(() {
      final idx = _discoveredServers.indexWhere((i) => i.entry.id == entry.id);
      if (idx >= 0) {
        _discoveredServers[idx] = _discoveredServers[idx].copyWith(
          isChecking: false,
          isOnline: latency != null,
          latencyMs: latency,
          clearLatency: latency == null,
          isSavedManually: _isUrlSavedManually(entry.baseUrl),
        );
      }
    });
  }

  Future<void> _saveDiscoveredToMyServers(DirectoryServerEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final normalized = _safeNormalizeUrl(entry.baseUrl);
    if (_isUrlSavedManually(normalized)) return;

    final newEntry = ServerEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baseUrl: normalized,
      cachedName: entry.name,
    );
    await _storage.upsertServer(newEntry);

    if (!mounted) return;
    setState(() {
      _myServers.add(newEntry);
      final idx = _discoveredServers.indexWhere((i) => i.entry.id == entry.id);
      if (idx >= 0) {
        _discoveredServers[idx] =
            _discoveredServers[idx].copyWith(isSavedManually: true);
      }
    });

    await _checkMyServerStatus(newEntry);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.savedToMyServersSnack(entry.name))),
      );
    }
  }

  Future<void> _connectToPublicServer(DirectoryServerEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final normalized = _safeNormalizeUrl(entry.baseUrl);
    final existingIdx = _myServers.indexWhere((s) => s.baseUrl == normalized);

    final targetEntry = existingIdx >= 0
        ? _myServers[existingIdx]
        : ServerEntry(
            id: 'public_${entry.id}',
            baseUrl: normalized,
            cachedName: entry.name,
          );

    try {
      final status = await _api.fetchServerStatus(normalized);
      if (!mounted) return;

      if (targetEntry.isAuthenticated) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileScreen(
              server: targetEntry,
              onServerUpdated: (updated) async {
                await _storage.upsertServer(updated);
                await _reloadSavedServersOnly();
              },
            ),
          ),
        );
      } else {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AuthScreen(
              server: targetEntry,
              status: status,
              onServerUpdated: (updated) async {
                await _storage.upsertServer(updated);
                await _reloadSavedServersOnly();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.connectFailedSnack(entry.name, e.toString())),
        ),
      );
    }
  }

  Future<void> _reloadSavedServersOnly() async {
    final loaded = await _storage.loadServers();
    if (!mounted) return;
    setState(() {
      _myServers = loaded;
      _discoveredServers = _discoveredServers
          .map(
            (item) => item.copyWith(
              isSavedManually: _isUrlSavedManually(item.entry.baseUrl),
            ),
          )
          .toList();
    });
  }

  List<String> get _availableLanguages {
    final langs = <String>{};
    for (final item in _discoveredServers) {
      langs.addAll(item.entry.languages);
    }
    return langs.toList()..sort();
  }

  Future<void> _openMitmGoogleSearch() async {
    final uri = Uri.https('www.google.com', '/search', {
      'q': 'what is man in the middle attack http security risk',
    });
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _showAddServerDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    String? validationError;
    String? blockedMitmHost;
    bool isTesting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(l10n.addServerDialogTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.12),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.45),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.security_outlined,
                          size: 20, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.addServerTrustWarning,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  autofocus: true,
                  enabled: !isTesting,
                  decoration: InputDecoration(
                    labelText: l10n.serverUrlLabel,
                    hintText: l10n.serverUrlHint,
                    border: const OutlineInputBorder(),
                    errorText: validationError,
                    errorMaxLines: 3,
                  ),
                ),
                if (blockedMitmHost != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.gpp_bad_outlined,
                                size: 20, color: Colors.redAccent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.mitmBlockedTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.mitmBlockedMessage(blockedMitmHost!),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _openMitmGoogleSearch,
                          icon: const Icon(Icons.search, size: 16),
                          label: Text(l10n.searchOnGoogleButton),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isTesting) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isTesting ? null : () => Navigator.pop(dialogCtx),
              child: Text(l10n.cancelButton),
            ),
            FilledButton.icon(
              onPressed: isTesting
                  ? null
                  : () async {
                      final raw = controller.text.trim();
                      if (raw.isEmpty) {
                        setDialogState(() {
                          validationError = l10n.invalidUrlError;
                          blockedMitmHost = null;
                        });
                        return;
                      }

                      final String normalized;
                      try {
                        normalized = HerrchtApiClient.normalizeBaseUrl(raw);
                      } on InsecurePublicHttpException catch (mitmEx) {
                        setDialogState(() {
                          validationError = null;
                          blockedMitmHost = mitmEx.host;
                        });
                        return;
                      } on FormatException {
                        setDialogState(() {
                          validationError = l10n.invalidUrlFormatError;
                          blockedMitmHost = null;
                        });
                        return;
                      }

                      if (_myServers.any((s) => s.baseUrl == normalized)) {
                        setDialogState(() {
                          validationError = l10n.duplicateServerError;
                          blockedMitmHost = null;
                        });
                        return;
                      }

                      setDialogState(() {
                        isTesting = true;
                        validationError = null;
                        blockedMitmHost = null;
                      });

                      try {
                        final status = await _api.fetchServerStatus(normalized);
                        final newEntry = ServerEntry(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          baseUrl: normalized,
                          cachedName: status.serverName,
                        );
                        await _storage.upsertServer(newEntry);

                        if (!mounted) return;
                        setState(() {
                          _myServers.add(newEntry);
                          _myStatuses[newEntry.id] = status;
                          _myErrors[newEntry.id] = null;
                        });
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                      } catch (e) {
                        setDialogState(() {
                          isTesting = false;
                          validationError =
                              l10n.connectionFailedError(e.toString());
                        });
                      }
                    },
              icon: const Icon(Icons.check),
              label: Text(l10n.addButton),
            ),
          ],
        ),
      ),
    );
  }

  void _openDocScreen(String serverName, String docTitle, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServerDocScreen(
          serverName: serverName,
          docTitle: docTitle,
          rawMarkdown: content,
        ),
      ),
    );
  }

  void _showServerDetails(ServerEntry server, ServerStatus status) {
    final l10n = AppLocalizations.of(context);
    final hasAnyLink = status.links.homepageUrl != null ||
        status.links.termsOfServiceUrl != null ||
        status.links.codeOfConductUrl != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.45,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              status.serverName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${server.baseUrl}${status.pingMs != null ? " • ${status.pingMs} ms" : ""}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheetCtx);
                if (server.isAuthenticated) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(
                        server: server,
                        onServerUpdated: (updated) async {
                          await _storage.upsertServer(updated);
                          await _reloadSavedServersOnly();
                        },
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuthScreen(
                        server: server,
                        status: status,
                        onServerUpdated: (updated) async {
                          await _storage.upsertServer(updated);
                          await _reloadSavedServersOnly();
                        },
                      ),
                    ),
                  );
                }
              },
              icon: Icon(server.isAuthenticated ? Icons.person : Icons.login),
              label: Text(
                server.isAuthenticated
                    ? l10n.continueSessionButton
                    : l10n.loginOrRegisterButton,
              ),
            ),
            const Divider(height: 24),
            if (status.docs.welcome.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.waving_hand_outlined,
                title: l10n.docWelcomeTitle,
                subtitle: l10n.docWelcomeSubtitle,
                onTap: () => _openDocScreen(
                  status.serverName,
                  l10n.docWelcomeTitle,
                  status.docs.welcome,
                ),
              ),
            if (status.docs.motd.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.campaign_outlined,
                title: l10n.docMotdTitle,
                subtitle: l10n.docMotdSubtitle,
                onTap: () => _openDocScreen(
                  status.serverName,
                  l10n.docMotdTitle,
                  status.docs.motd,
                ),
              ),
            if (status.docs.rules.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.rule_folder_outlined,
                title: l10n.docRulesTitle,
                subtitle: l10n.docRulesSubtitle,
                onTap: () => _openDocScreen(
                  status.serverName,
                  l10n.docRulesTitle,
                  status.docs.rules,
                ),
              ),
            if (hasAnyLink) ...[
              const Divider(height: 24),
              Text(
                l10n.externalLinksSectionTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (status.links.homepageUrl != null)
                _ExternalLinkTile(
                  icon: Icons.public,
                  label: l10n.linkHomepageLabel,
                  url: status.links.homepageUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkHomepageLabel,
                    rawUrl: status.links.homepageUrl!,
                  ),
                ),
              if (status.links.termsOfServiceUrl != null)
                _ExternalLinkTile(
                  icon: Icons.description_outlined,
                  label: l10n.linkTermsLabel,
                  url: status.links.termsOfServiceUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkTermsLabel,
                    rawUrl: status.links.termsOfServiceUrl!,
                  ),
                ),
              if (status.links.codeOfConductUrl != null)
                _ExternalLinkTile(
                  icon: Icons.gavel_outlined,
                  label: l10n.linkConductLabel,
                  url: status.links.codeOfConductUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkConductLabel,
                    rawUrl: status.links.codeOfConductUrl!,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _removeMyServer(ServerEntry server) async {
    await _storage.removeServer(server.id);
    await _reloadSavedServersOnly();
    if (!mounted) return;
    setState(() {
      _myStatuses.remove(server.id);
      _myErrors.remove(server.id);
      _myChecking.remove(server.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredPublic = ServerDirectoryFilterHelper.apply(
      items: _discoveredServers,
      selectedRegion: _selectedRegion,
      selectedLanguage: _selectedLanguage,
      sortBy: _sortOption,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.serversScreenTitle),
        actions: [
          IconButton(
            tooltip: _autoRefreshEnabled
                ? l10n.pauseAutoRefreshTooltip
                : l10n.enableAutoRefreshTooltip,
            icon: Icon(
              _autoRefreshEnabled ? Icons.timer : Icons.timer_off_outlined,
            ),
            onPressed: () {
              setState(() => _autoRefreshEnabled = !_autoRefreshEnabled);
              if (_autoRefreshEnabled) {
                _refreshMyServers();
                _startPolling();
              } else {
                _stopPolling();
              }
            },
          ),
          IconButton(
            tooltip: l10n.refreshAllTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshMyServers();
              _loadPublicDirectory();
            },
          ),
          IconButton(
            tooltip: l10n.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      SettingsScreen(localeController: widget.localeController),
                ),
              );
            },
          ),
        ],
      ),
      body: _initialLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  _refreshMyServers(),
                  _loadPublicDirectory(),
                ]);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                children: [
                  _ThirdPartyDisclaimerBanner(
                    disclaimerText: l10n.thirdPartyDisclaimer,
                  ),
                  const SizedBox(height: 16),

                  // ==========================================
                  // SEÇÃO 1: MEUS SERVIDORES (SALVOS)
                  // ==========================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.myServersSection(_myServers.length),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: _showAddServerDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addUrlButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_myServers.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.bookmark_border),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.noSavedServersMessage,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._myServers.map((server) {
                      final status = _myStatuses[server.id];
                      final error = _myErrors[server.id];
                      final isChecking = _myChecking[server.id] ?? false;
                      final isOnline = status != null && status.online;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: isChecking
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : Icon(
                                  Icons.circle,
                                  color: isOnline
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                  size: 14,
                                ),
                          title: Text(
                            status?.serverName ??
                                server.cachedName ??
                                server.baseUrl,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(server.baseUrl),
                              const SizedBox(height: 2),
                              if (isOnline)
                                Text(
                                  '${status.pingMs != null ? l10n.onlineWithPing(status.pingMs!) : l10n.onlineStatus}'
                                  '${server.isAuthenticated ? l10n.activeSessionTag : ""}',
                                  style: const TextStyle(
                                      color: Colors.greenAccent, fontSize: 12),
                                )
                              else
                                Text(
                                  error ?? l10n.offlineStatus,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.redAccent, fontSize: 12),
                                ),
                            ],
                          ),
                          onTap: isOnline
                              ? () => _showServerDetails(server, status)
                              : () => _checkMyServerStatus(server),
                          trailing: IconButton(
                            tooltip: l10n.removeFromMyServersTooltip,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _removeMyServer(server),
                          ),
                        ),
                      );
                    }),

                  const Divider(height: 32),

                  // ==========================================
                  // SEÇÃO 2: SERVIDORES PÚBLICOS (METASERVER)
                  // ==========================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.publicServersSection,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      IconButton(
                        tooltip: l10n.reloadPublicDirectoryTooltip,
                        icon: const Icon(Icons.sync, size: 20),
                        onPressed: _loadPublicDirectory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DropdownButton<String?>(
                        value: _selectedRegion,
                        hint: Text(l10n.filterRegionAll),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.filterRegionAll),
                          ),
                          ..._regions.map(
                            (r) => DropdownMenuItem<String?>(
                              value: r,
                              child: Text(l10n.filterRegionLabel(r)),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedRegion = val),
                      ),
                      DropdownButton<String?>(
                        value: _selectedLanguage,
                        hint: Text(l10n.filterLanguageAll),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.filterLanguageAll),
                          ),
                          ..._availableLanguages.map(
                            (lang) => DropdownMenuItem<String?>(
                              value: lang,
                              child: Text(l10n.filterLanguageLabel(lang)),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedLanguage = val),
                      ),
                      SegmentedButton<ServerSortOption>(
                        segments: [
                          ButtonSegment(
                            value: ServerSortOption.ping,
                            icon: const Icon(Icons.speed, size: 16),
                            label: Text(l10n.sortPing),
                          ),
                          ButtonSegment(
                            value: ServerSortOption.alphabetical,
                            icon: const Icon(Icons.sort_by_alpha, size: 16),
                            label: Text(l10n.sortAlphabetical),
                          ),
                        ],
                        selected: {_sortOption},
                        onSelectionChanged: (sel) =>
                            setState(() => _sortOption = sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_loadingDirectory)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_directoryError != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              l10n.directoryLoadError(_directoryError!),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _loadPublicDirectory,
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.retryButton),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filteredPublic.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.noPublicServersFiltered),
                      ),
                    )
                  else
                    ...filteredPublic.map((item) {
                      final entry = item.entry;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          entry.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (entry.official)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              l10n.officialBadge,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                            ),
                                          ),
                                        Chip(
                                          label: Text(entry.region),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (item.isChecking)
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  else if (item.latencyMs != null)
                                    Text(
                                      '${item.latencyMs} ms',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: item.latencyMs! < 150
                                            ? Colors.greenAccent
                                            : Colors.amber,
                                      ),
                                    )
                                  else
                                    const Text(
                                      'Offline',
                                      style: TextStyle(color: Colors.redAccent),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.baseUrl,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (entry.description != null &&
                                  entry.description!.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(entry.description!),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ...entry.languages.map(
                                    (lang) => Chip(
                                      avatar:
                                          const Icon(Icons.language, size: 14),
                                      label: Text(lang,
                                          style: const TextStyle(fontSize: 11)),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                  ...entry.tags.map(
                                    (tag) => Chip(
                                      label: Text('#$tag',
                                          style: const TextStyle(fontSize: 11)),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: item.isSavedManually
                                        ? null
                                        : () =>
                                            _saveDiscoveredToMyServers(entry),
                                    icon: Icon(
                                      item.isSavedManually
                                          ? Icons.bookmark_added
                                          : Icons.bookmark_add_outlined,
                                      size: 18,
                                    ),
                                    label: Text(
                                      item.isSavedManually
                                          ? l10n.alreadySaved
                                          : l10n.saveToMyServers,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _connectToPublicServer(entry),
                                    icon: const Icon(Icons.login, size: 18),
                                    label: Text(l10n.connectButton),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddServerDialog,
        icon: const Icon(Icons.add),
        label: Text(l10n.addServerButton),
      ),
    );
  }
}

class _ThirdPartyDisclaimerBanner extends StatelessWidget {
  final String disclaimerText;
  const _ThirdPartyDisclaimerBanner({required this.disclaimerText});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .secondaryContainer
            .withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              disclaimerText,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExternalLinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;
  final VoidCallback onTap;

  const _ExternalLinkTile({
    required this.icon,
    required this.label,
    required this.url,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(
          url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: onTap,
      ),
    );
  }
}

class _DocNavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DocNavigationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}