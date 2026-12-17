import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import '../../utils/building_catalog_projection.dart';
import '../../utils/number_formatter.dart';
import 'colony_meta.dart';

void showBuildingDetailsSheet(
  BuildContext context, {
  required AppLocalizations l10n,
  required PlanetState state,
  required BuildingInfo building,
}) {
  final meta = buildingMeta(l10n, building.type);
  final theme = Theme.of(context);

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

  final projections = BuildingCatalogProjection.projectNextLevels(
    type: building.type,
    currentLevel: building.currentLevel,
    adminCenterLevel: adminLevel,
    corruptionRate: state.planet.corruption,
    acceleration: state.acceleration,
    count: 20,
  );

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetCtx) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            children: [
              Icon(meta.icon, size: 30, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.name,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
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
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              meta.description,
              style: theme.textTheme.bodyMedium,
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
              headingRowHeight: 40,
              dataRowMinHeight: 46,
              dataRowMaxHeight: 64,
              border: TableBorder.all(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              columns: [
                DataColumn(label: Text(l10n.buildingColLevel)),
                DataColumn(label: Text(l10n.buildingColImpact)),
                DataColumn(label: Text(l10n.buildingColEnergy)),
                DataColumn(label: Text(l10n.buildingColCost)),
                DataColumn(label: Text(l10n.buildingColTime)),
              ],
              rows: projections.map((proj) {
                final costParts = <String>[
                  '${proj.creditCost.toInt()} Cr',
                  ...proj.resourceCosts.entries.map(
                    (e) => '${e.value.toInt()} ${resourceLabel(l10n, e.key)}',
                  ),
                ];

                final energyText = proj.energyProduction > 0
                    ? '+${proj.energyProduction}'
                    : '-${proj.energyConsumption}';

                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        'Lv. ${proj.targetLevel}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(
                      Text(
                        describeLevelImpact(
                          l10n,
                          proj,
                          state.acceleration,
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    DataCell(
                      Text(
                        energyText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: proj.energyProduction > 0
                              ? Colors.greenAccent
                              : Colors.amberAccent,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        costParts.join(' • '),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    DataCell(
                      Text(
                        formatDuration(
                          Duration(seconds: proj.durationSeconds),
                        ),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ),
  );
}
