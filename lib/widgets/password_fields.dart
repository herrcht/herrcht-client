import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../utils/naming_and_password_validator.dart';

class HoldToPeekPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? helperText;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  const HoldToPeekPasswordField({
    super.key,
    required this.controller,
    required this.labelText,
    this.helperText,
    this.autofillHints,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
  });

  @override
  State<HoldToPeekPasswordField> createState() =>
      _HoldToPeekPasswordFieldState();
}

class _HoldToPeekPasswordFieldState extends State<HoldToPeekPasswordField> {
  bool _peeking = false;

  void _setPeeking(bool value) {
    if (_peeking != value) {
      setState(() => _peeking = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return TextFormField(
      controller: widget.controller,
      obscureText: !_peeking,
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: InputDecoration(
        labelText: widget.labelText,
        helperText: widget.helperText,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: Tooltip(
          message: l10n.holdToPeekPasswordTooltip,
          child: Listener(
            onPointerDown: (_) => _setPeeking(true),
            onPointerUp: (_) => _setPeeking(false),
            onPointerCancel: (_) => _setPeeking(false),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onExit: (_) => _setPeeking(false),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  _peeking ? Icons.visibility : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordStrengthIndicator extends StatelessWidget {
  final PasswordStrengthResult result;

  const PasswordStrengthIndicator({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    if (result.level == PasswordStrengthLevel.empty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    final (Color color, String label) = switch (result.level) {
      PasswordStrengthLevel.empty => (Colors.grey, ''),
      PasswordStrengthLevel.weak => (
          Colors.redAccent,
          l10n.passwordStrengthWeak,
        ),
      PasswordStrengthLevel.fair => (
          Colors.orangeAccent,
          l10n.passwordStrengthFair,
        ),
      PasswordStrengthLevel.good => (
          Colors.lightGreenAccent,
          l10n.passwordStrengthGood,
        ),
      PasswordStrengthLevel.strong => (
          Colors.greenAccent,
          l10n.passwordStrengthStrong,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: result.progress,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _RequirementBadge(
                met: result.meetsMinimumLength,
                label: l10n.passwordReqMinLength,
              ),
              _RequirementBadge(
                met: result.hasUpperAndLower,
                label: l10n.passwordReqUpperLower,
              ),
              _RequirementBadge(
                met: result.hasNumber,
                label: l10n.passwordReqNumber,
              ),
              _RequirementBadge(
                met: result.hasSymbol,
                label: l10n.passwordReqSymbol,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequirementBadge extends StatelessWidget {
  final bool met;
  final String label;

  const _RequirementBadge({required this.met, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = met ? Colors.greenAccent : Colors.white54;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_outline : Icons.radio_button_unchecked,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: color),
        ),
      ],
    );
  }
}