import 'package:flutter/material.dart';

import '../../controllers/iam_staff_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/role_info.dart';

class IamRolesTab extends StatelessWidget {
  final IamStaffController controller;
  final VoidCallback onCreateRole;
  final ValueChanged<RoleInfo> onEditRole;
  final ValueChanged<RoleInfo> onDeleteRole;
  final Future<void> Function() onRefresh;

  const IamRolesTab({
    super.key,
    required this.controller,
    required this.onCreateRole,
    required this.onEditRole,
    required this.onDeleteRole,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentUser = controller.currentUser;
    final roles = controller.roles;

    return Column(
      children: [
        if (currentUser.canManageRoles)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: onCreateRole,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.iamCreateRoleTitle),
              ),
            ),
          ),
        Expanded(
          child: controller.loadingRoles
              ? const Center(child: CircularProgressIndicator())
              : controller.rolesError != null
              ? Center(child: Text(controller.rolesError!))
              : RefreshIndicator(
                  onRefresh: onRefresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: roles.length,
                    itemBuilder: (context, idx) {
                      final role = roles[idx];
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
                              if (currentUser.canManageRoles &&
                                  !role.isImmutable) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => onEditRole(role),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                      ),
                                      label: Text(l10n.iamEditAction),
                                    ),
                                    if (!role.system)
                                      TextButton.icon(
                                        onPressed: () => onDeleteRole(role),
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
