import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import '../../utils/number_formatter.dart';
import 'colony_meta.dart';

class ActiveConstructionCard extends StatelessWidget {
  final AppLocalizations l10n;
  final PendingGameEvent activeBuild;
  final Duration remaining;
  final DateTime serverNow;

  const ActiveConstructionCard({
    super.key,
    required this.l10n,
    required this.activeBuild,
    required this.remaining,
    required this.serverNow,
  });

  @override
  Widget build(BuildContext context) {
    final bType = activeBuild.buildingType ?? BuildingType.administrativeCenter;
    final meta = buildingMeta(l10n, bType);
    final targetLevel = activeBuild.targetLevel ?? 1;

    final totalSeconds = activeBuild.executeAt.difference(serverNow).inSeconds;
    final progress = totalSeconds > 0
        ? (1.0 - (remaining.inSeconds / totalSeconds)).clamp(0.0, 1.0)
        : 1.0;

    return Card(
      color: Theme.of(context)
          .colorScheme
          .primaryContainer
          .withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(meta.icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.colonyUpgradingToLevel(meta.name, targetLevel),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  formatDuration(remaining),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      ),
    );
  }
}
