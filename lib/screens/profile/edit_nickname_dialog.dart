import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/user_profile.dart';
import '../../utils/naming_and_password_validator.dart';

class EditNicknameDialog extends StatefulWidget {
  final String currentNickname;
  final AppLocalizations l10n;
  final Future<UserProfile> Function(String newNickname) onSave;

  const EditNicknameDialog({
    super.key,
    required this.currentNickname,
    required this.l10n,
    required this.onSave,
  });

  @override
  State<EditNicknameDialog> createState() => _EditNicknameDialogState();
}

class _EditNicknameDialogState extends State<EditNicknameDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _submitError;
  String? _takenNicknameNormalized;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentNickname);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String raw) => raw.trim().toLowerCase();

  bool get _isNicknameTaken {
    if (_takenNicknameNormalized == null) return false;
    return _normalize(_controller.text) == _takenNicknameNormalized;
  }

  DateTime? _cooldownUntilFromDetail(String detail) {
    final match = RegExp(r'\bafter\s+(.+)$').firstMatch(detail);
    if (match == null) return null;
    final value = match.group(1)!.trim().replaceFirst(RegExp(r'\.$'), '');
    return DateTime.tryParse(value);
  }

  String _localizeError(ApiProblem problem) {
    switch (problem.code) {
      case 'NICKNAME_IN_QUARANTINE':
        return widget.l10n.nicknameInQuarantineError;
      case 'NICKNAME_CHANGE_COOLDOWN':
        final until = _cooldownUntilFromDetail(problem.detail);
        if (until == null) return widget.l10n.nicknameCooldownGenericError;
        final remaining = until.toUtc().difference(DateTime.now().toUtc());
        if (remaining <= Duration.zero) {
          return widget.l10n.nicknameCooldownGenericError;
        }
        final minutes = (remaining.inSeconds / 60).ceil();
        final String formatted;
        if (minutes >= 24 * 60) {
          formatted = widget.l10n.nicknameCooldownDays(
            (minutes / (24 * 60)).ceil(),
          );
        } else if (minutes >= 60) {
          formatted = widget.l10n.nicknameCooldownHours((minutes / 60).ceil());
        } else {
          formatted = widget.l10n.nicknameCooldownMinutes(minutes);
        }
        return widget.l10n.nicknameChangeCooldownRemaining(formatted);
      case 'VALIDATION_ERROR':
        return widget.l10n.nicknameInvalidError;
      default:
        return problem.displayMessage;
    }
  }

  Future<void> _submit() async {
    final trimmed = _controller.text.trim();
    if (!InputValidators.isValidNickname(trimmed) ||
        _isNicknameTaken ||
        _saving) {
      return;
    }

    if (trimmed == widget.currentNickname) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _saving = true;
      _submitError = null;
    });

    try {
      final updated = await widget.onSave(trimmed);
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      if (e.code == 'NICKNAME_ALREADY_IN_USE') {
        setState(() {
          _saving = false;
          _takenNicknameNormalized = _normalize(trimmed);
        });
      } else {
        setState(() {
          _saving = false;
          _submitError = _localizeError(e);
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = widget.l10n.nicknameChangeFailedError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final trimmed = _controller.text.trim();
    final isFormatValid = InputValidators.isValidNickname(trimmed);
    final isTaken = _isNicknameTaken;
    final canSave = isFormatValid && !isTaken && !_saving;

    final String? fieldError = _controller.text.isNotEmpty && !isFormatValid
        ? l10n.nicknameInvalidError
        : isTaken
            ? l10n.nicknameAlreadyInUseError
            : null;

    return AlertDialog(
      title: Text(l10n.editNicknameDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              enabled: !_saving,
              autofocus: true,
              maxLength: InputValidators.nicknameMaxLength,
              textInputAction: TextInputAction.done,
              onChanged: (value) => setState(() {
                _submitError = null;
                if (_takenNicknameNormalized != null &&
                    _normalize(value) != _takenNicknameNormalized) {
                  _takenNicknameNormalized = null;
                }
              }),
              onSubmitted: (_) => canSave ? _submit() : null,
              decoration: InputDecoration(
                labelText: l10n.nicknameLabel,
                border: const OutlineInputBorder(),
                errorText: fieldError,
                errorMaxLines: 3,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 10),
              Text(
                _submitError!,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: canSave ? _submit : null,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.saveButton),
        ),
      ],
    );
  }
}
