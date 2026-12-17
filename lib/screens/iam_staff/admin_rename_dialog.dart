import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/user_profile.dart';
import '../../utils/naming_and_password_validator.dart';

typedef RenameUserCallback = Future<void> Function({required String nickname});

class AdminRenameDialog extends StatefulWidget {
  final UserProfile user;
  final RenameUserCallback onRename;

  const AdminRenameDialog({
    super.key,
    required this.user,
    required this.onRename,
  });

  @override
  State<AdminRenameDialog> createState() => _AdminRenameDialogState();
}

class _AdminRenameDialogState extends State<AdminRenameDialog> {
  late final TextEditingController _ctrl;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.user.nickname);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _localizedError(AppLocalizations l10n, ApiProblem e) {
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

  Future<void> _submit(AppLocalizations l10n) async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onRename(nickname: _ctrl.text);
      if (mounted) Navigator.pop(context, true);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = _localizedError(l10n, e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = l10n.iamRenameFailedError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = InputValidators.isValidNickname(_ctrl.text);
    return AlertDialog(
      title: Text(l10n.iamAdminRenameTitle(widget.user.nickname)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            enabled: !_saving,
            maxLength: InputValidators.nicknameMaxLength,
            decoration: InputDecoration(
              labelText: l10n.nicknameLabel,
              border: const OutlineInputBorder(),
              errorText: _ctrl.text.isNotEmpty && !valid
                  ? l10n.nicknameInvalidError
                  : null,
            ),
            onChanged: (_) => setState(() => _dialogError = null),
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
          onPressed: valid && !_saving ? () => _submit(l10n) : null,
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
