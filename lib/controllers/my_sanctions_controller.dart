import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../models/moderation_models.dart';
import '../services/herrcht_api_client.dart';

/// Controller da tela de sanções do usuário autenticado.
class MySanctionsController extends ChangeNotifier {
  final HerrchtApiClient _api;
  final String baseUrl;
  final String authToken;

  MySanctionsController({
    required HerrchtApiClient apiClient,
    required this.baseUrl,
    required this.authToken,
  }) : _api = apiClient;

  List<PlayerSanction> _sanctions = const [];
  bool _loading = true;
  String? _error;
  bool _disposed = false;

  List<PlayerSanction> get sanctions => List.unmodifiable(_sanctions);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadSanctions() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final page = await _api.fetchMySanctions(
        baseUrl: baseUrl,
        authToken: authToken,
        size: 50,
      );
      if (_disposed) return;
      _sanctions = page.content;
      _loading = false;
      _notify();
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

  /// Abre uma apelação para a sanção informada.
  ///
  /// Lança [ApiProblem] ou outras exceções para que o diálogo possa exibir o
  /// erro localmente, sem acoplar a chamada HTTP à view.
  Future<MessageThreadDetail> openAppeal({
    required String sanctionId,
    required String subject,
    required String body,
  }) {
    return _api.openModerationAppeal(
      baseUrl: baseUrl,
      authToken: authToken,
      sanctionId: sanctionId,
      subject: subject,
      body: body,
    );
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
