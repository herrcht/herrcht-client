import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/naming_and_password_validator.dart';

enum AccountSecurityResultStatus { success, validation, problem, failure, skipped }

enum AccountSecurityValidation {
  invalidEmail,
  passwordRequired,
  securityCodeRequired,
  passwordTooShort,
  passwordsDoNotMatch,
}

enum AccountSecurityNotice {
  verificationCodeSentToEmail,
  verificationCodeSent,
  emailVerified,
  emailUnlinked,
  passwordChangeWithoutEmailCode,
  languageUpdated,
}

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

/// Controller da tela de segurança da conta (e-mail, senha e idioma).
///
/// Mantém o perfil atualizado, os estados de envio e as regras de negócio; a
/// view permanece responsável apenas pelos [TextEditingController]s e pela
/// apresentação das mensagens localizadas.
class AccountSecurityController extends ChangeNotifier {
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

  UserProfile get profile => _profile;
  bool get emailBusy => _emailBusy;
  bool get passwordBusy => _passwordBusy;
  bool get emailCodeAvailable => _emailCodeAvailable;
  bool get passwordCodeRequired => _passwordCodeRequired;
  bool get passwordCodeAvailable => _passwordCodeAvailable;

  String? get _token => server.authToken;

  Future<void> _applyProfile(UserProfile profile) async {
    _profile = profile;
    await onProfileUpdated(profile);
    if (!_disposed) _notify();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await api.fetchMe(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
      );
      await _applyProfile(profile);
    } catch (_) {}
  }

  Future<AccountSecurityResult> requestEmailChange({
    required String email,
    required String currentPassword,
  }) async {
    if (!InputValidators.isValidEmail(email)) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.invalidEmail,
      );
    }
    if (_profile.emailVerified && currentPassword.isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.passwordRequired,
      );
    }
    _emailBusy = true;
    _notify();
    try {
      await api.updateEmail(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        email: email,
        currentPassword: currentPassword,
      );
      if (_disposed) return const AccountSecurityResult.skipped();
      final wasVerified = _profile.emailVerified;
      _emailCodeAvailable = true;
      _notify();
      if (!wasVerified) {
        await _loadProfile();
      }
      return AccountSecurityResult.success(
        AccountSecurityNotice.verificationCodeSentToEmail,
        email: email.trim(),
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _emailBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> resendEmailCode() async {
    _emailBusy = true;
    _notify();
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
      _emailBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> confirmEmail({required String code}) async {
    if (code.trim().isEmpty) {
      return const AccountSecurityResult.validation(
        AccountSecurityValidation.securityCodeRequired,
      );
    }
    _emailBusy = true;
    _notify();
    try {
      final updated = await api.confirmEmailVerification(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        code: code,
      );
      if (_disposed) return const AccountSecurityResult.skipped();
      _emailCodeAvailable = false;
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
      _emailBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> unlinkEmail({
    required String currentPassword,
  }) async {
    _emailBusy = true;
    _notify();
    try {
      final updated = await api.unlinkEmail(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        currentPassword: currentPassword,
      );
      if (_disposed) return const AccountSecurityResult.skipped();
      _emailCodeAvailable = false;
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
      _emailBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> requestPasswordCode() async {
    _passwordBusy = true;
    _notify();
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
      _passwordBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
    required String verificationCode,
  }) async {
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
    _passwordBusy = true;
    _notify();
    try {
      await api.changePassword(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        currentPassword: currentPassword,
        newPassword: newPassword,
        verificationCode: verificationCode,
      );
      return const AccountSecurityResult.completed();
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _passwordBusy = false;
      _notify();
    }
  }

  Future<AccountSecurityResult> updateLanguage(String? value) async {
    if (value == null || value == _profile.preferredLanguage) {
      return const AccountSecurityResult.skipped();
    }
    _emailBusy = true;
    _notify();
    try {
      final profile = await api.updatePreferredLanguage(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        preferredLanguage: value,
      );
      if (_disposed) return const AccountSecurityResult.skipped();
      await _applyProfile(profile);
      return const AccountSecurityResult.success(
        AccountSecurityNotice.languageUpdated,
      );
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
    } finally {
      _emailBusy = false;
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
