List<T> _parseTypedList<T>(
  dynamic rawList,
  T Function(Map<String, dynamic>) itemParser,
) {
  if (rawList is! List) return const [];
  final result = <T>[];
  for (final item in rawList) {
    if (item is Map<String, dynamic>) {
      result.add(itemParser(item));
    }
  }
  return result;
}

class PagedResponse<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  const PagedResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemParser,
  ) {
    final items = _parseTypedList(json['content'], itemParser);

    final pageInfo = json['pageable'] is Map<String, dynamic>
        ? json['pageable'] as Map<String, dynamic>
        : json['page'] is Map<String, dynamic>
        ? json['page'] as Map<String, dynamic>
        : json;

    final number =
        (json['number'] as num?)?.toInt() ??
        (pageInfo['number'] as num?)?.toInt() ??
        (pageInfo['pageNumber'] as num?)?.toInt() ??
        0;
    final size =
        (json['size'] as num?)?.toInt() ??
        (pageInfo['size'] as num?)?.toInt() ??
        items.length;
    final totalElements =
        (json['totalElements'] as num?)?.toInt() ?? items.length;
    final totalPages = (json['totalPages'] as num?)?.toInt() ?? 1;

    return PagedResponse(
      content: items,
      page: number,
      size: size,
      totalElements: totalElements,
      totalPages: totalPages,
      last: json['last'] as bool? ?? (number + 1 >= totalPages),
    );
  }
}

class ChatChannel {
  final String code;
  final String name;
  final bool staffOnly;

  const ChatChannel({
    required this.code,
    required this.name,
    this.staffOnly = false,
  });

  factory ChatChannel.fromJson(Map<String, dynamic> json) {
    final code = json['code']?.toString() ?? 'global';
    return ChatChannel(
      code: code,
      name: json['name']?.toString() ?? code,
      staffOnly: json['staffOnly'] == true,
    );
  }
}

class MessageParticipant {
  final String userId;
  final String nickname;
  final String role;
  final DateTime? lastReadAt;
  final bool archived;

  const MessageParticipant({
    required this.userId,
    required this.nickname,
    this.role = 'PLAYER',
    this.lastReadAt,
    this.archived = false,
  });

  factory MessageParticipant.fromJson(Map<String, dynamic> json) {
    return MessageParticipant(
      userId: json['userId']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      role: json['role']?.toString() ?? 'PLAYER',
      lastReadAt: json['lastReadAt'] != null
          ? DateTime.tryParse(json['lastReadAt'].toString())
          : null,
      archived: json['archived'] == true,
    );
  }
}

class MessageThreadSummary {
  final String id;
  final String channelType; // DIRECT, SYSTEM, MODERATION_APPEAL
  final String status; // OPEN, CLOSED
  final String subject;
  final String? referenceType;
  final String? referenceId;
  final int unreadCount;
  final bool unread;
  final bool archived;
  final String lastMessagePreview;
  final DateTime lastMessageAt;
  final DateTime createdAt;
  final List<MessageParticipant> participants;

  const MessageThreadSummary({
    required this.id,
    required this.channelType,
    required this.status,
    required this.subject,
    this.referenceType,
    this.referenceId,
    this.unreadCount = 0,
    this.unread = false,
    this.archived = false,
    this.lastMessagePreview = '',
    required this.lastMessageAt,
    required this.createdAt,
    this.participants = const [],
  });

  factory MessageThreadSummary.fromJson(Map<String, dynamic> json) {
    return MessageThreadSummary(
      id: json['id']?.toString() ?? '',
      channelType: json['channelType']?.toString() ?? 'DIRECT',
      status: json['status']?.toString() ?? 'OPEN',
      subject: json['subject']?.toString() ?? '',
      referenceType: json['referenceType']?.toString(),
      referenceId: json['referenceId']?.toString(),
      unreadCount:
          (json['unreadCount'] as num?)?.toInt() ??
          (json['unread'] == true ? 1 : 0),
      unread: json['unread'] == true,
      archived: json['archived'] == true,
      lastMessagePreview: json['lastMessagePreview']?.toString() ?? '',
      lastMessageAt:
          DateTime.tryParse(json['lastMessageAt']?.toString() ?? '') ??
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      participants: _parseTypedList(
        json['participants'],
        MessageParticipant.fromJson,
      ),
    );
  }
}

class ThreadMessage {
  final String id;
  final String threadId;
  final String? senderUserId;
  final String senderNickname;
  final String senderType;
  final String body;
  final DateTime createdAt;

  bool get systemGenerated => senderType == 'SYSTEM';

  const ThreadMessage({
    required this.id,
    required this.threadId,
    this.senderUserId,
    required this.senderNickname,
    this.senderType = 'PLAYER',
    required this.body,
    required this.createdAt,
  });

  factory ThreadMessage.fromJson(Map<String, dynamic> json) {
    return ThreadMessage(
      id: json['id']?.toString() ?? '',
      threadId: json['threadId']?.toString() ?? '',
      senderUserId: json['senderUserId']?.toString(),
      senderNickname: json['senderNickname']?.toString() ?? 'SYSTEM',
      senderType:
          json['senderType']?.toString() ??
          (json['systemGenerated'] == true ? 'SYSTEM' : 'PLAYER'),
      body: json['body']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class MessageThreadDetail {
  final MessageThreadSummary thread;
  final PagedResponse<ThreadMessage> messages;

  const MessageThreadDetail({required this.thread, required this.messages});

  factory MessageThreadDetail.fromJson(Map<String, dynamic> json) {
    final threadJson = json['thread'] is Map<String, dynamic>
        ? json['thread'] as Map<String, dynamic>
        : json;
    final rawMessages = json['messages'];
    final messagePage = rawMessages is Map<String, dynamic>
        ? PagedResponse<ThreadMessage>.fromJson(
            rawMessages,
            ThreadMessage.fromJson,
          )
        : PagedResponse<ThreadMessage>(
            content: _parseTypedList(rawMessages, ThreadMessage.fromJson),
            page: 0,
            size: rawMessages is List ? rawMessages.length : 0,
            totalElements: rawMessages is List ? rawMessages.length : 0,
            totalPages: 1,
            last: true,
          );

    return MessageThreadDetail(
      thread: MessageThreadSummary.fromJson(threadJson),
      messages: messagePage,
    );
  }
}

class SystemBroadcastResult {
  final String targetScope;
  final int deliveredCount;

  const SystemBroadcastResult({
    required this.targetScope,
    required this.deliveredCount,
  });

  factory SystemBroadcastResult.fromJson(Map<String, dynamic> json) {
    return SystemBroadcastResult(
      targetScope: json['targetScope']?.toString() ?? 'ALL_NON_STAFF',
      deliveredCount: (json['deliveredCount'] as num?)?.toInt() ?? 0,
    );
  }
}
