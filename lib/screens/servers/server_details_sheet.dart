import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../l10n/app_localizations.dart';
import '../../models/server_entry.dart';
import '../../models/server_status.dart';
import '../../utils/safe_markdown.dart';
import '../../utils/server_compatibility.dart';
import '../../widgets/external_link_dialog.dart';
import 'doc_navigation_tile.dart';
import 'external_link_tile.dart';
import 'server_version_chip.dart';

Future<void> showServerDetailsSheet(
  BuildContext context, {
  required ServerEntry server,
  required ServerStatus status,
  required ServerCompatibilityResult? compatibility,
  required VoidCallback onEnterServer,
  required void Function(String title, String markdown) onOpenDoc,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetCtx) {
      final l10n = AppLocalizations.of(sheetCtx);
      final theme = Theme.of(sheetCtx);
      final compat = compatibility;
      final preparedMotd = SafeMarkdown.prepareForRendering(status.docs.motd);
      final hasAnyLink = status.links.homepageUrl != null ||
          status.links.termsOfServiceUrl != null ||
          status.links.codeOfConductUrl != null;

      return DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    status.serverName,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (compat != null)
                  ServerVersionChip(l10n: l10n, compat: compat),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${server.baseUrl}${status.pingMs != null ? " • ${status.pingMs} ms" : ""}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: status.online
                  ? () {
                      Navigator.pop(sheetCtx);
                      onEnterServer();
                    }
                  : null,
              icon: Icon(
                !status.online
                    ? Icons.hourglass_top_rounded
                    : (server.isAuthenticated ? Icons.public : Icons.login),
              ),
              label: Text(
                !status.online
                    ? l10n.serverStartingStatus
                    : (server.isAuthenticated
                        ? l10n.enterColonyButton
                        : l10n.loginOrRegisterButton),
              ),
            ),
            if (preparedMotd.trim().isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.campaign_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.docMotdTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: MarkdownBody(
                  data: preparedMotd,
                  selectable: true,
                  onTapLink: (text, href, title) {
                    if (href != null && href.isNotEmpty) {
                      confirmAndLaunchExternalUrl(
                        sheetCtx,
                        label: text.isNotEmpty
                            ? text
                            : l10n.documentLinkFallbackLabel,
                        rawUrl: href,
                      );
                    }
                  },
                ),
              ),
            ],
            const Divider(height: 24),
            if (status.docs.welcome.trim().isNotEmpty)
              DocNavigationTile(
                icon: Icons.waving_hand_outlined,
                title: l10n.docWelcomeTitle,
                subtitle: l10n.docWelcomeSubtitle,
                onTap: () => onOpenDoc(
                  l10n.docWelcomeTitle,
                  status.docs.welcome,
                ),
              ),
            if (status.docs.rules.trim().isNotEmpty)
              DocNavigationTile(
                icon: Icons.rule_folder_outlined,
                title: l10n.docRulesTitle,
                subtitle: l10n.docRulesSubtitle,
                onTap: () => onOpenDoc(
                  l10n.docRulesTitle,
                  status.docs.rules,
                ),
              ),
            if (hasAnyLink) ...[
              const Divider(height: 24),
              Text(
                l10n.externalLinksSectionTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (status.links.homepageUrl != null)
                ExternalLinkTile(
                  icon: Icons.public,
                  label: l10n.linkHomepageLabel,
                  url: status.links.homepageUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkHomepageLabel,
                    rawUrl: status.links.homepageUrl!,
                  ),
                ),
              if (status.links.termsOfServiceUrl != null)
                ExternalLinkTile(
                  icon: Icons.description_outlined,
                  label: l10n.linkTermsLabel,
                  url: status.links.termsOfServiceUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkTermsLabel,
                    rawUrl: status.links.termsOfServiceUrl!,
                  ),
                ),
              if (status.links.codeOfConductUrl != null)
                ExternalLinkTile(
                  icon: Icons.gavel_outlined,
                  label: l10n.linkConductLabel,
                  url: status.links.codeOfConductUrl!,
                  onTap: () => confirmAndLaunchExternalUrl(
                    sheetCtx,
                    label: l10n.linkConductLabel,
                    rawUrl: status.links.codeOfConductUrl!,
                  ),
                ),
            ],
          ],
        ),
      );
    },
  );
}
