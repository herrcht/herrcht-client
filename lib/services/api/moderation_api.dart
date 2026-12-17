part of '../herrcht_api_client.dart';

extension HerrchtApiModerationApi on HerrchtApiClient {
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
}
