import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../controllers/locale_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/directory_server.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/metaserver_service.dart';
import '../services/server_storage.dart';
import '../utils/safe_markdown.dart';
import '../utils/server_compatibility.dart';
import '../utils/server_url_policy.dart';
import '../widgets/external_link_dialog.dart';
import 'auth_screen.dart';
import 'colony_screen.dart';
import 'server_doc_screen.dart';
import 'settings_screen.dart';

class ServersScreen extends StatefulWidget {
  final LocaleController? localeController;
  final HerrchtApiClient? apiClient;
  final MetaserverService? metaserverService;

  const ServersScreen({
    super.key,
    this.localeController,
    this.apiClient,
    this.metaserverService,
  });

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  String get _activeLanguageCode {
    final selected = widget.localeController?.selectedLocale;
    if (selected != null) {
      return selected.toLanguageTag();
    }
    return Localizations.localeOf(context).toLanguageTag();
  }

  final _storage = ServerStorage();
  late final HerrchtApiClient _api = widget.apiClient ?? HerrchtApiClient();
  late final MetaserverService _metaserver =
      widget.metaserverService ?? MetaserverService();

  List<ServerEntry> _myServers = [];
  final Map<String, ServerStatus> _statuses = {};
  final Map<String, ServerCompatibilityResult> _myCompatibilities = {};
  final Set<String> _checkingIds = {};
  bool _loadingMyServers = true;

  List<DiscoveredServerItem> _discoveredServers = [];
  final Map<String, ServerStatus> _publicStatuses = {};
  final Map<String, ServerCompatibilityResult> _publicCompatibilities = {};

  bool _loadingDirectory = false;
  String? _directoryError;
  String? _selectedRegion;
  String? _selectedLanguage;
  ServerSortOption _sortBy = ServerSortOption.ping;

  bool _autoRefreshEnabled = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _startPolling();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (_autoRefreshEnabled) {
          _refreshAllMyServersStatus();
        }
      },
    );
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  String _safeNormalizeUrl(String raw) {
    try {
      return ServerUrlPolicy.normalizeAndValidate(raw);
    } catch (_) {
      var trimmed = raw.trim();
      while (trimmed.endsWith('/')) {
        trimmed = trimmed.substring(0, trimmed.length - 1);
      }
      return trimmed;
    }
  }

  Future<void> _loadAll() async {
    await _loadMyServers();
    await _loadPublicDirectory();
  }

  Future<void> _loadMyServers() async {
    final loaded = await _storage.loadServers();
    if (!mounted) return;
    setState(() {
      _myServers = loaded;
      _loadingMyServers = false;
    });
    await _refreshAllMyServersStatus();
  }

  Future<void> _reloadSavedServersOnly() async {
    final loaded = await _storage.loadServers();
    if (!mounted) return;
    setState(() {
      _myServers = loaded;
    });
  }

  Future<void> _refreshAllMyServersStatus() async {
    for (final server in List<ServerEntry>.from(_myServers)) {
      await _checkMyServerStatus(server);
    }
  }

  Future<void> _checkMyServerStatus(ServerEntry server) async {
    if (!mounted) return;
    setState(() => _checkingIds.add(server.id));

    try {
      final normalized = _safeNormalizeUrl(server.baseUrl);
      final status = await _api.fetchServerStatus(
        normalized,
        language: _activeLanguageCode,
      );
      final rawVersion = status.pingMs != null
          ? await _api.fetchServerVersion(normalized)
          : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (!mounted) return;
      setState(() {
        _statuses[server.id] = status;
        _myCompatibilities[server.id] = compat;
      });

      if (server.cachedName != status.serverName) {
        final updated = server.copyWith(cachedName: status.serverName);
        await _storage.upsertServer(updated);
        if (mounted) {
          setState(() {
            final idx = _myServers.indexWhere((s) => s.id == server.id);
            if (idx >= 0) _myServers[idx] = updated;
          });
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statuses[server.id] = ServerStatus(
          serverName: server.cachedName ?? server.baseUrl,
          online: false,
          registrationEnabled: false,
          links: const ServerLinks(),
          docs: const ServerDocs(welcome: '', motd: '', rules: ''),
          checkedAt: DateTime.now(),
        );
        _myCompatibilities.remove(server.id);
      });
    } finally {
      if (mounted) {
        setState(() => _checkingIds.remove(server.id));
      }
    }
  }

  bool _isUrlSavedManually(String rawUrl) {
    final normalized = _safeNormalizeUrl(rawUrl);
    return _myServers.any((s) => _safeNormalizeUrl(s.baseUrl) == normalized);
  }

  Future<void> _loadPublicDirectory() async {
    if (!mounted) return;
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

      for (final entry in entries) {
        unawaited(_pingDiscoveredServer(entry));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingDirectory = false;
        _directoryError = e.toString();
      });
    }
  }

  Future<void> _pingDiscoveredServer(DirectoryServerEntry entry) async {
    final normalized = _safeNormalizeUrl(entry.baseUrl);
    try {
      final status = await _api.fetchServerStatus(
        normalized,
        language: _activeLanguageCode,
      );
      final rawVersion = status.pingMs != null
          ? await _api.fetchServerVersion(normalized)
          : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (!mounted) return;
      setState(() {
        _publicStatuses[entry.id] = status;
        _publicCompatibilities[entry.id] = compat;
        final idx = _discoveredServers.indexWhere((i) => i.entry.id == entry.id);
        if (idx >= 0) {
          _discoveredServers[idx] = _discoveredServers[idx].copyWith(
            isChecking: false,
            isOnline: status.online,
            latencyMs: status.pingMs,
            clearLatency: status.pingMs == null,
            registrationEnabled: status.registrationEnabled,
            isSavedManually: _isUrlSavedManually(entry.baseUrl),
          );
        }
      });
    } catch (_) {
      final latency = await _metaserver.measurePingMs(normalized);
      final rawVersion =
          latency != null ? await _api.fetchServerVersion(normalized) : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (!mounted) return;
      setState(() {
        if (latency != null) {
          _publicCompatibilities[entry.id] = compat;
        } else {
          _publicCompatibilities.remove(entry.id);
        }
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
  }

  Future<void> _saveDiscoveredToMyServers(DirectoryServerEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final normalized = _safeNormalizeUrl(entry.baseUrl);

    if (_isUrlSavedManually(normalized)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.duplicateServerError)),
      );
      return;
    }

    final newEntry = ServerEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baseUrl: normalized,
      cachedName: entry.name,
    );

    await _storage.upsertServer(newEntry);
    await _reloadSavedServersOnly();

    if (!mounted) return;
    setState(() {
      final idx = _discoveredServers.indexWhere((i) => i.entry.id == entry.id);
      if (idx >= 0) {
        _discoveredServers[idx] =
            _discoveredServers[idx].copyWith(isSavedManually: true);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.savedToMyServersSnack(entry.name))),
    );
    await _checkMyServerStatus(newEntry);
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
    final clearedServer = server.copyWith(clearAuthToken: true);
    await _storage.upsertServer(clearedServer);
    await _reloadSavedServersOnly();

    if (!mounted) return;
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
            await _storage.upsertServer(updated);
            await _reloadSavedServersOnly();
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
              await _storage.upsertServer(updated);
              await _reloadSavedServersOnly();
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
              await _storage.upsertServer(updated);
              await _reloadSavedServersOnly();
            },
          ),
        ),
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
      final status = _publicStatuses[entry.id] ??
      await _api.fetchServerStatus(
        normalized,
        language: _activeLanguageCode,
      );
      var compat = _publicCompatibilities[entry.id];
      if (compat == null && status.pingMs != null) {
        final rawVersion = await _api.fetchServerVersion(normalized);
        compat = ServerCompatibilityPolicy.evaluate(rawVersion);
        if (mounted) {
          setState(() => _publicCompatibilities[entry.id] = compat!);
        }
      }
      if (!mounted) return;
      await _enterServerFlow(targetEntry, status, compat);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.connectFailedSnack(entry.name, e.toString())),
        ),
      );
    }
  }

  Future<void> _promptAddServer() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final rawUrl = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addServerDialogTitle),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.amber,
                      size: 20,
                    ),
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
              TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: l10n.serverUrlLabel,
                  hintText: l10n.serverUrlHint,
                  border: const OutlineInputBorder(),
                ),
                autofocus: true,
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.invalidUrlError;
                  }
                  try {
                    ServerUrlPolicy.normalizeAndValidate(value);
                    return null;
                  } on FormatException catch (e) {
                    return e.message;
                  }
                },
                onFieldSubmitted: (_) {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.pop(ctx, controller.text);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, controller.text);
              }
            },
            child: Text(l10n.addButton),
          ),
        ],
      ),
    );

    if (rawUrl == null || rawUrl.trim().isEmpty) return;

    final normalized = ServerUrlPolicy.normalizeAndValidate(rawUrl);
    if (_myServers.any((s) => s.baseUrl == normalized)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.duplicateServerError)),
        );
      }
      return;
    }

    final entry = ServerEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baseUrl: normalized,
    );

    await _storage.upsertServer(entry);
    await _reloadSavedServersOnly();
    await _checkMyServerStatus(entry);
  }

  Future<void> _removeMyServer(ServerEntry server) async {
    await _storage.removeServer(server.id);
    if (!mounted) return;
    setState(() {
      _myServers.removeWhere((s) => s.id == server.id);
      _statuses.remove(server.id);
      _myCompatibilities.remove(server.id);
      for (var i = 0; i < _discoveredServers.length; i++) {
        final item = _discoveredServers[i];
        if (_safeNormalizeUrl(item.entry.baseUrl) ==
            _safeNormalizeUrl(server.baseUrl)) {
          _discoveredServers[i] = item.copyWith(isSavedManually: false);
        }
      }
    });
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
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final preparedMotd = SafeMarkdown.prepareForRendering(status.docs.motd);
    final hasAnyLink = status.links.homepageUrl != null ||
        status.links.termsOfServiceUrl != null ||
        status.links.codeOfConductUrl != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    status.serverName,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (compat != null) _buildVersionChip(l10n, compat),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${server.baseUrl}${status.pingMs != null ? " • ${status.pingMs} ms" : ""}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheetCtx);
                _enterServerFlow(server, status, compat);
              },
              icon: Icon(server.isAuthenticated ? Icons.public : Icons.login),
              label: Text(
                server.isAuthenticated
                    ? l10n.enterColonyButton
                    : l10n.loginOrRegisterButton,
              ),
            ),
            if (preparedMotd.trim().isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.campaign_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.docMotdTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: MarkdownBody(
                  data: preparedMotd,
                  selectable: true,
                  onTapLink: (text, href, title) {
                    if (href != null && href.isNotEmpty) {
                      confirmAndLaunchExternalUrl(
                        sheetCtx,
                        label: text.isNotEmpty
                            ? text
                            : l10n.documentLinkFallbackLabel,
                        rawUrl: href,
                      );
                    }
                  },
                ),
              ),
            ],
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
                style: theme.textTheme.titleMedium,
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

  Widget _buildVersionChip(
    AppLocalizations l10n,
    ServerCompatibilityResult compat,
  ) {
    switch (compat.status) {
      case ServerCompatibilityStatus.experimental:
        return _StatusChip(
          label: l10n.serverVersionExperimentalBadge,
          color: Colors.amber,
        );
      case ServerCompatibilityStatus.compatible:
        return _StatusChip(
          label: l10n.serverVersionBadge(compat.serverVersion!),
          color: Colors.blue,
        );
      case ServerCompatibilityStatus.outdatedServer:
      case ServerCompatibilityStatus.outdatedClient:
        return _StatusChip(
          label: '${l10n.serverIncompatibleBadge} (v${compat.serverVersion})',
          color: Colors.red,
        );
      case ServerCompatibilityStatus.unknown:
        return _StatusChip(
          label: l10n.serverIncompatibleBadge,
          color: Colors.red,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredPublic = ServerDirectoryFilterHelper.apply(
      items: _discoveredServers,
      selectedRegion: _selectedRegion,
      selectedLanguage: _selectedLanguage,
      sortBy: _sortBy,
    );

    final availableRegions = _discoveredServers
        .map((e) => e.entry.region)
        .toSet()
        .toList()
      ..sort();
    final availableLanguages = _discoveredServers
        .expand((e) => e.entry.languages)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.serversScreenTitle),
        actions: [
          IconButton(
            tooltip: _autoRefreshEnabled
                ? l10n.pauseAutoRefreshTooltip
                : l10n.enableAutoRefreshTooltip,
            icon: Icon(
              _autoRefreshEnabled ? Icons.sync : Icons.sync_disabled,
            ),
            onPressed: () {
              setState(() => _autoRefreshEnabled = !_autoRefreshEnabled);
            },
          ),
          IconButton(
            tooltip: l10n.refreshAllTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshAllMyServersStatus();
              _loadPublicDirectory();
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
                _refreshAllMyServersStatus();
                _loadPublicDirectory();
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
              onRefresh: _loadAll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                children: [
                  // Seção 1: Meus Servidores
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.myServersSection(_myServers.length),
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
                  if (_loadingMyServers)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_myServers.isEmpty)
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
                    ..._myServers.map(
                      (server) => _buildMyServerCard(l10n, server),
                    ),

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
                        onPressed: _loadPublicDirectory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DropdownButton<String?>(
                        value: _selectedRegion,
                        hint: Text(l10n.filterRegionAll),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.filterRegionAll),
                          ),
                          ...availableRegions.map(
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
                          ...availableLanguages.map(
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
                            label: Text(l10n.sortPing),
                          ),
                          ButtonSegment(
                            value: ServerSortOption.alphabetical,
                            label: Text(l10n.sortAlphabetical),
                          ),
                        ],
                        selected: {_sortBy},
                        onSelectionChanged: (sel) =>
                            setState(() => _sortBy = sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_loadingDirectory)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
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
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: _loadPublicDirectory,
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

  Widget _buildMyServerCard(AppLocalizations l10n, ServerEntry server) {
    final status = _statuses[server.id];
    final compat = _myCompatibilities[server.id];
    final isChecking = _checkingIds.contains(server.id);
    final isOnline = status?.online ?? false;

    final statusLabel = isOnline
        ? (status?.pingMs != null
            ? l10n.onlineWithPing(status!.pingMs!)
            : l10n.onlineStatus)
        : l10n.offlineStatus;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: isChecking
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Icon(
                isOnline ? Icons.dns : Icons.dns_outlined,
                color: isOnline ? Colors.greenAccent : Colors.redAccent,
              ),
        title: Text(
          status?.serverName ?? server.cachedName ?? server.baseUrl,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${server.baseUrl}\n$statusLabel${server.isAuthenticated ? l10n.activeSessionTag : ""}',
            ),
            if (isOnline && compat != null) ...[
              const SizedBox(height: 6),
              _buildVersionChip(l10n, compat),
            ],
          ],
        ),
        isThreeLine: true,
        onTap: isOnline && status != null
            ? () => _enterServerFlow(server, status, compat)
            : () => _checkMyServerStatus(server),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOnline && status != null)
              IconButton(
                tooltip: l10n.serverInfoTooltip,
                icon: const Icon(Icons.info_outline),
                onPressed: () => _showServerDetails(server, status, compat),
              ),
            IconButton(
              tooltip: l10n.removeFromMyServersTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _removeMyServer(server),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveredServerCard(
    AppLocalizations l10n,
    DiscoveredServerItem item,
  ) {
    final entry = item.entry;
    final publicStatus = _publicStatuses[entry.id];
    final compat = _publicCompatibilities[entry.id];
    final description = entry.description ?? '';
    final canConnect = !item.isChecking &&
        item.isOnline &&
        (compat == null || compat.isAllowed);
    final statusText = item.isChecking
        ? '...'
        : item.isOnline
            ? (item.latencyMs != null
                ? l10n.onlineWithPing(item.latencyMs!)
                : l10n.onlineStatus)
            : l10n.offlineStatus;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (item.isChecking)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    Icons.circle,
                    size: 14,
                    color: item.isOnline ? Colors.greenAccent : Colors.redAccent,
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (item.isOnline && compat != null) ...[
                  _buildVersionChip(l10n, compat),
                  const SizedBox(width: 6),
                ],
                if (entry.official) ...[
                  _StatusChip(
                    label: l10n.officialBadge,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 6),
                ],
                _StatusChip(
                  label: entry.region,
                  color: Colors.deepPurple,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${entry.baseUrl} • $statusText',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(fontSize: 13)),
            ],
            if (publicStatus != null &&
                (publicStatus.links.homepageUrl != null ||
                    publicStatus.links.termsOfServiceUrl != null ||
                    publicStatus.links.codeOfConductUrl != null)) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (publicStatus.links.homepageUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.public, size: 14),
                      label: Text(
                        l10n.linkHomepageLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkHomepageLabel,
                        rawUrl: publicStatus.links.homepageUrl!,
                      ),
                    ),
                  if (publicStatus.links.termsOfServiceUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.description_outlined, size: 14),
                      label: Text(
                        l10n.linkTermsLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkTermsLabel,
                        rawUrl: publicStatus.links.termsOfServiceUrl!,
                      ),
                    ),
                  if (publicStatus.links.codeOfConductUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.gavel_outlined, size: 14),
                      label: Text(
                        l10n.linkConductLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkConductLabel,
                        rawUrl: publicStatus.links.codeOfConductUrl!,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (publicStatus != null) ...[
                  IconButton(
                    tooltip: l10n.serverInfoTooltip,
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => _showServerDetails(
                      ServerEntry(
                        id: 'public_${entry.id}',
                        baseUrl: _safeNormalizeUrl(entry.baseUrl),
                        cachedName: entry.name,
                      ),
                      publicStatus,
                      compat,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                OutlinedButton.icon(
                  onPressed: item.isSavedManually
                      ? null
                      : () => _saveDiscoveredToMyServers(entry),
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
                  onPressed:
                      canConnect ? () => _connectToPublicServer(entry) : null,
                  icon: const Icon(Icons.login, size: 18),
                  label: Text(l10n.connectButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        url,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.primary,
          decoration: TextDecoration.underline,
        ),
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: onTap,
    );
  }
}