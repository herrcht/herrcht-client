import 'package:flutter/material.dart';

import '../../controllers/iam_staff_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';

class IamUsersTab extends StatelessWidget {
  final IamStaffController controller;
  final TextEditingController searchController;
  final ValueChanged<int> onLoadUsers;
  final VoidCallback onCreateUser;
  final ValueChanged<UserProfile> onAssignRole;
  final ValueChanged<UserProfile> onRenameUser;
  final ValueChanged<UserProfile> onResetPassword;
  final ValueChanged<UserProfile> onViewSessions;
  final ValueChanged<UserProfile> onDeleteUser;
  final ValueChanged<UserProfile> onViewHistory;

  const IamUsersTab({
    super.key,
    required this.controller,
    required this.searchController,
    required this.onLoadUsers,
    required this.onCreateUser,
    required this.onAssignRole,
    required this.onRenameUser,
    required this.onResetPassword,
    required this.onViewSessions,
    required this.onDeleteUser,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentUser = controller.currentUser;
    final users = controller.users;
    final usersPage = controller.usersPage;
    final usersTotalPages = controller.usersTotalPages;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: l10n.iamSearchUsersHint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => onLoadUsers(0),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.iamSearchAction,
                onPressed: () => onLoadUsers(0),
                icon: const Icon(Icons.search),
              ),
              if (currentUser.canCreateUsers) ...[
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onCreateUser,
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(l10n.iamCreateAction),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: controller.loadingUsers
              ? const Center(child: CircularProgressIndicator())
              : controller.usersError != null
              ? Center(child: Text(controller.usersError!))
              : RefreshIndicator(
                  onRefresh: () async => onLoadUsers(usersPage),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: users.length,
                    itemBuilder: (context, idx) {
                      final user = users[idx];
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
                          subtitle: user.email.trim().isNotEmpty
                              ? Text(user.email)
                              : null,
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) {
                              switch (action) {
                                case 'role':
                                  onAssignRole(user);
                                case 'rename':
                                  onRenameUser(user);
                                case 'password':
                                  onResetPassword(user);
                                case 'sessions':
                                  onViewSessions(user);
                                case 'history':
                                  onViewHistory(user);
                                case 'delete':
                                  onDeleteUser(user);
                              }
                            },
                            itemBuilder: (_) => [
                              if (currentUser.canAssignUserRole)
                                PopupMenuItem(
                                  value: 'role',
                                  child: Text(l10n.iamMenuAssignRole),
                                ),
                              if (currentUser.canRenameUsers)
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Text(l10n.iamMenuRenameUser),
                                ),
                              if (currentUser.canResetUserPassword)
                                PopupMenuItem(
                                  value: 'password',
                                  child: Text(l10n.iamMenuResetPassword),
                                ),
                              if (currentUser.canViewUserSessions)
                                PopupMenuItem(
                                  value: 'sessions',
                                  child: Text(l10n.iamMenuViewSessions),
                                ),
                              PopupMenuItem(
                                value: 'history',
                                child: Text(
                                  l10n.profileNicknameHistoryButton,
                                ),
                              ),
                              if (currentUser.canDeleteUsers && !isAdmin)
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
        if (usersTotalPages > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${usersPage + 1} / $usersTotalPages (${controller.usersTotalElements})',
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: usersPage > 0
                          ? () => onLoadUsers(usersPage - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      onPressed: usersPage + 1 < usersTotalPages
                          ? () => onLoadUsers(usersPage + 1)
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
}
