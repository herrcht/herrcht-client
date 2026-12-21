import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/directory_server.dart';
import '../models/server_status.dart';
import '../utils/directory_l10n.dart';
import '../utils/server_compatibility.dart';
import 'external_link_dialog.dart';

class DiscoveredServerCard extends StatelessWidget {
  final DiscoveredServerItem item;
  final ServerStatus? publicStatus;
  final ServerCompatibilityResult? compatibility;
  final String normalizedUrl;
  final Widget? versionChip;
  final VoidCallback onShowDetails;
  final VoidCallback onSaveToMyServers;
  final VoidCallback onConnect;

  const DiscoveredServerCard({
    super.key,
    required this.item,
    required this.publicStatus,
    required this.compatibility,
    required this.normalizedUrl,
    this.versionChip,
    required this.onShowDetails,
    required this.onSaveToMyServers,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeLocale = Localizations.maybeLocaleOf(context);
    final entry = item.entry;
    final description = entry.localizedDescription(activeLocale) ?? '';
    final regionLabel =
        DirectoryLocalizationHelper.regionLabel(l10n, entry.region);

    // Evita repetir a tag "official" caso o badge oficial já esteja no cabeçalho
    final visibleTags = entry.tags
        .where(
          (tag) => !(entry.official && tag.trim().toLowerCase() == 'official'),
        )
        .toList();

    final isStarting = publicStatus != null && !publicStatus!.online;
    final isOnline = item.isOnline && !isStarting;

    final canConnect = !item.isChecking &&
        isOnline &&
        (compatibility == null || compatibility!.isAllowed);

    final statusText = item.isChecking
        ? '...'
        : isOnline
            ? (item.latencyMs != null
                ? l10n.onlineWithPing(item.latencyMs!)
                : l10n.onlineStatus)
            : isStarting
                ? l10n.serverStartingStatus
                : l10n.offlineStatus;

    final Color indicatorColor = isOnline
        ? Colors.greenAccent
        : (isStarting ? Colors.amber : Colors.redAccent);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (item.isChecking)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    Icons.circle,
                    size: 14,
                    color: indicatorColor,
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (isOnline && versionChip != null) ...[
                  versionChip!,
                  const SizedBox(width: 6),
                ],
                if (entry.official) ...[
                  _CardBadgeChip(
                    label: l10n.officialBadge,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 6),
                ],
                _CardBadgeChip(
                  label: regionLabel,
                  color: Colors.deepPurple,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${entry.baseUrl} • $statusText',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(fontSize: 13)),
            ],
            if (visibleTags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: visibleTags
                    .map(
                      (tag) => _CardBadgeChip(
                        label: DirectoryLocalizationHelper.tagLabel(l10n, tag),
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (publicStatus != null &&
                (publicStatus!.links.homepageUrl != null ||
                    publicStatus!.links.termsOfServiceUrl != null ||
                    publicStatus!.links.codeOfConductUrl != null)) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (publicStatus!.links.homepageUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.public, size: 14),
                      label: Text(
                        l10n.linkHomepageLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkHomepageLabel,
                        rawUrl: publicStatus!.links.homepageUrl!,
                      ),
                    ),
                  if (publicStatus!.links.termsOfServiceUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.description_outlined, size: 14),
                      label: Text(
                        l10n.linkTermsLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkTermsLabel,
                        rawUrl: publicStatus!.links.termsOfServiceUrl!,
                      ),
                    ),
                  if (publicStatus!.links.codeOfConductUrl != null)
                    ActionChip(
                      avatar: const Icon(Icons.gavel_outlined, size: 14),
                      label: Text(
                        l10n.linkConductLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => confirmAndLaunchExternalUrl(
                        context,
                        label: l10n.linkConductLabel,
                        rawUrl: publicStatus!.links.codeOfConductUrl!,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (publicStatus != null) ...[
                  IconButton(
                    tooltip: l10n.serverInfoTooltip,
                    icon: const Icon(Icons.info_outline),
                    onPressed: onShowDetails,
                  ),
                  const SizedBox(width: 4),
                ],
                OutlinedButton.icon(
                  onPressed: item.isSavedManually ? null : onSaveToMyServers,
                  icon: Icon(
                    item.isSavedManually
                        ? Icons.bookmark_added
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(
                    item.isSavedManually
                        ? l10n.alreadySaved
                        : l10n.saveToMyServers,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: canConnect ? onConnect : null,
                  icon: Icon(
                    isStarting ? Icons.hourglass_top_rounded : Icons.login,
                    size: 18,
                  ),
                  label: Text(
                    isStarting ? l10n.serverStartingStatus : l10n.connectButton,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBadgeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _CardBadgeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}