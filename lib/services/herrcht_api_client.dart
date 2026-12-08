import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_problem.dart';
import '../models/server_status.dart';
import '../models/user_profile.dart';
import '../utils/server_url_policy.dart';
import '../models/planet_state.dart';

class HerrchtApiClient {
  final http.Client _client;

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
      final uri = Uri.parse('$baseUrl/api/v1/ping?clientTimestamp=$nowMs');
      final stopwatch = Stopwatch()..start();

      final response = await _client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 5));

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
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/status');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final pingMs = includePing ? await measurePing(baseUrl) : null;

    return ServerStatus.fromJson(json, pingMs: pingMs);
  }

  /// Cria uma nova conta na instância via POST /api/v1/auth/register.
  Future<void> register({
    required String baseUrl,
    required String nickname,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/auth/register');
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
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Autentica na instância via POST /api/v1/auth/login e retorna o X-Auth-Token.
  Future<String> login({
    required String baseUrl,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/auth/login');
    final response = await _client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 8));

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

  /// Busca os dados gerais da conta autenticada via GET /api/v1/auth/me.
  Future<UserProfile> fetchMe({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/auth/me');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return UserProfile.fromJson(json);
  }

  /// Revoga a sessão atual via POST /api/v1/auth/logout.
  Future<void> logout({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/auth/logout');
    await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(const Duration(seconds: 8));
  }

  /// Obtém o estado materializado da capital (ou realiza auto-fundação no 1º acesso)
  /// via GET /api/v1/planets/capital.
  Future<PlanetState> fetchCapitalPlanet({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/planets/capital');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PlanetState.fromJson(json);
  }

  /// Inicia a melhoria de uma construção via POST /api/v1/planets/{planetId}/buildings/{buildingType}/upgrade.
  Future<PlanetState> upgradeBuilding({
    required String baseUrl,
    required String authToken,
    required String planetId,
    required BuildingType buildingType,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/planets/$planetId/buildings/${buildingType.apiValue}/upgrade',
    );
    final response = await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PlanetState.fromJson(json);
  }
}