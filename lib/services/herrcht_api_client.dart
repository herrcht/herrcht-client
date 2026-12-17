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

  /// Cria uma nova conta na instância via POST /api/auth/register.
  Future<void> register({
    required String baseUrl,
    required String nickname,
    String? email,
    required String password,
    String? preferredLanguage,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/register');
    final cleanEmail = email?.trim();
    final response = await _client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'nickname': nickname.trim(),
            'email': (cleanEmail != null && cleanEmail.isNotEmpty)
                ? cleanEmail
                : null,
            'password': password,
            if (preferredLanguage != null && preferredLanguage.isNotEmpty)
              'preferredLanguage': preferredLanguage,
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
    required String nickname,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final response = await _client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'nickname': nickname.trim(),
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
        detail:
            'The server authenticated the request but did not return the X-Auth-Token header.',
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

  Future<UserProfile> updatePreferredLanguage({
    required String baseUrl,
    required String authToken,
    required String preferredLanguage,
  }) async {
    final response = await _client
        .patch(
          Uri.parse('$baseUrl/api/auth/me/language'),
          headers: _headers(authToken: authToken),
          body: jsonEncode({'preferredLanguage': preferredLanguage}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return UserProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<EmailActionResponse> updateEmail({
    required String baseUrl,
    required String authToken,
    required String email,
    String? currentPassword,
  }) async {
    final response = await _client
        .put(
          Uri.parse('$baseUrl/api/auth/me/email'),
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'email': email.trim(),
            if (currentPassword != null && currentPassword.isNotEmpty)
              'currentPassword': currentPassword,
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return EmailActionResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<EmailActionResponse> resendEmailVerification({
    required String baseUrl,
    required String authToken,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/me/email/resend'),
          headers: _headers(authToken: authToken),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return EmailActionResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<UserProfile> confirmEmailVerification({
    required String baseUrl,
    required String authToken,
    required String code,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/me/email/confirm'),
          headers: _headers(authToken: authToken),
          body: jsonEncode({'code': code.trim()}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return UserProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<UserProfile> unlinkEmail({
    required String baseUrl,
    required String authToken,
    String? currentPassword,
  }) async {
    final response = await _client
        .delete(
          Uri.parse('$baseUrl/api/auth/me/email'),
          headers: _headers(authToken: authToken),
          body: currentPassword == null || currentPassword.isEmpty
              ? null
              : jsonEncode({'currentPassword': currentPassword}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return UserProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> requestPasswordChangeCode({
    required String baseUrl,
    required String authToken,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/me/password/request-code'),
          headers: _headers(authToken: authToken),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  Future<void> changePassword({
    required String baseUrl,
    required String authToken,
    required String currentPassword,
    required String newPassword,
    String? verificationCode,
  }) async {
    final response = await _client
        .put(
          Uri.parse('$baseUrl/api/auth/me/password'),
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'currentPassword': currentPassword,
            'newPassword': newPassword,
            if (verificationCode != null && verificationCode.isNotEmpty)
              'verificationCode': verificationCode.trim(),
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  Future<void> requestPasswordReset({
    required String baseUrl,
    required String email,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/password/forgot'),
          headers: _headers(),
          body: jsonEncode({'email': email.trim()}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  Future<void> resetPassword({
    required String baseUrl,
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/password/reset'),
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'code': code.trim(),
            'newPassword': newPassword,
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Revoga a sessão atual via POST /api/auth/logout.
  Future<void> logout({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/logout');
    final response = await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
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

  /// Lista o histórico de nicknames do jogador autenticado via GET /api/auth/me/nickname-history.
  Future<List<NicknameHistoryEntry>> fetchOwnNicknameHistory({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/me/nickname-history');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) NicknameHistoryEntry.fromJson(item),
    ];
  }

  // ===========================================================================
  // MENSAGERIA & CAIXA DE ENTRADA (/api/messages)
  // ===========================================================================

  /// Lista as threads da caixa de entrada via GET /api/messages/inbox.
  Future<PagedResponse<MessageThreadSummary>> fetchInbox({
    required String baseUrl,
    required String authToken,
    String? channel,
    bool archived = false,
    int page = 0,
    int size = 20,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/messages/inbox');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        if (channel != null && channel.trim().isNotEmpty)
          'channelType': channel.trim(),
        'archived': archived.toString(),
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PagedResponse.fromJson(json, MessageThreadSummary.fromJson);
  }

  /// Obtém o total de mensagens não lidas via GET /api/messages/unread-count.
  Future<int> fetchUnreadMessagesCount({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/unread-count');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return (json['unreadCount'] as num?)?.toInt() ?? 0;
  }

  /// Abre os detalhes de uma thread via GET /api/messages/{threadId}.
  Future<MessageThreadDetail> fetchThreadDetail({
    required String baseUrl,
    required String authToken,
    required String threadId,
    int page = 0,
    int size = 30,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/messages/$threadId');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return MessageThreadDetail.fromJson(json);
  }

  /// Inicia uma conversa direta (DM) com outro jogador via POST /api/messages/direct.
  Future<MessageThreadDetail> startDirectThread({
    required String baseUrl,
    required String authToken,
    required String recipientNickname,
    required String subject,
    required String body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/direct');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'recipientNickname': recipientNickname.trim(),
            'subject': subject.trim(),
            'body': body.trim(),
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return MessageThreadDetail.fromJson(json);
  }

  /// Abre um recurso de apelação para uma sanção em POST /api/messages/appeals.
  Future<MessageThreadDetail> openModerationAppeal({
    required String baseUrl,
    required String authToken,
    required String sanctionId,
    required String subject,
    required String body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/appeals');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'sanctionId': sanctionId,
            'subject': subject.trim(),
            'body': body.trim(),
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 201) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return MessageThreadDetail.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteThread({
    required String baseUrl,
    required String authToken,
    required String threadId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/$threadId');
    final response = await _client
        .delete(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 204) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Envia uma resposta via POST /api/messages/threads/{threadId}/reply.
  Future<ThreadMessage> replyToThread({
    required String baseUrl,
    required String authToken,
    required String threadId,
    required String body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/$threadId/reply');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({'body': body.trim()}),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final detail = MessageThreadDetail.fromJson(json);
    if (detail.messages.content.isEmpty) {
      throw const ApiProblem(
        status: 502,
        title: 'Invalid server response',
        detail: 'The server did not return the newly created message.',
      );
    }
    return detail.messages.content.last;
  }

  /// Abre a thread; o GET do servidor também atualiza o estado de leitura.
  Future<void> markThreadAsRead({
    required String baseUrl,
    required String authToken,
    required String threadId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/$threadId');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Arquiva ou desarquiva uma thread via PATCH /api/messages/{threadId}/archive.
  Future<void> archiveThread({
    required String baseUrl,
    required String authToken,
    required String threadId,
    bool archived = true,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/messages/$threadId/archive');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        'archived': archived.toString(),
      },
    );

    final response = await _client
        .patch(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  /// Dispara um comunicado oficial do sistema para jogadores via POST /api/messages/system/broadcast.
  Future<SystemBroadcastResult> broadcastSystemMessage({
    required String baseUrl,
    required String authToken,
    String? targetRoleCode,
    required String subject,
    required String body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/messages/system/broadcast');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            if (targetRoleCode != null && targetRoleCode.trim().isNotEmpty)
              'targetRoleCode': targetRoleCode.trim(),
            'subject': subject.trim(),
            'body': body.trim(),
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return SystemBroadcastResult.fromJson(json);
  }

  // ===========================================================================
  // MODERAÇÃO & DENÚNCIAS (/api/moderation)
  // ===========================================================================

  /// Envia uma denúncia contra outro jogador via POST /api/moderation/reports.
  Future<ModerationReport> submitReport({
    required String baseUrl,
    required String authToken,
    required String targetNickname,
    required String category,
    String? sourceType,
    String? referenceId,
    required String description,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/reports');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'targetNickname': targetNickname.trim(),
            'category': _reportCategoryApiValue(category),
            if (sourceType != null && sourceType.trim().isNotEmpty)
              'sourceType': _reportSourceTypeApiValue(sourceType),
            if (referenceId != null && referenceId.trim().isNotEmpty)
              'referenceId': referenceId.trim(),
            'description': description.trim(),
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ModerationReport.fromJson(json);
  }

  String _reportCategoryApiValue(String value) => switch (value.trim()) {
    // Legacy UI labels mapped onto the enums accepted by the server DTO.
    'IMPERSONATION' => 'INAPPROPRIATE_NAME',
    'CHEATING' => 'CHEATING_EXPLOIT',
    _ => value.trim(),
  };

  String _reportSourceTypeApiValue(String value) => switch (value.trim()) {
    'CHAT' => 'CHAT_MESSAGE',
    _ => value.trim(),
  };

  /// Lista o histórico de sanções do próprio jogador via GET /api/moderation/sanctions/me.
  Future<PagedResponse<PlayerSanction>> fetchMySanctions({
    required String baseUrl,
    required String authToken,
    int page = 0,
    int size = 20,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/moderation/sanctions/me');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PagedResponse.fromJson(json, PlayerSanction.fromJson);
  }

  /// Lista denúncias para a equipe de moderação via GET /api/moderation/staff/reports.
  Future<PagedResponse<ModerationReport>> fetchStaffReports({
    required String baseUrl,
    required String authToken,
    String? status,
    String? targetUserId,
    int page = 0,
    int size = 20,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/moderation/staff/reports');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        if (targetUserId != null && targetUserId.trim().isNotEmpty)
          'targetUserId': targetUserId.trim(),
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PagedResponse.fromJson(json, ModerationReport.fromJson);
  }

  Future<List<ModerationReport>> fetchModerationReports({
    required String baseUrl,
    required String authToken,
    ReportStatus? status,
    String? targetUserId,
    int page = 0,
    int size = 20,
  }) async {
    final result = await fetchStaffReports(
      baseUrl: baseUrl,
      authToken: authToken,
      status: status?.apiValue,
      targetUserId: targetUserId,
      page: page,
      size: size,
    );
    return result.content;
  }

  /// Atualiza o parecer de uma denúncia (staff) via PATCH /api/moderation/staff/reports/{reportId}.
  Future<ModerationReport> reviewStaffReport({
    required String baseUrl,
    required String authToken,
    required String reportId,
    required String status,
    required String resolutionNote,
    String? resultingSanctionId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/staff/reports/$reportId');
    final response = await _client
        .patch(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'status': status.trim(),
            'resolutionNote': resolutionNote.trim(),
            if (resultingSanctionId != null &&
                resultingSanctionId.trim().isNotEmpty)
              'resultingSanctionId': resultingSanctionId.trim(),
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ModerationReport.fromJson(json);
  }

  Future<ModerationReport> reviewModerationReport({
    required String baseUrl,
    required String authToken,
    required String reportId,
    required ReportStatus status,
    String? resolutionNote,
    String? resultingSanctionId,
  }) => reviewStaffReport(
    baseUrl: baseUrl,
    authToken: authToken,
    reportId: reportId,
    status: status.apiValue,
    resolutionNote: resolutionNote ?? '',
    resultingSanctionId: resultingSanctionId,
  );

  /// Lista sanções para a equipe de moderação via GET /api/moderation/staff/sanctions.
  Future<PagedResponse<StaffSanction>> fetchStaffSanctions({
    required String baseUrl,
    required String authToken,
    String? status,
    String? targetUserId,
    int page = 0,
    int size = 20,
  }) async {
    final parsed = Uri.parse('$baseUrl/api/moderation/staff/sanctions');
    final uri = parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        if (targetUserId != null && targetUserId.trim().isNotEmpty)
          'targetUserId': targetUserId.trim(),
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PagedResponse.fromJson(json, StaffSanction.fromJson);
  }

  Future<List<ModerationSanction>> fetchModerationSanctions({
    required String baseUrl,
    required String authToken,
    SanctionStatus? status,
    String? targetUserId,
    int page = 0,
    int size = 20,
  }) async {
    final result = await fetchStaffSanctions(
      baseUrl: baseUrl,
      authToken: authToken,
      status: status?.apiValue,
      targetUserId: targetUserId,
      page: page,
      size: size,
    );
    return result.content;
  }

  /// Aplica uma sanção (staff) via POST /api/moderation/staff/sanctions.
  Future<StaffSanction> issueStaffSanction({
    required String baseUrl,
    required String authToken,
    required String targetNickname,
    required String type,
    int? durationMinutes,
    required String reason,
    String? internalNote,
    String? reportId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/staff/sanctions');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({
            'targetNickname': targetNickname.trim(),
            'type': type.trim(),
            'durationMinutes': ?durationMinutes,
            'reason': reason.trim(),
            if (internalNote != null && internalNote.trim().isNotEmpty)
              'internalNote': internalNote.trim(),
            if (reportId != null && reportId.trim().isNotEmpty)
              'reportId': reportId.trim(),
          }),
        )
        .timeout(_timeout);

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return StaffSanction.fromJson(json);
  }

  Future<ModerationSanction> issueModerationSanction({
    required String baseUrl,
    required String authToken,
    required String targetNickname,
    required SanctionType type,
    int? durationMinutes,
    required String reason,
    String? internalNote,
    String? reportId,
  }) => issueStaffSanction(
    baseUrl: baseUrl,
    authToken: authToken,
    targetNickname: targetNickname,
    type: type.apiValue,
    durationMinutes: durationMinutes,
    reason: reason,
    internalNote: internalNote,
    reportId: reportId,
  );

  /// Revoga uma sanção ativa (staff) via POST /api/moderation/staff/sanctions/{sanctionId}/revoke.
  Future<StaffSanction> revokeStaffSanction({
    required String baseUrl,
    required String authToken,
    required String sanctionId,
    required String reason,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/moderation/staff/sanctions/$sanctionId/revoke',
    );
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({'reason': reason.trim()}),
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return StaffSanction.fromJson(json);
  }

  Future<ModerationSanction> revokeModerationSanction({
    required String baseUrl,
    required String authToken,
    required String sanctionId,
    required String reason,
  }) => revokeStaffSanction(
    baseUrl: baseUrl,
    authToken: authToken,
    sanctionId: sanctionId,
    reason: reason,
  );

  Future<PagedResponse<MessageThreadSummary>> fetchModerationAppeals({
    required String baseUrl,
    required String authToken,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/appeals').replace(
      queryParameters: {
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        'page': '$page',
        'size': '$size',
      },
    );
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return PagedResponse.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
      MessageThreadSummary.fromJson,
    );
  }

  Future<ThreadMessage> replyToModerationAppeal({
    required String baseUrl,
    required String authToken,
    required String threadId,
    required String body,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/appeals/$threadId/reply');
    final response = await _client
        .post(
          uri,
          headers: _headers(authToken: authToken),
          body: jsonEncode({'body': body.trim()}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return ThreadMessage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> closeModerationAppeal({
    required String baseUrl,
    required String authToken,
    required String threadId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/moderation/appeals/$threadId/close');
    final response = await _client
        .post(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 204) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
  }

  Future<SystemBroadcastResult> sendSystemBroadcast({
    required String baseUrl,
    required String authToken,
    String? targetRoleCode,
    required String subject,
    required String body,
  }) => broadcastSystemMessage(
    baseUrl: baseUrl,
    authToken: authToken,
    targetRoleCode: targetRoleCode,
    subject: subject,
    body: body,
  );

  /// Lista os canais de chat em tempo real acessíveis ao jogador via GET /api/chat/channels.
  Future<List<ChatChannel>> fetchChatChannels({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/chat/channels');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) ChatChannel.fromJson(item),
    ];
  }

  // ===========================================================================
  // SESSÕES DO USUÁRIO (/api/auth/sessions)
  // ===========================================================================

  Future<List<SessionInfo>> fetchOwnSessions({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/sessions');
    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(SessionInfo.fromJson)
          .toList();
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<void> revokeOwnSession({
    required String baseUrl,
    required String authToken,
    required String sessionId,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/auth/sessions/${Uri.encodeComponent(sessionId)}',
    );
    final response = await _client
        .delete(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 204 || response.statusCode == 200) {
      return;
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<RevokedSessionsResult> revokeAllOtherOwnSessions({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/sessions');
    final response = await _client
        .delete(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return RevokedSessionsResult.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  // ===========================================================================
  // CARGOS IAM - STAFF (/api/iam/roles)
  // ===========================================================================

  Future<List<RoleInfo>> fetchIamRoles({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles');
    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(RoleInfo.fromJson)
          .toList();
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<RoleInfo> fetchIamRole({
    required String baseUrl,
    required String authToken,
    required String roleId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles/$roleId');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return RoleInfo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<String>> fetchAssignablePermissions({
    required String baseUrl,
    required String authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles/permissions');
    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => e.toString())
          .where((p) => !RoleInfo.consolidatedSystemPermissions.contains(p))
          .toList();
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<RoleInfo> createIamRole({
    required String baseUrl,
    required String authToken,
    required String code,
    required String name,
    String? description,
    int? priority,
    required Set<String> permissions,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles');
    final filteredPerms = permissions
        .where((p) => !RoleInfo.consolidatedSystemPermissions.contains(p))
        .toList();

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({
            'code': code.trim(),
            'name': name.trim(),
            if (description case final value? when value.trim().isNotEmpty)
              'description': value.trim(),
            'priority': ?priority,
            'permissions': filteredPerms,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return RoleInfo.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<RoleInfo> updateIamRole({
    required String baseUrl,
    required String authToken,
    required String roleId,
    required String name,
    String? description,
    int? priority,
    required Set<String> permissions,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles/$roleId');
    final filteredPerms = permissions
        .where((p) => !RoleInfo.consolidatedSystemPermissions.contains(p))
        .toList();

    final response = await _client
        .put(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({
            'name': name.trim(),
            'description':
                (description != null && description.trim().isNotEmpty)
                ? description.trim()
                : null,
            'priority': ?priority,
            'permissions': filteredPerms,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return RoleInfo.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<void> deleteIamRole({
    required String baseUrl,
    required String authToken,
    required String roleId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/roles/$roleId');
    final response = await _client
        .delete(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 204 || response.statusCode == 200) {
      return;
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  // ===========================================================================
  // USUÁRIOS & SESSÕES IAM - STAFF (/api/iam/users)
  // ===========================================================================

  Future<PaginatedUsersResult> fetchIamUsers({
    required String baseUrl,
    required String authToken,
    String? query,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, String>{
      'page': '$page',
      'size': '$size',
      if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
    };
    final uri = Uri.parse('$baseUrl/api/iam/users')
        .replace(queryParameters: queryParams);

    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PaginatedUsersResult.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<UserProfile> fetchIamUser({
    required String baseUrl,
    required String authToken,
    required String userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId');
    final response = await _client
        .get(uri, headers: _headers(authToken: authToken))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiProblem.fromResponseBody(response.statusCode, response.body);
    }
    return UserProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<UserProfile> assignUserRole({
    required String baseUrl,
    required String authToken,
    required String userId,
    String? roleId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/role');
    final response = await _client
        .put(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({'roleId': roleId}),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return UserProfile.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<UserProfile> adminChangeUserNickname({
    required String baseUrl,
    required String authToken,
    required String userId,
    required String nickname,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/nickname');
    final response = await _client
        .patch(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({'nickname': nickname.trim()}),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return UserProfile.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<void> adminResetUserPassword({
    required String baseUrl,
    required String authToken,
    required String userId,
    required String newPassword,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/reset-password');
    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({'newPassword': newPassword}),
        )
        .timeout(_timeout);

    if (response.statusCode == 204 || response.statusCode == 200) {
      return;
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<void> deleteIamUser({
    required String baseUrl,
    required String authToken,
    required String userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId');
    final response = await _client
        .delete(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 204 || response.statusCode == 200) {
      return;
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<List<SessionInfo>> fetchUserSessions({
    required String baseUrl,
    required String authToken,
    required String userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/sessions');
    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(SessionInfo.fromJson)
          .toList();
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<RevokedSessionsResult> revokeAllUserSessions({
    required String baseUrl,
    required String authToken,
    required String userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/sessions');
    final response = await _client
        .delete(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return RevokedSessionsResult.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<List<NicknameHistoryEntry>> fetchUserNicknameHistory({
    required String baseUrl,
    required String authToken,
    required String userId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users/$userId/nickname-history');
    final response = await _client
        .get(
          uri,
          headers: {'Accept': 'application/json', 'X-Auth-Token': authToken},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(NicknameHistoryEntry.fromJson)
          .toList();
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }

  Future<UserProfile> createIamUser({
    required String baseUrl,
    required String authToken,
    required String nickname,
    String? email,
    required String password,
    String? roleId,
  }) async {
    final uri = Uri.parse('$baseUrl/api/iam/users');
    final cleanEmail = email?.trim().toLowerCase();
    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Token': authToken,
          },
          body: jsonEncode({
            'nickname': nickname.trim(),
            'email': (cleanEmail != null && cleanEmail.isNotEmpty)
                ? cleanEmail
                : null,
            'password': password,
            if (roleId != null && roleId.isNotEmpty) 'roleId': roleId,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return UserProfile.fromJson(json);
    }
    throw ApiProblem.fromResponseBody(response.statusCode, response.body);
  }
}
