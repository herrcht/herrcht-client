import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';

class NewDirectMessageDialog extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String? initialRecipientNickname;

  const NewDirectMessageDialog({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    this.initialRecipientNickname,
  });

  static Future<MessageThreadDetail?> show(
    BuildContext context, {
    required HerrchtApiClient apiClient,
    required String baseUrl,
    required String authToken,
    String? initialRecipientNickname,
  }) {
    return showDialog<MessageThreadDetail>(
      context: context,
      builder: (_) => NewDirectMessageDialog(
        apiClient: apiClient,
        baseUrl: baseUrl,
        authToken: authToken,
        initialRecipientNickname: initialRecipientNickname,
      ),
    );
  }

  @override
  State<NewDirectMessageDialog> createState() => _NewDirectMessageDialogState();
}

class _NewDirectMessageDialogState extends State<NewDirectMessageDialog> {
  late final TextEditingController _recipientController;
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController(
      text: widget.initialRecipientNickname ?? '',
    );
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final recipient = _recipientController.text.trim();
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();

    if (!ModerationMessagingValidators.isValidTargetNickname(recipient) ||
        !ModerationMessagingValidators.isValidSubject(subject) ||
        !ModerationMessagingValidators.isValidBody(body)) {
      setState(() {
        _error = l10n.newDmValidationError;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final created = await widget.apiClient.startDirectThread(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        recipientNickname: recipient,
        subject: subject,
        body: body,
      );
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } on ApiProblem catch (problem) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = problem.displayMessage;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.newDmDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _recipientController,
                enabled: !_submitting,
                decoration: InputDecoration(
                  labelText: l10n.newDmRecipientLabel,
                  hintText: l10n.newDmRecipientHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subjectController,
                enabled: !_submitting,
                maxLength:
                    ModerationMessagingValidators.defaultSubjectMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.newDmSubjectLabel,
                  hintText: l10n.newDmSubjectHint,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bodyController,
                enabled: !_submitting,
                maxLines: 4,
                maxLength: ModerationMessagingValidators.defaultBodyMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.newDmBodyLabel,
                  hintText: l10n.newDmBodyHint,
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
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.reportCancelButton),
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
          label: Text(l10n.newDmSendButton),
        ),
      ],
    );
  }
}
