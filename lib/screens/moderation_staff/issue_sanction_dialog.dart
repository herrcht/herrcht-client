import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/moderation_models.dart';
import '../../utils/moderation_messaging_validators.dart';
import 'moderation_labels.dart';

typedef IssueSanctionCallback = Future<void> Function({
  required String targetNickname,
  required SanctionType type,
  required int? durationMinutes,
  required String reason,
  required String internalNote,
  required String reportId,
});

class IssueSanctionDialog extends StatefulWidget {
  final String? prefillNickname;
  final String? prefillReportId;
  final IssueSanctionCallback onIssue;

  const IssueSanctionDialog({
    super.key,
    this.prefillNickname,
    this.prefillReportId,
    required this.onIssue,
  });

  @override
  State<IssueSanctionDialog> createState() => _IssueSanctionDialogState();
}

class _IssueSanctionDialogState extends State<IssueSanctionDialog> {
  late final TextEditingController _nickController;
  final _durationController = TextEditingController(text: '60');
  final _reasonController = TextEditingController();
  final _internalNoteController = TextEditingController();
  late final TextEditingController _reportIdController;
  SanctionType _selectedType = SanctionType.warning;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nickController = TextEditingController(
      text: widget.prefillNickname ?? '',
    );
    _reportIdController = TextEditingController(
      text: widget.prefillReportId ?? '',
    );
  }

  @override
  void dispose() {
    _nickController.dispose();
    _durationController.dispose();
    _reasonController.dispose();
    _internalNoteController.dispose();
    _reportIdController.dispose();
    super.dispose();
  }

  Future<void> _submit(int? parsedDuration) async {
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await widget.onIssue(
        targetNickname: _nickController.text,
        type: _selectedType,
        durationMinutes: parsedDuration,
        reason: _reasonController.text,
        internalNote: _internalNoteController.text,
        reportId: _reportIdController.text,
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
    final needsDuration = ModerationMessagingValidators.requiresDuration(
      _selectedType,
    );
    final parsedDuration = needsDuration
        ? int.tryParse(_durationController.text.trim())
        : null;
    final isNickValid = ModerationMessagingValidators.isValidTargetNickname(
      _nickController.text,
    );
    final isDurationValid =
        ModerationMessagingValidators.isValidSanctionDuration(
          _selectedType,
          parsedDuration,
        );
    final isReasonValid = ModerationMessagingValidators.isValidSanctionReason(
      _reasonController.text,
    );
    final isInternalValid =
        ModerationMessagingValidators.isValidSanctionInternalNote(
          _internalNoteController.text,
        );
    final canSubmit =
        isNickValid &&
        isDurationValid &&
        isReasonValid &&
        isInternalValid &&
        !_saving;

    return AlertDialog(
      title: Text(l10n.staffIssueSanctionTitle),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nickController,
                enabled: !_saving,
                maxLength: 50,
                decoration: InputDecoration(
                  labelText: l10n.staffTargetNicknameLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _dialogError = null),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<SanctionType>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  labelText: l10n.staffSanctionTypeLabel,
                  border: const OutlineInputBorder(),
                ),
                items: SanctionType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(sanctionTypeLabel(l10n, t)),
                      ),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() {
                            _selectedType = val;
                            _dialogError = null;
                          });
                        }
                      },
              ),
              if (needsDuration) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _durationController,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.staffSanctionDurationMinutesLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() => _dialogError = null),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _reasonController,
                enabled: !_saving,
                maxLines: 3,
                maxLength:
                    ModerationMessagingValidators.sanctionReasonMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.staffSanctionReasonLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _dialogError = null),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _internalNoteController,
                enabled: !_saving,
                maxLines: 2,
                maxLength:
                    ModerationMessagingValidators.sanctionInternalNoteMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.staffInternalNoteLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _dialogError = null),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _reportIdController,
                enabled: !_saving,
                decoration: InputDecoration(
                  labelText: l10n.staffRelatedReportIdLabel,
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
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: canSubmit ? () => _submit(parsedDuration) : null,
          child: Text(l10n.staffIssueSanctionAction),
        ),
      ],
    );
  }
}
