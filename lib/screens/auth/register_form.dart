import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/naming_and_password_validator.dart';
import '../../widgets/password_fields.dart';

/// Seção de formulário do modo de cadastro.
class AuthRegisterForm extends StatelessWidget {
  final AppLocalizations l10n;
  final TextEditingController nicknameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final PasswordStrengthResult passwordStrength;
  final bool enabled;
  final bool mailEnabled;
  final bool Function(String value) isNicknameTaken;
  final bool Function(String value) isEmailTaken;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<String>? onEmailChanged;
  final ValueChanged<String>? onPasswordChanged;
  final VoidCallback? onConfirmChanged;
  final VoidCallback? onSubmitted;
  final FormFieldValidator<String> nicknameValidator;
  final FormFieldValidator<String> emailValidator;
  final FormFieldValidator<String> passwordValidator;
  final FormFieldValidator<String> confirmPasswordValidator;

  const AuthRegisterForm({
    super.key,
    required this.l10n,
    required this.nicknameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.passwordStrength,
    required this.enabled,
    required this.mailEnabled,
    required this.isNicknameTaken,
    required this.isEmailTaken,
    required this.nicknameValidator,
    required this.emailValidator,
    required this.passwordValidator,
    required this.confirmPasswordValidator,
    this.onNicknameChanged,
    this.onEmailChanged,
    this.onPasswordChanged,
    this.onConfirmChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: nicknameController,
          enabled: enabled,
          autofillHints: const [AutofillHints.nickname, AutofillHints.username],
          decoration: InputDecoration(
            labelText: l10n.nicknameLabel,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.badge_outlined),
          ),
          textInputAction: TextInputAction.next,
          onChanged: onNicknameChanged,
          validator: nicknameValidator,
        ),
        if (mailEnabled) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: emailController,
            enabled: enabled,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: l10n.emailOptionalLabel,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: onEmailChanged,
            validator: emailValidator,
          ),
        ],
        const SizedBox(height: 14),
        HoldToPeekPasswordField(
          controller: passwordController,
          labelText: l10n.passwordLabel,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          onChanged: onPasswordChanged,
          validator: passwordValidator,
        ),
        PasswordStrengthIndicator(result: passwordStrength),
        const SizedBox(height: 14),
        HoldToPeekPasswordField(
          controller: confirmPasswordController,
          labelText: l10n.confirmPasswordLabel,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onChanged: (_) => onConfirmChanged?.call(),
          onFieldSubmitted: (_) => onSubmitted?.call(),
          validator: confirmPasswordValidator,
        ),
      ],
    );
  }
}
