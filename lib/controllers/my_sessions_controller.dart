import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/session_info.dart';
import '../services/herrcht_api_client.dart';

enum RevokeSessionOutcome { revoked, currentSessionRevoked, failed }

/// Controller da tela de sessões ativas do usuário.
class MySessionsController extends ChangeNotifier {
  final HerrchtApiClient _api;
  final String baseUrl;
  final String authToken;

  MySessionsController({
    required HerrchtApiClient apiClient,
    required this.baseUrl,
    required this.authToken,
  }) : _api = apiClient;

  List<SessionInfo> _sessions = const [];
  bool _loading = true;
  bool _working = false;
  String? _error;
  String? _actionError;
  bool _disposed = false;

  List<SessionInfo> get sessions => List.unmodifiable(_sessions);
  bool get loading => _loading;
  bool get working => _working;
  String? get error => _error;
  String? get actionError => _actionError;

  Future<void> loadSessions() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final sessions = await _api.fetchOwnSessions(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      if (_disposed) return;
      sessions.sort((a, b) => b.lastAccessedTime.compareTo(a.lastAccessedTime));
      _sessions = sessions;
      _loading = false;
      _working = false;
      _notify();
    } on ApiProblem catch (problem) {
      if (_disposed) return;
      _error = problem.displayMessage;
      _loading = false;
      _working = false;
      _notify();
    } catch (error) {
      if (_disposed) return;
      _error = error.toString();
      _loading = false;
      _working = false;
      _notify();
    }
  }

  /// Revoga todas as outras sessões. Retorna a quantidade revogada ou `null`
  /// em caso de erro (disponível em [actionError]).
  Future<int?> revokeOtherSessions() async {
    _working = true;
    _actionError = null;
    _notify();
    try {
      final result = await _api.revokeAllOtherOwnSessions(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      if (_disposed) return null;
      await loadSessions();
      return result.revokedCount;
    } catch (error) {
      if (_disposed) return null;
      _working = false;
      _actionError =
          error is ApiProblem ? error.displayMessage : error.toString();
      _notify();
      return null;
    }
  }

  Future<RevokeSessionOutcome> revokeSession(SessionInfo session) async {
    _working = true;
    _actionError = null;
    _notify();
    try {
      await _api.revokeOwnSession(
        baseUrl: baseUrl,
        authToken: authToken,
        sessionId: session.sessionId,
      );
      if (_disposed) return RevokeSessionOutcome.failed;
      if (session.current) {
        return RevokeSessionOutcome.currentSessionRevoked;
      }
      await loadSessions();
      return RevokeSessionOutcome.revoked;
    } catch (error) {
      if (_disposed) return RevokeSessionOutcome.failed;
      _working = false;
      _actionError =
          error is ApiProblem ? error.displayMessage : error.toString();
      _notify();
      return RevokeSessionOutcome.failed;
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
