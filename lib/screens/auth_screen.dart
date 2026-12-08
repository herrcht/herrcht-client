import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import 'colony_screen.dart';

class AuthScreen extends StatefulWidget {
  final ServerEntry server;
  final ServerStatus status;
  final Future<void> Function(ServerEntry updated) onServerUpdated;

  const AuthScreen({
    super.key,
    required this.server,
    required this.status,
    required this.onServerUpdated,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _api = HerrchtApiClient();
  final _storage = ServerStorage();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _loginEmailCtrl;
  final _loginPasswordCtrl = TextEditingController();

  final _registerNicknameCtrl = TextEditingController();
  final _registerEmailCtrl = TextEditingController();
  final _registerPasswordCtrl = TextEditingController();

  bool _isRegisterMode = false;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loginEmailCtrl = TextEditingController(
      text: widget.server.lastLoginEmail ?? '',
    );
    _loadGlobalRegisterDefaults();
  }

  Future<void> _loadGlobalRegisterDefaults() async {
    final defaults = await _storage.loadGlobalIdentityDefaults();
    if (!mounted) return;
    if (_registerNicknameCtrl.text.isEmpty && defaults.nickname.isNotEmpty) {
      _registerNicknameCtrl.text = defaults.nickname;
    }
    if (_registerEmailCtrl.text.isEmpty && defaults.email.isNotEmpty) {
      _registerEmailCtrl.text = defaults.email;
    }
  }

  @override
  void dispose() {
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _registerNicknameCtrl.dispose();
    _registerEmailCtrl.dispose();
    _registerPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      if (_isRegisterMode && widget.status.registrationEnabled) {
        final nickname = _registerNicknameCtrl.text.trim();
        final email = _registerEmailCtrl.text.trim();
        final password = _registerPasswordCtrl.text;

        await _api.register(
          baseUrl: widget.server.baseUrl,
          nickname: nickname,
          email: email,
          password: password,
        );

        await _storage.saveGlobalIdentityDefaults(
          nickname: nickname,
          email: email,
        );

        final token = await _api.login(
          baseUrl: widget.server.baseUrl,
          email: email,
          password: password,
        );

        await _finishAuthentication(token, usedEmail: email);
      } else {
        final email = _loginEmailCtrl.text.trim();
        final token = await _api.login(
          baseUrl: widget.server.baseUrl,
          email: email,
          password: _loginPasswordCtrl.text,
        );

        await _finishAuthentication(token, usedEmail: email);
      }
    } on ApiProblem catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.detail);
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

  Future<void> _finishAuthentication(
    String token, {
    required String usedEmail,
  }) async {
    final updated = widget.server.copyWith(
      cachedName: widget.status.serverName,
      authToken: token,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registrationAllowed = widget.status.registrationEnabled;
    if (!registrationAllowed && _isRegisterMode) {
      _isRegisterMode = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.status.serverName),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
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
                      decoration: InputDecoration(
                        labelText: l10n.nicknameLabel,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.length < 3 || v.length > 50) {
                          return l10n.nicknameLengthError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _registerEmailCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.isEmpty || !v.contains('@')) {
                          return l10n.invalidEmailError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _registerPasswordCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.passwordLabel,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.password_outlined),
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) {
                        final v = value ?? '';
                        if (v.length < 6 || v.length > 100) {
                          return l10n.passwordLengthError;
                        }
                        return null;
                      },
                    ),
                  ] else ...[
                    TextFormField(
                      controller: _loginEmailCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final v = value?.trim() ?? '';
                        if (v.isEmpty || !v.contains('@')) {
                          return l10n.invalidEmailError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _loginPasswordCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.passwordLabel,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.password_outlined),
                      ),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) {
                        final v = value ?? '';
                        if (v.length < 6 || v.length > 100) {
                          return l10n.passwordLengthError;
                        }
                        return null;
                      },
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
                    onPressed: _submitting ? null : _submit,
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
    );
  }
}