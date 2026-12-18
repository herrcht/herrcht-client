import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/economy_coefficients.dart';
import '../models/planet_state.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';
import '../utils/building_catalog_projection.dart';

/// Controller da tela da colônia.
///
/// Concentra o carregamento do planeta capital, o cache de coeficientes
/// econômicos (com fallback local), o relógio de projeção dos recursos, o ciclo
/// de vida da sessão social e as ações de upgrade/rename.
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
  EconomyCoefficients _coefficients = EconomyCoefficients.defaultCatalog;
  String? _coefficientsBaseUrl;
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
  EconomyCoefficients get coefficients => _coefficients;
  double get acceleration => _coefficients.acceleration;
  String? get error => _error;
  bool get loading => _loading;
  BuildingType? get upgradingBuilding => _upgradingBuilding;
  DateTime get now => _now;

  int get administrativeCenterLevel {
    final buildings = _state?.buildings;
    if (buildings == null) return 1;
    for (final b in buildings) {
      if (b.type == BuildingType.administrativeCenter) {
        return b.currentLevel;
      }
    }
    return 1;
  }

  GlobalEconomyRules get economyRules => _coefficients.rules;

  double estimatedResourceNetPerHour(PlanetResource resource) {
    final baseNet = resource.netPerHour;
    final accel = _coefficients.acceleration;

    // Se há produção positiva e o snapshot já traz effectiveProductionPerHour,
    // usamos netPerHour escalado pela aceleração do servidor.
    if (baseNet >= 0) {
      return baseNet * accel;
    }

    // Em déficit, considera o piso de população das regras globais para evitar
    // projeções negativas irreais na UI local.
    final pop = _state?.planet.population ?? 0;
    if (pop <= _coefficients.rules.minPopulation.toDouble()) {
      return baseNet * accel;
    }

    return baseNet * accel;
  }

  double projectResourceAmount(PlanetResource resource) {
    final currentState = _state;
    if (currentState == null) return resource.amount;

    final elapsedSeconds =
        _now.difference(currentState.receivedAtLocal).inMilliseconds / 1000.0;
    final safeElapsed = elapsedSeconds < 0 ? 0.0 : elapsedSeconds;
    final effectiveNetPerHour = estimatedResourceNetPerHour(resource);
    final delta = (effectiveNetPerHour / 3600.0) * safeElapsed;

    return (resource.amount + delta)
        .clamp(0.0, resource.storageCapacity)
        .toDouble();
  }

  List<BuildingLevelProjection> projectionsFor(
    BuildingType type, {
    int count = 5,
  }) {
    final currentState = _state;
    final currentLevel = currentState?.buildings
            .where((b) => b.type == type)
            .map((b) => b.currentLevel)
            .firstOrNull ??
        0;

    return BuildingCatalogProjection.projectNextLevels(
      type: type,
      currentLevel: currentLevel,
      adminCenterLevel: administrativeCenterLevel,
      corruptionRate: currentState?.planet.corruption ?? 0.0,
      acceleration: _coefficients.acceleration,
      coefficients: _coefficients,
      count: count,
    );
  }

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
    await _ensureCoefficientsLoaded(baseUrl: _currentServer.baseUrl);
    if (_disposed) return;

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

  Future<void> _ensureCoefficientsLoaded({
    required String baseUrl,
    bool force = false,
  }) async {
    if (!force && _coefficientsBaseUrl == baseUrl) return;

    try {
      final fetched = await _api.fetchEconomyCoefficients(baseUrl: baseUrl);
      if (_disposed) return;
      _coefficients = fetched;
    } catch (_) {
      if (_disposed) return;
      _coefficients = EconomyCoefficients.defaultCatalog;
    }
    _coefficientsBaseUrl = baseUrl;
  }

  PlanetState _attachAcceleration(PlanetState raw) {
    return raw.copyWith(acceleration: _coefficients.acceleration);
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

  Future<void> loadCapital({
    bool silent = false,
    bool refreshCoefficients = false,
  }) async {
    final token = _currentServer.authToken;
    if (token == null || token.isEmpty) return;

    if (!silent && !_disposed) {
      _loading = true;
      _error = null;
      _notify();
    }

    await _ensureCoefficientsLoaded(
      baseUrl: _currentServer.baseUrl,
      force: refreshCoefficients,
    );
    if (_disposed) return;

    try {
      final fetched = await _api.fetchCapitalPlanet(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
      );
      if (_disposed) return;
      _state = _attachAcceleration(fetched);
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
      _state = _attachAcceleration(updated);
      _now = DateTime.now();
      _notify();
    }
    return _state;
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
      _state = _attachAcceleration(updated);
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
    final baseUrlChanged = updated.baseUrl != _currentServer.baseUrl;
    _currentServer = updated;
    if (baseUrlChanged) {
      _coefficientsBaseUrl = null;
      _coefficients = EconomyCoefficients.defaultCatalog;
    }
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