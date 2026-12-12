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

  String _formatDateTime(BuildContext context, DateTime date) {
    final localDate = date.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final time = TimeOfDay.fromDateTime(localDate);
    return '${localizations.formatMediumDate(localDate)} ${localizations.formatTimeOfDay(time)}';
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nextChange = widget.nextNicknameChangeAt;
    final hasCooldown =
        nextChange != null && nextChange.isAfter(DateTime.now().toUtc());

    return AlertDialog(
      title: Text(l10n.nicknameHistoryTitle),
      content: SizedBox(
        width: 460,
        height: 320,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              hasCooldown
                  ? l10n.nicknameHistoryNextChangeLabel(
                      _formatDateTime(context, nextChange),
                    )
                  : l10n.nicknameHistoryAvailableNowLabel,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 20),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? SingleChildScrollView(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    )
                  : _entries.isEmpty
                  ? Center(
                      child: Text(
                        l10n.nicknameHistoryEmptyState,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: _entries.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = _entries[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${entry.oldNickname} → ${entry.newNickname}',
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.nicknameHistoryChangedAtLabel(
                                  _formatDateTime(context, entry.changedAt),
                                ),
                              ),
                              Text(
                                l10n.nicknameHistoryQuarantineUntilLabel(
                                  _formatDateTime(
                                    context,
                                    entry.quarantineUntil,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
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
