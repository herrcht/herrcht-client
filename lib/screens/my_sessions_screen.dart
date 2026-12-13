import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/session_info.dart';
import '../services/herrcht_api_client.dart';

class MySessionsScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final Future<void> Function() onCurrentSessionRevoked;

  const MySessionsScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.onCurrentSessionRevoked,
  });

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> {
  List<SessionInfo> _sessions = const [];
  bool _loading = true;
  bool _working = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final sessions = await widget.apiClient.fetchOwnSessions(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
      );
      if (!mounted) return;
      sessions.sort((a, b) => b.lastAccessedTime.compareTo(a.lastAccessedTime));
      setState(() {
        _sessions = sessions;
        _loading = false;
        _working = false;
      });
    } on ApiProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _error = problem.displayMessage;
        _loading = false;
        _working = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
        _working = false;
      });
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
  }) async {
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.sessionsRevokeAction),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _revokeOthers() async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      title: l10n.sessionsRevokeOthersTitle,
      message: l10n.sessionsRevokeOthersConfirm,
    )) {
      return;
    }
    setState(() => _working = true);
    try {
      final result = await widget.apiClient.revokeAllOtherOwnSessions(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sessionsRevokedOthersSnack(result.revokedCount)),
        ),
      );
      await _loadSessions();
    } catch (error) {
      if (!mounted) return;
      setState(() => _working = false);
      _showError(error);
    }
  }

  Future<void> _revoke(SessionInfo session) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.sessionsRevokeSingleTitle,
      message: session.current
          ? l10n.sessionsRevokeCurrentConfirm
          : l10n.sessionsRevokeOtherConfirm,
    );
    if (!confirmed) return;
    setState(() => _working = true);
    try {
      await widget.apiClient.revokeOwnSession(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        sessionId: session.sessionId,
      );
      if (session.current) {
        await widget.onCurrentSessionRevoked();
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.sessionsRevokedSingleSnack)));
      await _loadSessions();
    } catch (error) {
      if (!mounted) return;
      setState(() => _working = false);
      _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error is ApiProblem ? error.displayMessage : error.toString()),
      ),
    );
  }

  String _date(DateTime value) => value.toLocal().toString().split('.').first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sessionsScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            onPressed: _loading || _working ? null : _loadSessions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _loadSessions,
                    child: Text(l10n.retryButton),
                  ),
                ],
              ),
            )
          : _sessions.isEmpty
          ? Center(child: Text(l10n.sessionsEmptyMessage))
          : RefreshIndicator(
              onRefresh: _loadSessions,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  OutlinedButton.icon(
                    onPressed: _working ? null : _revokeOthers,
                    icon: const Icon(Icons.devices_other),
                    label: Text(l10n.sessionsRevokeOthersButton),
                  ),
                  const SizedBox(height: 12),
                  for (final session in _sessions)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          session.current ? Icons.phone_android : Icons.devices,
                        ),
                        title: Text(
                          session.current
                              ? l10n.sessionsCurrentBadge
                              : session.sessionId,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.sessionsCreatedLabel}: ${_date(session.creationTime)}',
                            ),
                            Text(
                              '${l10n.sessionsLastAccessLabel}: ${_date(session.lastAccessedTime)}',
                            ),
                            Text(
                              '${l10n.sessionsExpiresLabel}: ${_date(session.expiresAt)}',
                            ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: l10n.sessionsRevokeAction,
                          onPressed: _working ? null : () => _revoke(session),
                          icon: const Icon(Icons.logout),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
