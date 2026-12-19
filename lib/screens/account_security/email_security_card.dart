import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../widgets/password_fields.dart';

/// Card de segurança e gerenciamento de e-mail da conta.
///
/// Exibe o estado atual do e-mail, o formulário para vincular ou solicitar troca,
/// a etapa de confirmação por código (quando aplicável), a ação de desvincular
/// e as mensagens de feedback da última operação.
class EmailSecurityCard extends StatelessWidget {
  final AppLocalizations l10n;
  final UserProfile profile;
  final TextEditingController emailController;
  final TextEditingController currentPasswordController;
  final TextEditingController codeController;
  final TextEditingController removePasswordController;

  /// Bloqueia campos e botões enquanto uma requisição está em andamento.
  final bool busy;

  /// Indica que um código de verificação já foi emitido para a conta.
  final bool codeAvailable;

  /// Mensagem de sucesso ou instrução exibida ao final do card.
  final String? message;

  /// Mensagem de erro exibida ao final do card.
  final String? error;

  final VoidCallback onRequestEmailChange;
  final VoidCallback onResendCode;
  final VoidCallback onConfirmEmail;
  final VoidCallback onUnlinkEmail;

  const EmailSecurityCard({
    super.key,
    required this.l10n,
    required this.profile,
    required this.emailController,
    required this.currentPasswordController,
    required this.codeController,
    required this.removePasswordController,
    required this.busy,
    required this.codeAvailable,
    required this.message,
    required this.error,
    required this.onRequestEmailChange,
    required this.onResendCode,
    required this.onConfirmEmail,
    required this.onUnlinkEmail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Destaca o status com a cor primária apenas quando o e-mail já foi verificado.
    final statusColor = profile.emailVerified
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Título da seção
            Text(
              l10n.emailAccountSectionTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // Resumo do e-mail atual e status de verificação
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.email.isEmpty
                        ? l10n.emailNotProvidedLabel
                        : profile.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.emailVerified
                        ? l10n.emailVerifiedStatus
                        : l10n.emailNotVerifiedStatus,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Campo para informar novo e-mail (vinculação inicial ou troca)
            TextField(
              controller: emailController,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                hintText: l10n.newEmailHint,
                border: const OutlineInputBorder(),
              ),
            ),

            // Contas já verificadas exigem a senha atual antes de solicitar a troca.
            if (profile.emailVerified) ...[
              const SizedBox(height: 14),
              HoldToPeekPasswordField(
                controller: currentPasswordController,
                labelText: l10n.currentPasswordLabel,
                autofillHints: const [AutofillHints.password],
              ),
            ],
            const SizedBox(height: 16),

            // Botão principal: muda o rótulo conforme o e-mail já esteja verificado
            SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: busy ? null : onRequestEmailChange,
                child: Text(
                  profile.emailVerified
                      ? l10n.requestEmailChangeButton
                      : l10n.linkEmailButton,
                ),
              ),
            ),

            // Bloco de confirmação por código (visível quando há código disponível
            // ou quando o e-mail já está verificado)
            if (codeAvailable || profile.emailVerified) ...[
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),
              TextField(
                controller: codeController,
                enabled: !busy,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.securityCodeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                runAlignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: busy ? null : onResendCode,
                    child: Text(l10n.resendCodeButton),
                  ),
                  FilledButton(
                    onPressed: busy ? null : onConfirmEmail,
                    child: Text(l10n.confirmEmailButton),
                  ),
                ],
              ),
            ],

            // Bloco de desvinculação (exibido apenas se existir e-mail associado)
            if (profile.email.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),

              // Reconfirmação de senha apenas para contas com e-mail verificado
              if (profile.emailVerified) ...[
                HoldToPeekPasswordField(
                  controller: removePasswordController,
                  labelText: l10n.currentPasswordLabel,
                  autofillHints: const [AutofillHints.password],
                ),
                const SizedBox(height: 14),
              ],
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onUnlinkEmail,
                  icon: const Icon(Icons.link_off),
                  label: Text(l10n.unlinkEmailButton),
                ),
              ),
            ],

            // Feedback de sucesso/aviso da última ação
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],

            // Feedback de erro da última ação
            if (error != null) ...[
              const SizedBox(height: 12),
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
    );
  }
}