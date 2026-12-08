import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import 'profile_screen.dart';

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

  bool _isRegisterMode = false;
  bool _submitting = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  late final TextEditingController _loginEmailCtrl;
  final _registerNicknameCtrl = TextEditingController();
  final _registerEmailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? HerrchtApiClient();
    _storage = widget.storage ?? ServerStorage();
    _loginEmailCtrl =
        TextEditingController(text: widget.server.lastLoginEmail ?? '');
    _loadGlobalRegistrationDefaults();
  }

  Future<void> _loadGlobalRegistrationDefaults() async {
    final defaults = await _storage.loadGlobalIdentityDefaults();
    if (!mounted) return;
    setState(() {
      if (_registerNicknameCtrl.text.isEmpty && defaults.nickname.isNotEmpty) {
        _registerNicknameCtrl.text = defaults.nickname;
      }
      if (_registerEmailCtrl.text.isEmpty && defaults.email.isNotEmpty) {
        _registerEmailCtrl.text = defaults.email;
      }
    });
  }

  @override
  void dispose() {
    _loginEmailCtrl.dispose();
    _registerNicknameCtrl.dispose();
    _registerEmailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final activeEmail = _isRegisterMode
          ? _registerEmailCtrl.text.trim()
          : _loginEmailCtrl.text.trim();

      if (_isRegisterMode && widget.status.registrationEnabled) {
        final nickname = _registerNicknameCtrl.text.trim();
        await _api.register(
          baseUrl: widget.server.baseUrl,
          nickname: nickname,
          email: activeEmail,
          password: _passwordCtrl.text,
        );
        await _storage.saveGlobalIdentityDefaults(
          nickname: nickname,
          email: activeEmail,
        );
      }

      final token = await _api.login(
        baseUrl: widget.server.baseUrl,
        email: activeEmail,
        password: _passwordCtrl.text,
      );
      await _finishAuthentication(token, activeEmail);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _submitting = false;
      });
    }
  }

  Future<void> _finishAuthentication(
      String authToken, String loggedEmail) async {
    final updated = widget.server.copyWith(
      authToken: authToken,
      lastLoginEmail: loggedEmail,
    );
    await widget.onServerUpdated(updated);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          server: updated,
          apiClient: _api,
          onServerUpdated: widget.onServerUpdated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registrationEnabled = widget.status.registrationEnabled;
    if (!registrationEnabled && _isRegisterMode) {
      _isRegisterMode = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.status.serverName, style: const TextStyle(fontSize: 17)),
            Text(widget.server.baseUrl,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (registrationEnabled) ...[
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.login),
                          label: Text(l10n.signInTabLabel),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.person_add_outlined),
                          label: Text(l10n.registerTabLabel),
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
                  ],
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_isRegisterMode) ...[
                    TextFormField(
                      controller: _registerNicknameCtrl,
                      enabled: !_submitting,
                      decoration: InputDecoration(
                        labelText: l10n.nicknameLabel,
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final len = v?.trim().length ?? 0;
                        if (len < 3 || len > 50) {
                          return l10n.nicknameLengthError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _registerEmailCtrl,
                      enabled: !_submitting,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty || !v.contains('@')) {
                          return l10n.invalidEmailError;
                        }
                        return null;
                      },
                    ),
                  ] else ...[
                    TextFormField(
                      controller: _loginEmailCtrl,
                      enabled: !_submitting,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty || !v.contains('@')) {
                          return l10n.invalidEmailError;
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordCtrl,
                    enabled: !_submitting,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n.passwordLabel,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) {
                      final len = v?.length ?? 0;
                      if (len < 6 || len > 100) {
                        return l10n.passwordLengthError;
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _submitting ? null : _submit(),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_isRegisterMode
                            ? Icons.person_add
                            : Icons.login),
                    label: Text(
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
    );
  }
}