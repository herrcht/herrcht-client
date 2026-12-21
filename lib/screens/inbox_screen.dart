import 'package:flutter/material.dart';
import '../controllers/inbox_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';
import '../widgets/new_direct_message_dialog.dart';
import 'thread_detail_screen.dart';

class InboxScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String currentUserId;
  final SocialSessionController? socialController;
  final String? initialDirectRecipientNickname;

  const InboxScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUserId,
    this.socialController,
    this.initialDirectRecipientNickname,
  });

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late final InboxController _controller;

  @override
  void initState() {
    super.initState();
    _controller = InboxController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      onUnreadStateChanged: widget.socialController?.refreshUnreadCount,
    )..addListener(_onControllerChanged);
    _loadInitialInbox();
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

  Future<void> _loadInitialInbox() async {
    await _controller.loadInbox();
    if (!mounted) return;
    final initialRecipient = widget.initialDirectRecipientNickname;
    if (initialRecipient != null && initialRecipient.trim().isNotEmpty) {
      _openNewDirectMessageDialog(initialRecipient: initialRecipient);
    }
  }

  Future<void> _openNewDirectMessageDialog({String? initialRecipient}) async {
    final created = await NewDirectMessageDialog.show(
      context,
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      initialRecipientNickname: initialRecipient,
    );
    if (created != null && mounted) {
      await _openThread(created.thread.id, initialDetail: created);
      _controller.loadInbox();
    }
  }

  Future<void> _openThread(
    String threadId, {
    MessageThreadDetail? initialDetail,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ThreadDetailScreen(
          apiClient: widget.apiClient,
          baseUrl: widget.baseUrl,
          authToken: widget.authToken,
          currentUserId: widget.currentUserId,
          threadId: threadId,
          initialDetail: initialDetail,
          onThreadUpdated: () {
            widget.socialController?.refreshUnreadCount();
          },
        ),
      ),
    );
    if (mounted) {
      _controller.loadInbox();
    }
  }

  Future<void> _toggleArchive(
    AppLocalizations l10n,
    MessageThreadSummary thread,
  ) async {
    final bool targetArchived = !_controller.isArchivedView;
    final success = await _controller.toggleArchive(thread);
    if (!mounted) return;
    final message = success
        ? (targetArchived
            ? l10n.inboxThreadArchivedSnackBar
            : l10n.inboxThreadUnarchivedSnackBar)
        : (_controller.actionError ?? '');
    if (message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _channelTag(AppLocalizations l10n, String channelType) {
    return switch (channelType) {
      'SYSTEM' => l10n.inboxChannelSystemTag,
      'MODERATION_APPEAL' => l10n.inboxChannelAppealTag,
      _ => l10n.inboxChannelDirectTag,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = [
      l10n.inboxTabAll,
      l10n.inboxTabDirect,
      l10n.inboxTabSystem,
      l10n.inboxTabArchived,
    ];
    final threads = _controller.threads;
    final loading = _controller.loading;
    final error = _controller.error;
    final selectedFilterIndex = _controller.selectedFilterIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inboxScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: loading ? null : _controller.loadInbox,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewDirectMessageDialog(),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.inboxNewDirectMessageTooltip),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return ChoiceChip(
                  label: Text(filters[index]),
                  selected: selectedFilterIndex == index,
                  onSelected: (_) => _controller.selectFilter(index),
                );
              },
            ),
          ),
          Expanded(
            child: loading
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
                                onPressed: _controller.loadInbox,
                                child: Text(l10n.inboxRetryButton),
                              ),
                            ],
                          ),
                        ),
                      )
                    : threads.isEmpty
                        ? Center(child: Text(l10n.inboxEmptyState))
                        : ListView.separated(
                            itemCount: threads.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final thread = threads[index];
                              final others = thread.participants
                                  .where(
                                    (p) => p.userId != widget.currentUserId,
                                  )
                                  .map((p) => p.nickname)
                                  .join(', ');
                              final hasUnread = thread.unreadCount > 0;

                              return ListTile(
                                leading: Badge(
                                  isLabelVisible: hasUnread,
                                  label: Text('${thread.unreadCount}'),
                                  child: Icon(
                                    thread.channelType == 'SYSTEM'
                                        ? Icons.campaign_outlined
                                        : thread.channelType ==
                                                'MODERATION_APPEAL'
                                            ? Icons.gavel_outlined
                                            : Icons.mail_outline,
                                  ),
                                ),
                                title: Text(
                                  thread.subject,
                                  style: TextStyle(
                                    fontWeight: hasUnread
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                subtitle: Text(
                                  '${_channelTag(l10n, thread.channelType)}'
                                  '${others.isNotEmpty ? ' • $others' : ''}'
                                  '${thread.status == 'CLOSED' ? ' • ${l10n.inboxThreadClosedBadge}' : ''}',
                                ),
                                trailing: IconButton(
                                  tooltip: selectedFilterIndex == 3
                                      ? l10n.inboxUnarchiveTooltip
                                      : l10n.inboxArchiveTooltip,
                                  icon: Icon(
                                    selectedFilterIndex == 3
                                        ? Icons.unarchive_outlined
                                        : Icons.archive_outlined,
                                  ),
                                  onPressed: () => _toggleArchive(l10n, thread),
                                ),
                                onTap: () => _openThread(thread.id),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
