import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';

class ReportPlayerDialog extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final String targetNickname;
  final String sourceType; // CHAT, DIRECT_MESSAGE, PROFILE
  final String? referenceId;

  const ReportPlayerDialog({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.targetNickname,
    this.sourceType = 'CHAT',
    this.referenceId,
  });

  static Future<bool?> show(
    BuildContext context, {
    required HerrchtApiClient apiClient,
    required String baseUrl,
    required String authToken,
    required String targetNickname,
    String sourceType = 'CHAT',
    String? referenceId,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => ReportPlayerDialog(
        apiClient: apiClient,
        baseUrl: baseUrl,
        authToken: authToken,
        targetNickname: targetNickname,
        sourceType: sourceType,
        referenceId: referenceId,
      ),
    );
  }

  @override
  State<ReportPlayerDialog> createState() => _ReportPlayerDialogState();
}

class _ReportPlayerDialogState extends State<ReportPlayerDialog> {
  static const List<String> _categoryCodes = [
    'HARASSMENT',
    'SPAM',
    'IMPERSONATION',
    'CHEATING',
    'OTHER',
  ];

  String _selectedCategory = 'HARASSMENT';
  final _descriptionController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n, String code) {
    return switch (code) {
      'HARASSMENT' => l10n.reportCategoryHarassment,
      'SPAM' => l10n.reportCategorySpam,
      'IMPERSONATION' => l10n.reportCategoryImpersonation,
      'CHEATING' => l10n.reportCategoryCheating,
      _ => l10n.reportCategoryOther,
    };
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final description = _descriptionController.text.trim();
    if (!ModerationMessagingValidators.isValidReportDescription(description)) {
      setState(() {
        _error = l10n.reportDescriptionMinLengthError;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.apiClient.submitReport(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        targetNickname: widget.targetNickname,
        category: _selectedCategory,
        sourceType: widget.sourceType,
        referenceId: widget.referenceId,
        description: description,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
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
      title: Text(l10n.reportDialogTitle(widget.targetNickname)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: l10n.reportCategoryLabel,
                  border: const OutlineInputBorder(),
                ),
                items: _categoryCodes
                    .map(
                      (code) => DropdownMenuItem<String>(
                        value: code,
                        child: Text(_categoryLabel(l10n, code)),
                      ),
                    )
                    .toList(),
                onChanged: _submitting
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                enabled: !_submitting,
                maxLines: 4,
                maxLength:
                    ModerationMessagingValidators.reportDescriptionMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.reportDescriptionLabel,
                  hintText: l10n.reportDescriptionHint,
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
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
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
              : const Icon(Icons.flag_outlined),
          label: Text(l10n.reportSubmitButton),
        ),
      ],
    );
  }
}
