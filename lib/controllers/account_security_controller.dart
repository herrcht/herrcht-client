import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/naming_and_password_validator.dart';

/// Resultado padronizado das operações da tela de segurança da conta.
enum AccountSecurityResultStatus { success, validation, problem, failure, skipped }

/// Motivos de validação local antes de chamar a API.
enum AccountSecurityValidation {
  invalidEmail,
  passwordRequired,
  securityCodeRequired,
  invalidSecurityCodeFormat,
  passwordTooShort,
  passwordsDoNotMatch,
}

/// Avisos de sucesso que a View traduz para mensagens localizadas.
enum AccountSecurityNotice {
  verificationCodeSentToEmail,
  verificationCodeSent,
  emailVerified,
  emailUnlinked,
  passwordChangeWithoutEmailCode,
}

/// Encapsula o desfecho de uma ação do [AccountSecurityController].
class AccountSecurityResult {
  final AccountSecurityResultStatus status;
  final AccountSecurityValidation? validation;
  final AccountSecurityNotice? notice;
  final String? email;
  final ApiProblem? problem;

  const AccountSecurityResult._({
    required this.status,
    this.validation,
    this.notice,
    this.email,
    this.problem,
  });

  const AccountSecurityResult.success(
    AccountSecurityNotice notice, {
    String? email,
  }) : this._(
          status: AccountSecurityResultStatus.success,
          notice: notice,
          email: email,
        );

  const AccountSecurityResult.completed()
      : this._(status: AccountSecurityResultStatus.success);

  const AccountSecurityResult.validation(
    AccountSecurityValidation validation,
  ) : this._(
          status: AccountSecurityResultStatus.validation,
          validation: validation,
        );

  const AccountSecurityResult.problem(ApiProblem problem)
      : this._(
          status: AccountSecurityResultStatus.problem,
          problem: problem,
        );

  const AccountSecurityResult.failure()
      : this._(status: AccountSecurityResultStatus.failure);

  const AccountSecurityResult.skipped()
      : this._(status: AccountSecurityResultStatus.skipped);
}

/// Controller da tela de segurança da conta (e-mail e senha).
///
/// Centraliza o estado reativo, validações de entrada e chamadas à API;
/// a View mantém os [TextEditingController]s e a renderização localizada.
class AccountSecurityController extends ChangeNotifier {
  static final RegExp _sixDigitCodeRegex = RegExp(r'^\d{6}$');

  final ServerEntry server;
  final HerrchtApiClient api;
  final bool mailEnabled;
  final Future<void> Function(UserProfile profile) onProfileUpdated;

  UserProfile _profile;
  bool _emailBusy = false;
  bool _passwordBusy = false;
  bool _emailCodeAvailable;
  bool _passwordCodeRequired = false;
  bool _passwordCodeAvailable = false;
  String? _pendingEmail;
  bool _disposed = false;

  AccountSecurityController({
    required this.server,
    required this.api,
    required this.mailEnabled,
    required UserProfile initialProfile,
    required this.onProfileUpdated,
  })  : _profile = initialProfile,
        _emailCodeAvailable =
            initialProfile.email.isNotEmpty && !initialProfile.emailVerified;

  // --- Estado exposto para a View ---
  UserProfile get profile => _profile;
  bool get emailBusy => _emailBusy;
  bool get passwordBusy => _passwordBusy;
  bool get emailCodeAvailable => _emailCodeAvailable;
  bool get passwordCodeRequired => _passwordCodeRequired;
  bool get passwordCodeAvailable => _passwordCodeAvailable;
  String? get pendingEmail => _pendingEmail;

  String? get _token => server.authToken;

  // --- Helpers puros de validação (reutilizáveis para habilitar/desabilitar botões) ---

  /// Valida formato de e-mail ignorando espaços nas pontas.
  static bool isValidEmailInput(String email) {
    return InputValidators.isValidEmail(email.trim());
  }

  /// Exige exatamente 6 dígitos numéricos para códigos de verificação.
  static bool isValidSixDigitCode(String code) {
    return _sixDigitCodeRegex.hasMatch(code.trim());
  }

  /// Libera o botão de vincular/trocar e-mail quando o endereço é válido e,
  /// se a conta já for verificada, a senha atual foi informada.
  bool canSubmitEmailChange({
    required String email,
    required String currentPassword,
  }) {
    if (_emailBusy) return false;
    if (!isValidEmailInput(email)) return false;
    if (_profile.emailVerified && currentPassword.isEmpty) return false;
    return true;
  }

  /// Libera o botão de confirmar e-mail apenas com código de 6 dígitos.
  bool canConfirmEmail({required String code}) {
    return !_emailBusy && isValidSixDigitCode(code);
  }

  /// Libera o botão de desvincular e-mail (exige senha atual se verificado).
  bool canUnlinkEmail({required String currentPassword}) {
    if (_emailBusy || _profile.email.isEmpty) return false;
    if (_profile.emailVerified && currentPassword.isEmpty) return false;
    return true;
  }

  /// Libera o botão de alterar senha quando campos obrigatórios e código (se exigido) estão válidos.
  bool canSubmitPasswordChange({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
    required String verificationCode,
  }) {
    if (_passwordBusy) return false;
    if (currentPassword.isEmpty) return false;
    if (!InputValidators.isValidPassword(newPassword)) return false;
    if (newPassword != confirmNewPassword) return false;
    if (_passwordCodeRequired && !isValidSixDigitCode(verificationCode)) {
      return false;
    }
    return true;
  }

  // --- Sincronização de perfil ---

  Future<void> _applyProfile(UserProfile profile) async {
    _profile = profile;
    if (profile.emailVerified) {
      _pendingEmail = null;
    }
    await onProfileUpdated(profile);
    if (!_disposed) _notify();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await api.fetchMe(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
      );
      if (_disposed) return;
      await _applyProfile(profile);
    } catch (_) {
      // Falha silenciosa no refresh auxiliar; o fluxo principal já notificou o envio.
    }
  }

  // --- Fluxo de e-mail ---

  Future<AccountSecurityResult> requestEmailChange({
    required String email,
    required String currentPassword,
  }) async {
    final normalizedEmail = email.trim();
    if (!isValidEmailInput(normalizedEmail)) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.invalidEmail,
      );
    }
    if (_profile.emailVerified && currentPassword.isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordRequired,
      );
    }

    _setEmailBusy(true);
    try {
      await api.updateEmail(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        email: normalizedEmail,
        currentPassword: currentPassword,
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      final wasVerified = _profile.emailVerified;
      _pendingEmail = normalizedEmail;
      _emailCodeAvailable = true;
      _notify();

      // Em conta ainda não verificada, recarrega o perfil para refletir o e-mail pendente.
      if (!wasVerified) {
        await _loadProfile();
      }
      return AccountSecurityResult.success(
        AccountSecurityNotice.verificationCodeSentToEmail,
        email: normalizedEmail,
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setEmailBusy(false);
    }
  }

  Future<AccountSecurityResult> resendEmailCode() async {
    _setEmailBusy(true);
    try {
      await api.resendEmailVerification(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      _emailCodeAvailable = true;
      _notify();
      return const AccountSecurityResult.success(
        AccountSecurityNotice.verificationCodeSent,
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setEmailBusy(false);
    }
  }

  Future<AccountSecurityResult> confirmEmail({required String code}) async {
    final normalizedCode = code.trim();
    if (normalizedCode.isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.securityCodeRequired,
      );
    }
    if (!isValidSixDigitCode(normalizedCode)) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.invalidSecurityCodeFormat,
      );
    }

    _setEmailBusy(true);
    try {
      final updated = await api.confirmEmailVerification(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        code: normalizedCode,
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      _emailCodeAvailable = false;
      _pendingEmail = null;
      _notify();
      await _applyProfile(updated);
      return const AccountSecurityResult.success(
        AccountSecurityNotice.emailVerified,
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setEmailBusy(false);
    }
  }

  Future<AccountSecurityResult> unlinkEmail({
    required String currentPassword,
  }) async {
    if (_profile.emailVerified && currentPassword.isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordRequired,
      );
    }

    _setEmailBusy(true);
    try {
      final updated = await api.unlinkEmail(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        currentPassword: currentPassword,
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      _emailCodeAvailable = false;
      _pendingEmail = null;
      _notify();
      await _applyProfile(updated);
      return const AccountSecurityResult.success(
        AccountSecurityNotice.emailUnlinked,
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setEmailBusy(false);
    }
  }

  // --- Fluxo de senha ---

  Future<AccountSecurityResult> requestPasswordCode() async {
    _setPasswordBusy(true);
    try {
      await api.requestPasswordChangeCode(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      _passwordCodeRequired = true;
      _passwordCodeAvailable = true;
      _notify();
      return const AccountSecurityResult.success(
        AccountSecurityNotice.verificationCodeSent,
      );
    } on ApiProblem catch (e) {
      if (e.code == 'RESEND_COOLDOWN_ACTIVE') {
        _passwordCodeRequired = true;
        _passwordCodeAvailable = true;
        _notify();
        return AccountSecurityResult.problem(e);
      }
      if (e.code == 'MAIL_DELIVERY_DISABLED') {
        _passwordCodeRequired = false;
        _passwordCodeAvailable = false;
        _notify();
        return const AccountSecurityResult.success(
          AccountSecurityNotice.passwordChangeWithoutEmailCode,
        );
      }
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setPasswordBusy(false);
    }
  }

  Future<AccountSecurityResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
    required String verificationCode,
  }) async {
    final normalizedCode = verificationCode.trim();

    if (currentPassword.isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordRequired,
      );
    }
    if (!InputValidators.isValidPassword(newPassword)) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordTooShort,
      );
    }
    if (newPassword != confirmNewPassword) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordsDoNotMatch,
      );
    }
    if (_passwordCodeRequired && !isValidSixDigitCode(normalizedCode)) {
      return AccountSecurityResult.validation(
        normalizedCode.isEmpty
            ? AccountSecurityValidation.securityCodeRequired
            : AccountSecurityValidation.invalidSecurityCodeFormat,
      );
    }
    
    _setPasswordBusy(true);
    try {
      await api.changePassword(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        currentPassword: currentPassword,
        newPassword: newPassword,
        verificationCode: normalizedCode,
      );
      if (_disposed) return const AccountSecurityResult.skipped();

      // Reseta o estado do OTP após troca bem-sucedida.
      _passwordCodeRequired = false;
      _passwordCodeAvailable = false;
      return const AccountSecurityResult.completed();
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _setPasswordBusy(false);
    }
  }

  // --- Ciclo de vida ---

  void _setEmailBusy(bool value) {
    if (_disposed || _emailBusy == value) return;
    _emailBusy = value;
    _notify();
  }

  void _setPasswordBusy(bool value) {
    if (_disposed || _passwordBusy == value) return;
    _passwordBusy = value;
    _notify();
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