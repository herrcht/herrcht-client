import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/moderation_models.dart';
import '../services/herrcht_api_client.dart';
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
  List<PlayerSanction> _sanctions = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSanctions();
  }

  Future<void> _loadSanctions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final page = await widget.apiClient.fetchMySanctions(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        size: 50,
      );
      if (!mounted) return;
      setState(() {
        _sanctions = page.content;
        _loading = false;
      });
    } on ApiProblem catch (problem) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = problem.displayMessage;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mySanctionsScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadSanctions,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loadSanctions,
                      child: Text(l10n.inboxRetryButton),
                    ),
                  ],
                ),
              ),
            )
          : _sanctions.isEmpty
          ? Center(child: Text(l10n.mySanctionsEmptyState))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sanctions.length,
              itemBuilder: (context, index) {
                final s = _sanctions[index];
                final isActive = s.status == SanctionStatus.active;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _typeLabel(l10n, s.type),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Chip(
                              label: Text(_statusLabel(l10n, s.status)),
                              backgroundColor: isActive
                                  ? Theme.of(context).colorScheme.errorContainer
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
                            label: Text(l10n.mySanctionsOpenAppealButton),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ThreadDetailScreen(
                                    apiClient: widget.apiClient,
                                    baseUrl: widget.baseUrl,
                                    authToken: widget.authToken,
                                    currentUserId: widget.currentUserId,
                                    threadId: s.appealThreadId!,
                                  ),
                                ),
                              );
                            },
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
