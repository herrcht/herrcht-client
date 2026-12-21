import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';

/// Controller do detalhe de uma conversa (thread).
class ThreadDetailController extends ChangeNotifier {
  final HerrchtApiClient _api;
  final String baseUrl;
  final String authToken;
  final String threadId;
  final VoidCallback? onThreadUpdated;

  ThreadDetailController({
    required HerrchtApiClient apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.threadId,
    this.onThreadUpdated,
  }) : _api = apiClient;

  MessageThreadDetail? _detail;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _actionError;
  bool _disposed = false;

  MessageThreadDetail? get detail => _detail;
  bool get loading => _loading;
  bool get sending => _sending;
  String? get error => _error;
  String? get actionError => _actionError;

  Future<void> initialize(MessageThreadDetail? initialDetail) async {
    if (initialDetail != null) {
      _detail = initialDetail;
      _loading = false;
      _notify();
      await markAsReadSilently();
    } else {
      await loadDetail();
    }
  }

  Future<void> markAsReadSilently() async {
    try {
      await _api.markThreadAsRead(
        baseUrl: baseUrl,
        authToken: authToken,
        threadId: threadId,
      );
      onThreadUpdated?.call();
    } catch (_) {}
  }

  Future<void> loadDetail() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final detail = await _api.fetchThreadDetail(
        baseUrl: baseUrl,
        authToken: authToken,
        threadId: threadId,
      );
      if (_disposed) return;
      _detail = detail;
      _loading = false;
      _notify();
      await markAsReadSilently();
    } on ApiProblem catch (problem) {
      if (_disposed) return;
      _loading = false;
      _error = problem.displayMessage;
      _notify();
    } catch (e) {
      if (_disposed) return;
      _loading = false;
      _error = e.toString();
      _notify();
    }
  }

  /// Envia uma resposta. Retorna `true` quando o envio é concluído.
  Future<bool> sendReply(String body) async {
    final text = body.trim();
    if (text.isEmpty || _sending) return false;

    _sending = true;
    _actionError = null;
    _notify();
    try {
      final sent = await _api.replyToThread(
        baseUrl: baseUrl,
        authToken: authToken,
        threadId: threadId,
        body: text,
      );
      if (_disposed) return false;
      _sending = false;
      final current = _detail;
      if (current != null) {
        final updatedList = [...current.messages.content, sent];
        _detail = MessageThreadDetail(
          thread: current.thread,
          messages: PagedResponse(
            content: updatedList,
            page: current.messages.page,
            size: current.messages.size,
            totalElements: current.messages.totalElements + 1,
            totalPages: current.messages.totalPages,
            last: current.messages.last,
          ),
        );
      }
      _notify();
      onThreadUpdated?.call();
      return true;
    } on ApiProblem catch (problem) {
      if (_disposed) return false;
      _sending = false;
      _actionError = problem.displayMessage;
      _notify();
      return false;
    } catch (e) {
      if (_disposed) return false;
      _sending = false;
      _actionError = e.toString();
      _notify();
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
