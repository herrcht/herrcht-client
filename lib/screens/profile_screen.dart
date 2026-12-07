import 'package:flutter/material.dart';
import '../models/api_problem.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';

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

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? HerrchtApiClient();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = widget.server.authToken;
      if (token == null || token.isEmpty) {
        throw const ApiProblem(
          status: 401,
          title: 'Unauthenticated',
          detail: 'Nenhuma sessão ativa encontrada para este servidor.',
        );
      }

      final profile = await _api.fetchMe(
        baseUrl: widget.server.baseUrl,
        authToken: token,
      );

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
        _error = e.detail;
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

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    final token = widget.server.authToken;
    if (token != null && token.isNotEmpty) {
      try {
        await _api.logout(
          baseUrl: widget.server.baseUrl,
          authToken: token,
        );
      } catch (_) {
        // Mesmo que o servidor esteja inacessível, revogamos localmente
      }
    }

    await widget.onServerUpdated(widget.server.copyWith(clearAuthToken: true));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.server.cachedName ?? 'Perfil do Jogador'),
        actions: [
          IconButton(
            tooltip: 'Atualizar dados',
            icon: const Icon(Icons.refresh),
            onPressed: _loading || _loggingOut ? null : _loadProfile,
          ),
          IconButton(
            tooltip: 'Sair (Logout)',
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
                              const Icon(Icons.lock_clock_outlined,
                                  size: 48, color: Colors.amber),
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Voltar para Instâncias'),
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
                                  CircleAvatar(
                                    radius: 26,
                                    child: Text(
                                      _profile!.nickname[0].toUpperCase(),
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _profile!.nickname,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                        Text(
                                          _profile!.email,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 32),
                              _ProfileField(label: 'ID da Conta', value: _profile!.id),
                              _ProfileField(
                                  label: 'Instância',
                                  value: widget.server.baseUrl),
                              _ProfileField(
                                label: 'Criado em',
                                value: _profile!.createdAt
                                    .toLocal()
                                    .toString()
                                    .split('.')
                                    .first,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _loggingOut ? null : _logout,
                                  icon: _loggingOut
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : const Icon(Icons.logout),
                                  label: const Text('Encerrar Sessão (Logout)'),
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