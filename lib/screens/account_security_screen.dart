import 'package:flutter/material.dart';

import '../controllers/account_security_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import 'account_security/email_security_card.dart';
import 'account_security/password_security_card.dart';
import 'account_security/unlink_email_dialog.dart';
import '../utils/naming_and_password_validator.dart';

enum AccountSecuritySection { email, password }

class AccountSecurityScreen extends StatefulWidget {
  final ServerEntry server;
  final UserProfile profile;
  final HerrchtApiClient apiClient;
  final bool mailEnabled;
  final AccountSecuritySection section;
  final Future<void> Function(UserProfile profile) onProfileUpdated;
  final Future<void> Function() onPasswordChanged;

  const AccountSecurityScreen({
    super.key,
    required this.server,
    required this.profile,
    required this.apiClient,
    required this.mailEnabled,
    required this.section,
    required this.onProfileUpdated,
    required this.onPasswordChanged,
  });

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  late final AccountSecurityController _controller;
  late final TextEditingController _emailCtrl;
  final _passwordFormKey = GlobalKey<FormState>();
  final _emailCurrentPasswordCtrl = TextEditingController();
  final _removePasswordCtrl = TextEditingController();
  final _emailCodeCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmNewPasswordCtrl = TextEditingController();
  final _passwordCodeCtrl = TextEditingController();
  late PasswordStrengthResult _newPasswordStrength;
  String? _emailMessage;
  String? _emailError;
  String? _passwordMessage;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController();
    _newPasswordStrength = InputValidators.evaluatePasswordStrength('');
    _controller = AccountSecurityController(
      server: widget.server,
      api: widget.apiClient,
      mailEnabled: widget.mailEnabled,
      initialProfile: widget.profile,
      onProfileUpdated: widget.onProfileUpdated,
    )..addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _emailCtrl.dispose();
    _emailCurrentPasswordCtrl.dispose();
    _removePasswordCtrl.dispose();
    _emailCodeCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmNewPasswordCtrl.dispose();
    _passwordCodeCtrl.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  String _localizeProblem(ApiProblem problem, AppLocalizations l10n) {
    switch (problem.code) {
      case 'EMAIL_ALREADY_IN_USE':
        return l10n.emailAlreadyInUseError;
      case 'INVALID_CREDENTIALS':
        return l10n.invalidCredentialsError;
      case 'RESEND_COOLDOWN_ACTIVE':
        return l10n.resendCooldownError;
      case 'NO_PENDING_EMAIL_VERIFICATION':
        return l10n.noPendingEmailVerificationError;
      case 'EMAIL_NOT_LINKED':
        return l10n.noEmailLinkedError;
      case 'VERIFIED_EMAIL_REQUIRED':
        return l10n.verifiedEmailRequiredError;
      case 'PASSWORD_VERIFICATION_CODE_REQUIRED':
        return l10n.passwordVerificationCodeRequiredError;
      case 'PASSWORD_UNCHANGED':
        return l10n.passwordUnchangedError;
      case 'INVALID_SECURITY_TOKEN':
        return l10n.invalidSecurityCodeError;
      case 'SECURITY_TOKEN_EXPIRED':
        return l10n.securityCodeExpiredError;
      case 'SECURITY_TOKEN_EXHAUSTED':
        return l10n.securityCodeAttemptsExceededError;
      case 'MAIL_DELIVERY_DISABLED':
        return l10n.mailDeliveryDisabledError;
      case 'VALIDATION_ERROR':
        return l10n.requestValidationError;
      default:
        return l10n.securityRequestFailedError;
    }
  }

  String _validationMessage(
    AccountSecurityValidation validation,
    AppLocalizations l10n,
  ) {
    return switch (validation) {
      AccountSecurityValidation.invalidEmail => l10n.invalidEmailError,
      AccountSecurityValidation.passwordRequired => l10n.passwordRequiredError,
      AccountSecurityValidation.securityCodeRequired =>
        l10n.securityCodeRequiredError,
      AccountSecurityValidation.passwordTooShort => l10n.passwordLengthError,
      AccountSecurityValidation.passwordsDoNotMatch =>
        l10n.passwordsDoNotMatchError,
      AccountSecurityValidation.invalidSecurityCodeFormat => l10n.invalidSecurityCodeError
    };
  }

  String? _noticeMessage(
    AccountSecurityNotice? notice,
    AppLocalizations l10n, {
    String? email,
  }) {
    return switch (notice) {
      AccountSecurityNotice.verificationCodeSentToEmail =>
        l10n.verificationCodeSentTo(email ?? ''),
      AccountSecurityNotice.verificationCodeSent =>
        l10n.verificationCodeSentMessage,
      AccountSecurityNotice.emailVerified => l10n.emailVerifiedMessage,
      AccountSecurityNotice.emailUnlinked => l10n.emailUnlinkedMessage,
      AccountSecurityNotice.passwordChangeWithoutEmailCode =>
        l10n.passwordChangeWithoutEmailCodeMessage,
      null => null,
    };
  }

  Future<void> _requestEmailChange() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _emailError = null;
      _emailMessage = null;
    });
    final result = await _controller.requestEmailChange(
      email: _emailCtrl.text,
      currentPassword: _emailCurrentPasswordCtrl.text,
    );
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }

    switch (result.status) {
      case AccountSecurityResultStatus.success:
        _emailCurrentPasswordCtrl.clear();
        setState(() {
          _emailMessage = _noticeMessage(
            result.notice,
            l10n,
            email: result.email,
          );
          _emailError = null;
        });
      case AccountSecurityResultStatus.validation:
        setState(() {
          _emailError = _validationMessage(result.validation!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.problem:
        setState(() {
          _emailError = _localizeProblem(result.problem!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _emailError = l10n.securityRequestFailedError;
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }

  Future<void> _resendEmailCode() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _emailError = null;
      _emailMessage = null;
    });
    final result = await _controller.resendEmailCode();
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }
    switch (result.status) {
      case AccountSecurityResultStatus.success:
        setState(() {
          _emailMessage = _noticeMessage(result.notice, l10n);
          _emailError = null;
        });
      case AccountSecurityResultStatus.validation:
        setState(() {
          _emailError = _validationMessage(result.validation!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.problem:
        setState(() {
          _emailError = _localizeProblem(result.problem!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _emailError = l10n.securityRequestFailedError;
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }

  Future<void> _confirmEmail() async {
    final l10n = AppLocalizations.of(context);
    final code = _emailCodeCtrl.text;
    if (code.trim().isNotEmpty) {
      setState(() {
        _emailError = null;
        _emailMessage = null;
      });
    }
    final result = await _controller.confirmEmail(code: code);
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }
    if (result.status == AccountSecurityResultStatus.validation) {
      setState(() {
        _emailError = _validationMessage(result.validation!, l10n);
      });
      return;
    }
    switch (result.status) {
      case AccountSecurityResultStatus.success:
        _emailCodeCtrl.clear();
        _emailCtrl.clear();
        setState(() {
          _emailMessage = _noticeMessage(result.notice, l10n);
          _emailError = null;
        });
      case AccountSecurityResultStatus.problem:
        setState(() {
          _emailError = _localizeProblem(result.problem!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _emailError = l10n.securityRequestFailedError;
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.validation:
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }

  Future<void> _unlinkEmail() async {
    final l10n = AppLocalizations.of(context);
    final shouldUnlink = await UnlinkEmailConfirmDialog.show(context);
    if (shouldUnlink != true || !mounted) return;
    setState(() {
      _emailError = null;
      _emailMessage = null;
    });
    final result = await _controller.unlinkEmail(
      currentPassword: _removePasswordCtrl.text,
    );
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }
    switch (result.status) {
      case AccountSecurityResultStatus.success:
        _removePasswordCtrl.clear();
        setState(() {
          _emailMessage = _noticeMessage(result.notice, l10n);
          _emailError = null;
        });
      case AccountSecurityResultStatus.problem:
        setState(() {
          _emailError = _localizeProblem(result.problem!, l10n);
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _emailError = l10n.securityRequestFailedError;
          _emailMessage = null;
        });
      case AccountSecurityResultStatus.validation:
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }

  Future<void> _requestPasswordCode() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _passwordError = null;
      _passwordMessage = null;
    });
    final result = await _controller.requestPasswordCode();
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }
    switch (result.status) {
      case AccountSecurityResultStatus.success:
        setState(() {
          _passwordMessage = _noticeMessage(result.notice, l10n);
          _passwordError = null;
        });
      case AccountSecurityResultStatus.problem:
        setState(() {
          _passwordError = _localizeProblem(result.problem!, l10n);
          _passwordMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _passwordError = l10n.securityRequestFailedError;
          _passwordMessage = null;
        });
      case AccountSecurityResultStatus.validation:
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }

  Future<void> _changePassword() async {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final result = await _controller.changePassword(
      currentPassword: _currentPasswordCtrl.text,
      newPassword: _newPasswordCtrl.text,
      confirmNewPassword: _confirmNewPasswordCtrl.text,
      verificationCode: _passwordCodeCtrl.text,
    );
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }
    if (result.status == AccountSecurityResultStatus.validation) {
      setState(() {
        _passwordError = _validationMessage(result.validation!, l10n);
      });
      return;
    }
    switch (result.status) {
      case AccountSecurityResultStatus.success:
        Navigator.of(context).pop();
        await widget.onPasswordChanged();
      case AccountSecurityResultStatus.problem:
        setState(() {
          _passwordError = _localizeProblem(result.problem!, l10n);
          _passwordMessage = null;
        });
      case AccountSecurityResultStatus.failure:
        setState(() {
          _passwordError = l10n.securityRequestFailedError;
          _passwordMessage = null;
        });
      case AccountSecurityResultStatus.validation:
      case AccountSecurityResultStatus.skipped:
        return;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = _controller.profile;
    final canSubmitPassword =
    _currentPasswordCtrl.text.isNotEmpty &&
    InputValidators.isValidPassword(_newPasswordCtrl.text) &&
    _confirmNewPasswordCtrl.text == _newPasswordCtrl.text;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSecurityTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
              children: [
                if (widget.mailEnabled &&
                    widget.section == AccountSecuritySection.email)
                  EmailSecurityCard(
                    l10n: l10n,
                    profile: profile,
                    emailController: _emailCtrl,
                    currentPasswordController: _emailCurrentPasswordCtrl,
                    codeController: _emailCodeCtrl,
                    removePasswordController: _removePasswordCtrl,
                    busy: _controller.emailBusy,
                    codeAvailable: _controller.emailCodeAvailable,
                    message: _emailMessage,
                    error: _emailError,
                    onRequestEmailChange: _requestEmailChange,
                    onResendCode: _resendEmailCode,
                    onConfirmEmail: _confirmEmail,
                    onUnlinkEmail: _unlinkEmail,
                  ),
                if (widget.section == AccountSecuritySection.password)
                  PasswordSecurityCard(
                    l10n: l10n,
                    profile: profile,
                    mailEnabled: widget.mailEnabled,
                    formKey: _passwordFormKey,
                    currentPasswordController: _currentPasswordCtrl,
                    newPasswordController: _newPasswordCtrl,
                    confirmNewPasswordController: _confirmNewPasswordCtrl,
                    codeController: _passwordCodeCtrl,
                    passwordStrength: _newPasswordStrength,
                    busy: _controller.passwordBusy,
                    canSubmit: canSubmitPassword,
                    codeRequired: _controller.passwordCodeRequired,
                    codeAvailable: _controller.passwordCodeAvailable,
                    message: _passwordMessage,
                    error: _passwordError,
                    onRequestCode: _requestPasswordCode,
                    onChangePassword: _changePassword,
                    onNewPasswordChanged: (value) {
                      setState(() {
                        _passwordError = null;
                        _newPasswordStrength = InputValidators.evaluatePasswordStrength(value);
                      });
                    },
                    onConfirmPasswordChanged: () {
                      setState(() => _passwordError = null);
                    },
                    newPasswordValidator: (value) {
                      final v = value ?? '';
                      if (!InputValidators.isValidPassword(v)) {
                        return l10n.passwordLengthError;
                      }
                      return null;
                    },
                    confirmPasswordValidator: (value) {
                      final v = value ?? '';
                      if (v.isEmpty) return l10n.passwordRequiredError;
                      if (v != _newPasswordCtrl.text) return l10n.passwordsDoNotMatchError;
                      return null;
                    },
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
