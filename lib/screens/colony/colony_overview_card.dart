import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import 'colony_meta.dart';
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
    final energyOk = state.energy.net >= 0;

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
              value: liveCredits.floor().toString(),
              subValue: l10n.colonyPerHourSuffix(
                formatRate(
                  state.workforce.netCreditsPerHour * state.acceleration,
                ),
              ),
              valueColor: Colors.amberAccent,
            ),
            ColonyMetricBadge(
              icon: Icons.groups_outlined,
              label: l10n.colonyPopulationLabel,
              value:
                  '${state.planet.population.floor()} / ${state.workforce.housingCapacity.floor()}',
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
              value:
                  '${state.energy.production.toInt()} / ${state.energy.consumption.toInt()}',
              subValue: formatRate(state.energy.net),
              valueColor: energyOk ? Colors.greenAccent : Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }
}
