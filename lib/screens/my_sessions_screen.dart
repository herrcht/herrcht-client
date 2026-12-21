import 'package:flutter/material.dart';

import '../controllers/my_sessions_controller.dart';
import '../l10n/app_localizations.dart';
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
  late final MySessionsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MySessionsController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
    )..addListener(_onControllerChanged);
    _controller.loadSessions();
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
    final revokedCount = await _controller.revokeOtherSessions();
    if (!mounted) return;
    if (revokedCount != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sessionsRevokedOthersSnack(revokedCount)),
        ),
      );
    } else {
      _showActionError();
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
    final outcome = await _controller.revokeSession(session);
    if (!mounted) return;
    switch (outcome) {
      case RevokeSessionOutcome.currentSessionRevoked:
        await widget.onCurrentSessionRevoked();
      case RevokeSessionOutcome.revoked:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.sessionsRevokedSingleSnack)),
        );
      case RevokeSessionOutcome.failed:
        _showActionError();
    }
  }

  void _showActionError() {
    final message = _controller.actionError;
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _date(DateTime value) => value.toLocal().toString().split('.').first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sessions = _controller.sessions;
    final loading = _controller.loading;
    final working = _controller.working;
    final error = _controller.error;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sessionsScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            onPressed: loading || working ? null : _controller.loadSessions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _controller.loadSessions,
                        child: Text(l10n.retryButton),
                      ),
                    ],
                  ),
                )
              : sessions.isEmpty
                  ? Center(child: Text(l10n.sessionsEmptyMessage))
                  : RefreshIndicator(
                      onRefresh: _controller.loadSessions,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          OutlinedButton.icon(
                            onPressed: working ? null : _revokeOthers,
                            icon: const Icon(Icons.devices_other),
                            label: Text(l10n.sessionsRevokeOthersButton),
                          ),
                          const SizedBox(height: 12),
                          for (final session in sessions)
                            Card(
                              child: ListTile(
                                leading: Icon(
                                  session.current
                                      ? Icons.phone_android
                                      : Icons.devices,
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
                                  onPressed: working
                                      ? null
                                      : () => _revoke(session),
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
