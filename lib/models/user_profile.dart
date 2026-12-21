class UserProfile {
  static const Set<String> hiddenConsolidatedPermissions = {
    'ROLE_ADMIN',
    'ROLE_PLAYER',
    'ROLE_MODERATOR',
  };

  final String id;
  final String nickname;
  final String email;
  final bool emailVerified;
  final DateTime? emailVerifiedAt;
  final String preferredLanguage;
  final String role;
  final List<String> permissions;
  final DateTime? nextNicknameChangeAt;
  final DateTime? createdAt;

  const UserProfile({
    required this.id,
    required this.nickname,
    required this.email,
    this.emailVerified = false,
    this.emailVerifiedAt,
    this.preferredLanguage = 'en',
    this.role = 'PLAYER',
    this.permissions = const [],
    this.nextNicknameChangeAt,
    this.createdAt,
  });

  /// Permissões granulares visíveis no cliente (sem ROLE_ADMIN / ROLE_PLAYER / ROLE_MODERATOR).
  List<String> get visibleGranularPermissions => permissions
      .where((p) => !hiddenConsolidatedPermissions.contains(p))
      .toList();

  bool hasPermission(String permission) => permissions.contains(permission);

  bool get canManageReports => hasPermission('MODERATION_REPORT_MANAGE');

  bool get canIssueSanctions => hasPermission('MODERATION_SANCTION_ISSUE');

  bool get canManageAppeals => hasPermission('MODERATION_APPEAL_MANAGE');

  bool get canSendSystemBroadcast =>
      hasPermission('MESSAGING_SYSTEM_BROADCAST');

  bool get canAccessStaffChat => hasPermission('CHAT_STAFF_ACCESS');

  // Permissões IAM granulares
  bool get canViewRoles => hasPermission('ROLE_VIEW');
  bool get canManageRoles => hasPermission('ROLE_MANAGE');
  bool get canViewUsers => hasPermission('USER_VIEW_DETAILS');
  bool get canCreateUsers => hasPermission('USER_CREATE');
  bool get canAssignUserRole => hasPermission('USER_ASSIGN_ROLE');
  bool get canRenameUsers => hasPermission('USER_RENAME_OVERRIDE');
  bool get canResetUserPassword => hasPermission('USER_PASSWORD_RESET');
  bool get canDeleteUsers => hasPermission('USER_DELETE');
  bool get canViewUserSessions => hasPermission('USER_VIEW_SESSIONS');
  bool get canRevokeUserSessions => hasPermission('USER_REVOKE_SESSIONS');

  bool get hasAnyModerationAccess =>
      canManageReports ||
      canIssueSanctions ||
      canManageAppeals ||
      canSendSystemBroadcast ||
      canAccessStaffChat;

  bool get hasAnyIamStaffAccess =>
      canViewRoles ||
      canManageRoles ||
      canViewUsers ||
      canCreateUsers ||
      canAssignUserRole ||
      canRenameUsers ||
      canResetUserPassword ||
      canDeleteUsers ||
      canViewUserSessions ||
      canRevokeUserSessions;

  bool get isStaff => hasAnyModerationAccess || hasAnyIamStaffAccess;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final parsedPerms = rawPerms is List
        ? rawPerms.map((e) => e.toString()).toList()
        : const <String>[];

    return UserProfile(
      id: json['id']?.toString() ?? '',
      nickname: json['nickname']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      emailVerified: json['emailVerified'] == true,
      emailVerifiedAt: json['emailVerifiedAt'] != null
          ? DateTime.tryParse(json['emailVerifiedAt'].toString())
          : null,
      preferredLanguage: json['preferredLanguage']?.toString() ?? 'en',
      role: json['role']?.toString() ?? 'PLAYER',
      permissions: parsedPerms,
      nextNicknameChangeAt: json['nextNicknameChangeAt'] != null
          ? DateTime.tryParse(json['nextNicknameChangeAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
