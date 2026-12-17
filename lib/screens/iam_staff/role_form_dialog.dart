import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/role_info.dart';
import '../../utils/naming_and_password_validator.dart';

typedef RoleFormSaveCallback = Future<void> Function({
  required String code,
  required String name,
  required String description,
  required int priority,
  required Set<String> permissions,
});

class RoleFormDialog extends StatefulWidget {
  final RoleInfo? existingRole;
  final List<String> assignablePermissions;
  final RoleFormSaveCallback onSave;

  const RoleFormDialog({
    super.key,
    this.existingRole,
    required this.assignablePermissions,
    required this.onSave,
  });

  @override
  State<RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<RoleFormDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priorityCtrl;
  late final Set<String> _selectedPerms;
  String? _dialogError;
  bool _saving = false;

  bool get _isEdit => widget.existingRole != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRole;
    _codeCtrl = TextEditingController(text: existing?.code ?? '');
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _descCtrl = TextEditingController(text: existing?.description ?? '');
    _priorityCtrl = TextEditingController(text: '${existing?.priority ?? 10}');
    _selectedPerms = <String>{...?existing?.assignablePermissions};
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priorityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(int? priorityParsed) async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onSave(
        code: _codeCtrl.text,
        name: _nameCtrl.text,
        description: _descCtrl.text,
        priority: priorityParsed!,
        permissions: _selectedPerms,
      );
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
    final isEdit = _isEdit;
    final existingRole = widget.existingRole;
    final codeValid =
        isEdit || InputValidators.isValidRoleCode(_codeCtrl.text);
    final nameTrimmed = _nameCtrl.text.trim();
    final nameValid = nameTrimmed.length >= 2 && nameTrimmed.length <= 100;
    final priorityParsed = int.tryParse(_priorityCtrl.text.trim());
    final priorityValid = priorityParsed != null;
    final canSave = codeValid && nameValid && priorityValid && !_saving;

    return AlertDialog(
      title: Text(
        isEdit
            ? l10n.iamEditRoleTitle(existingRole!.code)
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
                  controller: _codeCtrl,
                  enabled: !_saving,
                  maxLength: InputValidators.roleCodeMaxLength,
                  decoration: InputDecoration(
                    labelText: l10n.iamRoleCodeLabel,
                    border: const OutlineInputBorder(),
                    errorText: _codeCtrl.text.isNotEmpty && !codeValid
                        ? l10n.iamRoleCodeInvalidError
                        : null,
                  ),
                  onChanged: (_) => setState(() => _dialogError = null),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: _nameCtrl,
                enabled: !_saving,
                maxLength: 100,
                decoration: InputDecoration(
                  labelText: l10n.iamRoleNameLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _dialogError = null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                enabled: !_saving,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: l10n.iamRoleDescriptionLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _priorityCtrl,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.iamRolePriorityLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _dialogError = null),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.iamRolePermissionsSection,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              ...widget.assignablePermissions.map(
                (perm) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _selectedPerms.contains(perm),
                  title: Text(
                    perm,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                  onChanged: _saving
                      ? null
                      : (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedPerms.add(perm);
                            } else {
                              _selectedPerms.remove(perm);
                            }
                          });
                        },
                ),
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
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: canSave ? () => _submit(priorityParsed) : null,
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
