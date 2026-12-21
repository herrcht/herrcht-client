import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/directory_server.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/metaserver_service.dart';
import '../services/server_storage.dart';
import '../utils/server_compatibility.dart';
import '../utils/server_url_policy.dart';

enum SaveDiscoveredResult { duplicate, saved }

enum AddServerResult { duplicate, added }

enum PublicConnectStatus { ready, offline, failed, cancelled }

class PublicConnectOutcome {
  final PublicConnectStatus status;
  final ServerEntry? server;
  final ServerStatus? serverStatus;
  final ServerCompatibilityResult? compatibility;
  final Object? error;

  const PublicConnectOutcome._({
    required this.status,
    this.server,
    this.serverStatus,
    this.compatibility,
    this.error,
  });

  const PublicConnectOutcome.ready({
    required ServerEntry server,
    required ServerStatus serverStatus,
    required ServerCompatibilityResult? compatibility,
  }) : this._(
          status: PublicConnectStatus.ready,
          server: server,
          serverStatus: serverStatus,
          compatibility: compatibility,
        );

  const PublicConnectOutcome.offline(ServerStatus serverStatus)
      : this._(
          status: PublicConnectStatus.offline,
          serverStatus: serverStatus,
        );

  const PublicConnectOutcome.failed(Object error)
      : this._(status: PublicConnectStatus.failed, error: error);

  const PublicConnectOutcome.cancelled()
      : this._(status: PublicConnectStatus.cancelled);
}

/// Controller da tela de servidores.
///
/// Concentra o estado dos servidores salvos, o diretório público, polling de
/// status, compatibilidade de versões e persistência no [ServerStorage].
class ServersController extends ChangeNotifier {
  final HerrchtApiClient _api;
  final MetaserverService _metaserver;
  final ServerStorage _storage;
  final Locale Function() _localeProvider;
  final String Function() _languageCodeProvider;

  ServersController({
    required HerrchtApiClient apiClient,
    required MetaserverService metaserverService,
    required ServerStorage serverStorage,
    required Locale Function() localeResolver,
    required String Function() languageCodeResolver,
  })  : _api = apiClient,
        _metaserver = metaserverService,
        _storage = serverStorage,
        _localeProvider = localeResolver,
        _languageCodeProvider = languageCodeResolver;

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
  bool _disposed = false;

  List<ServerEntry> get myServers => List.unmodifiable(_myServers);
  bool get loadingMyServers => _loadingMyServers;

  List<DiscoveredServerItem> get discoveredServers =>
      List.unmodifiable(_discoveredServers);
  bool get loadingDirectory => _loadingDirectory;
  String? get directoryError => _directoryError;
  String? get selectedRegion => _selectedRegion;
  String? get selectedLanguage => _selectedLanguage;
  ServerSortOption get sortBy => _sortBy;
  bool get autoRefreshEnabled => _autoRefreshEnabled;

  ServerStatus? statusFor(String serverId) => _statuses[serverId];
  ServerCompatibilityResult? compatibilityFor(String serverId) =>
      _myCompatibilities[serverId];
  bool isChecking(String serverId) => _checkingIds.contains(serverId);

  ServerStatus? publicStatusFor(String entryId) => _publicStatuses[entryId];
  ServerCompatibilityResult? publicCompatibilityFor(String entryId) =>
      _publicCompatibilities[entryId];

  List<String> get availableRegions {
    final regions = _discoveredServers
        .map((e) => e.entry.region)
        .toSet()
        .toList()
      ..sort();
    return regions;
  }

  List<String> get availableLanguages {
    final languages = _discoveredServers
        .expand((e) => e.entry.languages)
        .toSet()
        .toList()
      ..sort();
    return languages;
  }

  List<DiscoveredServerItem> filteredDiscoveredServers(Locale locale) {
    return ServerDirectoryFilterHelper.apply(
      items: _discoveredServers,
      selectedRegion: _selectedRegion,
      selectedLanguage: _selectedLanguage,
      sortBy: _sortBy,
      locale: locale,
    );
  }

  void start() {
    unawaited(loadAll());
    _startPolling();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (_autoRefreshEnabled) {
          unawaited(refreshAllMyServersStatus());
        }
      },
    );
  }

  static String safeNormalizeUrl(String raw) {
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

  Future<void> loadAll() async {
    await loadMyServers();
    await loadPublicDirectory();
  }

  Future<void> loadMyServers() async {
    final loaded = await _storage.loadServers();
    if (_disposed) return;
    _myServers = loaded;
    _loadingMyServers = false;
    _notify();
    await refreshAllMyServersStatus();
  }

  Future<void> _reloadSavedServersOnly() async {
    final loaded = await _storage.loadServers();
    if (_disposed) return;
    _myServers = loaded;
    _notify();
  }

  Future<void> upsertAndReload(ServerEntry updated) async {
    await _storage.upsertServer(updated);
    await _reloadSavedServersOnly();
  }

  Future<ServerEntry?> clearAuthAndReload(ServerEntry server) async {
    final clearedServer = server.copyWith(clearAuthToken: true);
    await _storage.upsertServer(clearedServer);
    await _reloadSavedServersOnly();
    if (_disposed) return null;
    return clearedServer;
  }

  Future<void> refreshAllMyServersStatus() async {
    for (final server in List<ServerEntry>.from(_myServers)) {
      if (_disposed) return;
      await checkMyServerStatus(server);
    }
  }

  Future<void> checkMyServerStatus(ServerEntry server) async {
    if (_disposed) return;
    _checkingIds.add(server.id);
    _notify();

    try {
      final normalized = safeNormalizeUrl(server.baseUrl);
      final status = await _api.fetchServerStatus(
        normalized,
        language: _languageCodeProvider(),
      );
      final rawVersion = status.pingMs != null
          ? await _api.fetchServerVersion(normalized)
          : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (_disposed) return;
      _statuses[server.id] = status;
      _myCompatibilities[server.id] = compat;
      _notify();

      if (server.cachedName != status.serverName) {
        final updated = server.copyWith(cachedName: status.serverName);
        await _storage.upsertServer(updated);
        if (_disposed) return;
        final idx = _myServers.indexWhere((s) => s.id == server.id);
        if (idx >= 0) {
          _myServers[idx] = updated;
          _notify();
        }
      }
    } catch (_) {
      if (_disposed) return;
      _statuses[server.id] = ServerStatus(
        serverName: server.cachedName ?? server.baseUrl,
        online: false,
        registrationEnabled: false,
        links: const ServerLinks(),
        docs: const ServerDocs(welcome: '', motd: '', rules: ''),
        checkedAt: DateTime.now(),
      );
      _myCompatibilities.remove(server.id);
      _notify();
    } finally {
      if (!_disposed) {
        _checkingIds.remove(server.id);
        _notify();
      }
    }
  }

  bool _isUrlSavedManually(String rawUrl) {
    final normalized = safeNormalizeUrl(rawUrl);
    return _myServers.any((s) => safeNormalizeUrl(s.baseUrl) == normalized);
  }

  Future<void> loadPublicDirectory() async {
    if (_disposed) return;
    _loadingDirectory = true;
    _directoryError = null;
    _notify();

    try {
      final entries = await _metaserver.fetchPublicDirectory(
        locale: _localeProvider(),
      );
      if (_disposed) return;

      final items = entries
          .map(
            (e) => DiscoveredServerItem(
              entry: e,
              isChecking: true,
              isSavedManually: _isUrlSavedManually(e.baseUrl),
            ),
          )
          .toList();

      _discoveredServers = items;
      _loadingDirectory = false;
      _notify();

      for (final entry in entries) {
        unawaited(_pingDiscoveredServer(entry));
      }
    } catch (e) {
      if (_disposed) return;
      _loadingDirectory = false;
      _directoryError = e.toString();
      _notify();
    }
  }

  Future<void> _pingDiscoveredServer(DirectoryServerEntry entry) async {
    final normalized = safeNormalizeUrl(entry.baseUrl);
    try {
      final status = await _api.fetchServerStatus(
        normalized,
        language: _languageCodeProvider(),
      );
      final rawVersion = status.pingMs != null
          ? await _api.fetchServerVersion(normalized)
          : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (_disposed) return;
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
      _notify();
    } catch (_) {
      final latency = await _metaserver.measurePingMs(normalized);
      final rawVersion =
          latency != null ? await _api.fetchServerVersion(normalized) : null;
      final compat = ServerCompatibilityPolicy.evaluate(rawVersion);

      if (_disposed) return;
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
      _notify();
    }
  }

  Future<SaveDiscoveredResult> saveDiscoveredToMyServers(
    DirectoryServerEntry entry,
  ) async {
    final normalized = safeNormalizeUrl(entry.baseUrl);

    if (_isUrlSavedManually(normalized)) {
      return SaveDiscoveredResult.duplicate;
    }

    final newEntry = ServerEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baseUrl: normalized,
      cachedName: entry.name,
    );

    await _storage.upsertServer(newEntry);
    await _reloadSavedServersOnly();
    if (_disposed) return SaveDiscoveredResult.saved;

    final idx = _discoveredServers.indexWhere((i) => i.entry.id == entry.id);
    if (idx >= 0) {
      _discoveredServers[idx] =
          _discoveredServers[idx].copyWith(isSavedManually: true);
      _notify();
    }

    await checkMyServerStatus(newEntry);
    return SaveDiscoveredResult.saved;
  }

  Future<AddServerResult> addServerUrl(String rawUrl) async {
    final normalized = ServerUrlPolicy.normalizeAndValidate(rawUrl);
    if (_myServers.any((s) => s.baseUrl == normalized)) {
      return AddServerResult.duplicate;
    }

    final entry = ServerEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      baseUrl: normalized,
    );

    await _storage.upsertServer(entry);
    await _reloadSavedServersOnly();
    await checkMyServerStatus(entry);
    return AddServerResult.added;
  }

  Future<void> removeMyServer(ServerEntry server) async {
    await _storage.removeServer(server.id);
    if (_disposed) return;
    _myServers.removeWhere((s) => s.id == server.id);
    _statuses.remove(server.id);
    _myCompatibilities.remove(server.id);
    for (var i = 0; i < _discoveredServers.length; i++) {
      final item = _discoveredServers[i];
      if (safeNormalizeUrl(item.entry.baseUrl) ==
          safeNormalizeUrl(server.baseUrl)) {
        _discoveredServers[i] = item.copyWith(isSavedManually: false);
      }
    }
    _notify();
  }

  Future<PublicConnectOutcome> preparePublicConnection(
    DirectoryServerEntry entry,
  ) async {
    final normalized = safeNormalizeUrl(entry.baseUrl);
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
            language: _languageCodeProvider(),
          );
      if (_disposed) return const PublicConnectOutcome.cancelled();

      if (!status.online) {
        return PublicConnectOutcome.offline(status);
      }

      var compat = _publicCompatibilities[entry.id];
      if (compat == null && status.pingMs != null) {
        final rawVersion = await _api.fetchServerVersion(normalized);
        compat = ServerCompatibilityPolicy.evaluate(rawVersion);
        if (_disposed) return const PublicConnectOutcome.cancelled();
        _publicCompatibilities[entry.id] = compat;
        _notify();
      }
      if (_disposed) return const PublicConnectOutcome.cancelled();
      return PublicConnectOutcome.ready(
        server: targetEntry,
        serverStatus: status,
        compatibility: compat,
      );
    } catch (e) {
      if (_disposed) return const PublicConnectOutcome.cancelled();
      return PublicConnectOutcome.failed(e);
    }
  }

  void toggleAutoRefresh() {
    _autoRefreshEnabled = !_autoRefreshEnabled;
    _notify();
  }

  void setSelectedRegion(String? value) {
    _selectedRegion = value;
    _notify();
  }

  void setSelectedLanguage(String? value) {
    _selectedLanguage = value;
    _notify();
  }

  void setSortBy(ServerSortOption value) {
    _sortBy = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _pollingTimer?.cancel();
    super.dispose();
  }
}
