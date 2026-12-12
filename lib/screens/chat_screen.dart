import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/chat_models.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';
import '../widgets/report_player_dialog.dart';

class ChatScreen extends StatefulWidget {
  final SocialSessionController socialController;
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String currentUserId;
  final void Function(String targetNickname)? onOpenDirectMessage;

  const ChatScreen({
    super.key,
    required this.socialController,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUserId,
    this.onOpenDirectMessage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.socialController.addListener(_onControllerUpdated);
  }

  @override
  void dispose() {
    widget.socialController.removeListener(_onControllerUpdated);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    setState(() {});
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

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    widget.socialController.sendChatMessage(text);
    _inputController.clear();
  }

  String _statusLabel(AppLocalizations l10n, ChatConnectionStatus status) {
    return switch (status) {
      ChatConnectionStatus.connected => l10n.chatStatusConnected,
      ChatConnectionStatus.connecting => l10n.chatStatusConnecting,
      ChatConnectionStatus.reconnecting => l10n.chatStatusReconnecting,
      ChatConnectionStatus.error => l10n.chatStatusError,
      ChatConnectionStatus.disconnected => l10n.chatStatusDisconnected,
    };
  }

  Color _statusColor(ChatConnectionStatus status) {
    return switch (status) {
      ChatConnectionStatus.connected => Colors.green,
      ChatConnectionStatus.connecting ||
      ChatConnectionStatus.reconnecting => Colors.amber,
      ChatConnectionStatus.error ||
      ChatConnectionStatus.disconnected => Colors.redAccent,
    };
  }

  Future<void> _openReportDialog(
    AppLocalizations l10n,
    ChatMessageEvent msg,
  ) async {
    final reported = await ReportPlayerDialog.show(
      context,
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      targetNickname: msg.senderNickname,
      sourceType: 'CHAT',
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

  Future<void> _openPlayerProfile(
    AppLocalizations l10n,
    ChatMessageEvent message,
  ) async {
    final shouldReport = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.chatPlayerProfileTitle(message.senderNickname)),
        content: Text(message.senderNickname),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.flag_outlined),
            label: Text(l10n.chatActionReportPlayer),
          ),
        ],
      ),
    );
    if (shouldReport == true && mounted) {
      final reported = await ReportPlayerDialog.show(
        context,
        apiClient: widget.apiClient,
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        targetNickname: message.senderNickname,
        sourceType: 'PROFILE',
      );
      if (reported == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.reportSubmittedSnackBar(message.senderNickname)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ctrl = widget.socialController;
    final channels = ctrl.channels;
    final messages = ctrl.activeChannelMessages;
    final chatError = ctrl.lastChatError;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatScreenTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 10,
                  color: _statusColor(ctrl.connectionStatus),
                ),
                const SizedBox(width: 6),
                Text(
                  _statusLabel(l10n, ctrl.connectionStatus),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (channels.length > 1)
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: channels.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final ch = channels[index];
                  final selected = ch.code == ctrl.activeChannelCode;
                  return ChoiceChip(
                    label: Text('# ${ch.name}'),
                    selected: selected,
                    onSelected: (_) => ctrl.selectChannel(ch.code),
                  );
                },
              ),
            ),
          if (chatError != null)
            MaterialBanner(
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
              content: Text(
                chatError.message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: ctrl.clearChatError,
                  child: Text(l10n.chatCloseErrorBannerButton),
                ),
              ],
            ),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      l10n.chatEmptyChannelHint,
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMine = msg.senderUserId == widget.currentUserId;
                      final time = msg.sentAt.toLocal().toString().substring(
                        11,
                        16,
                      );

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '[$time] ',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (!isMine)
                              PopupMenuButton<String>(
                                tooltip: l10n.chatPlayerActionsTooltip,
                                onSelected: (action) {
                                  if (action == 'dm') {
                                    widget.onOpenDirectMessage?.call(
                                      msg.senderNickname,
                                    );
                                  } else if (action == 'profile') {
                                    _openPlayerProfile(l10n, msg);
                                  } else if (action == 'report') {
                                    _openReportDialog(l10n, msg);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'profile',
                                    child: ListTile(
                                      dense: true,
                                      leading: const Icon(Icons.person_outline),
                                      title: Text(
                                        l10n.chatActionViewPlayerProfile,
                                      ),
                                    ),
                                  ),
                                  if (widget.onOpenDirectMessage != null)
                                    PopupMenuItem(
                                      value: 'dm',
                                      child: ListTile(
                                        dense: true,
                                        leading: const Icon(Icons.mail_outline),
                                        title: Text(
                                          l10n.chatActionSendDirectMessage,
                                        ),
                                      ),
                                    ),
                                  PopupMenuItem(
                                    value: 'report',
                                    child: ListTile(
                                      dense: true,
                                      leading: const Icon(Icons.flag_outlined),
                                      title: Text(l10n.chatActionReportPlayer),
                                    ),
                                  ),
                                ],
                                child: Text(
                                  '${msg.senderNickname}: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                              )
                            else
                              Text(
                                '${msg.senderNickname}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            Expanded(child: Text(msg.content)),
                            if (!isMine)
                              IconButton(
                                tooltip: l10n.chatActionReportPlayer,
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints.tightFor(
                                  width: 36,
                                  height: 36,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () => _openReportDialog(l10n, msg),
                                icon: const Icon(Icons.flag_outlined, size: 18),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: l10n.chatMessageInputHint,
                      border: const OutlineInputBorder(),
                      counterText: '',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: l10n.chatSendTooltip,
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
