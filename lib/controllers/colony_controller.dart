import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/planet_state.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';

/// Controller da tela da colônia.
///
/// Concentra o carregamento do planeta capital, o relógio de projeção dos
/// recursos, o ciclo de vida da sessão social e as ações de upgrade/rename.
class ColonyController extends ChangeNotifier {
  final ServerEntry _providedServer;
  final HerrchtApiClient? _providedApi;
  final SocialSessionController? _providedSocial;
  final Future<void> Function(ServerEntry updated) onServerUpdated;
  final VoidCallback? onSessionUnauthorized;

  late final HerrchtApiClient _api;
  late final SocialSessionController _socialController;
  late final bool _ownsSocialController;

  late ServerEntry _currentServer;
  UserProfile? _profile;
  PlanetState? _state;
  String? _error;
  bool _loading = true;
  bool _syncingCompletion = false;
  BuildingType? _upgradingBuilding;
  Timer? _tickTimer;
  DateTime _now = DateTime.now();
  bool _disposed = false;

  ColonyController({
    required ServerEntry server,
    HerrchtApiClient? apiClient,
    SocialSessionController? socialController,
    required this.onServerUpdated,
    this.onSessionUnauthorized,
  })  : _providedServer = server,
        _providedApi = apiClient,
        _providedSocial = socialController {
    _api = _providedApi ?? HerrchtApiClient();
    _ownsSocialController = _providedSocial == null;
    _socialController =
        _providedSocial ?? SocialSessionController(apiClient: _api);
    _currentServer = _providedServer;
  }

  HerrchtApiClient get api => _api;
  SocialSessionController get socialController => _socialController;
  ServerEntry get currentServer => _currentServer;
  UserProfile? get profile => _profile;
  PlanetState? get state => _state;
  String? get error => _error;
  bool get loading => _loading;
  BuildingType? get upgradingBuilding => _upgradingBuilding;
  DateTime get now => _now;

  void start() {
    _socialController.addListener(_onSocialUpdated);
    _initializeSession();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      final current = DateTime.now();
      _now = current;
      _notify();
      _checkPendingBuildCompletion(current);
    });
  }

  void _onSocialUpdated() {
    _notify();
  }

  Future<void> _initializeSession() async {
    await loadCapital();
    final token = _currentServer.authToken;
    if (_disposed || token == null || token.isEmpty) return;

    try {
      final me = await _api.fetchMe(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
      );
      if (!_disposed) {
        _profile = me;
        _notify();
      }
    } catch (_) {}

    if (_disposed) return;
    await _socialController.startSession(
      baseUrl: _currentServer.baseUrl,
      authToken: token,
    );
  }

  Future<void> _handleUnauthorized() async {
    _socialController.stopSession();
    final cleared = _currentServer.copyWith(clearAuthToken: true);
    _currentServer = cleared;
    await onServerUpdated(cleared);
    if (_disposed) return;
    _notify();
    onSessionUnauthorized?.call();
  }

  Future<void> loadCapital({bool silent = false}) async {
    final token = _currentServer.authToken;
    if (token == null || token.isEmpty) return;

    if (!silent && !_disposed) {
      _loading = true;
      _error = null;
      _notify();
    }

    try {
      final fetched = await _api.fetchCapitalPlanet(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
      );
      if (_disposed) return;
      _state = fetched;
      _now = DateTime.now();
      _loading = false;
      _error = null;
      _notify();
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await _handleUnauthorized();
        return;
      }
      if (_disposed) return;
      _error = e.displayMessage;
      _loading = false;
      _notify();
    } catch (e) {
      if (_disposed) return;
      _error = e.toString();
      _loading = false;
      _notify();
    }
  }

  void _checkPendingBuildCompletion(DateTime current) {
    final state = _state;
    if (state == null || _syncingCompletion) return;
    final activeBuild = state.activeBuildingEvent;
    if (activeBuild == null) return;

    if (state.remainingBuildTimeAt(current) == Duration.zero) {
      _syncingCompletion = true;
      loadCapital(silent: true).whenComplete(() {
        _syncingCompletion = false;
      });
    }
  }

  Future<PlanetState?> renameColony(String newName) async {
    final state = _state;
    final token = _currentServer.authToken;
    if (state == null || token == null || token.isEmpty) return null;

    final updated = await _api.renamePlanet(
      baseUrl: _currentServer.baseUrl,
      authToken: token,
      planetId: state.planet.id,
      name: newName,
    );
    if (!_disposed) {
      _state = updated;
      _now = DateTime.now();
      _notify();
    }
    return updated;
  }

  /// Executa o upgrade e retorna a mensagem de erro, quando houver.
  ///
  /// Retorna `null` em caso de sucesso, no-op ou sessão expirada (que dispara
  /// o fluxo de logout no callback configurado).
  Future<String?> upgradeBuilding(BuildingInfo building) async {
    final state = _state;
    final token = _currentServer.authToken;
    if (state == null || token == null || _upgradingBuilding != null) {
      return null;
    }

    _upgradingBuilding = building.type;
    _notify();
    try {
      final updated = await _api.upgradeBuilding(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
        planetId: state.planet.id,
        buildingType: building.type,
      );
      if (_disposed) return null;
      _state = updated;
      _now = DateTime.now();
      _upgradingBuilding = null;
      _notify();
      return null;
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await _handleUnauthorized();
        return null;
      }
      if (_disposed) return null;
      _upgradingBuilding = null;
      _notify();
      return e.displayMessage;
    } catch (e) {
      if (_disposed) return null;
      _upgradingBuilding = null;
      _notify();
      return e.toString();
    }
  }

  Future<void> updateServer(ServerEntry updated) async {
    _currentServer = updated;
    await onServerUpdated(updated);
    if (!updated.isAuthenticated) {
      _socialController.stopSession();
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _tickTimer?.cancel();
    _socialController.removeListener(_onSocialUpdated);
    if (_ownsSocialController) {
      _socialController.dispose();
    }
    super.dispose();
  }
}
