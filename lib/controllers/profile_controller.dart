import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';

enum EmailActionStatus { success, problem, failed, skipped }

class EmailActionOutcome {
  final EmailActionStatus status;
  final ApiProblem? problem;

  const EmailActionOutcome._(this.status, [this.problem]);

  const EmailActionOutcome.success() : this._(EmailActionStatus.success);
  const EmailActionOutcome.problem(ApiProblem problem)
      : this._(EmailActionStatus.problem, problem);
  const EmailActionOutcome.failed() : this._(EmailActionStatus.failed);
  const EmailActionOutcome.skipped() : this._(EmailActionStatus.skipped);
}

/// Controller da tela de perfil.
///
/// Gerencia o carregamento do perfil, verificação de e-mail, troca de nickname
/// e logout, mantendo as chamadas de API fora da view.
class ProfileController extends ChangeNotifier {
  final HerrchtApiClient api;
  final ServerEntry server;
  final Future<void> Function(ServerEntry updated) onServerUpdated;

  UserProfile? _profile;
  String? _error;
  bool _loading = true;
  bool _loggingOut = false;
  bool _mailEnabled = false;
  bool _emailActionBusy = false;
  bool _disposed = false;

  ProfileController({
    required this.server,
    required this.api,
    required this.onServerUpdated,
  });

  UserProfile? get profile => _profile;
  String? get error => _error;
  bool get loading => _loading;
  bool get loggingOut => _loggingOut;
  bool get mailEnabled => _mailEnabled;
  bool get emailActionBusy => _emailActionBusy;

  bool get canPerformEmailAction {
    final token = server.authToken;
    return _mailEnabled &&
        token != null &&
        token.isNotEmpty &&
        !_emailActionBusy;
  }

  Future<void> loadProfile({required String noActiveSessionMessage}) async {
    if (_disposed) return;
    _loading = true;
    _error = null;
    _notify();

    try {
      final token = server.authToken;
      if (token == null || token.isEmpty) {
        throw ApiProblem(
          status: 401,
          title: 'Unauthenticated',
          detail: noActiveSessionMessage,
        );
      }

      final mailEnabledFuture = api
          .fetchServerStatus(
            server.baseUrl,
            includePing: false,
          )
          .then((status) => status.mailEnabled)
          .catchError((_) => false);
      final profile = await api.fetchMe(
        baseUrl: server.baseUrl,
        authToken: token,
      );
      final mailEnabled = await mailEnabledFuture;

      final normalizedEmail =
          profile.email.trim().isEmpty ? null : profile.email.trim();
      if (server.lastLoginNickname != profile.nickname ||
          server.lastLoginEmail != normalizedEmail) {
        await onServerUpdated(
          server.copyWith(
            lastLoginNickname: profile.nickname,
            lastLoginEmail: normalizedEmail,
          ),
        );
      }

      if (server.lastLoginEmail != profile.email) {
        await onServerUpdated(
          server.copyWith(lastLoginEmail: profile.email),
        );
      }

      if (_disposed) return;
      _profile = profile;
      _mailEnabled = mailEnabled;
      _loading = false;
      _notify();
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await onServerUpdated(
          server.copyWith(clearAuthToken: true),
        );
      }
      if (_disposed) return;
      _error = e.displayMessage;
      _loading = false;
      _notify();
    } catch (e) {
      if (_disposed) return;
      _error = e.toString();
      _loading = false;
      _notify();
    }
  }

  Future<UserProfile> updateNickname(String newNickname) async {
    final token = server.authToken ?? '';
    final updated = await api.updateNickname(
      baseUrl: server.baseUrl,
      authToken: token,
      nickname: newNickname,
    );
    await onServerUpdated(
      server.copyWith(lastLoginNickname: updated.nickname),
    );
    if (!_disposed) {
      _profile = updated;
      _notify();
    }
    return updated;
  }

  Future<EmailActionOutcome> sendEmailVerification() async {
    final token = server.authToken;
    if (!_mailEnabled ||
        token == null ||
        token.isEmpty ||
        _emailActionBusy) {
      return const EmailActionOutcome.skipped();
    }
    _emailActionBusy = true;
    _notify();
    try {
      await api.resendEmailVerification(
        baseUrl: server.baseUrl,
        authToken: token,
      );
      return const EmailActionOutcome.success();
    } on ApiProblem catch (e) {
      return EmailActionOutcome.problem(e);
    } catch (_) {
      return const EmailActionOutcome.failed();
    } finally {
      _emailActionBusy = false;
      _notify();
    }
  }

  Future<EmailActionOutcome> confirmEmailVerification(String code) async {
    final token = server.authToken;
    if (!_mailEnabled ||
        token == null ||
        token.isEmpty ||
        _emailActionBusy) {
      return const EmailActionOutcome.skipped();
    }
    _emailActionBusy = true;
    _notify();
    try {
      final updated = await api.confirmEmailVerification(
        baseUrl: server.baseUrl,
        authToken: token,
        code: code,
      );
      await onServerUpdated(
        server.copyWith(lastLoginEmail: updated.email),
      );
      if (!_disposed) {
        _profile = updated;
        _notify();
      }
      return const EmailActionOutcome.success();
    } on ApiProblem catch (e) {
      return EmailActionOutcome.problem(e);
    } catch (_) {
      return const EmailActionOutcome.failed();
    } finally {
      _emailActionBusy = false;
      _notify();
    }
  }

  Future<void> applyAccountSecurityProfile(UserProfile updated) async {
    await onServerUpdated(
      server.copyWith(
        lastLoginEmail:
            updated.email.trim().isEmpty ? null : updated.email.trim(),
      ),
    );
    if (!_disposed) {
      _profile = updated;
      _notify();
    }
  }

  Future<void> logout() async {
    _loggingOut = true;
    _notify();
    final token = server.authToken;
    if (token != null && token.isNotEmpty) {
      try {
        await api.logout(
          baseUrl: server.baseUrl,
          authToken: token,
        );
      } catch (_) {}
    }

    await onServerUpdated(server.copyWith(clearAuthToken: true));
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
