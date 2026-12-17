import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/moderation_models.dart';
import '../../utils/moderation_messaging_validators.dart';
import 'moderation_labels.dart';

typedef ReviewReportCallback = Future<void> Function({
  required ReportStatus status,
  required String resolutionNote,
  required String resultingSanctionId,
});

class ReviewReportDialog extends StatefulWidget {
  final ModerationReport report;
  final ReviewReportCallback onReview;

  const ReviewReportDialog({
    super.key,
    required this.report,
    required this.onReview,
  });

  @override
  State<ReviewReportDialog> createState() => _ReviewReportDialogState();
}

class _ReviewReportDialogState extends State<ReviewReportDialog> {
  final _noteController = TextEditingController();
  final _sanctionIdController = TextEditingController();
  late ReportStatus _nextStatus;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nextStatus = widget.report.status == ReportStatus.open
        ? ReportStatus.underReview
        : ReportStatus.resolved;
  }

  @override
  void dispose() {
    _noteController.dispose();
    _sanctionIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onReview(
        status: _nextStatus,
        resolutionNote: _noteController.text,
        resultingSanctionId: _sanctionIdController.text,
      );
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
    final isNoteValid = ModerationMessagingValidators.isValidResolutionNote(
      _noteController.text,
    );
    return AlertDialog(
      title: Text(l10n.staffReviewReportTitle(widget.report.targetNickname)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ReportStatus>(
              initialValue: _nextStatus,
              decoration: InputDecoration(
                labelText: l10n.staffReportNextStatusLabel,
                border: const OutlineInputBorder(),
              ),
              items:
                  const [
                        ReportStatus.underReview,
                        ReportStatus.resolved,
                        ReportStatus.dismissed,
                      ]
                      .map(
                        (st) => DropdownMenuItem(
                          value: st,
                          child: Text(reportStatusLabel(l10n, st)),
                        ),
                      )
                      .toList(),
              onChanged: _saving
                  ? null
                  : (val) {
                      if (val != null) {
                        setState(() => _nextStatus = val);
                      }
                    },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              enabled: !_saving,
              maxLines: 3,
              maxLength:
                  ModerationMessagingValidators.reviewResolutionNoteMaxLength,
              decoration: InputDecoration(
                labelText: l10n.staffResolutionNoteLabel,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() => _dialogError = null),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _sanctionIdController,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: l10n.staffResultingSanctionIdLabel,
                border: const OutlineInputBorder(),
              ),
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
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: !_saving && isNoteValid ? _submit : null,
          child: Text(l10n.saveButton),
        ),
      ],
    );
  }
}
