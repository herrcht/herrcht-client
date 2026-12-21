import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/auth_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import '../utils/naming_and_password_validator.dart';
import 'auth/login_form.dart';
import 'auth/password_recovery_dialog.dart';
import 'auth/register_form.dart';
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
  late final AuthController _controller;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _loginNicknameCtrl;
  final _loginPasswordCtrl = TextEditingController();

  final _registerNicknameCtrl = TextEditingController();
  final _registerEmailCtrl = TextEditingController();
  final _registerPasswordCtrl = TextEditingController();
  final _registerConfirmPasswordCtrl = TextEditingController();

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = AuthController(
      api: widget.apiClient ?? HerrchtApiClient(),
      storage: widget.storage ?? ServerStorage(),
      server: widget.server,
      status: widget.status,
    )..addListener(_onControllerChanged);
    _loginNicknameCtrl = TextEditingController(
      text: widget.server.lastLoginNickname ?? '',
    );
    _loadGlobalRegisterDefaults();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _loginNicknameCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _registerNicknameCtrl.dispose();
    _registerEmailCtrl.dispose();
    _registerPasswordCtrl.dispose();
    _registerConfirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadGlobalRegisterDefaults() async {
    final defaults = await _controller.loadGlobalIdentityDefaults();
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

  bool get _isRegisterMode =>
      _controller.registrationEnabled && _controller.isRegisterMode;

  /// Valida em tempo real se o formulário ativo está apto a ser enviado ao backend.
  bool get _isCurrentFormValid {
    if (_isRegisterMode) {
      return _controller.isRegisterFormValid(
        nickname: _registerNicknameCtrl.text,
        email: _registerEmailCtrl.text,
        password: _registerPasswordCtrl.text,
        confirmPassword: _registerConfirmPasswordCtrl.text,
      );
    }
    return _controller.isLoginFormValid(
      nickname: _loginNicknameCtrl.text,
      password: _loginPasswordCtrl.text,
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_isCurrentFormValid || _controller.submitting) return;

    setState(() => _errorMessage = null);

    final registerMode = _isRegisterMode;
    final result = await _controller.submit(
      registerMode: registerMode,
      nickname: registerMode
          ? _registerNicknameCtrl.text
          : _loginNicknameCtrl.text,
      email: registerMode ? _registerEmailCtrl.text : null,
      password: registerMode
          ? _registerPasswordCtrl.text
          : _loginPasswordCtrl.text,
      preferredLanguage: Localizations.localeOf(context).toLanguageTag(),
    );
    if (!mounted) return;

    if (result.fieldConflict) {
      _formKey.currentState?.validate();
    } else if (result.problem != null) {
      setState(() => _errorMessage = _localizeAuthError(result.problem!));
    } else if (result.rawError != null) {
      setState(() => _errorMessage = result.rawError.toString());
    } else if (result.success) {
      await _finishAuthentication(
        result.token!,
        usedNickname: result.usedNickname ?? '',
        usedEmail: result.usedEmail,
      );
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
          apiClient: _controller.api,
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
      builder: (_) => PasswordRecoveryDialog(
        api: _controller.api,
        baseUrl: widget.server.baseUrl,
        initialEmail: initialEmail,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registrationAllowed = _controller.registrationEnabled;
    final submitting = _controller.submitting;
    final canSubmit = !submitting && _isCurrentFormValid;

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
                        onSelectionChanged: submitting
                            ? null
                            : (selection) {
                                setState(() => _errorMessage = null);
                                _controller.setRegisterMode(selection.first);
                              },
                      ),
                    const SizedBox(height: 20),
                    if (_isRegisterMode)
                      AuthRegisterForm(
                        l10n: l10n,
                        nicknameController: _registerNicknameCtrl,
                        emailController: _registerEmailCtrl,
                        passwordController: _registerPasswordCtrl,
                        confirmPasswordController: _registerConfirmPasswordCtrl,
                        passwordStrength: _controller.passwordStrength,
                        enabled: !submitting,
                        mailEnabled: widget.status.mailEnabled,
                        isNicknameTaken: _controller.isRegisterNicknameTaken,
                        isEmailTaken: _controller.isRegisterEmailTaken,
                        onNicknameChanged: (value) {
                          _controller.updateRegisterNickname(value);
                          setState(() {});
                        },
                        onEmailChanged: (value) {
                          _controller.updateRegisterEmail(value);
                          setState(() {});
                        },
                        onPasswordChanged: (value) {
                          _controller.updatePasswordStrength(value);
                          if (_registerConfirmPasswordCtrl.text.isNotEmpty) {
                            _formKey.currentState?.validate();
                          }
                        },
                        onConfirmChanged: () => setState(() {}),
                        onSubmitted: () => canSubmit ? _submit() : null,
                        nicknameValidator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return l10n.nicknameLengthError;
                          }
                          if (!InputValidators.isValidNickname(trimmed)) {
                            return l10n.nicknameInvalidError;
                          }
                          if (_controller.isRegisterNicknameTaken(trimmed)) {
                            return l10n.nicknameAlreadyInUseError;
                          }
                          return null;
                        },
                        emailValidator: (value) {
                          if (!InputValidators.isValidOptionalEmail(
                            value ?? '',
                          )) {
                            return l10n.invalidEmailError;
                          }
                          if (_controller.isRegisterEmailTaken(value ?? '')) {
                            return l10n.emailAlreadyInUseError;
                          }
                          return null;
                        },
                        passwordValidator: (value) {
                          if (!InputValidators.isValidPassword(value ?? '')) {
                            return l10n.passwordLengthError;
                          }
                          return null;
                        },
                        confirmPasswordValidator: (value) {
                          if ((value ?? '').isEmpty) {
                            return l10n.confirmPasswordRequiredError;
                          }
                          if (value != _registerPasswordCtrl.text) {
                            return l10n.passwordsDoNotMatchError;
                          }
                          return null;
                        },
                      )
                    else
                      AuthLoginForm(
                        l10n: l10n,
                        nicknameController: _loginNicknameCtrl,
                        passwordController: _loginPasswordCtrl,
                        enabled: !submitting,
                        showForgotPassword: widget.status.mailEnabled,
                        onNicknameChanged: (_) => setState(() {}),
                        onPasswordChanged: (_) => setState(() {}),
                        onSubmitted: () => canSubmit ? _submit() : null,
                        onForgotPassword: _showPasswordRecoveryDialog,
                        nicknameValidator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return l10n.nicknameLengthError;
                          }
                          if (!InputValidators.isValidNickname(trimmed)) {
                            return l10n.nicknameInvalidError;
                          }
                          return null;
                        },
                        passwordValidator: (value) {
                          if ((value ?? '').isEmpty) {
                            return l10n.passwordRequiredError;
                          }
                          return null;
                        },
                      ),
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
                      child: submitting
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
