import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../models/chat_models.dart';
import '../models/messaging_models.dart';
import '../utils/moderation_messaging_validators.dart';

class ChatWebSocketService {
  /// Em testes de widget (FakeAsync), pode ser desativado para evitar sockets reais pendentes.
  static bool disableNetworkInTests = false;
  StompClient? _client;
  final Map<String, StompUnsubscribe> _channelSubscriptions = {};
  final Map<String, List<ChatMessageEvent>> _channelBuffers = {};
  final List<ChatChannel> _subscribedChannels = [];

  final _statusController = StreamController<ChatConnectionStatus>.broadcast();
  final _messageController = StreamController<ChatMessageEvent>.broadcast();
  final _errorController = StreamController<ChatErrorEvent>.broadcast();

  ChatConnectionStatus _status = ChatConnectionStatus.disconnected;
  static const int _maxMessagesPerChannel = 200;

  ChatConnectionStatus get status => _status;
  Stream<ChatConnectionStatus> get statusStream => _statusController.stream;
  Stream<ChatMessageEvent> get messageStream => _messageController.stream;
  Stream<ChatErrorEvent> get errorStream => _errorController.stream;

  /// Retorna o histórico efêmero em memória de um canal específico.
  List<ChatMessageEvent> getMessagesForChannel(String channelCode) {
    return List.unmodifiable(_channelBuffers[channelCode] ?? const []);
  }

  // Converte a baseUrl HTTP(S) da instância para o endpoint STOMP do servidor.
  /// Na Web, anexa `?token=` pois navegadores bloqueiam headers customizados no handshake WS.
  static String buildWebSocketUrl(String baseUrl, {String? authToken}) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final wsBase = switch (trimmed) {
      _ when trimmed.startsWith('https://') =>
        '${trimmed.replaceFirst('https://', 'wss://')}/ws/chat',
      _ when trimmed.startsWith('http://') =>
        '${trimmed.replaceFirst('http://', 'ws://')}/ws/chat',
      _ => 'ws://$trimmed/ws/chat',
    };

    if (kIsWeb && authToken != null && authToken.trim().isNotEmpty) {
      final uri = Uri.parse(wsBase);
      final updatedQuery = Map<String, String>.from(uri.queryParameters)
        ..['token'] = authToken.trim();
      return uri.replace(queryParameters: updatedQuery).toString();
    }

    return wsBase;
  }

  void _updateStatus(ChatConnectionStatus next) {
    if (_status != next) {
      _status = next;
      if (!_statusController.isClosed) {
        _statusController.add(next);
      }
    }
  }

  /// Inicia a conexão STOMP autenticada e assina os canais fornecidos.
  void connect({
    required String baseUrl,
    required String authToken,
    required List<ChatChannel> channels,
  }) {
    disconnect(clearBuffers: false);

    _subscribedChannels
      ..clear()
      ..addAll(channels);

    if (disableNetworkInTests) {
      _updateStatus(ChatConnectionStatus.disconnected);
      return;
    }

    final wsUrl = buildWebSocketUrl(baseUrl, authToken: authToken);
    _updateStatus(ChatConnectionStatus.connecting);

    final headers = <String, String>{'X-Auth-Token': authToken};

    _client = StompClient(
      config: StompConfig(
        url: wsUrl,
        // No browser, headers de handshake são ignorados pela WebSocket API nativa;
        // o token vai via query param na URL e reforçado no frame STOMP CONNECT.
        webSocketConnectHeaders: kIsWeb ? const {} : headers,
        stompConnectHeaders: headers,
        reconnectDelay: const Duration(seconds: 5),
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        onConnect: _onConnect,
        onDisconnect: (_) {
          if (_status != ChatConnectionStatus.disconnected) {
            _updateStatus(ChatConnectionStatus.reconnecting);
          }
        },
        onWebSocketError: (dynamic error) {
          _updateStatus(ChatConnectionStatus.error);
          if (!_errorController.isClosed) {
            _errorController.add(
              ChatErrorEvent(
                code: 'WS_CONNECTION_ERROR',
                message: error?.toString() ?? 'Falha na conexão WebSocket.',
              ),
            );
          }
        },
        onStompError: (StompFrame frame) {
          final body = frame.body ?? '';
          _handleErrorPayload(
            body.isNotEmpty ? body : (frame.headers['message'] ?? 'Erro STOMP'),
          );
        },
      ),
    );

    _client!.activate();
  }

  void _onConnect(StompFrame frame) {
    _updateStatus(ChatConnectionStatus.connected);
    _channelSubscriptions.clear();

    // Assina todos os canais acessíveis retornados por GET /api/chat/channels.
    // O servidor configura o broker somente para /topic, então erros chegam
    // por frames STOMP ERROR tratados no StompConfig.onStompError.
    for (final channel in _subscribedChannels) {
      subscribeChannel(channel.code);
    }
  }

  /// Assina um canal adicional em tempo real (`/topic/chat.{channelCode}`).
  void subscribeChannel(String channelCode) {
    final client = _client;
    if (client == null || !client.connected) return;
    if (_channelSubscriptions.containsKey(channelCode)) return;

    final unsubscribe = client.subscribe(
      destination: '/topic/chat.$channelCode',
      callback: (StompFrame frame) {
        final rawBody = frame.body;
        if (rawBody == null || rawBody.isEmpty) return;

        try {
          final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
          final event = ChatMessageEvent.fromJson(decoded);
          final buffer = _channelBuffers.putIfAbsent(event.channel, () => []);
          buffer.add(event);
          if (buffer.length > _maxMessagesPerChannel) {
            buffer.removeAt(0);
          }
          if (!_messageController.isClosed) {
            _messageController.add(event);
          }
        } catch (_) {}
      },
    );

    _channelSubscriptions[channelCode] = unsubscribe;
  }

  /// Envia uma mensagem para `/app/chat.{channelCode}`.
  void sendMessage({required String channelCode, required String content}) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    if (!ModerationMessagingValidators.isValidChatMessage(trimmed)) {
      if (!_errorController.isClosed) {
        _errorController.add(
          const ChatErrorEvent(
            code: 'VALIDATION_ERROR',
            message: 'A mensagem deve ter entre 1 e 500 caracteres.',
          ),
        );
      }
      return;
    }

    final client = _client;
    if (client == null || !client.connected) {
      if (!_errorController.isClosed) {
        _errorController.add(
          const ChatErrorEvent(
            code: 'NOT_CONNECTED',
            message: 'Chat desconectado. Tentando reconectar ao servidor...',
          ),
        );
      }
      return;
    }

    client.send(
      destination: '/app/chat.$channelCode',
      body: jsonEncode({'content': trimmed}),
    );
  }

  void _handleErrorPayload(String rawPayload) {
    if (_errorController.isClosed) return;
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is Map<String, dynamic>) {
        _errorController.add(ChatErrorEvent.fromJson(decoded));
        return;
      }
    } catch (_) {}

    _errorController.add(
      ChatErrorEvent(code: 'STOMP_ERROR', message: rawPayload),
    );
  }

  /// Encerra a conexão STOMP atual.
  void disconnect({bool clearBuffers = true}) {
    for (final unsub in _channelSubscriptions.values) {
      try {
        unsub();
      } catch (_) {}
    }
    _channelSubscriptions.clear();

    try {
      _client?.deactivate();
    } catch (_) {}
    _client = null;

    if (clearBuffers) {
      _channelBuffers.clear();
    }
    _updateStatus(ChatConnectionStatus.disconnected);
  }

  void dispose() {
    disconnect(clearBuffers: true);
    _statusController.close();
    _messageController.close();
    _errorController.close();
  }
}
