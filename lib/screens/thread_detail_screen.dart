import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';
import '../widgets/report_player_dialog.dart';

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
  final _replyController = TextEditingController();
  final _scrollController = ScrollController();

  MessageThreadDetail? _detail;
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialDetail != null) {
      _detail = widget.initialDetail;
      _loading = false;
      _markAsReadSilently();
    } else {
      _loadDetail();
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _markAsReadSilently() async {
    try {
      await widget.apiClient.markThreadAsRead(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        threadId: widget.threadId,
      );
      widget.onThreadUpdated?.call();
    } catch (_) {}
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final detail = await widget.apiClient.fetchThreadDetail(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        threadId: widget.threadId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
      await _markAsReadSilently();
      _scrollToBottom();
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
    final text = _replyController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final sent = await widget.apiClient.replyToThread(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        threadId: widget.threadId,
        body: text,
      );
      if (!mounted) return;
      _replyController.clear();
      setState(() {
        _sending = false;
        if (_detail != null) {
          final updatedList = [..._detail!.messages.content, sent];
          _detail = MessageThreadDetail(
            thread: _detail!.thread,
            messages: PagedResponse(
              content: updatedList,
              page: _detail!.messages.page,
              size: _detail!.messages.size,
              totalElements: _detail!.messages.totalElements + 1,
              totalPages: _detail!.messages.totalPages,
              last: _detail!.messages.last,
            ),
          );
        }
      });
      widget.onThreadUpdated?.call();
      _scrollToBottom();
    } on ApiProblem catch (problem) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(problem.displayMessage)));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final thread = _detail?.thread;
    final messages = _detail?.messages.content ?? const [];
    final canReply =
        thread != null &&
        thread.status == 'OPEN' &&
        thread.channelType != 'SYSTEM';

    return Scaffold(
      appBar: AppBar(
        title: Text(thread?.subject ?? l10n.inboxScreenTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadDetail,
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
                      onPressed: _loadDetail,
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
                      ? Center(child: Text(l10n.threadDetailEmptyMessages))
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
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              msg.senderNickname,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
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
                                        Text(msg.body),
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
                            enabled: !_sending,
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
                          onPressed: _sending ? null : _sendReply,
                          icon: _sending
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
