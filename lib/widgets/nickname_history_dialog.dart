import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/nickname_history_entry.dart';
import '../services/herrcht_api_client.dart';

class NicknameHistoryDialog extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final DateTime? nextNicknameChangeAt;
  final String? targetUserId;

  const NicknameHistoryDialog({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    this.nextNicknameChangeAt,
    this.targetUserId,
  });

  static Future<void> show(
    BuildContext context, {
    required HerrchtApiClient apiClient,
    required String baseUrl,
    required String authToken,
    DateTime? nextNicknameChangeAt,
    String? targetUserId,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => NicknameHistoryDialog(
        apiClient: apiClient,
        baseUrl: baseUrl,
        authToken: authToken,
        nextNicknameChangeAt: nextNicknameChangeAt,
        targetUserId: targetUserId,
      ),
    );
  }

  @override
  State<NicknameHistoryDialog> createState() => _NicknameHistoryDialogState();
}

class _NicknameHistoryDialogState extends State<NicknameHistoryDialog> {
  List<NicknameHistoryEntry> _entries = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final targetUserId = widget.targetUserId;
      final list = targetUserId == null
          ? await widget.apiClient.fetchOwnNicknameHistory(
              baseUrl: widget.baseUrl,
              authToken: widget.authToken,
            )
          : await widget.apiClient.fetchUserNicknameHistory(
              baseUrl: widget.baseUrl,
              authToken: widget.authToken,
              userId: targetUserId,
            );
      if (mounted) {
        setState(() {
          _entries = list;
          _loading = false;
        });
      }
    } on ApiProblem catch (problem) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = problem.detail;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nextChange = widget.nextNicknameChangeAt;
    final hasCooldown =
        nextChange != null && nextChange.isAfter(DateTime.now().toUtc());

    return AlertDialog(
      title: Text(l10n.nicknameHistoryTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              hasCooldown
                  ? l10n.nicknameHistoryNextChangeLabel(
                      nextChange.toLocal().toString().substring(0, 16),
                    )
                  : l10n.nicknameHistoryAvailableNowLabel,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 20),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            else if (_entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.nicknameHistoryEmptyState,
                  textAlign: TextAlign.center,
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${entry.oldNickname} -> ${entry.newNickname}',
                      ),
                      subtitle: Text(
                        l10n.nicknameHistoryQuarantineUntilLabel(
                          entry.quarantineUntil.toLocal().toString().substring(
                            0,
                            16,
                          ),
                        ),
                      ),
                      trailing: entry.administrative
                          ? Chip(
                              label: Text(
                                l10n.nicknameHistoryAdministrativeTag,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeButton),
        ),
      ],
    );
  }
}
