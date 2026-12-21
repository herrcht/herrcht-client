import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../models/economy_coefficients.dart';
import '../../models/planet_state.dart';
import '../../utils/number_formatter.dart';
import 'colony_meta.dart';

class ColonyResourcesGrid extends StatelessWidget {
  final AppLocalizations l10n;
  final PlanetState state;
  final DateTime now;
  final GlobalEconomyRules rules;
  final double Function(PlanetResource resource)? projectAmount;
  final double Function(PlanetResource resource)? projectNetPerHour;

  static const List<ResourceType> _fixedOrder = [
    ResourceType.water,
    ResourceType.food,
    ResourceType.minerals,
    ResourceType.materials,
    ResourceType.manufacturedProducts,
  ];

  const ColonyResourcesGrid({
    super.key,
    required this.l10n,
    required this.state,
    required this.now,
    this.rules = const GlobalEconomyRules(),
    this.projectAmount,
    this.projectNetPerHour,
  });

  List<PlanetResource> _orderedResources() {
    final byType = <ResourceType, PlanetResource>{
      for (final r in state.resources) r.type: r,
    };

    final ordered = <PlanetResource>[];
    for (final type in _fixedOrder) {
      final res = byType.remove(type);
      if (res != null) {
        ordered.add(res);
      }
    }
    ordered.addAll(byType.values);
    return ordered;
  }

  @override
  Widget build(BuildContext context) {
    final resources = _orderedResources();
    final elapsedSeconds =
        now.difference(state.receivedAtLocal).inMilliseconds / 1000.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        const minCardWidth = 180.0;

        final crossAxisCount = ((constraints.maxWidth + spacing) /
                (minCardWidth + spacing))
            .floor()
            .clamp(1, resources.isEmpty ? 1 : resources.length);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: resources.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, index) {
            final res = resources[index];
            final netPerHour = projectNetPerHour?.call(res) ??
                (res.netPerHour * state.acceleration);
            final current = projectAmount?.call(res) ??
                res.projectAmount(elapsedSeconds, state.acceleration);

            final effectiveCapacity = res.storageCapacity > 0
                ? res.storageCapacity
                : rules.minStorageCapacity;
            final ratio = effectiveCapacity > 0
                ? (current / effectiveCapacity).clamp(0.0, 1.0)
                : 0.0;

            return Card(
              key: ValueKey(res.type),
              margin: EdgeInsets.zero,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(resourceIcon(res.type), size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            resourceLabel(l10n, res.type),
                            style: Theme.of(context).textTheme.labelMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          l10n.colonyPerHourSuffix(formatRate(netPerHour, unit: 'g')),
                          style: TextStyle(
                            fontSize: 11,
                            color: netPerHour >= 0
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${formatSI(current, unit: 'g')} / ${formatSI(effectiveCapacity, unit: 'g')}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}