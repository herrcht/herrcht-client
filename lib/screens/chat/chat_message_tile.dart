import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/chat_models.dart';

class ChatMessageTile extends StatelessWidget {
  final ChatMessageEvent message;
  final bool isMine;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenReport;
  final void Function(String targetNickname)? onOpenDirectMessage;

  const ChatMessageTile({
    super.key,
    required this.message,
    required this.isMine,
    required this.onOpenProfile,
    required this.onOpenReport,
    this.onOpenDirectMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = message.sentAt.toLocal().toString().substring(11, 16);
    final msg = message;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('[$time] ', style: theme.textTheme.bodySmall),
          if (!isMine)
            PopupMenuButton<String>(
              tooltip: l10n.chatPlayerActionsTooltip,
              onSelected: (action) {
                if (action == 'dm') {
                  onOpenDirectMessage?.call(msg.senderNickname);
                } else if (action == 'profile') {
                  onOpenProfile();
                } else if (action == 'report') {
                  onOpenReport();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'profile',
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.person_outline),
                    title: Text(l10n.chatActionViewPlayerProfile),
                  ),
                ),
                if (onOpenDirectMessage != null)
                  PopupMenuItem(
                    value: 'dm',
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.mail_outline),
                      title: Text(l10n.chatActionSendDirectMessage),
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
                  color: theme.colorScheme.primary,
                ),
              ),
            )
          else
            Text(
              '${msg.senderNickname}: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          Expanded(child: Text(msg.content)),
          if (!isMine)
            IconButton(
              tooltip: l10n.chatActionReportPlayer,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              padding: EdgeInsets.zero,
              onPressed: onOpenReport,
              icon: const Icon(Icons.flag_outlined, size: 18),
            ),
        ],
      ),
    );
  }
}
