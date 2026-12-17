import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/role_info.dart';
import '../models/session_info.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';

/// Controller da tela de administração de IAM (usuários e cargos).
///
/// Centraliza o estado das abas, paginação/busca de usuários e as chamadas de
/// API; a view permanece responsável pela apresentação e mensagens localizadas.
class IamStaffController extends ChangeNotifier {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final UserProfile currentUser;

  IamStaffController({
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUser,
  });

  List<UserProfile> _users = const [];
  int _usersPage = 0;
  int _usersTotalPages = 1;
  int _usersTotalElements = 0;
  bool _loadingUsers = false;
  String? _usersError;
  bool _disposed = false;

  List<RoleInfo> _roles = const [];
  List<String> _assignablePermissions = const [];
  bool _loadingRoles = false;
  String? _rolesError;

  List<UserProfile> get users => _users;
  int get usersPage => _usersPage;
  int get usersTotalPages => _usersTotalPages;
  int get usersTotalElements => _usersTotalElements;
  bool get loadingUsers => _loadingUsers;
  String? get usersError => _usersError;

  List<RoleInfo> get roles => _roles;
  List<String> get assignablePermissions => _assignablePermissions;
  bool get loadingRoles => _loadingRoles;
  String? get rolesError => _rolesError;

  bool get showUsersTab => currentUser.canViewUsers || currentUser.canCreateUsers;
  bool get showRolesTab => currentUser.canViewRoles || currentUser.canManageRoles;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> loadUsers({int page = 0, String query = ''}) async {
    if (!currentUser.canViewUsers) return;
    _loadingUsers = true;
    _usersError = null;
    _notify();
    try {
      final result = await apiClient.fetchIamUsers(
        baseUrl: baseUrl,
        authToken: authToken,
        query: query,
        page: page,
        size: 20,
      );
      _users = result.content;
      _usersPage = result.number;
      _usersTotalPages = result.totalPages;
      _usersTotalElements = result.totalElements;
      _loadingUsers = false;
      _notify();
    } on ApiProblem catch (e) {
      _usersError = e.displayMessage;
      _loadingUsers = false;
      _notify();
    } catch (e) {
      _usersError = e.toString();
      _loadingUsers = false;
      _notify();
    }
  }

  Future<void> loadRolesAndPermissions() async {
    if (!currentUser.canViewRoles) return;
    _loadingRoles = true;
    _rolesError = null;
    _notify();
    try {
      final roles = await apiClient.fetchIamRoles(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      final perms = await apiClient.fetchAssignablePermissions(
        baseUrl: baseUrl,
        authToken: authToken,
      );
      _roles = roles;
      _assignablePermissions = perms;
      _loadingRoles = false;
      _notify();
    } on ApiProblem catch (e) {
      _rolesError = e.displayMessage;
      _loadingRoles = false;
      _notify();
    } catch (e) {
      _rolesError = e.toString();
      _loadingRoles = false;
      _notify();
    }
  }

  Future<UserProfile> createUser({
    required String nickname,
    required String email,
    required String password,
    String? roleId,
  }) {
    return apiClient.createIamUser(
      baseUrl: baseUrl,
      authToken: authToken,
      nickname: nickname,
      email: email,
      password: password,
      roleId: roleId,
    );
  }

  Future<UserProfile> assignRole({
    required String userId,
    String? roleId,
  }) {
    return apiClient.assignUserRole(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
      roleId: roleId,
    );
  }

  Future<UserProfile> changeNickname({
    required String userId,
    required String nickname,
  }) {
    return apiClient.adminChangeUserNickname(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
      nickname: nickname,
    );
  }

  Future<void> resetPassword({
    required String userId,
    required String newPassword,
  }) {
    return apiClient.adminResetUserPassword(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
      newPassword: newPassword,
    );
  }

  Future<List<SessionInfo>> fetchUserSessions(String userId) {
    return apiClient.fetchUserSessions(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
    );
  }

  Future<RevokedSessionsResult> revokeAllUserSessions(String userId) {
    return apiClient.revokeAllUserSessions(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
    );
  }

  Future<void> deleteUser(String userId) {
    return apiClient.deleteIamUser(
      baseUrl: baseUrl,
      authToken: authToken,
      userId: userId,
    );
  }

  Future<RoleInfo> createRole({
    required String code,
    required String name,
    required String description,
    required int priority,
    required Set<String> permissions,
  }) {
    return apiClient.createIamRole(
      baseUrl: baseUrl,
      authToken: authToken,
      code: code,
      name: name,
      description: description,
      priority: priority,
      permissions: permissions,
    );
  }

  Future<RoleInfo> updateRole({
    required String roleId,
    required String name,
    required String description,
    required int priority,
    required Set<String> permissions,
  }) {
    return apiClient.updateIamRole(
      baseUrl: baseUrl,
      authToken: authToken,
      roleId: roleId,
      name: name,
      description: description,
      priority: priority,
      permissions: permissions,
    );
  }

  Future<void> deleteRole(String roleId) {
    return apiClient.deleteIamRole(
      baseUrl: baseUrl,
      authToken: authToken,
      roleId: roleId,
    );
  }
}
