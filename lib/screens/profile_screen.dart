import 'package:flutter/material.dart';

import '../controllers/profile_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../widgets/nickname_history_dialog.dart';
import 'account_security_screen.dart';
import 'iam_staff_screen.dart';
import 'moderation_staff_screen.dart';
import 'my_sanctions_screen.dart';
import 'my_sessions_screen.dart';
import 'profile/edit_nickname_dialog.dart';
import 'profile/email_verification_banner.dart';
import 'profile/email_verification_code_dialog.dart';
import 'profile/profile_field.dart';
import 'profile/profile_identity_header.dart';
import 'account_language_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ServerEntry server;
  final HerrchtApiClient? apiClient;
  final Future<void> Function(ServerEntry updated) onServerUpdated;

  const ProfileScreen({
    super.key,
    required this.server,
    this.apiClient,
    required this.onServerUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final api = widget.apiClient ?? HerrchtApiClient();
    _controller = ProfileController(
      server: widget.server,
      api: api,
      onServerUpdated: widget.onServerUpdated,
    )..addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadProfile();
    }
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

  Future<void> _loadProfile() {
    return _controller.loadProfile(
      noActiveSessionMessage:
          AppLocalizations.of(context).noActiveSessionError,
    );
  }

  Future<void> _showEditNicknameDialog() async {
    final profile = _controller.profile;
    if (profile == null) return;

    final l10n = AppLocalizations.of(context);

    final updatedProfile = await showDialog<UserProfile>(
      context: context,
      builder: (_) => EditNicknameDialog(
        currentNickname: profile.nickname,
        l10n: l10n,
        onSave: _controller.updateNickname,
      ),
    );

    if (updatedProfile == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.nicknameUpdatedSnack(updatedProfile.nickname)),
      ),
    );
  }

  void _openNicknameHistory() {
    final profile = _controller.profile;
    final token = widget.server.authToken;
    if (profile == null || token == null || token.isEmpty) return;

    NicknameHistoryDialog.show(
      context,
      apiClient: _controller.api,
      baseUrl: widget.server.baseUrl,
      authToken: token,
      nextNicknameChangeAt: profile.nextNicknameChangeAt,
    );
  }

  void _openMySanctions() {
    final profile = _controller.profile;
    final token = widget.server.authToken;
    if (profile == null || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MySanctionsScreen(
          apiClient: _controller.api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          currentUserId: profile.id,
        ),
      ),
    );
  }

  void _openMySessions() {
    final token = widget.server.authToken;
    if (token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MySessionsScreen(
          apiClient: _controller.api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          onCurrentSessionRevoked: _logout,
        ),
      ),
    );
  }

  Future<void> _openAccountSecurity(AccountSecuritySection section) async {
    final profile = _controller.profile;
    if (profile == null || widget.server.authToken == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccountSecurityScreen(
          server: widget.server,
          profile: profile,
          apiClient: _controller.api,
          mailEnabled: _controller.mailEnabled,
          section: section,
          onProfileUpdated: _controller.applyAccountSecurityProfile,
          onPasswordChanged: _logout,
        ),
      ),
    );
  }

  Future<void> _openAccountLanguage() async {
    final profile = _controller.profile;
    if (profile == null || widget.server.authToken == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccountLanguageScreen(
          server: widget.server,
          profile: profile,
          apiClient: _controller.api,
          onProfileUpdated: _controller.applyAccountSecurityProfile,
        ),
      ),
    );
  }

  String _emailActionError(ApiProblem problem, AppLocalizations l10n) {
    switch (problem.code) {
      case 'RESEND_COOLDOWN_ACTIVE':
        return l10n.resendCooldownError;
      case 'NO_PENDING_EMAIL_VERIFICATION':
        return l10n.noPendingEmailVerificationError;
      case 'INVALID_SECURITY_TOKEN':
        return l10n.invalidSecurityCodeError;
      case 'SECURITY_TOKEN_EXPIRED':
        return l10n.securityCodeExpiredError;
      case 'SECURITY_TOKEN_EXHAUSTED':
        return l10n.securityCodeAttemptsExceededError;
      default:
        return l10n.securityRequestFailedError;
    }
  }

  void _showEmailActionMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendEmailVerification() async {
    final outcome = await _controller.sendEmailVerification();
    if (!mounted || outcome.status == EmailActionStatus.skipped) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (outcome.status) {
      EmailActionStatus.success => l10n.verificationCodeSentMessage,
      EmailActionStatus.problem => _emailActionError(outcome.problem!, l10n),
      EmailActionStatus.failed => l10n.securityRequestFailedError,
      EmailActionStatus.skipped => '',
    };
    _showEmailActionMessage(message);
  }

  Future<void> _confirmEmailVerification() async {
    if (!_controller.canPerformEmailAction) return;

    final code = await EmailVerificationCodeDialog.show(context);
    if (code == null || code.isEmpty || !mounted) return;

    final outcome = await _controller.confirmEmailVerification(code);
    if (!mounted || outcome.status == EmailActionStatus.skipped) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (outcome.status) {
      EmailActionStatus.success => l10n.emailVerifiedMessage,
      EmailActionStatus.problem => _emailActionError(outcome.problem!, l10n),
      EmailActionStatus.failed => l10n.securityRequestFailedError,
      EmailActionStatus.skipped => '',
    };
    _showEmailActionMessage(message);
  }

  void _openStaffModeration() {
    final profile = _controller.profile;
    final token = widget.server.authToken;
    if (profile == null ||
        token == null ||
        token.isEmpty ||
        !profile.hasAnyModerationAccess) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModerationStaffScreen(
          apiClient: _controller.api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  void _openIamStaff() {
    final profile = _controller.profile;
    final token = widget.server.authToken;
    if (profile == null ||
        token == null ||
        token.isEmpty ||
        !profile.hasAnyIamStaffAccess) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IamStaffScreen(
          apiClient: _controller.api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await _controller.logout();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = _controller.profile;
    final loading = _controller.loading;
    final error = _controller.error;
    final loggingOut = _controller.loggingOut;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.server.cachedName ?? l10n.playerProfileDefaultTitle,
        ),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: loading || loggingOut ? null : _loadProfile,
          ),
          IconButton(
            tooltip: l10n.logoutTooltip,
            icon: const Icon(Icons.logout),
            onPressed: loggingOut ? null : _logout,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_clock_outlined,
                                size: 48,
                                color: Colors.amber,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                error,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(l10n.backToInstancesButton),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _buildProfileCard(context, l10n, profile!),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    AppLocalizations l10n,
    UserProfile profile,
  ) {
    final loggingOut = _controller.loggingOut;
    final mailEnabled = _controller.mailEnabled;
    final emailActionBusy = _controller.emailActionBusy;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileIdentityHeader(
              l10n: l10n,
              profile: profile,
              editEnabled: !loggingOut,
              onEditNickname: _showEditNicknameDialog,
            ),
            if (mailEnabled && profile.email.isNotEmpty && !profile.emailVerified)
              ...[
              const SizedBox(height: 16),
              EmailVerificationBanner(
                l10n: l10n,
                busy: emailActionBusy,
                onSendEmail: _sendEmailVerification,
                onConfirmEmail: _confirmEmailVerification,
              ),
            ],
            const Divider(height: 32),
            ProfileField(
              label: l10n.accountIdLabel,
              value: profile.id,
            ),
            if (profile.role != 'PLAYER')
              ProfileField(
                label: l10n.profileRoleLabel,
                value: profile.role,
              ),
            ProfileField(
              label: l10n.instanceLabel,
              value: widget.server.baseUrl,
            ),
            ProfileField(
              label: l10n.createdAtLabel,
              value: profile.createdAt != null
                  ? profile.createdAt!
                      .toLocal()
                      .toString()
                      .split('.')
                      .first
                  : '-',
            ),
            const Divider(height: 28),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history),
              title: Text(l10n.profileNicknameHistoryButton),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openNicknameHistory,
            ),
            if (mailEnabled) 
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.translate_outlined),
                title: Text(l10n.accountLanguageTitle),
                subtitle: Text(profile.preferredLanguage),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openAccountLanguage,
              ),
            if (mailEnabled) 
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.alternate_email),
                title: Text(l10n.profileChangeEmailButton),
                subtitle: Text(
                  profile.emailVerified
                      ? l10n.emailVerifiedStatus
                      : profile.email.isNotEmpty
                          ? l10n.emailNotVerifiedStatus
                          : l10n.emailNotProvidedLabel,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openAccountSecurity(
                  AccountSecuritySection.email,
                ),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_reset),
              title: Text(l10n.profileChangePasswordButton),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openAccountSecurity(
                AccountSecuritySection.password,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.devices_outlined),
              title: Text(l10n.profileSessionsButton),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openMySessions,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.gavel_outlined),
              title: Text(l10n.profileMySanctionsButton),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openMySanctions,
            ),
            if (profile.hasAnyModerationAccess)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.shield_outlined),
                title: Text(
                  l10n.profileStaffModerationButton,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openStaffModeration,
              ),
            if (profile.hasAnyIamStaffAccess)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.admin_panel_settings_outlined,
                ),
                title: Text(l10n.profileIamStaffButton),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openIamStaff,
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: loggingOut ? null : _logout,
                icon: loggingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.logout),
                label: Text(l10n.endSessionButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
