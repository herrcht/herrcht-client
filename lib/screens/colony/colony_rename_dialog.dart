import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/planet_state.dart';
import '../../utils/naming_and_password_validator.dart';

class RenameColonyDialog extends StatefulWidget {
  final String currentName;
  final AppLocalizations l10n;
  final Future<PlanetState?> Function(String newName) onSave;

  const RenameColonyDialog({
    super.key,
    required this.currentName,
    required this.l10n,
    required this.onSave,
  });

  @override
  State<RenameColonyDialog> createState() => _RenameColonyDialogState();
}

class _RenameColonyDialogState extends State<RenameColonyDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final trimmed = _controller.text.trim();
    if (!InputValidators.isValidColonyName(trimmed) || _saving) return;

    if (trimmed == widget.currentName) {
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
      setState(() {
        _saving = false;
        _submitError = e.displayMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final trimmed = _controller.text.trim();
    final isValid = InputValidators.isValidColonyName(trimmed);

    return AlertDialog(
      title: Text(l10n.colonyRenameDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              enabled: !_saving,
              autofocus: true,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {
                _submitError = null;
              }),
              onSubmitted: (_) => isValid ? _submit() : null,
              decoration: InputDecoration(
                labelText: l10n.colonyNameLabel,
                border: const OutlineInputBorder(),
                errorText: _controller.text.isNotEmpty && !isValid
                    ? l10n.colonyNameInvalidError
                    : null,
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
          onPressed: (!isValid || _saving) ? null : _submit,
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
