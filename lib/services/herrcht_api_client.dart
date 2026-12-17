import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/api_problem.dart';
import '../models/account_security_models.dart';
import '../models/game_models.dart';
import '../models/iam_models.dart';
import '../models/messaging_models.dart';
import '../models/moderation_models.dart';
import '../models/server_status.dart';
import '../utils/server_url_policy.dart';

part 'api/auth_api.dart';
part 'api/game_api.dart';
part 'api/messaging_api.dart';
part 'api/moderation_api.dart';
part 'api/iam_api.dart';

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
            queryParameters: {...parsed.queryParameters, 'language': cleanLang},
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
}
