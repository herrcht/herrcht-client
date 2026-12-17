import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/naming_and_password_validator.dart';
import '../widgets/password_fields.dart';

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
  late UserProfile _profile;
  late final TextEditingController _emailCtrl;
  final _emailCurrentPasswordCtrl = TextEditingController();
  final _removePasswordCtrl = TextEditingController();
  final _emailCodeCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmNewPasswordCtrl = TextEditingController();
  final _passwordCodeCtrl = TextEditingController();
  bool _emailBusy = false;
  bool _passwordBusy = false;
  bool _emailCodeAvailable = false;
  bool _passwordCodeRequired = false;
  bool _passwordCodeAvailable = false;
  String? _emailMessage;
  String? _emailError;
  String? _passwordMessage;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _emailCtrl = TextEditingController();
    _emailCodeAvailable = _profile.email.isNotEmpty && !_profile.emailVerified;
  }

  @override
  void dispose() {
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

  String? get _token => widget.server.authToken;

  Future<void> _applyProfile(UserProfile profile) async {
    _profile = profile;
    await widget.onProfileUpdated(profile);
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

  Future<void> _requestEmailChange() async {
    final l10n = AppLocalizations.of(context);
    if (!InputValidators.isValidEmail(_emailCtrl.text)) {
      setState(() {
        _emailError = l10n.invalidEmailError;
        _emailMessage = null;
      });
      return;
    }
    if (_profile.emailVerified && _emailCurrentPasswordCtrl.text.isEmpty) {
      setState(() {
        _emailError = l10n.passwordRequiredError;
        _emailMessage = null;
      });
      return;
    }
    setState(() {
      _emailBusy = true;
      _emailError = null;
      _emailMessage = null;
    });
    try {
      await widget.apiClient.updateEmail(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
        email: _emailCtrl.text,
        currentPassword: _emailCurrentPasswordCtrl.text,
      );
      if (!mounted) return;
      _emailCurrentPasswordCtrl.clear();
      setState(() {
        _emailCodeAvailable = true;
        _emailMessage = l10n.verificationCodeSentTo(_emailCtrl.text.trim());
      });
      if (!_profile.emailVerified) {
        await _loadProfile();
      }
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _emailError = _localizeProblem(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _emailError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _resendEmailCode() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _emailBusy = true;
      _emailError = null;
      _emailMessage = null;
    });
    try {
      await widget.apiClient.resendEmailVerification(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
      );
      if (!mounted) return;
      setState(() {
        _emailCodeAvailable = true;
        _emailMessage = l10n.verificationCodeSentMessage;
      });
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _emailError = _localizeProblem(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _emailError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _confirmEmail() async {
    final l10n = AppLocalizations.of(context);
    if (_emailCodeCtrl.text.trim().isEmpty) {
      setState(() => _emailError = l10n.securityCodeRequiredError);
      return;
    }
    setState(() {
      _emailBusy = true;
      _emailError = null;
      _emailMessage = null;
    });
    try {
      final updated = await widget.apiClient.confirmEmailVerification(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
        code: _emailCodeCtrl.text,
      );
      if (!mounted) return;
      _emailCodeCtrl.clear();
      _emailCtrl.clear();
      _emailMessage = l10n.emailVerifiedMessage;
      _emailCodeAvailable = false;
      await _applyProfile(updated);
      if (mounted) setState(() {});
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _emailError = _localizeProblem(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _emailError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _unlinkEmail() async {
    final l10n = AppLocalizations.of(context);
    final shouldUnlink = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.unlinkEmailConfirmTitle),
        content: Text(l10n.unlinkEmailConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.unlinkEmailButton),
          ),
        ],
      ),
    );
    if (shouldUnlink != true || !mounted) return;
    setState(() {
      _emailBusy = true;
      _emailError = null;
      _emailMessage = null;
    });
    try {
      final updated = await widget.apiClient.unlinkEmail(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
        currentPassword: _removePasswordCtrl.text,
      );
      if (!mounted) return;
      _removePasswordCtrl.clear();
      _emailCodeAvailable = false;
      _emailMessage = l10n.emailUnlinkedMessage;
      await _applyProfile(updated);
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _emailError = _localizeProblem(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _emailError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await widget.apiClient.fetchMe(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
      );
      await _applyProfile(profile);
    } catch (_) {}
  }

  Future<void> _requestPasswordCode() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _passwordBusy = true;
      _passwordError = null;
      _passwordMessage = null;
    });
    try {
      await widget.apiClient.requestPasswordChangeCode(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
      );
      if (!mounted) return;
      setState(() {
        _passwordCodeRequired = true;
        _passwordCodeAvailable = true;
        _passwordMessage = l10n.verificationCodeSentMessage;
      });
    } on ApiProblem catch (e) {
      if (!mounted) return;
      if (e.code == 'RESEND_COOLDOWN_ACTIVE') {
        setState(() {
          _passwordCodeRequired = true;
          _passwordCodeAvailable = true;
          _passwordError = _localizeProblem(e, l10n);
        });
      } else if (e.code == 'MAIL_DELIVERY_DISABLED') {
        setState(() {
          _passwordCodeRequired = false;
          _passwordCodeAvailable = false;
          _passwordMessage = l10n.passwordChangeWithoutEmailCodeMessage;
        });
      } else {
        setState(() => _passwordError = _localizeProblem(e, l10n));
      }
    } catch (_) {
      if (mounted) setState(() => _passwordError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _passwordBusy = false);
    }
  }

  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context);
    if (_currentPasswordCtrl.text.isEmpty) {
      setState(() => _passwordError = l10n.passwordRequiredError);
      return;
    }
    if (!InputValidators.isValidPassword(_newPasswordCtrl.text)) {
      setState(() => _passwordError = l10n.passwordLengthError);
      return;
    }
    if (_newPasswordCtrl.text != _confirmNewPasswordCtrl.text) {
      setState(() => _passwordError = l10n.passwordsDoNotMatchError);
      return;
    }
    setState(() {
      _passwordBusy = true;
      _passwordError = null;
      _passwordMessage = null;
    });
    try {
      await widget.apiClient.changePassword(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
        currentPassword: _currentPasswordCtrl.text,
        newPassword: _newPasswordCtrl.text,
        verificationCode: _passwordCodeCtrl.text,
      );
      if (mounted) Navigator.of(context).pop();
      await widget.onPasswordChanged();
    } on ApiProblem catch (e) {
      if (mounted) setState(() => _passwordError = _localizeProblem(e, l10n));
    } catch (_) {
      if (mounted) setState(() => _passwordError = l10n.securityRequestFailedError);
    } finally {
      if (mounted) setState(() => _passwordBusy = false);
    }
  }

  Future<void> _updateLanguage(String? value) async {
    if (value == null || value == _profile.preferredLanguage) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _emailBusy = true);
    try {
      final profile = await widget.apiClient.updatePreferredLanguage(
        baseUrl: widget.server.baseUrl,
        authToken: _token ?? '',
        preferredLanguage: value,
      );
      await _applyProfile(profile);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.accountLanguageUpdatedMessage)),
        );
      }
    } on ApiProblem catch (e) {
      if (!mounted) return;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_localizeProblem(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = _profile.preferredLanguage.toLowerCase().startsWith('pt')
        ? 'pt'
        : 'en';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSecurityTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.mailEnabled &&
                  widget.section == AccountSecuritySection.email)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.emailAccountSectionTitle,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(_profile.email.isEmpty
                          ? l10n.emailNotProvidedLabel
                          : _profile.email),
                      const SizedBox(height: 4),
                      Text(_profile.emailVerified
                          ? l10n.emailVerifiedStatus
                          : l10n.emailNotVerifiedStatus),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _emailCtrl,
                        enabled: !_emailBusy,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: l10n.emailLabel,
                          hintText: l10n.newEmailHint,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      if (_profile.emailVerified) ...[
                        const SizedBox(height: 12),
                        HoldToPeekPasswordField(
                          controller: _emailCurrentPasswordCtrl,
                          labelText: l10n.currentPasswordLabel,
                          autofillHints: const [AutofillHints.password],
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _emailBusy ? null : _requestEmailChange,
                        child: Text(_profile.emailVerified
                            ? l10n.requestEmailChangeButton
                            : l10n.linkEmailButton),
                      ),
                      if (_emailCodeAvailable || _profile.emailVerified) ...[
                        const Divider(height: 28),
                        TextField(
                          controller: _emailCodeCtrl,
                          enabled: !_emailBusy,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.securityCodeLabel,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: _emailBusy ? null : _resendEmailCode,
                              child: Text(l10n.resendCodeButton),
                            ),
                            FilledButton(
                              onPressed: _emailBusy ? null : _confirmEmail,
                              child: Text(l10n.confirmEmailButton),
                            ),
                          ],
                        ),
                      ],
                      if (_profile.email.isNotEmpty) ...[
                        const Divider(height: 28),
                        if (_profile.emailVerified)
                          HoldToPeekPasswordField(
                            controller: _removePasswordCtrl,
                            labelText: l10n.currentPasswordLabel,
                            autofillHints: const [AutofillHints.password],
                          ),
                        OutlinedButton.icon(
                          onPressed: _emailBusy ? null : _unlinkEmail,
                          icon: const Icon(Icons.link_off),
                          label: Text(l10n.unlinkEmailButton),
                        ),
                      ],
                      if (_emailMessage != null) ...[
                        const SizedBox(height: 10),
                        Text(_emailMessage!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.primary)),
                      ],
                      if (_emailError != null) ...[
                        const SizedBox(height: 10),
                        Text(_emailError!,
                            style: const TextStyle(color: Colors.redAccent)),
                      ],
                    ],
                  ),
                ),
              ),
              if (widget.section == AccountSecuritySection.password) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.changePasswordTitle,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      if (widget.mailEnabled && _profile.emailVerified)
                        OutlinedButton.icon(
                          onPressed: _passwordBusy ? null : _requestPasswordCode,
                          icon: const Icon(Icons.mark_email_read_outlined),
                          label: Text(l10n.sendPasswordCodeButton),
                        ),
                      if (_passwordMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(_passwordMessage!),
                      ],
                      const SizedBox(height: 12),
                      HoldToPeekPasswordField(
                        controller: _currentPasswordCtrl,
                        labelText: l10n.currentPasswordLabel,
                        autofillHints: const [AutofillHints.password],
                      ),
                      const SizedBox(height: 12),
                      HoldToPeekPasswordField(
                        controller: _newPasswordCtrl,
                        labelText: l10n.newPasswordLabel,
                        autofillHints: const [AutofillHints.newPassword],
                      ),
                      const SizedBox(height: 12),
                      HoldToPeekPasswordField(
                        controller: _confirmNewPasswordCtrl,
                        labelText: l10n.confirmPasswordLabel,
                        autofillHints: const [AutofillHints.newPassword],
                      ),
                      if (_passwordCodeRequired ||
                          (_profile.emailVerified && _passwordCodeAvailable)) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordCodeCtrl,
                          enabled: !_passwordBusy,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.securityCodeLabel,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _passwordBusy ? null : _changePassword,
                        child: Text(l10n.changePasswordButton),
                      ),
                      if (_passwordError != null) ...[
                        const SizedBox(height: 10),
                        Text(_passwordError!,
                            style: const TextStyle(color: Colors.redAccent)),
                      ],
                    ],
                  ),
                ),
              ),
              ],
              if (widget.mailEnabled &&
                  widget.section == AccountSecuritySection.email) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.accountLanguageTitle,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(l10n.accountLanguageSubtitle),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: language,
                        decoration: InputDecoration(
                          labelText: l10n.accountLanguageTitle,
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(l10n.languageEnglish),
                          ),
                          DropdownMenuItem(
                            value: 'pt',
                            child: Text(l10n.languagePortuguese),
                          ),
                        ],
                        onChanged: _emailBusy ? null : _updateLanguage,
                      ),
                    ],
                  ),
                ),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
