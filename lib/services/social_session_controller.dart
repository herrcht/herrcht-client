import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/chat_models.dart';
import '../models/messaging_models.dart';
import 'chat_websocket_service.dart';
import 'herrcht_api_client.dart';

class SocialSessionController extends ChangeNotifier {
  final HerrchtApiClient _apiClient;
  final ChatWebSocketService _chatService;

  String? _baseUrl;
  String? _authToken;

  List<ChatChannel> _channels = const [];
  String _activeChannelCode = 'global';
  ChatConnectionStatus _connectionStatus = ChatConnectionStatus.disconnected;
  ChatErrorEvent? _lastChatError;
  int _unreadMessagesCount = 0;

  Timer? _unreadPollingTimer;
  StreamSubscription<ChatConnectionStatus>? _statusSub;
  StreamSubscription<ChatMessageEvent>? _messageSub;
  StreamSubscription<ChatErrorEvent>? _errorSub;

  SocialSessionController({
    HerrchtApiClient? apiClient,
    ChatWebSocketService? chatService,
  })  : _apiClient = apiClient ?? HerrchtApiClient(),
        _chatService = chatService ?? ChatWebSocketService() {
    _statusSub = _chatService.statusStream.listen((status) {
      _connectionStatus = status;
      notifyListeners();
    });

    _messageSub = _chatService.messageStream.listen((_) {
      notifyListeners();
    });

    _errorSub = _chatService.errorStream.listen((error) {
      _lastChatError = error;
      notifyListeners();
    });
  }

  List<ChatChannel> get channels => List.unmodifiable(_channels);
  String get activeChannelCode => _activeChannelCode;
  ChatConnectionStatus get connectionStatus => _connectionStatus;
  ChatErrorEvent? get lastChatError => _lastChatError;
  int get unreadMessagesCount => _unreadMessagesCount;

  List<ChatMessageEvent> get activeChannelMessages =>
      _chatService.getMessagesForChannel(_activeChannelCode);

  List<ChatMessageEvent> messagesForChannel(String channelCode) =>
      _chatService.getMessagesForChannel(channelCode);

  /// Inicializa canais, WebSocket STOMP e contador de mensagens não lidas.
  Future<void> startSession({
    required String baseUrl,
    required String authToken,
    Duration unreadPollInterval = const Duration(seconds: 30),
  }) async {
    stopSession();
    _baseUrl = baseUrl;
    _authToken = authToken;

    try {
      final fetchedChannels = await _apiClient.fetchChatChannels(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      _channels = fetchedChannels.isNotEmpty
          ? fetchedChannels
          : const [ChatChannel(code: 'global', name: 'Global')];
    } catch (_) {
      _channels = const [ChatChannel(code: 'global', name: 'Global')];
    }

    if (!_channels.any((c) => c.code == _activeChannelCode)) {
      _activeChannelCode = _channels.first.code;
    }

    _chatService.connect(
      baseUrl: baseUrl,
      authToken: authToken,
      channels: _channels,
    );

    await refreshUnreadCount();

    if (unreadPollInterval > Duration.zero) {
      _unreadPollingTimer = Timer.periodic(
        unreadPollInterval,
        (_) => refreshUnreadCount(),
      );
    }

    notifyListeners();
  }

  void selectChannel(String channelCode) {
    if (_activeChannelCode == channelCode) return;
    _activeChannelCode = channelCode;
    _lastChatError = null;
    notifyListeners();
  }

  void sendChatMessage(String content) {
    _lastChatError = null;
    _chatService.sendMessage(
      channelCode: _activeChannelCode,
      content: content,
    );
  }

  void clearChatError() {
    if (_lastChatError != null) {
      _lastChatError = null;
      notifyListeners();
    }
  }

  Future<void> refreshUnreadCount() async {
    final baseUrl = _baseUrl;
    final authToken = _authToken;
    if (baseUrl == null || authToken == null) return;

    try {
      final count = await _apiClient.fetchUnreadMessagesCount(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      if (_unreadMessagesCount != count) {
        _unreadMessagesCount = count;
        notifyListeners();
      }
    } catch (_) {}
  }

  void stopSession() {
    _unreadPollingTimer?.cancel();
    _unreadPollingTimer = null;
    _chatService.disconnect(clearBuffers: true);
    _channels = const [];
    _activeChannelCode = 'global';
    _lastChatError = null;
    _unreadMessagesCount = 0;
    _baseUrl = null;
    _authToken = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _unreadPollingTimer?.cancel();
    _statusSub?.cancel();
    _messageSub?.cancel();
    _errorSub?.cancel();
    _chatService.dispose();
    super.dispose();
  }
}