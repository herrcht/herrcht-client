import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/role_info.dart';
import '../../models/user_profile.dart';

typedef AssignRoleCallback = Future<void> Function({String? roleId});

class AssignRoleDialog extends StatefulWidget {
  final UserProfile user;
  final List<RoleInfo> roles;
  final AssignRoleCallback onAssign;

  const AssignRoleDialog({
    super.key,
    required this.user,
    required this.roles,
    required this.onAssign,
  });

  @override
  State<AssignRoleDialog> createState() => _AssignRoleDialogState();
}

class _AssignRoleDialogState extends State<AssignRoleDialog> {
  String? _selectedRoleId;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final currentMatch = widget.roles
        .where((r) => r.code == widget.user.role)
        .firstOrNull;
    _selectedRoleId = currentMatch?.id;
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onAssign(roleId: _selectedRoleId);
      if (mounted) Navigator.pop(context, true);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = e.displayMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.iamAssignRoleTitle(widget.user.nickname)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String?>(
            initialValue: _selectedRoleId,
            decoration: InputDecoration(
              labelText: l10n.profileRoleLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.defaultRoleOption),
              ),
              ...widget.roles.map(
                (r) => DropdownMenuItem<String?>(
                  value: r.id,
                  child: Text('${r.name} (${r.code})'),
                ),
              ),
            ],
            onChanged: _saving
                ? null
                : (val) => setState(() => _selectedRoleId = val),
          ),
          if (_dialogError != null) ...[
            const SizedBox(height: 10),
            Text(
              _dialogError!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
