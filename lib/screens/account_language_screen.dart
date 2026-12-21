import 'package:flutter/material.dart';

import '../controllers/account_language_controller.dart';
import '../controllers/account_security_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import './account_language/account_language_card.dart';

class AccountLanguageScreen extends StatefulWidget {
  final ServerEntry server;
  final UserProfile profile;
  final HerrchtApiClient apiClient;
  final Future<void> Function(UserProfile profile) onProfileUpdated;

  const AccountLanguageScreen({
    super.key,
    required this.server,
    required this.profile,
    required this.apiClient,
    required this.onProfileUpdated,
  });

  @override
  State<AccountLanguageScreen> createState() => _AccountLanguageScreenState();
}

class _AccountLanguageScreenState extends State<AccountLanguageScreen> {
  late final AccountLanguageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AccountLanguageController(
      server: widget.server,
      api: widget.apiClient,
      initialProfile: widget.profile,
      onProfileUpdated: widget.onProfileUpdated,
    )..addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  String _localizeProblem(ApiProblem problem, AppLocalizations l10n) {
    return switch (problem.code) {
      'VALIDATION_ERROR' => l10n.requestValidationError,
      _ => l10n.securityRequestFailedError,
    };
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

  Future<void> _updateLanguage(String? value) async {
    final l10n = AppLocalizations.of(context);
    final result = await _controller.updateLanguage(value);
    if (!mounted || result.status == AccountSecurityResultStatus.skipped) {
      return;
    }

    final message = switch (result.status) {
      AccountSecurityResultStatus.success => l10n.accountLanguageUpdatedMessage,
      AccountSecurityResultStatus.problem =>
        _localizeProblem(result.problem!, l10n),
      AccountSecurityResultStatus.failure => l10n.securityRequestFailedError,
      AccountSecurityResultStatus.validation =>
        _validationMessage(result.validation!, l10n),
      AccountSecurityResultStatus.skipped => '',
    };
    if (message.isEmpty) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = _controller.profile;
    final language = profile.preferredLanguage.toLowerCase().startsWith('pt')
        ? 'pt'
        : 'en';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountLanguageTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: [
                AccountLanguageCard(
                  l10n: l10n,
                  language: language,
                  busy: _controller.busy,
                  onChanged: _updateLanguage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}