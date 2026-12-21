import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../utils/naming_and_password_validator.dart';
import '../../widgets/password_fields.dart';

class PasswordSecurityCard extends StatelessWidget {
  final AppLocalizations l10n;
  final UserProfile profile;
  final bool mailEnabled;
  final GlobalKey<FormState> formKey;
  final TextEditingController currentPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmNewPasswordController;
  final TextEditingController codeController;
  final PasswordStrengthResult passwordStrength;
  final bool busy;
  final bool canSubmit;
  final bool codeRequired;
  final bool codeAvailable;
  final String? message;
  final String? error;
  final VoidCallback onRequestCode;
  final VoidCallback onChangePassword;
  final ValueChanged<String>? onNewPasswordChanged;
  final VoidCallback? onConfirmPasswordChanged;
  final FormFieldValidator<String>? newPasswordValidator;
  final FormFieldValidator<String>? confirmPasswordValidator;

  const PasswordSecurityCard({
    super.key,
    required this.l10n,
    required this.profile,
    required this.mailEnabled,
    required this.formKey,
    required this.currentPasswordController,
    required this.newPasswordController,
    required this.confirmNewPasswordController,
    required this.codeController,
    required this.passwordStrength,
    required this.busy,
    required this.canSubmit,
    required this.codeRequired,
    required this.codeAvailable,
    required this.message,
    required this.error,
    required this.onRequestCode,
    required this.onChangePassword,
    this.onNewPasswordChanged,
    this.onConfirmPasswordChanged,
    this.newPasswordValidator,
    this.confirmPasswordValidator,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showCodeField =
        codeRequired || (profile.emailVerified && codeAvailable);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.changePasswordTitle,
                style: theme.textTheme.titleMedium,
              ),
              if (mailEnabled && profile.emailVerified) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onRequestCode,
                    icon: const Icon(Icons.mark_email_read_outlined),
                    label: Text(l10n.sendPasswordCodeButton),
                  ),
                ),
              ],
              if (message != null) ...[
                const SizedBox(height: 12),
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              HoldToPeekPasswordField(
                controller: currentPasswordController,
                labelText: l10n.currentPasswordLabel,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              HoldToPeekPasswordField(
                controller: newPasswordController,
                labelText: l10n.newPasswordLabel,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                onChanged: onNewPasswordChanged,
                validator: newPasswordValidator,
              ),
              PasswordStrengthIndicator(result: passwordStrength),
              const SizedBox(height: 14),
              HoldToPeekPasswordField(
                controller: confirmNewPasswordController,
                labelText: l10n.confirmPasswordLabel,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: showCodeField
                    ? TextInputAction.next
                    : TextInputAction.done,
                onChanged: (_) => onConfirmPasswordChanged?.call(),
                onFieldSubmitted:
                    !showCodeField && canSubmit && !busy
                        ? (_) => onChangePassword()
                        : null,
                validator: confirmPasswordValidator,
              ),
              if (showCodeField) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: codeController,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.securityCodeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted:
                      canSubmit && !busy ? (_) => onChangePassword() : null,
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: (busy || !canSubmit) ? null : onChangePassword,
                  child: Text(l10n.changePasswordButton),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 14),
                Text(
                  error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}