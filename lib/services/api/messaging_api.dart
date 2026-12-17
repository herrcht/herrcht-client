part of '../herrcht_api_client.dart';

extension HerrchtApiMessagingApi on HerrchtApiClient {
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
}
