import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/moderation_messaging_validators.dart';

class ModerationBroadcastTab extends StatelessWidget {
  final TextEditingController roleController;
  final TextEditingController subjectController;
  final TextEditingController bodyController;
  final bool sending;
  final VoidCallback onChanged;
  final VoidCallback onSend;

  const ModerationBroadcastTab({
    super.key,
    required this.roleController,
    required this.subjectController,
    required this.bodyController,
    required this.sending,
    required this.onChanged,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roleValid =
        ModerationMessagingValidators.isValidBroadcastTargetRoleCode(
          roleController.text,
        );
    final subjectValid = ModerationMessagingValidators.isValidSubject(
      subjectController.text,
    );
    final bodyValid = ModerationMessagingValidators.isValidBody(
      bodyController.text,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: roleController,
                enabled: !sending,
                maxLength:
                    ModerationMessagingValidators.targetRoleCodeMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.staffBroadcastTargetRoleLabel,
                  hintText: l10n.staffBroadcastTargetRoleHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => onChanged(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subjectController,
                enabled: !sending,
                maxLength:
                    ModerationMessagingValidators.defaultSubjectMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.dmSubjectLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => onChanged(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                enabled: !sending,
                maxLines: 6,
                maxLength: ModerationMessagingValidators.defaultBodyMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.dmBodyLabel,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => onChanged(),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: roleValid && subjectValid && bodyValid && !sending
                    ? onSend
                    : null,
                icon: sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.campaign_outlined),
                label: Text(l10n.staffBroadcastSendAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
