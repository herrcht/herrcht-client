import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/role_info.dart';
import '../../utils/naming_and_password_validator.dart';

typedef CreateUserCallback = Future<void> Function({
  required String nickname,
  required String email,
  required String password,
  String? roleId,
});

class CreateUserDialog extends StatefulWidget {
  final List<RoleInfo> roles;
  final CreateUserCallback onCreate;

  const CreateUserDialog({
    super.key,
    required this.roles,
    required this.onCreate,
  });

  @override
  State<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<CreateUserDialog> {
  final _nickCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _selectedRoleId;
  String? _dialogError;
  bool _saving = false;

  @override
  void dispose() {
    _nickCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onCreate(
        nickname: _nickCtrl.text,
        email: _emailCtrl.text,
        password: _passCtrl.text,
        roleId: _selectedRoleId,
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = e.displayMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNickValid = InputValidators.isValidNickname(_nickCtrl.text);
    final isEmailValid = InputValidators.isValidOptionalEmail(_emailCtrl.text);
    final isPassValid = InputValidators.isValidPassword(_passCtrl.text);
    final canSubmit = isNickValid && isEmailValid && isPassValid && !_saving;

    return AlertDialog(
      title: Text(l10n.iamCreateUserTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nickCtrl,
              enabled: !_saving,
              maxLength: InputValidators.nicknameMaxLength,
              decoration: InputDecoration(
                labelText: l10n.nicknameLabel,
                border: const OutlineInputBorder(),
                errorText: _nickCtrl.text.isNotEmpty && !isNickValid
                    ? l10n.nicknameInvalidError
                    : null,
              ),
              onChanged: (_) => setState(() => _dialogError = null),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              enabled: !_saving,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.emailOptionalLabel,
                border: const OutlineInputBorder(),
                errorText: _emailCtrl.text.isNotEmpty && !isEmailValid
                    ? l10n.emailInvalidError
                    : null,
              ),
              onChanged: (_) => setState(() => _dialogError = null),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passCtrl,
              enabled: !_saving,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                border: const OutlineInputBorder(),
                errorText: _passCtrl.text.isNotEmpty && !isPassValid
                    ? l10n.passwordInvalidError
                    : null,
              ),
              onChanged: (_) => setState(() => _dialogError = null),
            ),
            if (widget.roles.isNotEmpty) ...[
              const SizedBox(height: 12),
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
            ],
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
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: canSubmit ? _submit : null,
          child: Text(l10n.iamCreateAction),
        ),
      ],
    );
  }
}
