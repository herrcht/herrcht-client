import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/thread_detail_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';
import '../utils/safe_markdown.dart';
import '../widgets/report_player_dialog.dart';
import '../widgets/external_link_dialog.dart';

class ThreadDetailScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String currentUserId;
  final String threadId;
  final MessageThreadDetail? initialDetail;
  final VoidCallback? onThreadUpdated;

  const ThreadDetailScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUserId,
    required this.threadId,
    this.initialDetail,
    this.onThreadUpdated,
  });

  @override
  State<ThreadDetailScreen> createState() => _ThreadDetailScreenState();
}

class _ThreadDetailScreenState extends State<ThreadDetailScreen> {
  late final ThreadDetailController _controller;
  final _replyController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = ThreadDetailController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      threadId: widget.threadId,
      onThreadUpdated: widget.onThreadUpdated,
    )..addListener(_onControllerChanged);
    _initialize();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _controller.initialize(widget.initialDetail);
    if (mounted) _scrollToBottom();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendReply() async {
    final sent = await _controller.sendReply(_replyController.text);
    if (!mounted) return;
    if (sent) {
      _replyController.clear();
      _scrollToBottom();
    } else if (_controller.actionError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_controller.actionError!)),
      );
    }
  }

  Future<void> _reportMessage(AppLocalizations l10n, ThreadMessage msg) async {
    final reported = await ReportPlayerDialog.show(
      context,
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      targetNickname: msg.senderNickname,
      sourceType: 'DIRECT_MESSAGE',
      referenceId: msg.id,
    );
    if (reported == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.reportSubmittedSnackBar(msg.senderNickname)),
        ),
      );
    }
  }

  Future<void> _openSafeLink(String? text, String? href) async {
    if (!mounted) return;
    final rawUrl = href?.trim() ?? '';
    if (rawUrl.isEmpty) return;

    final label = (text != null && text.trim().isNotEmpty)
        ? text.trim()
        : rawUrl;

    await confirmAndLaunchExternalUrl(
      context,
      label: label,
      rawUrl: rawUrl,
    );
  }

  Widget _buildMessageBody(
    BuildContext context,
    ThreadMessage msg,
    bool renderMarkdown,
  ) {
    if (!renderMarkdown) {
      return SelectableText(msg.body);
    }

    final theme = Theme.of(context);
    final safeData = SafeMarkdown.prepareForRendering(msg.body);

    return MarkdownBody(
      data: safeData,
      selectable: true,
      onTapLink: (text, href, _) => _openSafeLink(text, href),
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: theme.textTheme.bodyMedium,
        code: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
        codeblockDecoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        blockquoteDecoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: theme.colorScheme.primary,
              width: 3,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = _controller.detail;
    final loading = _controller.loading;
    final sending = _controller.sending;
    final error = _controller.error;
    final thread = detail?.thread;
    final messages = detail?.messages.content ?? const [];
    final canReply =
        thread != null &&
        thread.status == 'OPEN' &&
        thread.channelType != 'SYSTEM';
    final isSystemThread = thread?.channelType == 'SYSTEM';

    return Scaffold(
      appBar: AppBar(
        title: Text(thread?.subject ?? l10n.inboxScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: loading ? null : _controller.loadDetail,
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
                          onPressed: _controller.loadDetail,
                          child: Text(l10n.inboxRetryButton),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: messages.isEmpty
                          ? Center(
                              child: Text(l10n.threadDetailEmptyMessages),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final msg = messages[index];
                                final isMine =
                                    msg.senderUserId == widget.currentUserId;
                                final timestamp = msg.createdAt
                                    .toLocal()
                                    .toString()
                                    .substring(0, 16);
                                final renderMarkdown =
                                    isSystemThread || msg.systemGenerated;

                                return Align(
                                  alignment: isMine
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 520,
                                    ),
                                    child: Card(
                                      color: msg.systemGenerated
                                          ? Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer
                                          : isMine
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .primaryContainer
                                              : null,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  msg.senderNickname,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      timestamp,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall,
                                                    ),
                                                    if (!isMine &&
                                                        !msg.systemGenerated)
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.flag_outlined,
                                                          size: 16,
                                                        ),
                                                        tooltip: l10n
                                                            .threadDetailReportSenderTooltip,
                                                        onPressed: () =>
                                                            _reportMessage(
                                                              l10n,
                                                              msg,
                                                            ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            _buildMessageBody(
                                              context,
                                              msg,
                                              renderMarkdown,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(height: 1),
                    if (canReply)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _replyController,
                                enabled: !sending,
                                maxLength: ModerationMessagingValidators
                                    .defaultBodyMaxLength,
                                decoration: InputDecoration(
                                  hintText: l10n.threadDetailReplyHint,
                                  border: const OutlineInputBorder(),
                                  counterText: '',
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _sendReply(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              tooltip: l10n.chatSendTooltip,
                              onPressed: sending ? null : _sendReply,
                              icon: sending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.send),
                            ),
                          ],
                        ),
                      )
                    else if (thread != null && thread.status == 'CLOSED')
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          l10n.threadDetailClosedNotice,
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
    );
  }
}