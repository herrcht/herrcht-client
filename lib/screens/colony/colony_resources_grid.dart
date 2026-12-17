import 'package:flutter/material.dart';
import '../../utils/number_formatter.dart';
import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import 'colony_meta.dart';

class ColonyResourcesGrid extends StatelessWidget {
  final AppLocalizations l10n;
  final PlanetState state;
  final DateTime now;

  const ColonyResourcesGrid({
    super.key,
    required this.l10n,
    required this.state,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        const minCardWidth = 180.0;

        final crossAxisCount = ((
          constraints.maxWidth + spacing
        ) / (minCardWidth + spacing))
            .floor()
            .clamp(1, state.resources.length);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.resources.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, index) {
            final res = state.resources[index];
            final current = res.projectAmount(
              now.difference(state.receivedAtLocal).inMilliseconds / 1000.0,
              state.acceleration,
            );
            final ratio = res.storageCapacity > 0
                ? (current / res.storageCapacity).clamp(0.0, 1.0)
                : 0.0;

            return Card(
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
                          l10n.colonyPerHourSuffix(
                            formatRate(res.netPerHour * state.acceleration),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: res.netPerHour >= 0
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${formatSI(current)} / ${formatSI(res.storageCapacity)}',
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
