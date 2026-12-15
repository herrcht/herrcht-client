import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/naming_and_password_validator.dart';
import '../widgets/nickname_history_dialog.dart';
import '../widgets/player_avatar.dart';
import 'iam_staff_screen.dart';
import 'moderation_staff_screen.dart';
import 'my_sanctions_screen.dart';
import 'my_sessions_screen.dart';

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
  late final HerrchtApiClient _api;
  UserProfile? _profile;
  String? _error;
  bool _loading = true;
  bool _loggingOut = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? HerrchtApiClient();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = widget.server.authToken;
      if (token == null || token.isEmpty) {
        throw ApiProblem(
          status: 401,
          title: 'Unauthenticated',
          detail: l10n.noActiveSessionError,
        );
      }

      final profile = await _api.fetchMe(
        baseUrl: widget.server.baseUrl,
        authToken: token,
      );

      final normalizedEmail =
          profile.email.trim().isEmpty ? null : profile.email.trim();
      if (widget.server.lastLoginNickname != profile.nickname ||
          widget.server.lastLoginEmail != normalizedEmail) {
        await widget.onServerUpdated(
          widget.server.copyWith(
            lastLoginNickname: profile.nickname,
            lastLoginEmail: normalizedEmail,
          ),
        );
      }

      if (widget.server.lastLoginEmail != profile.email) {
        await widget.onServerUpdated(
          widget.server.copyWith(lastLoginEmail: profile.email),
        );
      }

      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await widget.onServerUpdated(
          widget.server.copyWith(clearAuthToken: true),
        );
      }
      if (!mounted) return;
      setState(() {
        _error = e.displayMessage;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _showEditNicknameDialog() async {
    final profile = _profile;
    final token = widget.server.authToken;
    if (profile == null || token == null || token.isEmpty) return;

    final l10n = AppLocalizations.of(context);

    final updatedProfile = await showDialog<UserProfile>(
      context: context,
      builder: (_) => _EditNicknameDialog(
        currentNickname: profile.nickname,
        l10n: l10n,
        onSave: (newNickname) => _api.updateNickname(
          baseUrl: widget.server.baseUrl,
          authToken: token,
          nickname: newNickname,
        ),
      ),
    );

    if (updatedProfile == null || !mounted) return;

    await widget.onServerUpdated(
      widget.server.copyWith(lastLoginNickname: updatedProfile.nickname),
    );
    if (!mounted) return;

    setState(() {
      _profile = updatedProfile;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.nicknameUpdatedSnack(updatedProfile.nickname)),
      ),
    );
  }

  void _openNicknameHistory() {
    final profile = _profile;
    final token = widget.server.authToken;
    if (profile == null || token == null || token.isEmpty) return;

    NicknameHistoryDialog.show(
      context,
      apiClient: _api,
      baseUrl: widget.server.baseUrl,
      authToken: token,
      nextNicknameChangeAt: profile.nextNicknameChangeAt,
    );
  }

  void _openMySanctions() {
    final profile = _profile;
    final token = widget.server.authToken;
    if (profile == null || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MySanctionsScreen(
          apiClient: _api,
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
          apiClient: _api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          onCurrentSessionRevoked: _logout,
        ),
      ),
    );
  }

  void _openStaffModeration() {
    final profile = _profile;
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
          apiClient: _api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  void _openIamStaff() {
    final profile = _profile;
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
          apiClient: _api,
          baseUrl: widget.server.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    final token = widget.server.authToken;
    if (token != null && token.isNotEmpty) {
      try {
        await _api.logout(
          baseUrl: widget.server.baseUrl,
          authToken: token,
        );
      } catch (_) {}
    }

    await widget.onServerUpdated(widget.server.copyWith(clearAuthToken: true));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.server.cachedName ?? l10n.playerProfileDefaultTitle,
        ),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: _loading || _loggingOut ? null : _loadProfile,
          ),
          IconButton(
            tooltip: l10n.logoutTooltip,
            icon: const Icon(Icons.logout),
            onPressed: _loggingOut ? null : _logout,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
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
                                _error!,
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
                    : Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  PlayerAvatar(
                                    email: _profile!.email,
                                    nickname: _profile!.nickname,
                                    radius: 26,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Tooltip(
                                          message: l10n.editNicknameTooltip,
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: _loggingOut
                                                ? null
                                                : _showEditNicknameDialog,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 2,
                                                horizontal: 4,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      _profile!.nickname,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleLarge,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Icon(
                                                    Icons.edit_outlined,
                                                    size: 16,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                       const SizedBox(height: 2),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 4),
                                          child: Text(
                                            _profile!.email.trim().isNotEmpty
                                                ? _profile!.email
                                                : l10n.emailNotProvidedLabel,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 32),
                              _ProfileField(
                                label: l10n.accountIdLabel,
                                value: _profile!.id,
                              ),
                              if (_profile!.role != 'PLAYER')
                                _ProfileField(
                                  label: l10n.profileRoleLabel,
                                  value: _profile!.role,
                                ),
                              _ProfileField(
                                label: l10n.instanceLabel,
                                value: widget.server.baseUrl,
                              ),
                              _ProfileField(
                                label: l10n.createdAtLabel,
                                value: _profile!.createdAt != null
                                    ? _profile!.createdAt!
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
                              if (_profile!.hasAnyModerationAccess)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.shield_outlined),
                                  title: Text(
                                    l10n.profileStaffModerationButton,
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: _openStaffModeration,
                                ),
                              if (_profile!.hasAnyIamStaffAccess)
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
                                  onPressed: _loggingOut ? null : _logout,
                                  icon: _loggingOut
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
                      ),
          ),
        ),
      ),
    );
  }
}

class _EditNicknameDialog extends StatefulWidget {
  final String currentNickname;
  final AppLocalizations l10n;
  final Future<UserProfile> Function(String newNickname) onSave;

  const _EditNicknameDialog({
    required this.currentNickname,
    required this.l10n,
    required this.onSave,
  });

  @override
  State<_EditNicknameDialog> createState() => _EditNicknameDialogState();
}

class _EditNicknameDialogState extends State<_EditNicknameDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _submitError;
  String? _takenNicknameNormalized;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentNickname);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String raw) => raw.trim().toLowerCase();

  bool get _isNicknameTaken {
    if (_takenNicknameNormalized == null) return false;
    return _normalize(_controller.text) == _takenNicknameNormalized;
  }

  DateTime? _cooldownUntilFromDetail(String detail) {
    final match = RegExp(r'\bafter\s+(.+)$').firstMatch(detail);
    if (match == null) return null;
    final value = match.group(1)!.trim().replaceFirst(RegExp(r'\.$'), '');
    return DateTime.tryParse(value);
  }

  String _localizeError(ApiProblem problem) {
    switch (problem.code) {
      case 'NICKNAME_IN_QUARANTINE':
        return widget.l10n.nicknameInQuarantineError;
      case 'NICKNAME_CHANGE_COOLDOWN':
        final until = _cooldownUntilFromDetail(problem.detail);
        if (until == null) return widget.l10n.nicknameCooldownGenericError;
        final remaining = until.toUtc().difference(DateTime.now().toUtc());
        if (remaining <= Duration.zero) {
          return widget.l10n.nicknameCooldownGenericError;
        }
        final minutes = (remaining.inSeconds / 60).ceil();
        final String formatted;
        if (minutes >= 24 * 60) {
          formatted = widget.l10n.nicknameCooldownDays(
            (minutes / (24 * 60)).ceil(),
          );
        } else if (minutes >= 60) {
          formatted = widget.l10n.nicknameCooldownHours((minutes / 60).ceil());
        } else {
          formatted = widget.l10n.nicknameCooldownMinutes(minutes);
        }
        return widget.l10n.nicknameChangeCooldownRemaining(formatted);
      case 'VALIDATION_ERROR':
        return widget.l10n.nicknameInvalidError;
      default:
        return problem.displayMessage;
    }
  }

  Future<void> _submit() async {
    final trimmed = _controller.text.trim();
    if (!InputValidators.isValidNickname(trimmed) ||
        _isNicknameTaken ||
        _saving) {
      return;
    }

    if (trimmed == widget.currentNickname) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _saving = true;
      _submitError = null;
    });

    try {
      final updated = await widget.onSave(trimmed);
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      if (e.code == 'NICKNAME_ALREADY_IN_USE') {
        setState(() {
          _saving = false;
          _takenNicknameNormalized = _normalize(trimmed);
        });
      } else {
        setState(() {
          _saving = false;
          _submitError = _localizeError(e);
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = widget.l10n.nicknameChangeFailedError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final trimmed = _controller.text.trim();
    final isFormatValid = InputValidators.isValidNickname(trimmed);
    final isTaken = _isNicknameTaken;
    final canSave = isFormatValid && !isTaken && !_saving;

    final String? fieldError = _controller.text.isNotEmpty && !isFormatValid
        ? l10n.nicknameInvalidError
        : isTaken
            ? l10n.nicknameAlreadyInUseError
            : null;

    return AlertDialog(
      title: Text(l10n.editNicknameDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              enabled: !_saving,
              autofocus: true,
              maxLength: InputValidators.nicknameMaxLength,
              textInputAction: TextInputAction.done,
              onChanged: (value) => setState(() {
                _submitError = null;
                if (_takenNicknameNormalized != null &&
                    _normalize(value) != _takenNicknameNormalized) {
                  _takenNicknameNormalized = null;
                }
              }),
              onSubmitted: (_) => canSave ? _submit() : null,
              decoration: InputDecoration(
                labelText: l10n.nicknameLabel,
                border: const OutlineInputBorder(),
                errorText: fieldError,
                errorMaxLines: 3,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 10),
              Text(
                _submitError!,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: canSave ? _submit : null,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.saveButton),
        ),
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}
