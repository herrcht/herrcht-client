import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/messaging_models.dart';
import '../../utils/moderation_messaging_validators.dart';

typedef AppealSubmitCallback = Future<MessageThreadDetail> Function({
  required String sanctionId,
  required String subject,
  required String body,
});

/// Diálogo de criação de apelação de sanção.
///
/// A chamada de API é injetada via [onSubmit] para manter a view desacoplada
/// do controller/serviço.
class AppealSanctionDialog extends StatefulWidget {
  final String sanctionId;
  final String subject;
  final AppealSubmitCallback onSubmit;

  const AppealSanctionDialog({
    super.key,
    required this.sanctionId,
    required this.subject,
    required this.onSubmit,
  });

  @override
  State<AppealSanctionDialog> createState() => _AppealSanctionDialogState();
}

class _AppealSanctionDialogState extends State<AppealSanctionDialog> {
  final _bodyController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final body = _bodyController.text.trim();
    if (!ModerationMessagingValidators.isValidBody(body)) {
      setState(() => _error = l10n.mySanctionsAppealBodyRequired);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final detail = await widget.onSubmit(
        sanctionId: widget.sanctionId,
        subject: widget.subject,
        body: body,
      );
      if (mounted) Navigator.of(context).pop(detail);
    } on ApiProblem catch (problem) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = problem.displayMessage;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.mySanctionsAppealDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.mySanctionsAppealDialogHint),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              enabled: !_submitting,
              minLines: 4,
              maxLines: 8,
              maxLength: ModerationMessagingValidators.defaultBodyMaxLength,
              decoration: InputDecoration(
                labelText: l10n.mySanctionsAppealBodyLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton.icon(
          onPressed: _submitting ? null : () => _submit(l10n),
          icon: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send),
          label: Text(l10n.mySanctionsAppealSubmitButton),
        ),
      ],
    );
  }
}
