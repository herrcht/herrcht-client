import 'package:flutter/material.dart';

import '../controllers/my_sanctions_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/messaging_models.dart';
import '../models/moderation_models.dart';
import '../services/herrcht_api_client.dart';
import 'my_sanctions/appeal_sanction_dialog.dart';
import 'thread_detail_screen.dart';

class MySanctionsScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String currentUserId;

  const MySanctionsScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUserId,
  });

  @override
  State<MySanctionsScreen> createState() => _MySanctionsScreenState();
}

class _MySanctionsScreenState extends State<MySanctionsScreen> {
  late final MySanctionsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MySanctionsController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
    )..addListener(_onControllerChanged);
    _controller.loadSanctions();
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

  String _typeLabel(AppLocalizations l10n, SanctionType type) {
    return switch (type) {
      SanctionType.warning => l10n.sanctionTypeWarning,
      SanctionType.chatMute => l10n.sanctionTypeChatMute,
      SanctionType.temporaryBan => l10n.sanctionTypeTemporaryBan,
      SanctionType.permanentBan => l10n.sanctionTypePermanentBan,
    };
  }

  String _statusLabel(AppLocalizations l10n, SanctionStatus status) {
    return switch (status) {
      SanctionStatus.active => l10n.sanctionStatusActive,
      SanctionStatus.expired => l10n.sanctionStatusExpired,
      SanctionStatus.revoked => l10n.sanctionStatusRevoked,
    };
  }

  Future<void> _openAppeal(PlayerSanction sanction) async {
    final l10n = AppLocalizations.of(context);
    final detail = await showDialog<MessageThreadDetail>(
      context: context,
      builder: (_) => AppealSanctionDialog(
        sanctionId: sanction.id,
        subject: l10n.mySanctionsAppealSubject(_typeLabel(l10n, sanction.type)),
        onSubmit: _controller.openAppeal,
      ),
    );
    if (!mounted || detail == null) return;
    await _controller.loadSanctions();
    if (!mounted) return;
    await _openThread(detail.thread.id);
  }

  Future<void> _openThread(String threadId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ThreadDetailScreen(
          apiClient: widget.apiClient,
          baseUrl: widget.baseUrl,
          authToken: widget.authToken,
          currentUserId: widget.currentUserId,
          threadId: threadId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sanctions = _controller.sanctions;
    final loading = _controller.loading;
    final error = _controller.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mySanctionsScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: loading ? null : _controller.loadSanctions,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _controller.loadSanctions,
                          child: Text(l10n.inboxRetryButton),
                        ),
                      ],
                    ),
                  ),
                )
              : sanctions.isEmpty
                  ? Center(child: Text(l10n.mySanctionsEmptyState))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: sanctions.length,
                      itemBuilder: (context, index) {
                        final s = sanctions[index];
                        final isActive = s.status == SanctionStatus.active;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _typeLabel(l10n, s.type),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Chip(
                                      label: Text(_statusLabel(l10n, s.status)),
                                      backgroundColor: isActive
                                          ? Theme.of(context)
                                                .colorScheme
                                                .errorContainer
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(s.reason),
                                if (s.expiresAt != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.mySanctionsExpiresAtLabel(
                                      s.expiresAt!.toLocal().toString().substring(
                                        0,
                                        16,
                                      ),
                                    ),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                                if (s.revokedAt != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.mySanctionsRevokedLabel(
                                      s.revokedAt!.toLocal().toString().substring(
                                        0,
                                        16,
                                      ),
                                      s.revokeReason ?? '-',
                                    ),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                                if (s.appealThreadId != null) ...[
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.gavel_outlined),
                                    label: Text(
                                      l10n.mySanctionsOpenAppealButton,
                                    ),
                                    onPressed: () =>
                                        _openThread(s.appealThreadId!),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.gavel_outlined),
                                    label: Text(l10n.mySanctionsAppealButton),
                                    onPressed: s.status == SanctionStatus.revoked
                                        ? null
                                        : () => _openAppeal(s),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
