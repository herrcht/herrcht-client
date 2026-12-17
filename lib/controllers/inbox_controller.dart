import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';

/// Controller da caixa de entrada (Inbox).
///
/// Mantém o estado da listagem, filtro selecionado, carregamento e erros,
/// concentrando as chamadas ao [HerrchtApiClient] fora da camada de view.
class InboxController extends ChangeNotifier {
  final HerrchtApiClient _api;
  final String baseUrl;
  final String authToken;
  final VoidCallback? onUnreadStateChanged;

  InboxController({
    required HerrchtApiClient apiClient,
    required this.baseUrl,
    required this.authToken,
    this.onUnreadStateChanged,
  }) : _api = apiClient;

  // 0: All, 1: DIRECT, 2: SYSTEM, 3: Archived
  int _selectedFilterIndex = 0;
  List<MessageThreadSummary> _threads = const [];
  bool _loading = true;
  String? _error;
  String? _actionError;
  bool _disposed = false;

  int get selectedFilterIndex => _selectedFilterIndex;
  List<MessageThreadSummary> get threads => List.unmodifiable(_threads);
  bool get loading => _loading;
  String? get error => _error;
  String? get actionError => _actionError;
  bool get isArchivedView => _selectedFilterIndex == 3;

  Future<void> loadInbox() async {
    _loading = true;
    _error = null;
    _notify();

    final String? channel = switch (_selectedFilterIndex) {
      1 => 'DIRECT',
      2 => 'SYSTEM',
      _ => null,
    };
    final bool archived = _selectedFilterIndex == 3;

    try {
      final page = await _api.fetchInbox(
        baseUrl: baseUrl,
        authToken: authToken,
        channel: channel,
        archived: archived,
        size: 50,
      );
      if (_disposed) return;
      _threads = page.content;
      _loading = false;
      _notify();
      onUnreadStateChanged?.call();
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

  Future<void> selectFilter(int index) async {
    if (_selectedFilterIndex == index) return;
    _selectedFilterIndex = index;
    await loadInbox();
  }

  /// Arquiva ou desarquiva uma thread conforme o filtro atual.
  ///
  /// Retorna `true` quando a operação foi concluída com sucesso. Em caso de
  /// falha, preenche [actionError] com a mensagem apropriada.
  Future<bool> toggleArchive(MessageThreadSummary thread) async {
    final targetArchived = _selectedFilterIndex != 3;
    _actionError = null;
    try {
      await _api.archiveThread(
        baseUrl: baseUrl,
        authToken: authToken,
        threadId: thread.id,
        archived: targetArchived,
      );
      if (_disposed) return false;
      await loadInbox();
      return true;
    } on ApiProblem catch (problem) {
      _actionError = problem.displayMessage;
      _notify();
      return false;
    } catch (error) {
      _actionError = error.toString();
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
