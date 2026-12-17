import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import '../utils/naming_and_password_validator.dart';
import '../widgets/password_fields.dart';
import 'colony_screen.dart';

class AuthScreen extends StatefulWidget {
  final ServerEntry server;
  final ServerStatus status;
  final HerrchtApiClient? apiClient;
  final ServerStorage? storage;
  final Future<void> Function(ServerEntry updated) onServerUpdated;

  const AuthScreen({
    super.key,
    required this.server,
    required this.status,
    this.apiClient,
    this.storage,
    required this.onServerUpdated,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late final HerrchtApiClient _api;
  late final ServerStorage _storage;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _loginNicknameCtrl;
  final _loginPasswordCtrl = TextEditingController();

  final _registerNicknameCtrl = TextEditingController();
  final _registerEmailCtrl = TextEditingController();
  final _registerPasswordCtrl = TextEditingController();
  final _registerConfirmPasswordCtrl = TextEditingController();

  PasswordStrengthResult _passwordStrength =
      InputValidators.evaluatePasswordStrength('');

  bool _isRegisterMode = false;
  bool _submitting = false;
  String? _errorMessage;

  /// Valores rejeitados pelo backend por conflito (409), comparados de forma normalizada.
  String? _takenEmailNormalized;
  String? _takenNicknameNormalized;

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? HerrchtApiClient();
    _storage = widget.storage ?? ServerStorage();
    _loginNicknameCtrl = TextEditingController(
      text: widget.server.lastLoginNickname ?? '',
    );
    _loadGlobalRegisterDefaults();
  }

  Future<void> _loadGlobalRegisterDefaults() async {
    final defaults = await _storage.loadGlobalIdentityDefaults();
    if (!mounted) return;
    setState(() {
      if (_loginNicknameCtrl.text.isEmpty && defaults.nickname.isNotEmpty) {
        _loginNicknameCtrl.text = defaults.nickname;
      }
      if (_registerNicknameCtrl.text.isEmpty && defaults.nickname.isNotEmpty) {
        _registerNicknameCtrl.text = defaults.nickname;
      }
      if (widget.status.mailEnabled &&
          _registerEmailCtrl.text.isEmpty &&
          defaults.email.isNotEmpty) {
        _registerEmailCtrl.text = defaults.email;
      }
    });
  }

  @override
  void dispose() {
    _loginNicknameCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _registerNicknameCtrl.dispose();
    _registerEmailCtrl.dispose();
    _registerPasswordCtrl.dispose();
    _registerConfirmPasswordCtrl.dispose();
    super.dispose();
  }

  String _normalizeEmail(String raw) => raw.trim().toLowerCase();
  String _normalizeNickname(String raw) => raw.trim().toLowerCase();

  bool get _isRegisterEmailTaken {
    if (_takenEmailNormalized == null) return false;
    final current = _normalizeEmail(_registerEmailCtrl.text);
    return current.isNotEmpty && current == _takenEmailNormalized;
  }

  bool get _isRegisterNicknameTaken {
    if (_takenNicknameNormalized == null) return false;
    return _normalizeNickname(_registerNicknameCtrl.text) ==
        _takenNicknameNormalized;
  }

  /// Valida em tempo real se o formulário ativo está apto a ser enviado ao backend.
  bool get _isCurrentFormValid {
    if (_isRegisterMode) {
      final nickname = _registerNicknameCtrl.text.trim();
      final email = _registerEmailCtrl.text.trim();
      final password = _registerPasswordCtrl.text;
      final confirm = _registerConfirmPasswordCtrl.text;

      if (!InputValidators.isValidNickname(nickname)) return false;
      if (_isRegisterNicknameTaken) return false;
      if (widget.status.mailEnabled &&
          !InputValidators.isValidOptionalEmail(email)) {
        return false;
      }
      if (widget.status.mailEnabled && _isRegisterEmailTaken) return false;
      if (!InputValidators.isValidPassword(password)) return false;
      if (confirm.isEmpty || confirm != password) return false;
      return true;
    } else {
      final nickname = _loginNicknameCtrl.text.trim();
      final password = _loginPasswordCtrl.text;

      if (!InputValidators.isValidNickname(nickname)) return false;
      if (password.isEmpty) return false;
      return true;
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_isCurrentFormValid || _submitting) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      if (_isRegisterMode && widget.status.registrationEnabled) {
        final nickname = _registerNicknameCtrl.text.trim();
        final email = widget.status.mailEnabled
            ? _registerEmailCtrl.text.trim()
            : '';
        final password = _registerPasswordCtrl.text;

        await _api.register(
          baseUrl: widget.server.baseUrl,
          nickname: nickname,
          email: email.isEmpty ? null : email,
          password: password,
          preferredLanguage: Localizations.localeOf(context).toLanguageTag(),
        );

        await _storage.saveGlobalIdentityDefaults(
          nickname: nickname,
          email: email,
        );

        final token = await _api.login(
          baseUrl: widget.server.baseUrl,
          nickname: nickname,
          password: password,
        );

        await _finishAuthentication(
          token,
          usedNickname: nickname,
          usedEmail: email.isEmpty ? null : email,
        );
      } else {
        final nickname = _loginNicknameCtrl.text.trim();
        final token = await _api.login(
          baseUrl: widget.server.baseUrl,
          nickname: nickname,
          password: _loginPasswordCtrl.text,
        );

        await _finishAuthentication(
          token,
          usedNickname: nickname,
        );
      }
    } on ApiProblem catch (e) {
      if (!mounted) return;
      if (_isRegisterMode && e.code == 'EMAIL_ALREADY_IN_USE') {
        setState(() {
          _takenEmailNormalized = _normalizeEmail(_registerEmailCtrl.text);
        });
        _formKey.currentState?.validate();
      } else if (_isRegisterMode && e.code == 'NICKNAME_ALREADY_IN_USE') {
        setState(() {
          _takenNicknameNormalized =
              _normalizeNickname(_registerNicknameCtrl.text);
        });
        _formKey.currentState?.validate();
      } else {
        setState(() => _errorMessage = _localizeAuthError(e));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String _localizeAuthError(ApiProblem problem) {
    final l10n = AppLocalizations.of(context);
    switch (problem.code) {
      case 'REGISTRATION_DISABLED':
        return l10n.registrationDisabledError;
      case 'INVALID_CREDENTIALS':
        return l10n.invalidCredentialsError;
      case 'NICKNAME_IN_QUARANTINE':
        return l10n.nicknameInQuarantineError;
      case 'ACCOUNT_BANNED':
        final ban = RegExp(
          r'Your account is suspended\s*\((.+?)\)\.\s*Reason:\s*(.+)$',
          caseSensitive: false,
        ).firstMatch(problem.detail);
        final banType = ban?.group(1)?.trim();
        final reason = ban?.group(2)?.trim();
        return banType == null || reason == null || reason.isEmpty
            ? l10n.accountSuspendedError
            : l10n.accountSuspendedWithReasonError(banType, reason);
      case 'VALIDATION_ERROR':
        for (final entry in problem.fieldErrors.entries) {
          switch (entry.key.toLowerCase()) {
            case 'nickname':
              return l10n.nicknameInvalidError;
            case 'email':
              return l10n.invalidEmailError;
            case 'password':
              return l10n.passwordLengthError;
          }
        }
        return l10n.requestValidationError;
      default:
        return problem.displayMessage;
    }
  }

  Future<void> _finishAuthentication(
    String token, {
    required String usedNickname,
    String? usedEmail,
  }) async {
    TextInput.finishAutofillContext(shouldSave: true);

    final updated = widget.server.copyWith(
      cachedName: widget.status.serverName,
      authToken: token,
      lastLoginNickname: usedNickname,
      lastLoginEmail: usedEmail,
    );
    await widget.onServerUpdated(updated);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ColonyScreen(
          server: updated,
          apiClient: _api,
          onServerUpdated: widget.onServerUpdated,
        ),
      ),
    );
  }

  Future<void> _showPasswordRecoveryDialog() async {
    final initialEmail = _registerEmailCtrl.text.trim().isNotEmpty
        ? _registerEmailCtrl.text.trim()
        : widget.server.lastLoginEmail ?? '';
    await showDialog<void>(
      context: context,
      builder: (_) => _PasswordRecoveryDialog(
        api: _api,
        baseUrl: widget.server.baseUrl,
        initialEmail: initialEmail,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registrationAllowed = widget.status.registrationEnabled;
    if (!registrationAllowed && _isRegisterMode) {
      _isRegisterMode = false;
    }

    final canSubmit = !_submitting && _isCurrentFormValid;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.status.serverName),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.server.baseUrl,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (registrationAllowed)
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(l10n.signInTabLabel),
                            icon: const Icon(Icons.login),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(l10n.registerTabLabel),
                            icon: const Icon(Icons.person_add_outlined),
                          ),
                        ],
                        selected: {_isRegisterMode},
                        onSelectionChanged: _submitting
                            ? null
                            : (selection) {
                                setState(() {
                                  _isRegisterMode = selection.first;
                                  _errorMessage = null;
                                });
                              },
                      ),
                    const SizedBox(height: 20),
                    if (_isRegisterMode) ...[
                      TextFormField(
                        controller: _registerNicknameCtrl,
                        enabled: !_submitting,
                        autofillHints: const [
                          AutofillHints.nickname,
                          AutofillHints.username,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.nicknameLabel,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.badge_outlined),
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          setState(() {
                            if (_takenNicknameNormalized != null &&
                                _normalizeNickname(value) !=
                                    _takenNicknameNormalized) {
                              _takenNicknameNormalized = null;
                            }
                          });
                        },
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return l10n.nicknameLengthError;
                          }
                          if (!InputValidators.isValidNickname(trimmed)) {
                            return l10n.nicknameInvalidError;
                          }
                          if (_isRegisterNicknameTaken) {
                            return l10n.nicknameAlreadyInUseError;
                          }
                          return null;
                        },
                      ),
                      if (widget.status.mailEnabled) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _registerEmailCtrl,
                          enabled: !_submitting,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: l10n.emailOptionalLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            setState(() {
                              if (_takenEmailNormalized != null &&
                                  _normalizeEmail(value) !=
                                      _takenEmailNormalized) {
                                _takenEmailNormalized = null;
                              }
                            });
                          },
                          validator: (value) {
                            if (!InputValidators.isValidOptionalEmail(
                              value ?? '',
                            )) {
                              return l10n.invalidEmailError;
                            }
                            if (_isRegisterEmailTaken) {
                              return l10n.emailAlreadyInUseError;
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 14),
                      HoldToPeekPasswordField(
                        controller: _registerPasswordCtrl,
                        labelText: l10n.passwordLabel,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          setState(() {
                            _passwordStrength =
                                InputValidators.evaluatePasswordStrength(value);
                          });
                          if (_registerConfirmPasswordCtrl.text.isNotEmpty) {
                            _formKey.currentState?.validate();
                          }
                        },
                        validator: (value) {
                          final v = value ?? '';
                          if (!InputValidators.isValidPassword(v)) {
                            return l10n.passwordLengthError;
                          }
                          return null;
                        },
                      ),
                      PasswordStrengthIndicator(result: _passwordStrength),
                      const SizedBox(height: 14),
                      HoldToPeekPasswordField(
                        controller: _registerConfirmPasswordCtrl,
                        labelText: l10n.confirmPasswordLabel,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => canSubmit ? _submit() : null,
                        validator: (value) {
                          if ((value ?? '').isEmpty) {
                            return l10n.confirmPasswordRequiredError;
                          }
                          if (value != _registerPasswordCtrl.text) {
                            return l10n.passwordsDoNotMatchError;
                          }
                          return null;
                        },
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _loginNicknameCtrl,
                        enabled: !_submitting,
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.nickname,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.nicknameLabel,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.badge_outlined),
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return l10n.nicknameLengthError;
                          }
                          if (!InputValidators.isValidNickname(trimmed)) {
                            return l10n.nicknameInvalidError;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      HoldToPeekPasswordField(
                        controller: _loginPasswordCtrl,
                        labelText: l10n.passwordLabel,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => canSubmit ? _submit() : null,
                        validator: (value) {
                          final v = value ?? '';
                          if (v.isEmpty) {
                            return l10n.passwordRequiredError;
                          }
                          return null;
                        },
                      ),
                      if (widget.status.mailEnabled)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _submitting
                                ? null
                                : _showPasswordRecoveryDialog,
                            child: Text(l10n.forgotPasswordButton),
                          ),
                        ),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.redAccent.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: canSubmit ? _submit : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isRegisterMode
                                  ? l10n.createAccountButton
                                  : l10n.signInTabLabel,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordRecoveryDialog extends StatefulWidget {
  final HerrchtApiClient api;
  final String baseUrl;
  final String initialEmail;

  const _PasswordRecoveryDialog({
    required this.api,
    required this.baseUrl,
    required this.initialEmail,
  });

  @override
  State<_PasswordRecoveryDialog> createState() =>
      _PasswordRecoveryDialogState();
}

class _PasswordRecoveryDialogState extends State<_PasswordRecoveryDialog> {
  late final TextEditingController _emailCtrl;
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _codeRequested = false;
  bool _busy = false;
  bool _completed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    final l10n = AppLocalizations.of(context);
    if (!InputValidators.isValidEmail(_emailCtrl.text)) {
      setState(() => _error = l10n.invalidEmailError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.requestPasswordReset(
        baseUrl: widget.baseUrl,
        email: _emailCtrl.text,
      );
      if (!mounted) return;
      setState(() => _codeRequested = true);
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _error = _recoveryError(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.resetPassword(
        baseUrl: widget.baseUrl,
        email: _emailCtrl.text,
        code: _codeCtrl.text,
        newPassword: _passwordCtrl.text,
      );
      if (!mounted) return;
      setState(() => _completed = true);
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _error = _recoveryError(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(_completed
          ? l10n.passwordResetCompleteTitle
          : l10n.passwordRecoveryTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_completed)
              Text(l10n.passwordResetCompleteMessage)
            else ...[
              TextField(
                controller: _emailCtrl,
                enabled: !_busy && !_codeRequested,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_codeRequested) ...[
                const SizedBox(height: 12),
                Text(l10n.passwordRecoveryNeutralMessage),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeCtrl,
                  enabled: !_busy,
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
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(_completed ? l10n.closeButton : l10n.cancelButton),
        ),
        if (!_completed)
          FilledButton(
            onPressed: _busy
                ? null
                : (_codeRequested ? _resetPassword : _requestCode),
            child: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_codeRequested
                    ? l10n.resetPasswordButton
                    : l10n.sendRecoveryCodeButton),
          ),
      ],
    );
  }
}
