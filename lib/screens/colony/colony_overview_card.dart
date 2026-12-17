
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import '../../utils/number_formatter.dart';
import 'colony_metric_badge.dart';

class ColonyOverviewCard extends StatelessWidget {
  final AppLocalizations l10n;
  final PlanetState state;
  final double liveCredits;

  const ColonyOverviewCard({
    super.key,
    required this.l10n,
    required this.state,
    required this.liveCredits,
  });

  @override
  Widget build(BuildContext context) {
    final energy = state.energy;
    final administrative = state.administrative;

    final energyNet = energy.production - energy.consumption;
    final administrativeBalance =
        administrative.capacity - administrative.complexity;

    final energyOk = energyNet >= 0;
    final administrativeOk = administrativeBalance >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            ColonyMetricBadge(
              icon: Icons.monetization_on_outlined,
              label: l10n.colonyCreditsLabel,
              value: formatCredits(
                liveCredits,
                trillion: l10n.colonyScaleTrillion,
                quadrillion: l10n.colonyScaleQuadrillion,
                quintillion: l10n.colonyScaleQuintillion,
                sextillion: l10n.colonyScaleSextillion,
                septillion: l10n.colonyScaleSeptillion,
              ),
              subValue: l10n.colonyPerHourSuffix(
                formatRate(
                  state.workforce.netCreditsPerHour *
                      state.acceleration,
                ),
              ),
              valueColor: Colors.amberAccent,
            ),
            ColonyMetricBadge(
              icon: Icons.groups_outlined,
              label: l10n.colonyPopulationLabel,
              value:
                  '${formatPopulation(
                state.planet.population,
                billion: l10n.colonyScaleBillion,
                trillion: l10n.colonyScaleTrillion,
                quadrillion: l10n.colonyScaleQuadrillion,
                quintillion: l10n.colonyScaleQuintillion,
                sextillion: l10n.colonyScaleSextillion,
              )} / ${formatPopulation(
                state.workforce.housingCapacity,
                billion: l10n.colonyScaleBillion,
                trillion: l10n.colonyScaleTrillion,
                quadrillion: l10n.colonyScaleQuadrillion,
                quintillion: l10n.colonyScaleQuintillion,
                sextillion: l10n.colonyScaleSextillion,
              )}',
              subValue:
                  '${(state.workforce.employmentRate * 100).round()}% emp.',
            ),
            ColonyMetricBadge(
              icon: Icons.sentiment_satisfied_outlined,
              label: l10n.colonyMoraleLabel,
              value: '${state.planet.morale.toStringAsFixed(0)}%',
            ),
            ColonyMetricBadge(
              icon: Icons.bolt,
              label: l10n.colonyEnergyLabel,
              value: formatPercentage(energy.efficiency),
              subValue:
                  '${formatEnergy(energy.production)} / '
                  '${formatEnergy(energy.consumption)} | '
                  '${formatEnergy(energyNet)}',
              valueColor:
                  energyOk ? Colors.greenAccent : Colors.redAccent,
            ),
            ColonyMetricBadge(
              icon: Icons.gavel_outlined,
              label: l10n.colonyCorruptionLabel,
              value: formatPercentage(state.planet.corruption),
              valueColor: state.planet.corruption > 50
                  ? Colors.redAccent
                  : null,
            ),
            ColonyMetricBadge(
              icon: Icons.factory_outlined,
              label: l10n.colonyProductionFactorLabel,
              value: formatPercentage(state.productionFactor),
            ),
            ColonyMetricBadge(
              icon: Icons.account_balance_outlined,
              label: l10n.colonyAdministrationLabel,
              value: formatPercentage(administrative.efficiency),
              subValue:
                  '${formatAdministration(administrative.capacity)} / '
                  '${formatAdministration(administrative.complexity)} | '
                  '${formatAdministration(administrativeBalance)}',
              valueColor: administrativeOk
                  ? Colors.greenAccent
                  : Colors.orangeAccent,
            ),
          ],
        ),
      ),
    );
  }
}
