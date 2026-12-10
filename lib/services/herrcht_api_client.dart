import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_problem.dart';
import '../models/server_status.dart';
import '../models/user_profile.dart';
import '../utils/server_url_policy.dart';
import '../models/planet_state.dart';

class HerrchtApiClient {
  final http.Client _client;
  final Duration _timeout = const Duration(seconds: 8);

  HerrchtApiClient([http.Client? client]) : _client = client ?? http.Client();

  static String normalizeBaseUrl(String raw) {
    return ServerUrlPolicy.normalizeAndValidate(raw);
  }

  Map<String, String> _headers({String? authToken}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'X-Auth-Token': authToken,
    };
  }

  Future<int?> measurePing(String baseUrl) async {
    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final uri = Uri.parse('$baseUrl/api/ping?clientTimestamp=$nowMs');
      final stopwatch = Stopwatch()..start();

      final response = await _client
          .get(uri, headers: _headers())
          .timeout(_timeout);

      stopwatch.stop();
      if (response.statusCode == 200) {
        return stopwatch.elapsedMilliseconds;
      }
    } catch (_) {}
    return null;
  }

  Future<ServerStatus> fetchServerStatus(
    String baseUrl, {
    bool includePing = true,
    String? language,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/status');
    final cleanLang = language?.trim();
    final uri = (cleanLang != null && cleanLang.isNotEmpty)
        ? parsed.replace(
            queryParameters: {
              ...parsed.queryParameters,
              'language': cleanLang,
            },
          )
        : parsed;

    final response = await _client
        .get(uri, headers: _headers())
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final pingMs = includePing ? await measurePing(baseUrl) : null;

    return ServerStatus.fromJson(json, pingMs: pingMs);
  }

  /// Cria uma nova conta na instância via POST /api/auth/register.
  Future<void> register({
    required String baseUrl,
    required String nickname,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/register');
    final response = await _client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'nickname': nickname.trim(),
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Autentica na instância via POST /api/auth/login e retorna o X-Auth-Token.
  Future<String> login({
    required String baseUrl,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final response = await _client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final token = response.headers['x-auth-token'];
    if (token == null || token.trim().isEmpty) {
      throw const ApiProblem(
        status: 500,
        title: 'Missing Session Token',
        detail: 'The server authenticated the request but did not return the X-Auth-Token header.',
      );
    }
    return token.trim();
  }

  /// Busca os dados gerais da conta autenticada via GET /api/auth/me.
  Future<UserProfile> fetchMe({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/me');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return UserProfile.fromJson(json);
  }

  /// Revoga a sessão atual via POST /api/auth/logout.
  Future<void> logout({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/logout');
    await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
  }

  /// Obtém o estado materializado da capital (ou realiza auto-fundação no 1º acesso)
  /// via GET /api/planets/capital.
  Future<PlanetState> fetchCapitalPlanet({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/planets/capital');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PlanetState.fromJson(json);
  }

  /// Inicia a melhoria de uma construção via POST /api/planets/{planetId}/buildings/{buildingType}/upgrade.
  Future<PlanetState> upgradeBuilding({
    required String baseUrl,
    required String authToken,
    required String planetId,
    required BuildingType buildingType,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/planets/$planetId/buildings/${buildingType.apiValue}/upgrade',
    );
    final response = await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PlanetState.fromJson(json);
  }

  /// Consulta o endpoint dedicado GET {baseUrl}/api/version.
  /// Retorna a string da versão (ex.: "0.3.0" ou "dev") ou null se indisponível.
  Future<String?> fetchServerVersion(String baseUrl) async {
    try {
      final uri = Uri.parse('$baseUrl/api/version');
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final raw = decoded['version']?.toString().trim();
          if (raw != null && raw.isNotEmpty) {
            return raw;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  /// Renomeia uma colônia/planeta via PATCH /api/planets/{planetId}.
  Future<PlanetState> renamePlanet({
    required String baseUrl,
    required String authToken,
    required String planetId,
    required String name,
  }) async {
    final uri = Uri.parse('$baseUrl/api/planets/$planetId');
    final response = await _client
        .patch(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({'name': name.trim()}),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PlanetState.fromJson(json);
  }

  /// Atualiza o nickname do jogador autenticado via PATCH /api/auth/me/nickname.
  Future<UserProfile> updateNickname({
    required String baseUrl,
    required String authToken,
    required String nickname,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/me/nickname');
    final response = await _client
        .patch(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({'nickname': nickname.trim()}),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return UserProfile.fromJson(json);
  }
}