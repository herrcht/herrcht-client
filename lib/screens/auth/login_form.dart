import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/password_fields.dart';

/// Seção de formulário do modo de login.
class AuthLoginForm extends StatelessWidget {
  final AppLocalizations l10n;
  final TextEditingController nicknameController;
  final TextEditingController passwordController;
  final bool enabled;
  final bool showForgotPassword;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<String>? onPasswordChanged;
  final VoidCallback? onSubmitted;
  final VoidCallback? onForgotPassword;
  final FormFieldValidator<String> nicknameValidator;
  final FormFieldValidator<String> passwordValidator;

  const AuthLoginForm({
    super.key,
    required this.l10n,
    required this.nicknameController,
    required this.passwordController,
    required this.enabled,
    required this.showForgotPassword,
    required this.nicknameValidator,
    required this.passwordValidator,
    this.onNicknameChanged,
    this.onPasswordChanged,
    this.onSubmitted,
    this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: nicknameController,
          enabled: enabled,
          autofillHints: const [
            AutofillHints.username,
            AutofillHints.nickname,
          ],
          decoration: InputDecoration(
            labelText: l10n.nicknameLabel,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.badge_outlined),
          ),
          textInputAction: TextInputAction.next,
          onChanged: onNicknameChanged,
          validator: nicknameValidator,
        ),
        const SizedBox(height: 14),
        HoldToPeekPasswordField(
          controller: passwordController,
          labelText: l10n.passwordLabel,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onChanged: onPasswordChanged,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          validator: passwordValidator,
        ),
        if (showForgotPassword)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: enabled ? onForgotPassword : null,
              child: Text(l10n.forgotPasswordButton),
            ),
          ),
      ],
    );
  }
}
