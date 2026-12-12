import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/role_info.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/naming_and_password_validator.dart';
import '../widgets/nickname_history_dialog.dart';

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

  // Estado Usuários
  List<UserProfile> _users = const [];
  int _usersPage = 0;
  int _usersTotalPages = 1;
  int _usersTotalElements = 0;
  bool _loadingUsers = false;
  String? _usersError;

  // Estado Cargos
  List<RoleInfo> _roles = const [];
  List<String> _assignablePermissions = const [];
  bool _loadingRoles = false;
  String? _rolesError;

  bool get _showUsersTab =>
      widget.currentUser.canViewUsers || widget.currentUser.canCreateUsers;

  bool get _showRolesTab =>
      widget.currentUser.canViewRoles || widget.currentUser.canManageRoles;

  @override
  void initState() {
    super.initState();
    if (_showUsersTab) {
      _loadUsers(page: 0);
    }
    if (_showRolesTab) {
      _loadRolesAndPermissions();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<T?> _showDialogWithControllers<T>({
    required List<TextEditingController> controllers,
    required WidgetBuilder builder,
  }) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => _TextEditingControllerOwner(
        controllers: controllers,
        child: builder(dialogContext),
      ),
    );
  }

  Future<void> _loadUsers({int page = 0}) async {
    if (!widget.currentUser.canViewUsers) return;
    setState(() {
      _loadingUsers = true;
      _usersError = null;
    });
    try {
      final result = await widget.apiClient.fetchIamUsers(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        query: _searchController.text,
        page: page,
        size: 20,
      );
      if (!mounted) return;
      setState(() {
        _users = result.content;
        _usersPage = result.number;
        _usersTotalPages = result.totalPages;
        _usersTotalElements = result.totalElements;
        _loadingUsers = false;
      });
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _usersError = e.displayMessage;
        _loadingUsers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _usersError = e.toString();
        _loadingUsers = false;
      });
    }
  }

  Future<void> _loadRolesAndPermissions() async {
    if (!widget.currentUser.canViewRoles) return;
    setState(() {
      _loadingRoles = true;
      _rolesError = null;
    });
    try {
      final roles = await widget.apiClient.fetchIamRoles(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
      );
      final perms = await widget.apiClient.fetchAssignablePermissions(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
      );
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _assignablePermissions = perms;
        _loadingRoles = false;
      });
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _rolesError = e.displayMessage;
        _loadingRoles = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _rolesError = e.toString();
        _loadingRoles = false;
      });
    }
  }

  // ===========================================================================
  // DIALOGS DE USUÁRIOS
  // ===========================================================================

  Future<void> _showCreateUserDialog() async {
    final l10n = AppLocalizations.of(context);
    final nickCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String? selectedRoleId;
    String? dialogError;
    bool saving = false;

    final created = await _showDialogWithControllers<bool>(
      controllers: [nickCtrl, emailCtrl, passCtrl],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isNickValid = InputValidators.isValidNickname(nickCtrl.text);
          final isEmailValid = InputValidators.isValidEmail(emailCtrl.text);
          final isPassValid = InputValidators.isValidPassword(passCtrl.text);
          final canSubmit =
              isNickValid && isEmailValid && isPassValid && !saving;

          return AlertDialog(
            title: Text(l10n.iamCreateUserTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nickCtrl,
                    enabled: !saving,
                    maxLength: InputValidators.nicknameMaxLength,
                    decoration: InputDecoration(
                      labelText: l10n.nicknameLabel,
                      border: const OutlineInputBorder(),
                      errorText: nickCtrl.text.isNotEmpty && !isNickValid
                          ? l10n.nicknameInvalidError
                          : null,
                    ),
                    onChanged: (_) => setDialogState(() => dialogError = null),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    enabled: !saving,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.emailLabel,
                      border: const OutlineInputBorder(),
                      errorText: emailCtrl.text.isNotEmpty && !isEmailValid
                          ? l10n.emailInvalidError
                          : null,
                    ),
                    onChanged: (_) => setDialogState(() => dialogError = null),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    enabled: !saving,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.passwordLabel,
                      border: const OutlineInputBorder(),
                      errorText: passCtrl.text.isNotEmpty && !isPassValid
                          ? l10n.passwordInvalidError
                          : null,
                    ),
                    onChanged: (_) => setDialogState(() => dialogError = null),
                  ),
                  if (_roles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: selectedRoleId,
                      decoration: InputDecoration(
                        labelText: l10n.profileRoleLabel,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.defaultRoleOption),
                        ),
                        ..._roles.map(
                          (r) => DropdownMenuItem<String?>(
                            value: r.id,
                            child: Text('${r.name} (${r.code})'),
                          ),
                        ),
                      ],
                      onChanged: saving
                          ? null
                          : (val) => setDialogState(() => selectedRoleId = val),
                    ),
                  ],
                  if (dialogError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      dialogError!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: canSubmit
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.createIamUser(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            nickname: nickCtrl.text,
                            email: emailCtrl.text,
                            password: passCtrl.text,
                            roleId: selectedRoleId,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.displayMessage;
                          });
                        } catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.toString();
                          });
                        }
                      }
                    : null,
                child: Text(l10n.iamCreateAction),
              ),
            ],
          );
        },
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserCreatedSnack)));
      await _loadUsers(page: 0);
    }
  }

  Future<void> _showAssignRoleDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    if (_roles.isEmpty && widget.currentUser.canViewRoles) {
      await _loadRolesAndPermissions();
    }
    if (!mounted) return;

    final currentMatch = _roles.where((r) => r.code == user.role).firstOrNull;
    String? selectedRoleId = currentMatch?.id;
    bool saving = false;
    String? dialogError;

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.iamAssignRoleTitle(user.nickname)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String?>(
                initialValue: selectedRoleId,
                decoration: InputDecoration(
                  labelText: l10n.profileRoleLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.defaultRoleOption),
                  ),
                  ..._roles.map(
                    (r) => DropdownMenuItem<String?>(
                      value: r.id,
                      child: Text('${r.name} (${r.code})'),
                    ),
                  ),
                ],
                onChanged: saving
                    ? null
                    : (val) => setDialogState(() => selectedRoleId = val),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Text(
                  dialogError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: Text(l10n.cancelButton),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setDialogState(() {
                        saving = true;
                        dialogError = null;
                      });
                      try {
                        await widget.apiClient.assignUserRole(
                          baseUrl: widget.baseUrl,
                          authToken: widget.authToken,
                          userId: user.id,
                          roleId: selectedRoleId,
                        );
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } on ApiProblem catch (e) {
                        if (!ctx.mounted) return;
                        setDialogState(() {
                          saving = false;
                          dialogError = e.displayMessage;
                        });
                      }
                    },
              child: Text(l10n.saveButton),
            ),
          ],
        ),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleAssignedSnack)));
      await _loadUsers(page: _usersPage);
    }
  }

  Future<void> _showAdminRenameDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: user.nickname);
    bool saving = false;
    String? dialogError;

    final updated = await _showDialogWithControllers<bool>(
      controllers: [ctrl],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final valid = InputValidators.isValidNickname(ctrl.text);
          return AlertDialog(
            title: Text(l10n.iamAdminRenameTitle(user.nickname)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: ctrl,
                  enabled: !saving,
                  maxLength: InputValidators.nicknameMaxLength,
                  decoration: InputDecoration(
                    labelText: l10n.nicknameLabel,
                    border: const OutlineInputBorder(),
                    errorText: ctrl.text.isNotEmpty && !valid
                        ? l10n.nicknameInvalidError
                        : null,
                  ),
                  onChanged: (_) => setDialogState(() => dialogError = null),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: valid && !saving
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.adminChangeUserNickname(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            userId: user.id,
                            nickname: ctrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = _localizedNicknameRenameError(
                              l10n,
                              e,
                            );
                          });
                        } catch (_) {
                          setDialogState(() {
                            saving = false;
                            dialogError = l10n.iamRenameFailedError;
                          });
                        }
                      }
                    : null,
                child: Text(l10n.saveButton),
              ),
            ],
          );
        },
      ),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserRenamedSnack)));
      await _loadUsers(page: _usersPage);
    }
  }

  String _localizedNicknameRenameError(AppLocalizations l10n, ApiProblem e) {
    return switch (e.code) {
      'NICKNAME_ALREADY_IN_USE' => l10n.iamNicknameAlreadyInUseError,
      'NICKNAME_IN_QUARANTINE' => l10n.iamNicknameInQuarantineError,
      'NICKNAME_CHANGE_COOLDOWN' => l10n.iamNicknameCooldownError,
      'VALIDATION_ERROR' => l10n.iamNicknameValidationError,
      'FEATURE_DISABLED' => l10n.iamRenameFeatureDisabledError,
      'ACCESS_DENIED' => l10n.iamRenamePermissionDeniedError,
      'USER_NOT_FOUND' => l10n.iamRenameUserNotFoundError,
      _ => e.displayMessage,
    };
  }

  Future<void> _showAdminResetPasswordDialog(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    bool saving = false;
    String? dialogError;

    final updated = await _showDialogWithControllers<bool>(
      controllers: [ctrl],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final valid = InputValidators.isValidPassword(ctrl.text);
          return AlertDialog(
            title: Text(l10n.iamResetPasswordTitle(user.nickname)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: ctrl,
                  enabled: !saving,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.iamNewPasswordLabel,
                    border: const OutlineInputBorder(),
                    errorText: ctrl.text.isNotEmpty && !valid
                        ? l10n.passwordInvalidError
                        : null,
                  ),
                  onChanged: (_) => setDialogState(() => dialogError = null),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: valid && !saving
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.adminResetUserPassword(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            userId: user.id,
                            newPassword: ctrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.displayMessage;
                          });
                        }
                      }
                    : null,
                child: Text(l10n.saveButton),
              ),
            ],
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
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => FutureBuilder(
        future: widget.apiClient.fetchUserSessions(
          baseUrl: widget.baseUrl,
          authToken: widget.authToken,
          userId: user.id,
        ),
        builder: (ctx, snapshot) {
          return AlertDialog(
            title: Text(l10n.iamUserSessionsTitle(user.nickname)),
            content: SizedBox(
              width: 420,
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const SizedBox(
                      height: 80,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : snapshot.hasError
                  ? Text(
                      snapshot.error is ApiProblem
                          ? (snapshot.error as ApiProblem).displayMessage
                          : snapshot.error.toString(),
                    )
                  : (snapshot.data == null || snapshot.data!.isEmpty)
                  ? Text(l10n.sessionsEmptyMessage)
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: snapshot.data!.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, idx) {
                        final s = snapshot.data![idx];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            s.sessionId,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                          subtitle: Text(
                            '${l10n.sessionsLastAccessLabel}: ${s.lastAccessedTime.toLocal().toString().split('.').first}',
                            style: const TextStyle(fontSize: 11),
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              if (widget.currentUser.canRevokeUserSessions &&
                  snapshot.hasData &&
                  snapshot.data!.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    try {
                      final res = await widget.apiClient.revokeAllUserSessions(
                        baseUrl: widget.baseUrl,
                        authToken: widget.authToken,
                        userId: user.id,
                      );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.sessionsRevokedOthersSnack(res.revokedCount),
                            ),
                          ),
                        );
                      }
                    } on ApiProblem catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
                      }
                    }
                  },
                  child: Text(
                    l10n.iamRevokeAllUserSessionsAction,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.okButton),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteUser(UserProfile user) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.iamDeleteUserTitle(user.nickname)),
        content: Text(l10n.iamDeleteUserConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.iamDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.apiClient.deleteIamUser(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        userId: user.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamUserDeletedSnack)));
      await _loadUsers(page: _usersPage);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  // ===========================================================================
  // DIALOGS DE CARGOS
  // ===========================================================================

  Future<void> _showRoleFormDialog({RoleInfo? existingRole}) async {
    final l10n = AppLocalizations.of(context);
    final isEdit = existingRole != null;
    final codeCtrl = TextEditingController(text: existingRole?.code ?? '');
    final nameCtrl = TextEditingController(text: existingRole?.name ?? '');
    final descCtrl = TextEditingController(
      text: existingRole?.description ?? '',
    );
    final priorityCtrl = TextEditingController(
      text: '${existingRole?.priority ?? 10}',
    );
    final selectedPerms = <String>{...?existingRole?.assignablePermissions};
    bool saving = false;
    String? dialogError;

    final saved = await _showDialogWithControllers<bool>(
      controllers: [codeCtrl, nameCtrl, descCtrl, priorityCtrl],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final codeValid =
              isEdit || InputValidators.isValidRoleCode(codeCtrl.text);
          final nameTrimmed = nameCtrl.text.trim();
          final nameValid =
              nameTrimmed.length >= 2 && nameTrimmed.length <= 100;
          final priorityParsed = int.tryParse(priorityCtrl.text.trim());
          final priorityValid = priorityParsed != null;
          final canSave = codeValid && nameValid && priorityValid && !saving;

          return AlertDialog(
            title: Text(
              isEdit
                  ? l10n.iamEditRoleTitle(existingRole.code)
                  : l10n.iamCreateRoleTitle,
            ),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isEdit) ...[
                      TextField(
                        controller: codeCtrl,
                        enabled: !saving,
                        maxLength: InputValidators.roleCodeMaxLength,
                        decoration: InputDecoration(
                          labelText: l10n.iamRoleCodeLabel,
                          border: const OutlineInputBorder(),
                          errorText: codeCtrl.text.isNotEmpty && !codeValid
                              ? l10n.iamRoleCodeInvalidError
                              : null,
                        ),
                        onChanged: (_) =>
                            setDialogState(() => dialogError = null),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: nameCtrl,
                      enabled: !saving,
                      maxLength: 100,
                      decoration: InputDecoration(
                        labelText: l10n.iamRoleNameLabel,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) =>
                          setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      enabled: !saving,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText: l10n.iamRoleDescriptionLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: priorityCtrl,
                      enabled: !saving,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.iamRolePriorityLabel,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) =>
                          setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.iamRolePermissionsSection,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    ..._assignablePermissions.map(
                      (perm) => CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: selectedPerms.contains(perm),
                        title: Text(
                          perm,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                        onChanged: saving
                            ? null
                            : (checked) {
                                setDialogState(() {
                                  if (checked == true) {
                                    selectedPerms.add(perm);
                                  } else {
                                    selectedPerms.remove(perm);
                                  }
                                });
                              },
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: canSave
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          if (isEdit) {
                            await widget.apiClient.updateIamRole(
                              baseUrl: widget.baseUrl,
                              authToken: widget.authToken,
                              roleId: existingRole.id,
                              name: nameCtrl.text,
                              description: descCtrl.text,
                              priority: priorityParsed,
                              permissions: selectedPerms,
                            );
                          } else {
                            await widget.apiClient.createIamRole(
                              baseUrl: widget.baseUrl,
                              authToken: widget.authToken,
                              code: codeCtrl.text,
                              name: nameCtrl.text,
                              description: descCtrl.text,
                              priority: priorityParsed,
                              permissions: selectedPerms,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.displayMessage;
                          });
                        }
                      }
                    : null,
                child: Text(l10n.saveButton),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleSavedSnack)));
      await _loadRolesAndPermissions();
    }
  }

  Future<void> _confirmDeleteRole(RoleInfo role) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.iamDeleteRoleTitle(role.code)),
        content: Text(l10n.iamDeleteRoleConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.iamDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.apiClient.deleteIamRole(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        roleId: role.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.iamRoleDeletedSnack)));
      await _loadRolesAndPermissions();
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <Tab>[
      if (_showUsersTab) Tab(text: l10n.iamUsersTabLabel),
      if (_showRolesTab) Tab(text: l10n.iamRolesTabLabel),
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
            if (_showUsersTab) _buildUsersTab(l10n),
            if (_showRolesTab) _buildRolesTab(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTab(AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.iamSearchUsersHint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _loadUsers(page: 0),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.iamSearchAction,
                onPressed: () => _loadUsers(page: 0),
                icon: const Icon(Icons.search),
              ),
              if (widget.currentUser.canCreateUsers) ...[
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _showCreateUserDialog,
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(l10n.iamCreateAction),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _loadingUsers
              ? const Center(child: CircularProgressIndicator())
              : _usersError != null
              ? Center(child: Text(_usersError!))
              : RefreshIndicator(
                  onRefresh: () => _loadUsers(page: _usersPage),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: _users.length,
                    itemBuilder: (context, idx) {
                      final user = _users[idx];
                      final isAdmin = user.role == 'ADMIN';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  user.nickname,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  user.role,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                          subtitle: Text(user.email),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) {
                              switch (action) {
                                case 'role':
                                  _showAssignRoleDialog(user);
                                case 'rename':
                                  _showAdminRenameDialog(user);
                                case 'password':
                                  _showAdminResetPasswordDialog(user);
                                case 'sessions':
                                  _showUserSessionsDialog(user);
                                case 'history':
                                  NicknameHistoryDialog.show(
                                    context,
                                    apiClient: widget.apiClient,
                                    baseUrl: widget.baseUrl,
                                    authToken: widget.authToken,
                                    targetUserId: user.id,
                                  );
                                case 'delete':
                                  _confirmDeleteUser(user);
                              }
                            },
                            itemBuilder: (_) => [
                              if (widget.currentUser.canAssignUserRole)
                                PopupMenuItem(
                                  value: 'role',
                                  child: Text(l10n.iamMenuAssignRole),
                                ),
                              if (widget.currentUser.canRenameUsers)
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Text(l10n.iamMenuRenameUser),
                                ),
                              if (widget.currentUser.canResetUserPassword)
                                PopupMenuItem(
                                  value: 'password',
                                  child: Text(l10n.iamMenuResetPassword),
                                ),
                              if (widget.currentUser.canViewUserSessions)
                                PopupMenuItem(
                                  value: 'sessions',
                                  child: Text(l10n.iamMenuViewSessions),
                                ),
                              PopupMenuItem(
                                value: 'history',
                                child: Text(l10n.profileNicknameHistoryButton),
                              ),
                              if (widget.currentUser.canDeleteUsers && !isAdmin)
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    l10n.iamMenuDeleteUser,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        if (_usersTotalPages > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_usersPage + 1} / $_usersTotalPages ($_usersTotalElements)',
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _usersPage > 0
                          ? () => _loadUsers(page: _usersPage - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: _usersPage + 1 < _usersTotalPages
                          ? () => _loadUsers(page: _usersPage + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRolesTab(AppLocalizations l10n) {
    return Column(
      children: [
        if (widget.currentUser.canManageRoles)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _showRoleFormDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.iamCreateRoleTitle),
              ),
            ),
          ),
        Expanded(
          child: _loadingRoles
              ? const Center(child: CircularProgressIndicator())
              : _rolesError != null
              ? Center(child: Text(_rolesError!))
              : RefreshIndicator(
                  onRefresh: _loadRolesAndPermissions,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _roles.length,
                    itemBuilder: (context, idx) {
                      final role = _roles[idx];
                      final visiblePerms = role.assignablePermissions;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${role.name} (${role.code})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      'P:${role.priority}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                  ),
                                  if (role.system) ...[
                                    const SizedBox(width: 6),
                                    Chip(
                                      label: Text(
                                        l10n.iamSystemRoleBadge,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ],
                              ),
                              if (role.description != null &&
                                  role.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  role.description!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              if (visiblePerms.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: visiblePerms
                                      .map(
                                        (p) => Chip(
                                          label: Text(
                                            p,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              if (widget.currentUser.canManageRoles &&
                                  !role.isImmutable) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _showRoleFormDialog(
                                        existingRole: role,
                                      ),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                      ),
                                      label: Text(l10n.iamEditAction),
                                    ),
                                    if (!role.system)
                                      TextButton.icon(
                                        onPressed: () =>
                                            _confirmDeleteRole(role),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 16,
                                          color: Colors.redAccent,
                                        ),
                                        label: Text(
                                          l10n.iamDeleteAction,
                                          style: const TextStyle(
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _TextEditingControllerOwner extends StatefulWidget {
  final List<TextEditingController> controllers;
  final Widget child;

  const _TextEditingControllerOwner({
    required this.controllers,
    required this.child,
  });

  @override
  State<_TextEditingControllerOwner> createState() =>
      _TextEditingControllerOwnerState();
}

class _TextEditingControllerOwnerState
    extends State<_TextEditingControllerOwner> {
  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
