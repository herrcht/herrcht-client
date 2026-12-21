import 'package:flutter/material.dart';

import '../controllers/iam_staff_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/role_info.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../widgets/nickname_history_dialog.dart';
import 'iam_staff/admin_rename_dialog.dart';
import 'iam_staff/admin_reset_password_dialog.dart';
import 'iam_staff/assign_role_dialog.dart';
import 'iam_staff/create_user_dialog.dart';
import 'iam_staff/delete_role_dialog.dart';
import 'iam_staff/delete_user_dialog.dart';
import 'iam_staff/role_form_dialog.dart';
import 'iam_staff/roles_tab.dart';
import 'iam_staff/user_sessions_dialog.dart';
import 'iam_staff/users_tab.dart';

class IamStaffScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final UserProfile currentUser;

  const IamStaffScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUser,
  });

  @override
  State<IamStaffScreen> createState() => _IamStaffScreenState();
}

class _IamStaffScreenState extends State<IamStaffScreen> {
  final _searchController = TextEditingController();
  late final IamStaffController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = IamStaffController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      currentUser: widget.currentUser,
    )..addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (_controller.showUsersTab) {
        _controller.loadUsers(page: 0, query: _searchController.text);
      }
      if (_controller.showRolesTab) {
        _controller.loadRolesAndPermissions();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadUsers(int page) {
    return _controller.loadUsers(page: page, query: _searchController.text);
  }

  Future<void> _showCreateUserDialog() async {
    final l10n = AppLocalizations.of(context);
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => CreateUserDialog(
        roles: _controller.roles,
        onCreate:
            ({
              required String nickname,
              required String email,
              required String password,
              String? roleId,
            }) async {
              await _controller.createUser(
                nickname: nickname,
                email: email,
                password: password,
                roleId: roleId,
              );
            },
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserCreatedSnack)));
      await _loadUsers(0);
    }
  }

  Future<void> _showAssignRoleDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    if (_controller.roles.isEmpty && widget.currentUser.canViewRoles) {
      await _controller.loadRolesAndPermissions();
    }
    if (!mounted) return;

    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => AssignRoleDialog(
        user: user,
        roles: _controller.roles,
        onAssign: ({String? roleId}) async {
          await _controller.assignRole(userId: user.id, roleId: roleId);
        },
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleAssignedSnack)));
      await _loadUsers(_controller.usersPage);
    }
  }

  Future<void> _showAdminRenameDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => AdminRenameDialog(
        user: user,
        onRename: ({required String nickname}) async {
          await _controller.changeNickname(
            userId: user.id,
            nickname: nickname,
          );
        },
      ),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserRenamedSnack)));
      await _loadUsers(_controller.usersPage);
    }
  }

  Future<void> _showAdminResetPasswordDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => AdminResetPasswordDialog(
        user: user,
        onReset: ({required String newPassword}) async {
          await _controller.resetPassword(
            userId: user.id,
            newPassword: newPassword,
          );
        },
      ),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamPasswordResetSnack)));
    }
  }

  Future<void> _showUserSessionsDialog(UserProfile user) async {
    await showDialog<void>(
      context: context,
      builder: (_) => UserSessionsDialog(
        user: user,
        canRevoke: widget.currentUser.canRevokeUserSessions,
        loadSessions: () => _controller.fetchUserSessions(user.id),
        revokeSessions: () => _controller.revokeAllUserSessions(user.id),
      ),
    );
  }

  Future<void> _confirmDeleteUser(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await DeleteUserDialog.show(context, user);
    if (confirmed != true || !mounted) return;

    try {
      await _controller.deleteUser(user.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserDeletedSnack)));
      await _loadUsers(_controller.usersPage);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  Future<void> _showRoleFormDialog({RoleInfo? existingRole}) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => RoleFormDialog(
        existingRole: existingRole,
        assignablePermissions: _controller.assignablePermissions,
        onSave:
            ({
              required String code,
              required String name,
              required String description,
              required int priority,
              required Set<String> permissions,
            }) async {
              if (existingRole != null) {
                await _controller.updateRole(
                  roleId: existingRole.id,
                  name: name,
                  description: description,
                  priority: priority,
                  permissions: permissions,
                );
              } else {
                await _controller.createRole(
                  code: code,
                  name: name,
                  description: description,
                  priority: priority,
                  permissions: permissions,
                );
              }
            },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleSavedSnack)));
      await _controller.loadRolesAndPermissions();
    }
  }

  Future<void> _confirmDeleteRole(RoleInfo role) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await DeleteRoleDialog.show(context, role);
    if (confirmed != true || !mounted) return;

    try {
      await _controller.deleteRole(role.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleDeletedSnack)));
      await _controller.loadRolesAndPermissions();
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <Tab>[
      if (_controller.showUsersTab) Tab(text: l10n.iamUsersTabLabel),
      if (_controller.showRolesTab) Tab(text: l10n.iamRolesTabLabel),
    ];

    if (tabs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.iamScreenTitle)),
        body: Center(child: Text(l10n.iamNoAccessMessage)),
      );
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.iamScreenTitle),
          bottom: TabBar(tabs: tabs),
        ),
        body: TabBarView(
          children: [
            if (_controller.showUsersTab)
              IamUsersTab(
                controller: _controller,
                searchController: _searchController,
                onLoadUsers: _loadUsers,
                onCreateUser: _showCreateUserDialog,
                onAssignRole: _showAssignRoleDialog,
                onRenameUser: _showAdminRenameDialog,
                onResetPassword: _showAdminResetPasswordDialog,
                onViewSessions: _showUserSessionsDialog,
                onDeleteUser: _confirmDeleteUser,
                onViewHistory: (user) => NicknameHistoryDialog.show(
                  context,
                  apiClient: widget.apiClient,
                  baseUrl: widget.baseUrl,
                  authToken: widget.authToken,
                  targetUserId: user.id,
                ),
              ),
            if (_controller.showRolesTab)
              IamRolesTab(
                controller: _controller,
                onCreateRole: () => _showRoleFormDialog(),
                onEditRole: (role) => _showRoleFormDialog(existingRole: role),
                onDeleteRole: _confirmDeleteRole,
                onRefresh: _controller.loadRolesAndPermissions,
              ),
          ],
        ),
      ),
    );
  }
}
