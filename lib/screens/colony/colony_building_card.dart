import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import 'colony_cost_pill.dart';
import 'colony_meta.dart';
import '../../utils/number_formatter.dart';

class ColonyBuildingCard extends StatelessWidget {
  final AppLocalizations l10n;
  final PlanetState state;
  final BuildingInfo building;
  final double liveCredits;
  final DateTime now;
  final BuildingType? upgradingBuilding;
  final bool hasActiveBuild;
  final VoidCallback onTap;
  final VoidCallback onUpgrade;

  const ColonyBuildingCard({
    super.key,
    required this.l10n,
    required this.state,
    required this.building,
    required this.liveCredits,
    required this.now,
    required this.upgradingBuilding,
    required this.hasActiveBuild,
    required this.onTap,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final meta = buildingMeta(l10n, building.type);

    final hasEnoughCredits = liveCredits >= building.upgradeCreditCost;
    var hasEnoughResources = true;
    for (final entry in building.upgradeResourceCosts.entries) {
      final avail = state.currentResourceAmountAt(entry.key, now);
      if (avail < entry.value) {
        hasEnoughResources = false;
        break;
      }
    }

    final canAfford = hasEnoughCredits && hasEnoughResources;
    final isThisUpgrading = upgradingBuilding == building.type;
    final canTrigger =
        !hasActiveBuild && canAfford && upgradingBuilding == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(meta.icon, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                meta.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.analytics_outlined,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        Text(
                          meta.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(l10n.colonyLevelLabel(building.currentLevel)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ColonyCostPill(
                    icon: Icons.monetization_on_outlined,
                    label: formatCredits(
                      building.upgradeCreditCost,
                      trillion: l10n.colonyScaleTrillion,
                      quadrillion: l10n.colonyScaleQuadrillion,
                      quintillion: l10n.colonyScaleQuintillion,
                      sextillion: l10n.colonyScaleSextillion,
                      septillion: l10n.colonyScaleSeptillion,
                    ),
                    affordable: hasEnoughCredits,
                  ),
                  ...building.upgradeResourceCosts.entries.map((entry) {
                    final avail =
                        state.currentResourceAmountAt(entry.key, now);
                    return ColonyCostPill(
                      icon: resourceIcon(entry.key),
                      label:
                          '${resourceLabel(l10n, entry.key)}: ${formatResourceAmount(entry)}',
                      affordable: avail >= entry.value,
                    );
                  }),
                  ColonyCostPill(
                    icon: Icons.schedule,
                    label: formatDuration(
                      Duration(seconds: building.upgradeDurationSeconds),
                    ),
                    affordable: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: canTrigger ? onUpgrade : null,
                  icon: isThisUpgrading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upgrade, size: 18),
                  label: Text(
                    hasActiveBuild
                        ? l10n.colonyQueueBusy
                        : !canAfford
                            ? l10n.colonyInsufficientFunds
                            : l10n.colonyUpgradeAction(building.nextLevel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
