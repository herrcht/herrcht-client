import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/moderation_models.dart';
import '../../utils/moderation_messaging_validators.dart';

typedef RevokeSanctionCallback = Future<void> Function({
  required String reason,
});

class RevokeSanctionDialog extends StatefulWidget {
  final ModerationSanction sanction;
  final RevokeSanctionCallback onRevoke;

  const RevokeSanctionDialog({
    super.key,
    required this.sanction,
    required this.onRevoke,
  });

  @override
  State<RevokeSanctionDialog> createState() => _RevokeSanctionDialogState();
}

class _RevokeSanctionDialogState extends State<RevokeSanctionDialog> {
  final _reasonController = TextEditingController();
  String? _dialogError;
  bool _saving = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onRevoke(reason: _reasonController.text);
      if (mounted) Navigator.pop(context, true);
    } on ApiProblem catch (p) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = p.displayMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dialogError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isReasonValid = ModerationMessagingValidators.isValidRevokeReason(
      _reasonController.text,
    );
    return AlertDialog(
      title: Text(l10n.staffRevokeSanctionTitle(widget.sanction.targetNickname)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _reasonController,
            enabled: !_saving,
            maxLines: 3,
            maxLength: ModerationMessagingValidators.revokeReasonMaxLength,
            decoration: InputDecoration(
              labelText: l10n.staffRevokeReasonLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() => _dialogError = null),
          ),
          if (_dialogError != null) ...[
            const SizedBox(height: 10),
            Text(
              _dialogError!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: isReasonValid && !_saving ? _submit : null,
          child: Text(l10n.staffRevokeAction),
        ),
      ],
    );
  }
}
