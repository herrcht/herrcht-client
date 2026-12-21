part of '../herrcht_api_client.dart';

extension HerrchtApiAuthApi on HerrchtApiClient {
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
          body: jsonEncode({'nickname': nickname.trim(), 'password': password}),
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
    return UserProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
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
    return UserProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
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
    return UserProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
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
}
