part of '../herrcht_api_client.dart';

extension HerrchtApiIamApi on HerrchtApiClient {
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
