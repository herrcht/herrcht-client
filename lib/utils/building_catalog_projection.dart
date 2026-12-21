import 'dart:math' as math;
import '../models/economy_coefficients.dart';
import '../models/planet_state.dart';

class BuildingLevelProjection {
  final int targetLevel;
  final double creditCost;
  final Map<ResourceType, double> resourceCosts;
  final int durationSeconds;
  final double energyProduction;
  final double energyConsumption;
  final Map<ResourceType, double> productionPerHour;
  final Map<ResourceType, double> consumptionPerHour;
  final double storageBonus;
  final double housingBonus;
  final double jobSlots;
  final double creditPerWorkerPerHour;

  const BuildingLevelProjection({
    required this.targetLevel,
    required this.creditCost,
    required this.resourceCosts,
    required this.durationSeconds,
    required this.energyProduction,
    required this.energyConsumption,
    required this.productionPerHour,
    required this.consumptionPerHour,
    required this.storageBonus,
    required this.housingBonus,
    required this.jobSlots,
    required this.creditPerWorkerPerHour,
  });
}

class BuildingCatalogProjection {
  static double scaleLinearExp(
    double base,
    int level, {
    double growthBase = 1.12,
  }) {
    if (level <= 0 || base == 0) return 0;
    final factor = level * math.pow(growthBase, level - 1);
    return base * factor;
  }

  static double scaleEnergy(
    double base,
    int level, {
    double growthBase = 1.12,
  }) {
    if (level <= 0 || base == 0) return 0;
    final raw = base * level * math.pow(growthBase, level - 1);
    return (raw * 10000).round() / 10000.0;
  }

  static BuildingLevelProjection projectTransition({
    required BuildingSpec spec,
    required GlobalEconomyRules rules,
    required int fromLevel,
    required int adminCenterLevel,
    required double corruptionRate,
    required double acceleration,
  }) {
    final targetLevel = fromLevel + 1;
    final levelCostFactor = math.pow(spec.costMultiplier, fromLevel);
    final corruptionFactor = 1.0 + corruptionRate;

    final creditCost =
        (spec.baseCreditCost * levelCostFactor * corruptionFactor)
            .ceilToDouble();

    final resCosts = <ResourceType, double>{};
    spec.baseResourceCosts.forEach((res, base) {
      resCosts[res] =
          (base * levelCostFactor * corruptionFactor).ceilToDouble();
    });

    final effectiveAdmin = spec.type == BuildingType.administrativeCenter
        ? fromLevel
        : adminCenterLevel;
    final rawSeconds =
        spec.baseBuildSeconds * math.pow(spec.timeMultiplier, fromLevel);
    final adminSpeedBonus =
        1.0 + (rules.adminCenterSpeedBonusPerLevel * math.max(0, effectiveAdmin));
    final accelerated =
        ((rawSeconds / adminSpeedBonus) * corruptionFactor) / acceleration;
    final durationSeconds =
        math.max(rules.minBuildDurationSeconds, accelerated.ceil());

    final prodPerHour = <ResourceType, double>{};
    spec.baseProductionPerHour.forEach((res, base) {
      prodPerHour[res] = scaleLinearExp(
        base,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      );
    });

    final consPerHour = <ResourceType, double>{};
    spec.baseConsumptionPerHour.forEach((res, base) {
      consPerHour[res] = scaleLinearExp(
        base,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      );
    });

    return BuildingLevelProjection(
      targetLevel: targetLevel,
      creditCost: creditCost,
      resourceCosts: resCosts,
      durationSeconds: durationSeconds,
      energyProduction: scaleEnergy(
        spec.baseEnergyProduction,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      ),
      energyConsumption: scaleEnergy(
        spec.baseEnergyConsumption,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      ),
      productionPerHour: prodPerHour,
      consumptionPerHour: consPerHour,
      storageBonus: scaleLinearExp(
        spec.baseStorageBonus,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      ),
      housingBonus: scaleLinearExp(
        spec.baseHousingBonus,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      ),
      jobSlots: scaleLinearExp(
        spec.baseJobSlots,
        targetLevel,
        growthBase: rules.levelGrowthBase,
      ),
      creditPerWorkerPerHour: spec.creditPerWorkerPerHour,
    );
  }

  static List<BuildingLevelProjection> projectNextLevels({
    required BuildingType type,
    required int currentLevel,
    required int adminCenterLevel,
    required double corruptionRate,
    required double acceleration,
    EconomyCoefficients? coefficients,
    int count = 20,
  }) {
    final activeCoefficients =
        coefficients ?? EconomyCoefficients.defaultCatalog;
    final spec = activeCoefficients.specFor(type);
    final result = <BuildingLevelProjection>[];

    for (var i = 0; i < count; i++) {
      result.add(
        projectTransition(
          spec: spec,
          rules: activeCoefficients.rules,
          fromLevel: currentLevel + i,
          adminCenterLevel: adminCenterLevel,
          corruptionRate: corruptionRate,
          acceleration: acceleration,
        ),
      );
    }

    return result;
  }
}