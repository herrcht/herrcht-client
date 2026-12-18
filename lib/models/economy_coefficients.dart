import 'planet_state.dart';

class MoraleWeights {
  final double energy;
  final double food;
  final double water;
  final double workforce;

  const MoraleWeights({
    this.energy = 0.25,
    this.food = 0.30,
    this.water = 0.30,
    this.workforce = 0.15,
  });

  factory MoraleWeights.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MoraleWeights();
    return MoraleWeights(
      energy: (json['energy'] as num?)?.toDouble() ?? 0.25,
      food: (json['food'] as num?)?.toDouble() ?? 0.30,
      water: (json['water'] as num?)?.toDouble() ?? 0.30,
      workforce: (json['workforce'] as num?)?.toDouble() ?? 0.15,
    );
  }
}

class ProductionFactorRules {
  final double base;
  final double corruptionWeight;
  final double moraleWeight;

  const ProductionFactorRules({
    this.base = 0.50,
    this.corruptionWeight = 0.25,
    this.moraleWeight = 0.25,
  });

  factory ProductionFactorRules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProductionFactorRules();
    return ProductionFactorRules(
      base: (json['base'] as num?)?.toDouble() ?? 0.50,
      corruptionWeight: (json['corruptionWeight'] as num?)?.toDouble() ?? 0.25,
      moraleWeight: (json['moraleWeight'] as num?)?.toDouble() ?? 0.25,
    );
  }
}

class GlobalEconomyRules {
  /// Fator exponencial base por nível usado em `scaleLinearExp` e `scaleEnergy` (padrão: 1.12).
  final double levelGrowthBase;

  /// Bônus de velocidade de construção por nível do Centro Administrativo (padrão: 0.08 = 8%/nível).
  final double adminCenterSpeedBonusPerLevel;

  /// Tempo mínimo de construção em segundos após aplicar bônus e aceleração (padrão: 3s).
  final int minBuildDurationSeconds;

  final double foodPerCapitaPerHour;
  final double waterPerCapitaPerHour;
  final double basePopGrowthPerHour;
  final double popStarvationDecayPerHour;
  final double minStorageCapacity;
  final double minPopulation;
  final double moraleGrowthDivisor;
  final MoraleWeights moraleWeights;
  final ProductionFactorRules productionFactor;

  const GlobalEconomyRules({
    this.levelGrowthBase = 1.12,
    this.adminCenterSpeedBonusPerLevel = 0.08,
    this.minBuildDurationSeconds = 3,
    this.foodPerCapitaPerHour = 0.05,
    this.waterPerCapitaPerHour = 0.05,
    this.basePopGrowthPerHour = 0.0082,
    this.popStarvationDecayPerHour = 0.0195,
    this.minStorageCapacity = 500.0,
    this.minPopulation = 10.0,
    this.moraleGrowthDivisor = 75.0,
    this.moraleWeights = const MoraleWeights(),
    this.productionFactor = const ProductionFactorRules(),
  });

  factory GlobalEconomyRules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GlobalEconomyRules();
    return GlobalEconomyRules(
      levelGrowthBase: (json['levelGrowthBase'] as num?)?.toDouble() ?? 1.12,
      adminCenterSpeedBonusPerLevel:
          (json['adminCenterSpeedBonusPerLevel'] as num?)?.toDouble() ?? 0.08,
      minBuildDurationSeconds:
          (json['minBuildDurationSeconds'] as num?)?.toInt() ?? 3,
      foodPerCapitaPerHour:
          (json['foodPerCapitaPerHour'] as num?)?.toDouble() ?? 0.05,
      waterPerCapitaPerHour:
          (json['waterPerCapitaPerHour'] as num?)?.toDouble() ?? 0.05,
      basePopGrowthPerHour:
          (json['basePopGrowthPerHour'] as num?)?.toDouble() ?? 0.0082,
      popStarvationDecayPerHour:
          (json['popStarvationDecayPerHour'] as num?)?.toDouble() ?? 0.0195,
      minStorageCapacity:
          (json['minStorageCapacity'] as num?)?.toDouble() ?? 500.0,
      minPopulation: (json['minPopulation'] as num?)?.toDouble() ?? 10.0,
      moraleGrowthDivisor:
          (json['moraleGrowthDivisor'] as num?)?.toDouble() ?? 75.0,
      moraleWeights: MoraleWeights.fromJson(
        json['moraleWeights'] as Map<String, dynamic>?,
      ),
      productionFactor: ProductionFactorRules.fromJson(
        json['productionFactor'] as Map<String, dynamic>?,
      ),
    );
  }
}

class BuildingSpec {
  final BuildingType type;
  final Map<ResourceType, double> baseResourceCosts;
  final double baseCreditCost;
  final int baseBuildSeconds;
  final double costMultiplier;
  final double timeMultiplier;
  final double baseEnergyProduction;
  final double baseEnergyConsumption;
  final Map<ResourceType, double> baseProductionPerHour;
  final Map<ResourceType, double> baseConsumptionPerHour;
  final double baseStorageBonus;
  final double baseHousingBonus;
  final double baseJobSlots;
  final double creditPerWorkerPerHour;
  final double baseAdminCapacity;
  final double baseAdminComplexity;
  final double adminMultiplier;

  const BuildingSpec({
    required this.type,
    required this.baseResourceCosts,
    required this.baseCreditCost,
    required this.baseBuildSeconds,
    required this.costMultiplier,
    required this.timeMultiplier,
    this.baseEnergyProduction = 0,
    this.baseEnergyConsumption = 0,
    this.baseProductionPerHour = const {},
    this.baseConsumptionPerHour = const {},
    this.baseStorageBonus = 0,
    this.baseHousingBonus = 0,
    this.baseJobSlots = 0,
    this.creditPerWorkerPerHour = 0,
    this.baseAdminCapacity = 0,
    this.baseAdminComplexity = 0,
    this.adminMultiplier = 1.15,
  });

  factory BuildingSpec.fromJson(Map<String, dynamic> json) {
    Map<ResourceType, double> parseResourceMap(dynamic raw) {
      if (raw is! Map<String, dynamic>) return const {};
      final result = <ResourceType, double>{};
      for (final entry in raw.entries) {
        result[ResourceType.fromApi(entry.key)] =
            (entry.value as num).toDouble();
      }
      return result;
    }

    return BuildingSpec(
      type: BuildingType.fromApi(json['type'] as String),
      baseResourceCosts: parseResourceMap(json['baseResourceCosts']),
      baseCreditCost: (json['baseCreditCost'] as num).toDouble(),
      baseBuildSeconds: (json['baseBuildSeconds'] as num).toInt(),
      costMultiplier: (json['costMultiplier'] as num).toDouble(),
      timeMultiplier: (json['timeMultiplier'] as num).toDouble(),
      baseEnergyProduction:
          (json['baseEnergyProduction'] as num?)?.toDouble() ?? 0,
      baseEnergyConsumption:
          (json['baseEnergyConsumption'] as num?)?.toDouble() ?? 0,
      baseProductionPerHour: parseResourceMap(json['baseProductionPerHour']),
      baseConsumptionPerHour: parseResourceMap(json['baseConsumptionPerHour']),
      baseStorageBonus: (json['baseStorageBonus'] as num?)?.toDouble() ?? 0,
      baseHousingBonus: (json['baseHousingBonus'] as num?)?.toDouble() ?? 0,
      baseJobSlots: (json['baseJobSlots'] as num?)?.toDouble() ?? 0,
      creditPerWorkerPerHour:
          (json['creditPerWorkerPerHour'] as num?)?.toDouble() ?? 0,
      baseAdminCapacity:
          (json['baseAdminCapacity'] as num?)?.toDouble() ?? 0,
      baseAdminComplexity:
          (json['baseAdminComplexity'] as num?)?.toDouble() ?? 0,
      adminMultiplier: (json['adminMultiplier'] as num?)?.toDouble() ?? 1.15,
    );
  }
}

class EconomyCoefficients {
  final double acceleration;
  final GlobalEconomyRules rules;
  final Map<BuildingType, BuildingSpec> buildings;

  const EconomyCoefficients({
    this.acceleration = 1.0,
    required this.rules,
    required this.buildings,
  });

  /// Catálogo padrão espelhado de `GameProperties.EconomyConfig` (v0.4.0).
  static const EconomyCoefficients defaultCatalog = EconomyCoefficients(
    acceleration: 1.0,
    rules: GlobalEconomyRules(),
    buildings: {
      BuildingType.administrativeCenter: BuildingSpec(
        type: BuildingType.administrativeCenter,
        baseResourceCosts: {
          ResourceType.materials: 120,
          ResourceType.minerals: 40,
        },
        baseCreditCost: 100,
        baseBuildSeconds: 30,
        costMultiplier: 1.50,
        timeMultiplier: 1.40,
        baseEnergyConsumption: 5,
        baseStorageBonus: 1000,
        baseJobSlots: 50,
        creditPerWorkerPerHour: 1.50,
        baseAdminCapacity: 100,
        baseAdminComplexity: 0,
        adminMultiplier: 1.25,
      ),
      BuildingType.housing: BuildingSpec(
        type: BuildingType.housing,
        baseResourceCosts: {
          ResourceType.materials: 60,
          ResourceType.minerals: 10,
        },
        baseCreditCost: 40,
        baseBuildSeconds: 20,
        costMultiplier: 1.42,
        timeMultiplier: 1.32,
        baseEnergyConsumption: 4,
        baseHousingBonus: 250,
        baseAdminComplexity: 5,
        adminMultiplier: 1.10,
      ),
      BuildingType.powerPlant: BuildingSpec(
        type: BuildingType.powerPlant,
        baseResourceCosts: {
          ResourceType.materials: 70,
          ResourceType.minerals: 30,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyProduction: 40,
        baseAdminComplexity: 8,
        adminMultiplier: 1.12,
      ),
      BuildingType.waterTreatmentPlant: BuildingSpec(
        type: BuildingType.waterTreatmentPlant,
        baseResourceCosts: {
          ResourceType.materials: 65,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 45,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseProductionPerHour: {ResourceType.water: 60},
        baseAdminComplexity: 8,
        adminMultiplier: 1.12,
      ),
      BuildingType.hydroponicFarm: BuildingSpec(
        type: BuildingType.hydroponicFarm,
        baseResourceCosts: {
          ResourceType.materials: 75,
          ResourceType.minerals: 15,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseProductionPerHour: {ResourceType.food: 60},
        baseConsumptionPerHour: {ResourceType.water: 15},
        baseAdminComplexity: 8,
        adminMultiplier: 1.12,
      ),
      BuildingType.miningComplex: BuildingSpec(
        type: BuildingType.miningComplex,
        baseResourceCosts: {
          ResourceType.materials: 80,
          ResourceType.minerals: 25,
        },
        baseCreditCost: 60,
        baseBuildSeconds: 30,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 8,
        baseProductionPerHour: {ResourceType.minerals: 55},
        baseConsumptionPerHour: {ResourceType.water: 10},
        baseAdminComplexity: 10,
        adminMultiplier: 1.15,
      ),
      BuildingType.materialFactory: BuildingSpec(
        type: BuildingType.materialFactory,
        baseResourceCosts: {
          ResourceType.materials: 90,
          ResourceType.minerals: 35,
        },
        baseCreditCost: 70,
        baseBuildSeconds: 30,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 10,
        baseProductionPerHour: {ResourceType.materials: 45},
        baseConsumptionPerHour: {
          ResourceType.minerals: 20,
          ResourceType.water: 10,
        },
        baseAdminComplexity: 12,
        adminMultiplier: 1.15,
      ),
      BuildingType.warehouse: BuildingSpec(
        type: BuildingType.warehouse,
        baseResourceCosts: {
          ResourceType.materials: 85,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.48,
        timeMultiplier: 1.30,
        baseEnergyConsumption: 2,
        baseStorageBonus: 1500,
        baseAdminComplexity: 4,
        adminMultiplier: 1.08,
      ),
      BuildingType.market: BuildingSpec(
        type: BuildingType.market,
        baseResourceCosts: {
          ResourceType.materials: 100,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 120,
        baseBuildSeconds: 35,
        costMultiplier: 1.48,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseConsumptionPerHour: {
          ResourceType.manufacturedProducts: 8,
          ResourceType.food: 8,
          ResourceType.water: 8,
        },
        baseJobSlots: 120,
        creditPerWorkerPerHour: 2.50,
        baseAdminComplexity: 15,
        adminMultiplier: 1.18,
      ),
      BuildingType.industry: BuildingSpec(
        type: BuildingType.industry,
        baseResourceCosts: {
          ResourceType.materials: 140,
          ResourceType.minerals: 60,
        },
        baseCreditCost: 150,
        baseBuildSeconds: 45,
        costMultiplier: 1.50,
        timeMultiplier: 1.38,
        baseEnergyConsumption: 14,
        baseProductionPerHour: {ResourceType.manufacturedProducts: 30},
        baseConsumptionPerHour: {
          ResourceType.materials: 15,
          ResourceType.water: 12,
        },
        baseJobSlots: 200,
        creditPerWorkerPerHour: 4.50,
        baseAdminComplexity: 20,
        adminMultiplier: 1.20,
      ),
    },
  );

  BuildingSpec specFor(BuildingType type) {
    return buildings[type] ?? defaultCatalog.buildings[type]!;
  }

  /// Desserializa coeficientes enviados por `GET /api/economy/coefficients`.
  /// Faz fallback por construção para o catálogo padrão caso algum item falte.
  factory EconomyCoefficients.fromJson(Map<String, dynamic> json) {
    final merged = Map<BuildingType, BuildingSpec>.from(
      defaultCatalog.buildings,
    );

    final rawBuildings = json['buildings'];
    if (rawBuildings is List) {
      for (final item in rawBuildings) {
        if (item is Map<String, dynamic>) {
          final spec = BuildingSpec.fromJson(item);
          merged[spec.type] = spec;
        }
      }
    } else if (rawBuildings is Map<String, dynamic>) {
      for (final entry in rawBuildings.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          final mapWithType = <String, dynamic>{'type': entry.key, ...value};
          final spec = BuildingSpec.fromJson(mapWithType);
          merged[spec.type] = spec;
        }
      }
    }

    return EconomyCoefficients(
      acceleration: (json['acceleration'] as num?)?.toDouble() ?? 1.0,
      rules: GlobalEconomyRules.fromJson(
        json['rules'] as Map<String, dynamic>?,
      ),
      buildings: Map.unmodifiable(merged),
    );
  }
}