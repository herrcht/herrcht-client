import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import '../utils/naming_and_password_validator.dart';

/// Resultado de uma tentativa de autenticação (login ou cadastro).
class AuthSubmitResult {
  final String? token;
  final String? usedNickname;
  final String? usedEmail;
  final ApiProblem? problem;
  final Object? rawError;
  final bool fieldConflict;

  const AuthSubmitResult({
    this.token,
    this.usedNickname,
    this.usedEmail,
    this.problem,
    this.rawError,
    this.fieldConflict = false,
  });

  bool get success => token != null;
}

/// Controller responsável pelo estado e pelas regras da tela de autenticação.
///
/// A view mantém apenas os [TextEditingController]s e a navegação; validações,
/// chamadas de API e persistência de padrões globais ficam concentradas aqui.
class AuthController extends ChangeNotifier {
  final HerrchtApiClient api;
  final ServerStorage storage;
  final ServerEntry server;
  final ServerStatus status;

  AuthController({
    required this.api,
    required this.storage,
    required this.server,
    required this.status,
  });

  bool _isRegisterMode = false;
  bool _submitting = false;
  String? _takenEmailNormalized;
  String? _takenNicknameNormalized;
  PasswordStrengthResult _passwordStrength =
      InputValidators.evaluatePasswordStrength('');
  bool _disposed = false;

  bool get isRegisterMode => _isRegisterMode;
  bool get submitting => _submitting;
  String? get takenEmailNormalized => _takenEmailNormalized;
  String? get takenNicknameNormalized => _takenNicknameNormalized;
  PasswordStrengthResult get passwordStrength => _passwordStrength;
  bool get mailEnabled => status.mailEnabled;
  bool get registrationEnabled => status.registrationEnabled;

  static String normalizeEmail(String raw) => raw.trim().toLowerCase();
  static String normalizeNickname(String raw) => raw.trim().toLowerCase();

  void setRegisterMode(bool value) {
    if (_isRegisterMode == value) return;
    _isRegisterMode = value;
    _notify();
  }

  void updateRegisterNickname(String value) {
    final normalized = normalizeNickname(value);
    if (_takenNicknameNormalized != null &&
        normalized != _takenNicknameNormalized) {
      _takenNicknameNormalized = null;
      _notify();
    }
  }

  void updateRegisterEmail(String value) {
    final normalized = normalizeEmail(value);
    if (_takenEmailNormalized != null && normalized != _takenEmailNormalized) {
      _takenEmailNormalized = null;
      _notify();
    }
  }

  void updatePasswordStrength(String password) {
    _passwordStrength = InputValidators.evaluatePasswordStrength(password);
    _notify();
  }

  bool isRegisterEmailTaken(String email) {
    if (_takenEmailNormalized == null) return false;
    final current = normalizeEmail(email);
    return current.isNotEmpty && current == _takenEmailNormalized;
  }

  bool isRegisterNicknameTaken(String nickname) {
    if (_takenNicknameNormalized == null) return false;
    return normalizeNickname(nickname) == _takenNicknameNormalized;
  }

  bool isRegisterFormValid({
    required String nickname,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final nick = nickname.trim();
    if (!InputValidators.isValidNickname(nick)) return false;
    if (isRegisterNicknameTaken(nick)) return false;
    if (mailEnabled) {
      if (!InputValidators.isValidOptionalEmail(email.trim())) return false;
      if (isRegisterEmailTaken(email)) return false;
    }
    if (!InputValidators.isValidPassword(password)) return false;
    if (confirmPassword.isEmpty || confirmPassword != password) return false;
    return true;
  }

  bool isLoginFormValid({
    required String nickname,
    required String password,
  }) {
    if (!InputValidators.isValidNickname(nickname.trim())) return false;
    if (password.isEmpty) return false;
    return true;
  }

  Future<GlobalIdentityDefaults> loadGlobalIdentityDefaults() {
    return storage.loadGlobalIdentityDefaults();
  }

  Future<AuthSubmitResult> submit({
    required bool registerMode,
    required String nickname,
    String? email,
    required String password,
    String? preferredLanguage,
  }) async {
    if (_submitting) {
      return const AuthSubmitResult();
    }
    _submitting = true;
    _notify();

    try {
      if (registerMode && registrationEnabled) {
        final trimmedNickname = nickname.trim();
        final trimmedEmail = (email ?? '').trim();
        await api.register(
          baseUrl: server.baseUrl,
          nickname: trimmedNickname,
          email: trimmedEmail.isEmpty ? null : trimmedEmail,
          password: password,
          preferredLanguage: preferredLanguage,
        );
        await storage.saveGlobalIdentityDefaults(
          nickname: trimmedNickname,
          email: trimmedEmail,
        );
        final token = await api.login(
          baseUrl: server.baseUrl,
          nickname: trimmedNickname,
          password: password,
        );
        return AuthSubmitResult(
          token: token,
          usedNickname: trimmedNickname,
          usedEmail: trimmedEmail.isEmpty ? null : trimmedEmail,
        );
      }

      final trimmedNickname = nickname.trim();
      final token = await api.login(
        baseUrl: server.baseUrl,
        nickname: trimmedNickname,
        password: password,
      );
      return AuthSubmitResult(
        token: token,
        usedNickname: trimmedNickname,
      );
    } on ApiProblem catch (e) {
      if (registerMode && e.code == 'EMAIL_ALREADY_IN_USE') {
        _takenEmailNormalized = normalizeEmail(email ?? '');
        return const AuthSubmitResult(fieldConflict: true);
      }
      if (registerMode && e.code == 'NICKNAME_ALREADY_IN_USE') {
        _takenNicknameNormalized = normalizeNickname(nickname);
        return const AuthSubmitResult(fieldConflict: true);
      }
      return AuthSubmitResult(problem: e);
    } catch (e) {
      return AuthSubmitResult(rawError: e);
    } finally {
      _submitting = false;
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
