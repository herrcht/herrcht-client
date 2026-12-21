class ChatMessageEvent {
  final String id;
  final String channel;
  final String senderUserId;
  final String senderNickname;
  final bool staff;
  final String content;
  final DateTime sentAt;

  const ChatMessageEvent({
    required this.id,
    required this.channel,
    required this.senderUserId,
    required this.senderNickname,
    this.staff = false,
    required this.content,
    required this.sentAt,
  });

  factory ChatMessageEvent.fromJson(Map<String, dynamic> json) {
    return ChatMessageEvent(
      id: json['id']?.toString() ?? '',
      channel: json['channel']?.toString() ?? 'global',
      senderUserId: json['senderUserId']?.toString() ?? '',
      senderNickname: json['senderNickname']?.toString() ?? '',
      staff: json['staff'] == true,
      content: json['content']?.toString() ?? '',
      sentAt:
          DateTime.tryParse(json['sentAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class ChatErrorEvent {
  final String code;
  final String message;
  final DateTime? expiresAt;

  const ChatErrorEvent({
    required this.code,
    required this.message,
    this.expiresAt,
  });

  factory ChatErrorEvent.fromJson(Map<String, dynamic> json) {
    return ChatErrorEvent(
      code: json['code']?.toString() ?? 'CHAT_ERROR',
      message:
          json['message']?.toString() ??
          json['detail']?.toString() ??
          'Não foi possível enviar a mensagem no chat.',
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
    );
  }
}

enum ChatConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}
