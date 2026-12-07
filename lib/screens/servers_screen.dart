import 'dart:async';
import 'package:flutter/material.dart';
import '../models/server_entry.dart';
import '../models/server_status.dart';
import '../services/herrcht_api_client.dart';
import '../services/server_storage.dart';
import '../widgets/external_link_dialog.dart';
import 'server_doc_screen.dart';
import 'auth_screen.dart';
import 'profile_screen.dart';

class ServersScreen extends StatefulWidget {
  const ServersScreen({super.key});

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen>
    with WidgetsBindingObserver {
  static const Duration _pollingInterval = Duration(seconds: 15);

  final _storage = ServerStorage();
  final _api = HerrchtApiClient();

  List<ServerEntry> _servers = [];
  final Map<String, ServerStatus?> _statuses = {};
  final Map<String, String?> _errors = {};
  final Map<String, bool> _checking = {};

  bool _initialLoading = true;
  bool _autoRefreshEnabled = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initServers();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _autoRefreshEnabled) {
      _refreshAllServers();
      _startPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopPolling();
    }
  }

  Future<void> _initServers() async {
    final loaded = await _storage.loadServers();
    if (!mounted) return;
    setState(() {
      _servers = loaded;
      _initialLoading = false;
    });
    await _refreshAllServers();
    _startPolling();
  }

  void _startPolling() {
    _stopPolling();
    if (!_autoRefreshEnabled) return;
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      if (mounted && _servers.isNotEmpty) {
        _refreshAllServers(silent: true);
      }
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _refreshAllServers({bool silent = false}) async {
    if (_servers.isEmpty) return;
    await Future.wait(
      _servers.map((server) => _checkServerStatus(server, silent: silent)),
    );
  }

  Future<void> _checkServerStatus(
    ServerEntry server, {
    bool silent = false,
  }) async {
    if (_checking[server.id] == true) return;

    if (!silent && mounted) {
      setState(() => _checking[server.id] = true);
    }

    try {
      final status = await _api.fetchServerStatus(server.baseUrl);
      if (!mounted) return;
      setState(() {
        _statuses[server.id] = status;
        _errors[server.id] = null;
        _checking[server.id] = false;
      });

      if (server.cachedName != status.serverName) {
        final updated = server.copyWith(cachedName: status.serverName);
        await _storage.upsertServer(updated);
        if (!mounted) return;
        setState(() {
          final idx = _servers.indexWhere((s) => s.id == server.id);
          if (idx >= 0) _servers[idx] = updated;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statuses[server.id] = null;
        _errors[server.id] = e.toString();
        _checking[server.id] = false;
      });
    }
  }

  Future<void> _showAddServerDialog() async {
    final controller = TextEditingController(text: 'http://localhost:8080');
    String? validationError;
    bool isTesting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text('Adicionar Servidor'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.12),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.45),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.security_outlined,
                          size: 20, color: Colors.amber),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Adicione somente servidores de terceiros em que você confie. '
                          'Suas credenciais de conta e dados de jogo são armazenados diretamente na instância escolhida.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  autofocus: true,
                  enabled: !isTesting,
                  decoration: InputDecoration(
                    labelText: 'URL do Servidor',
                    hintText: 'http://localhost:8080',
                    border: const OutlineInputBorder(),
                    errorText: validationError,
                    errorMaxLines: 3,
                  ),
                ),
                if (isTesting) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 6),
                  const Text(
                    'Verificando status da instância...',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isTesting ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: isTesting
                  ? null
                  : () async {
                      final raw = controller.text.trim();
                      if (raw.isEmpty) {
                        setDialogState(
                            () => validationError = 'Informe uma URL válida.');
                        return;
                      }
                      final normalized = HerrchtApiClient.normalizeBaseUrl(raw);
                      final uri = Uri.tryParse(normalized);
                      if (uri == null || uri.host.isEmpty) {
                        setDialogState(
                            () => validationError = 'Formato de URL inválido.');
                        return;
                      }
                      if (_servers.any((s) => s.baseUrl == normalized)) {
                        setDialogState(() =>
                            validationError = 'Este servidor já está na lista.');
                        return;
                      }

                      setDialogState(() {
                        isTesting = true;
                        validationError = null;
                      });

                      try {
                        final status = await _api.fetchServerStatus(normalized);
                        final newEntry = ServerEntry(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          baseUrl: normalized,
                          cachedName: status.serverName,
                        );
                        await _storage.upsertServer(newEntry);

                        if (!mounted) return;
                        setState(() {
                          _servers.add(newEntry);
                          _statuses[newEntry.id] = status;
                          _errors[newEntry.id] = null;
                        });
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                      } catch (e) {
                        setDialogState(() {
                          isTesting = false;
                          validationError = 'Falha ao conectar: $e';
                        });
                      }
                    },
              icon: const Icon(Icons.check),
              label: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
  }

  void _openDocScreen(String serverName, String docTitle, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServerDocScreen(
          serverName: serverName,
          docTitle: docTitle,
          rawMarkdown: content,
        ),
      ),
    );
  }

  void _showServerDetails(ServerEntry server, ServerStatus status) {
    final hasAnyLink = status.links.homepageUrl != null ||
        status.links.termsOfServiceUrl != null ||
        status.links.codeOfConductUrl != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.45,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              status.serverName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${server.baseUrl}${status.pingMs != null ? " • ${status.pingMs} ms" : ""}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 24),
            Text(
              'Documentos da Instância',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (status.docs.welcome.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.waving_hand_outlined,
                title: 'Boas-vindas',
                subtitle: 'Apresentação e guia inicial do servidor',
                onTap: () => _openDocScreen(
                  status.serverName,
                  'Boas-vindas',
                  status.docs.welcome,
                ),
              ),
            if (status.docs.motd.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.campaign_outlined,
                title: 'Mensagem do Dia (MOTD)',
                subtitle: 'Avisos recentes e novidades da administração',
                onTap: () => _openDocScreen(
                  status.serverName,
                  'Mensagem do Dia (MOTD)',
                  status.docs.motd,
                ),
              ),
            if (status.docs.rules.trim().isNotEmpty)
              _DocNavigationTile(
                icon: Icons.rule_folder_outlined,
                title: 'Regras do Servidor',
                subtitle: 'Normas de conduta e convivência da instância',
                onTap: () => _openDocScreen(
                  status.serverName,
                  'Regras do Servidor',
                  status.docs.rules,
                ),
              ),
            if (hasAnyLink) ...[
              const Divider(height: 24),
              Text(
                'Links Externos da Instância',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (status.links.homepageUrl != null)
                _ExternalLinkTile(
                  icon: Icons.public,
                  label: 'Página Principal',
                  url: status.links.homepageUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: 'Página Principal',
                    rawUrl: status.links.homepageUrl!,
                  ),
                ),
              if (status.links.termsOfServiceUrl != null)
                _ExternalLinkTile(
                  icon: Icons.description_outlined,
                  label: 'Termos de Serviço',
                  url: status.links.termsOfServiceUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: 'Termos de Serviço',
                    rawUrl: status.links.termsOfServiceUrl!,
                  ),
                ),
              if (status.links.codeOfConductUrl != null)
                _ExternalLinkTile(
                  icon: Icons.gavel_outlined,
                  label: 'Código de Conduta',
                  url: status.links.codeOfConductUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: 'Código de Conduta',
                    rawUrl: status.links.codeOfConductUrl!,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _removeServer(ServerEntry server) async {
    await _storage.removeServer(server.id);
    if (!mounted) return;
    setState(() {
      _servers.removeWhere((s) => s.id == server.id);
      _statuses.remove(server.id);
      _errors.remove(server.id);
      _checking.remove(server.id);
    });
  }

  Future<void> _openInstanceSession(
      ServerEntry server, ServerStatus status) async {
    Future<void> handleServerUpdate(ServerEntry updated) async {
      await _storage.upsertServer(updated);
      if (!mounted) return;
      setState(() {
        final idx = _servers.indexWhere((s) => s.id == updated.id);
        if (idx >= 0) _servers[idx] = updated;
      });
    }

    if (server.isAuthenticated) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileScreen(
            server: server,
            apiClient: _api,
            onServerUpdated: handleServerUpdate,
          ),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          server: server,
          status: status,
          apiClient: _api,
          onServerUpdated: handleServerUpdate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Herrcht — Instâncias'),
        actions: [
          IconButton(
            tooltip: _autoRefreshEnabled
                ? 'Pausar verificação automática (15s)'
                : 'Ativar verificação automática (15s)',
            icon: Icon(
              _autoRefreshEnabled ? Icons.timer : Icons.timer_off_outlined,
            ),
            onPressed: () {
              setState(() => _autoRefreshEnabled = !_autoRefreshEnabled);
              if (_autoRefreshEnabled) {
                _refreshAllServers();
                _startPolling();
              } else {
                _stopPolling();
              }
            },
          ),
          IconButton(
            tooltip: 'Atualizar agora',
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAllServers,
          ),
        ],
      ),
      body: Column(
        children: [
          const _ThirdPartyDisclaimerBanner(),
          Expanded(
            child: _initialLoading
                ? const Center(child: CircularProgressIndicator())
                : _servers.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.dns_outlined, size: 64),
                              const SizedBox(height: 12),
                              const Text(
                                'Nenhum servidor adicionado.',
                                style: TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Adicione o endereço de uma instância Herrcht para verificar o status e jogar.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: _showAddServerDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Adicionar Servidor'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshAllServers,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: _servers.length,
                          itemBuilder: (context, index) {
                            final server = _servers[index];
                            final status = _statuses[server.id];
                            final error = _errors[server.id];
                            final isChecking = _checking[server.id] ?? false;
                            final isOnline = status != null && status.online;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: isChecking
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : Icon(
                                        Icons.circle,
                                        color: isOnline
                                            ? Colors.greenAccent
                                            : Colors.redAccent,
                                        size: 16,
                                      ),
                                title: Text(
                                  status?.serverName ??
                                      server.cachedName ??
                                      server.baseUrl,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(server.baseUrl),
                                    const SizedBox(height: 4),
                                    if (isOnline)
                                      Wrap(
                                        spacing: 8,
                                        children: [
                                          Text(
                                            status.pingMs != null
                                                ? 'Online • ${status.pingMs} ms'
                                                : 'Online',
                                            style: const TextStyle(
                                                color: Colors.greenAccent),
                                          ),
                                          Text(
                                            status.registrationEnabled
                                                ? '• Registro aberto'
                                                : '• Registro fechado',
                                          ),
                                        ],
                                      )
                                    else
                                      Text(
                                        error ?? 'Offline / Inacessível',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: Colors.redAccent),
                                      ),
                                  ],
                                ),
                                isThreeLine: true,
                                onTap: isOnline
                                    ? () => _openInstanceSession(server, status)
                                    : () => _checkServerStatus(server),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isOnline) ...[
                                      FilledButton.tonal(
                                        onPressed: () => _openInstanceSession(server, status),
                                        child: Text(server.isAuthenticated ? 'Perfil' : 'Entrar'),
                                      ),
                                      const SizedBox(width: 4),
                                      IconButton(
                                        tooltip: 'Documentos e links da instância',
                                        icon: const Icon(Icons.info_outline),
                                        onPressed: () => _showServerDetails(server, status),
                                      ),
                                    ],
                                    IconButton(
                                      tooltip: 'Remover servidor',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _removeServer(server),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddServerDialog,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Servidor'),
      ),
    );
  }
}

class _ThirdPartyDisclaimerBanner extends StatelessWidget {
  const _ThirdPartyDisclaimerBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Aviso: Cada servidor é operado de forma independente. A moderação, regras, disponibilidade e segurança dos dados são de inteira responsabilidade da equipe administrativa de cada instância.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExternalLinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;
  final VoidCallback onTap;

  const _ExternalLinkTile({
    required this.icon,
    required this.label,
    required this.url,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(
          url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: onTap,
      ),
    );
  }
}

class _DocNavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DocNavigationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}