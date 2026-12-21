import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../services/herrcht_api_client.dart';

/// Controller do fluxo de recuperação de senha por e-mail.
class PasswordRecoveryController extends ChangeNotifier {
  final HerrchtApiClient api;
  final String baseUrl;

  PasswordRecoveryController({required this.api, required this.baseUrl});

  bool _codeRequested = false;
  bool _busy = false;
  bool _completed = false;
  ApiProblem? _problem;
  bool _genericError = false;
  bool _disposed = false;

  bool get codeRequested => _codeRequested;
  bool get busy => _busy;
  bool get completed => _completed;
  ApiProblem? get problem => _problem;
  bool get genericError => _genericError;

  Future<bool> requestCode(String email) async {
    _busy = true;
    _problem = null;
    _genericError = false;
    _notify();
    try {
      await api.requestPasswordReset(baseUrl: baseUrl, email: email);
      if (_disposed) return false;
      _codeRequested = true;
      return true;
    } on ApiProblem catch (e) {
      _problem = e;
      return false;
    } catch (_) {
      _genericError = true;
      return false;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _busy = true;
    _problem = null;
    _genericError = false;
    _notify();
    try {
      await api.resetPassword(
        baseUrl: baseUrl,
        email: email,
        code: code,
        newPassword: newPassword,
      );
      if (_disposed) return false;
      _completed = true;
      return true;
    } on ApiProblem catch (e) {
      _problem = e;
      return false;
    } catch (_) {
      _genericError = true;
      return false;
    } finally {
      _busy = false;
      _notify();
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
