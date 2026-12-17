import 'package:flutter/material.dart';

import '../../controllers/password_recovery_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../services/herrcht_api_client.dart';
import '../../utils/naming_and_password_validator.dart';
import '../../widgets/password_fields.dart';

class PasswordRecoveryDialog extends StatefulWidget {
  final HerrchtApiClient api;
  final String baseUrl;
  final String initialEmail;

  const PasswordRecoveryDialog({
    super.key,
    required this.api,
    required this.baseUrl,
    required this.initialEmail,
  });

  @override
  State<PasswordRecoveryDialog> createState() => _PasswordRecoveryDialogState();
}

class _PasswordRecoveryDialogState extends State<PasswordRecoveryDialog> {
  late final PasswordRecoveryController _controller;
  late final TextEditingController _emailCtrl;
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = PasswordRecoveryController(
      api: widget.api,
      baseUrl: widget.baseUrl,
    )..addListener(_onControllerChanged);
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  String _recoveryError(ApiProblem problem, AppLocalizations l10n) {
    switch (problem.code) {
      case 'INVALID_SECURITY_TOKEN':
        return l10n.invalidSecurityCodeError;
      case 'SECURITY_TOKEN_EXPIRED':
        return l10n.securityCodeExpiredError;
      case 'SECURITY_TOKEN_EXHAUSTED':
        return l10n.securityCodeAttemptsExceededError;
      case 'VALIDATION_ERROR':
        return l10n.requestValidationError;
      default:
        return l10n.securityRequestFailedError;
    }
  }

  Future<void> _requestCode() async {
    final l10n = AppLocalizations.of(context);
    if (!InputValidators.isValidEmail(_emailCtrl.text)) {
      setState(() => _error = l10n.invalidEmailError);
      return;
    }
    setState(() => _error = null);
    final ok = await _controller.requestCode(_emailCtrl.text);
    if (!mounted || ok) return;
    setState(() {
      final problem = _controller.problem;
      _error = problem != null
          ? _recoveryError(problem, l10n)
          : l10n.securityRequestFailedError;
    });
  }

  Future<void> _resetPassword() async {
    final l10n = AppLocalizations.of(context);
    if (_codeCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.securityCodeRequiredError);
      return;
    }
    if (!InputValidators.isValidPassword(_passwordCtrl.text)) {
      setState(() => _error = l10n.passwordLengthError);
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = l10n.passwordsDoNotMatchError);
      return;
    }
    setState(() => _error = null);
    final ok = await _controller.resetPassword(
      email: _emailCtrl.text,
      code: _codeCtrl.text,
      newPassword: _passwordCtrl.text,
    );
    if (!mounted || ok) return;
    setState(() {
      final problem = _controller.problem;
      _error = problem != null
          ? _recoveryError(problem, l10n)
          : l10n.securityRequestFailedError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = _controller.busy;
    final codeRequested = _controller.codeRequested;
    final completed = _controller.completed;
    return AlertDialog(
      title: Text(
        completed
            ? l10n.passwordResetCompleteTitle
            : l10n.passwordRecoveryTitle,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (completed)
              Text(l10n.passwordResetCompleteMessage)
            else ...[
              TextField(
                controller: _emailCtrl,
                enabled: !busy && !codeRequested,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (codeRequested) ...[
                const SizedBox(height: 12),
                Text(l10n.passwordRecoveryNeutralMessage),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeCtrl,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.securityCodeLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                HoldToPeekPasswordField(
                  controller: _passwordCtrl,
                  labelText: l10n.newPasswordLabel,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 12),
                HoldToPeekPasswordField(
                  controller: _confirmCtrl,
                  labelText: l10n.confirmPasswordLabel,
                  autofillHints: const [AutofillHints.newPassword],
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: Text(completed ? l10n.closeButton : l10n.cancelButton),
        ),
        if (!completed)
          FilledButton(
            onPressed: busy
                ? null
                : (codeRequested ? _resetPassword : _requestCode),
            child: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    codeRequested
                        ? l10n.resetPasswordButton
                        : l10n.sendRecoveryCodeButton,
                  ),
          ),
      ],
    );
  }
}
