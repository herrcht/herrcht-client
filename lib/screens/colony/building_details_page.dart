import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/economy_coefficients.dart';
import '../../models/planet_state.dart';
import '../../utils/building_catalog_projection.dart';
import '../../utils/number_formatter.dart';
import 'colony_meta.dart';

Future<void> openBuildingDetailsPage(
  BuildContext context, {
  required AppLocalizations l10n,
  required PlanetState state,
  required BuildingInfo building,
  EconomyCoefficients coefficients = EconomyCoefficients.defaultCatalog,
}) {
  return Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => BuildingDetailsPage(
        l10n: l10n,
        state: state,
        building: building,
        coefficients: coefficients,
      ),
    ),
  );
}

class BuildingDetailsPage extends StatelessWidget {
  final AppLocalizations l10n;
  final PlanetState state;
  final BuildingInfo building;
  final EconomyCoefficients coefficients;

  const BuildingDetailsPage({
    super.key,
    required this.l10n,
    required this.state,
    required this.building,
    this.coefficients = EconomyCoefficients.defaultCatalog,
  });

  double _adminAtLevel(double base, double multiplier, int level) {
    if (level <= 0 || base == 0) return 0;
    return base * math.pow(multiplier, level - 1);
  }

  String _formatPop(AppLocalizations l10n, double value) => formatPopulation(
        value,
        billion: l10n.colonyScaleBillion,
        trillion: l10n.colonyScaleTrillion,
        quadrillion: l10n.colonyScaleQuadrillion,
        quintillion: l10n.colonyScaleQuintillion,
        sextillion: l10n.colonyScaleSextillion,
      );

  String _formatCreditsRate(AppLocalizations l10n, double value) =>
      formatCreditsPerHour(
        value,
        trillion: l10n.colonyScaleTrillion,
        quadrillion: l10n.colonyScaleQuadrillion,
        quintillion: l10n.colonyScaleQuintillion,
        sextillion: l10n.colonyScaleSextillion,
        septillion: l10n.colonyScaleSeptillion,
      );

  String _describeAdminImpact(BuildingSpec spec, int level) {
    final cap =
        _adminAtLevel(spec.baseAdminCapacity, spec.adminMultiplier, level);
    final comp =
        _adminAtLevel(spec.baseAdminComplexity, spec.adminMultiplier, level);
    final parts = <String>[];
    if (cap > 0) {
      parts.add('${formatAdministration(cap)} ${l10n.buildingMetricAdminCap}');
    }
    if (comp > 0) {
      parts.add('${formatAdministration(comp)} ${l10n.buildingMetricAdminComp}');
    }
    return parts.join(' • ');
  }

  String _describeAdminDelta(
    BuildingSpec spec,
    int currentLevel,
    int prevLevel,
  ) {
    final dCap = _adminAtLevel(
          spec.baseAdminCapacity,
          spec.adminMultiplier,
          currentLevel,
        ) -
        _adminAtLevel(
          spec.baseAdminCapacity,
          spec.adminMultiplier,
          prevLevel,
        );
    final dComp = _adminAtLevel(
          spec.baseAdminComplexity,
          spec.adminMultiplier,
          currentLevel,
        ) -
        _adminAtLevel(
          spec.baseAdminComplexity,
          spec.adminMultiplier,
          prevLevel,
        );

    final parts = <String>[];
    if (dCap.abs() >= 0.0001) {
      parts.add('${formatAdministration(dCap)} ${l10n.buildingMetricAdminCap}');
    }
    if (dComp.abs() >= 0.0001) {
      parts.add('${formatAdministration(dComp)} ${l10n.buildingMetricAdminComp}');
    }
    return parts.join(' • ');
  }

  String _describeEffectiveImpact(
    BuildingLevelProjection proj,
    double acceleration,
    double productionFactor,
  ) {
    final parts = <String>[];

    proj.productionPerHour.forEach((res, amount) {
      final effective = amount * acceleration * productionFactor;
      parts.add(
        l10n.colonyPerHourSuffix(
          '${formatRate(effective, unit: 'g')} ${resourceLabel(l10n, res)}',
        ),
      );
    });

    proj.consumptionPerHour.forEach((res, amount) {
      final effective = amount * acceleration;
      parts.add(
        l10n.colonyPerHourSuffix(
          '${formatRate(-effective, unit: 'g')} ${resourceLabel(l10n, res)}',
        ),
      );
    });

    if (proj.storageBonus > 0) {
      parts.add(
        '${formatRate(proj.storageBonus, unit: 'g')} ${l10n.buildingMetricStorage}',
      );
    }
    if (proj.housingBonus > 0) {
      parts.add(
        '${_formatPop(l10n, proj.housingBonus)} ${l10n.buildingMetricHousing}',
      );
    }
    if (proj.jobSlots > 0) {
      final maxCredits = proj.jobSlots *
          proj.creditPerWorkerPerHour *
          acceleration *
          productionFactor;
      parts.add(
        '${_formatPop(l10n, proj.jobSlots)} ${l10n.buildingMetricJobs} '
        '(${_formatCreditsRate(l10n, maxCredits)})',
      );
    }

    return parts.isEmpty ? '—' : parts.join(' • ');
  }

  String _describeDeltaOnly({
    required BuildingLevelProjection current,
    required BuildingLevelProjection previous,
    required BuildingSpec spec,
    required int prevLevel,
    required double acceleration,
    required double productionFactor,
  }) {
    final parts = <String>[];

    final allProdRes = <ResourceType>{
      ...current.productionPerHour.keys,
      ...previous.productionPerHour.keys,
    };
    for (final res in allProdRes) {
      final diff = ((current.productionPerHour[res] ?? 0) -
              (previous.productionPerHour[res] ?? 0)) *
          acceleration *
          productionFactor;
      if (diff.abs() >= 0.05) {
        parts.add(
          l10n.colonyPerHourSuffix(
            '${formatRate(diff, unit: 'g')} ${resourceLabel(l10n, res)}',
          ),
        );
      }
    }

    final allConsRes = <ResourceType>{
      ...current.consumptionPerHour.keys,
      ...previous.consumptionPerHour.keys,
    };
    for (final res in allConsRes) {
      final diff = ((current.consumptionPerHour[res] ?? 0) -
              (previous.consumptionPerHour[res] ?? 0)) *
          acceleration;
      if (diff.abs() >= 0.05) {
        parts.add(
          l10n.colonyPerHourSuffix(
            '${formatRate(-diff, unit: 'g')} ${resourceLabel(l10n, res)}',
          ),
        );
      }
    }

    final dStorage = current.storageBonus - previous.storageBonus;
    if (dStorage.abs() >= 0.5) {
      parts.add('${formatRate(dStorage, unit: 'g')} ${l10n.buildingMetricStorage}');
    }

    final dHousing = current.housingBonus - previous.housingBonus;
    if (dHousing.abs() >= 0.5) {
      parts.add('${_formatPop(l10n, dHousing)} ${l10n.buildingMetricHousing}');
    }

    final dJobs = current.jobSlots - previous.jobSlots;
    if (dJobs.abs() >= 0.5) {
      parts.add('${_formatPop(l10n, dJobs)} ${l10n.buildingMetricJobs}');
    }

    if (prevLevel > 0) {
      final adminDelta =
          _describeAdminDelta(spec, current.targetLevel, prevLevel);
      if (adminDelta.isNotEmpty) {
        parts.add(adminDelta);
      }
    }

    return parts.isEmpty ? '—' : parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final meta = buildingMeta(l10n, building.type);
    final theme = Theme.of(context);
    final spec = coefficients.specFor(building.type);
    final rules = coefficients.rules;
    final acceleration = coefficients.acceleration;
    final productionFactor =
        state.productionFactor > 0 ? state.productionFactor : 1.0;

    final currentEnergyNet = state.energy.production - state.energy.consumption;

    final adminLevel = state.buildings
        .firstWhere(
          (b) => b.type == BuildingType.administrativeCenter,
          orElse: () => BuildingInfo(
            type: BuildingType.administrativeCenter,
            currentLevel: 1,
            nextLevel: 2,
            upgradeCreditCost: 0,
            upgradeResourceCosts: const {},
            upgradeDurationSeconds: 0,
          ),
        )
        .currentLevel;

    final currentProjection = building.currentLevel > 0
        ? BuildingCatalogProjection.projectTransition(
            spec: spec,
            rules: rules,
            fromLevel: building.currentLevel - 1,
            adminCenterLevel: adminLevel,
            corruptionRate: state.planet.corruption,
            acceleration: acceleration,
          )
        : null;

    final projections = BuildingCatalogProjection.projectNextLevels(
      type: building.type,
      currentLevel: building.currentLevel,
      adminCenterLevel: adminLevel,
      corruptionRate: state.planet.corruption,
      acceleration: acceleration,
      coefficients: coefficients,
      count: 20,
    );

    String formatScaledCredits(double value) => formatCredits(
          value,
          trillion: l10n.colonyScaleTrillion,
          quadrillion: l10n.colonyScaleQuadrillion,
          quintillion: l10n.colonyScaleQuintillion,
          sextillion: l10n.colonyScaleSextillion,
          septillion: l10n.colonyScaleSeptillion,
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.buildingDetailsPageTitle(meta.name)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(meta.icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.name, style: theme.textTheme.headlineSmall),
                    Text(
                      l10n.colonyLevelLabel(building.currentLevel),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (currentEnergyNet < 0)
                Chip(
                  label: Text(
                    l10n.buildingEnergyDeficitBadge(
                      formatEnergy(currentEnergyNet),
                    ),
                  ),
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.18),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                meta.description,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
          if (currentProjection != null) ...[
            const SizedBox(height: 12),
            Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.buildingCurrentLevelGainTitle(building.currentLevel),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      [
                        _describeEffectiveImpact(
                          currentProjection,
                          acceleration,
                          productionFactor,
                        ),
                        _describeAdminImpact(spec, building.currentLevel),
                      ].where((s) => s.isNotEmpty && s != '—').join(' • '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: ExpansionTile(
              title: Text(
                l10n.buildingLegendTitle,
                style: theme.textTheme.titleSmall,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText(
                    [
                      l10n.buildingLegendStorage,
                      l10n.buildingLegendJobs,
                      l10n.buildingLegendHousing,
                      l10n.buildingLegendAdminCap,
                      l10n.buildingLegendAdminComp,
                    ].join('\n'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.buildingNext20LevelsTitle,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              headingRowHeight: 42,
              dataRowMinHeight: 50,
              dataRowMaxHeight: 76,
              border: TableBorder.all(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              columns: [
                DataColumn(label: Text(l10n.buildingColLevel)),
                DataColumn(label: Text(l10n.buildingColImpact)),
                DataColumn(label: Text(l10n.buildingColDeltaPrevious)),
                DataColumn(label: Text(l10n.buildingColEnergyAfter)),
                DataColumn(label: Text(l10n.buildingColCost)),
                DataColumn(label: Text(l10n.buildingColTime)),
              ],
              rows: List.generate(projections.length, (index) {
                final proj = projections[index];
                final prevProj =
                    index == 0 ? currentProjection : projections[index - 1];
                final prevLevel = proj.targetLevel - 1;

                final deltaText = prevProj == null
                    ? '—'
                    : _describeDeltaOnly(
                        current: proj,
                        previous: prevProj,
                        spec: spec,
                        prevLevel: prevLevel,
                        acceleration: acceleration,
                        productionFactor: productionFactor,
                      );

                final levelEnergyDelta =
                    proj.energyProduction - proj.energyConsumption;
                final afterEnergyNet = currentEnergyNet + levelEnergyDelta;

                final costParts = <String>[
                  '\$ ${formatScaledCredits(-proj.creditCost)}',
                  ...proj.resourceCosts.entries.map(
                    (e) => '${formatSI(-e.value, unit: 'g')} ${resourceLabel(l10n, e.key)}',
                  ),
                ];

                final impactParts = <String>[
                  _describeEffectiveImpact(
                    proj,
                    acceleration,
                    productionFactor,
                  ),
                  _describeAdminImpact(spec, proj.targetLevel),
                ].where((s) => s.isNotEmpty && s != '—').join(' • ');

                return DataRow(
                  cells: [
                    DataCell(
                      SelectableText(
                        'Lv. ${proj.targetLevel}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      SelectableText(
                        impactParts.isEmpty ? '—' : impactParts,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    DataCell(
                      SelectableText(
                        deltaText,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    DataCell(
                      SelectableText(
                        l10n.buildingEnergyAfterSummary(
                          formatEnergy(afterEnergyNet),
                          formatEnergy(currentEnergyNet),
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: afterEnergyNet >= 0
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                      ),
                    ),
                    DataCell(
                      SelectableText(
                        costParts.join(' '),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    DataCell(
                      SelectableText(
                        formatDuration(Duration(seconds: proj.durationSeconds)),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}