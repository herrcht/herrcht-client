import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import 'account_security_controller.dart';

/// Controller dedicado à preferência de idioma da conta (BCP-47).
class AccountLanguageController extends ChangeNotifier {
  final ServerEntry server;
  final HerrchtApiClient api;
  final Future<void> Function(UserProfile profile) onProfileUpdated;

  UserProfile _profile;
  bool _busy = false;
  bool _disposed = false;

  AccountLanguageController({
    required this.server,
    required this.api,
    required UserProfile initialProfile,
    required this.onProfileUpdated,
  }) : _profile = initialProfile;

  UserProfile get profile => _profile;
  bool get busy => _busy;

  String? get _token => server.authToken;

  Future<AccountSecurityResult> updateLanguage(String? value) async {
    if (value == null || value == _profile.preferredLanguage) {
      return const AccountSecurityResult.skipped();
    }
    _busy = true;
    _notify();
    try {
      final updated = await api.updatePreferredLanguage(
        baseUrl: server.baseUrl,
        authToken: _token ?? '',
        preferredLanguage: value,
      );
      if (_disposed) return const AccountSecurityResult.skipped();
      _profile = updated;
      await onProfileUpdated(updated);
      if (_disposed) return const AccountSecurityResult.skipped();
      return const AccountSecurityResult.completed();
    } on ApiProblem catch (e) {
      return AccountSecurityResult.problem(e);
    } catch (_) {
      return const AccountSecurityResult.failure();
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