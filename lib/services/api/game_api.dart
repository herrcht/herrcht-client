part of '../herrcht_api_client.dart';

extension HerrchtApiGameApi on HerrchtApiClient {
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

  /// Obtém os coeficientes oficiais expostos por GET /api/economy/coefficients.
  Future<EconomyCoefficients> fetchEconomyCoefficients({
    required String baseUrl,
  }) async {
    final uri = Uri.parse('$baseUrl/api/economy/coefficients');
    final response = await _client
        .get(uri, headers: _headers())
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return EconomyCoefficients.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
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
}
