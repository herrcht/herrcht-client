import 'planet_state.dart';

class GlobalEconomyRules {
  /// Fator exponencial base por nível usado em `scaleLinearExp` e `scaleEnergy` (padrão: 1.12).
  final double levelGrowthBase;

  /// Bônus de velocidade de construção por nível do Centro Administrativo (padrão: 0.08 = 8%/nível).
  final double adminCenterSpeedBonusPerLevel;

  /// Tempo mínimo de construção em segundos após aplicar bônus e aceleração (padrão: 3s).
  final int minBuildDurationSeconds;

  const GlobalEconomyRules({
    this.levelGrowthBase = 1.12,
    this.adminCenterSpeedBonusPerLevel = 0.08,
    this.minBuildDurationSeconds = 3,
  });

  factory GlobalEconomyRules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GlobalEconomyRules();
    return GlobalEconomyRules(
      levelGrowthBase: (json['levelGrowthBase'] as num?)?.toDouble() ?? 1.12,
      adminCenterSpeedBonusPerLevel:
          (json['adminCenterSpeedBonusPerLevel'] as num?)?.toDouble() ?? 0.08,
      minBuildDurationSeconds:
          (json['minBuildDurationSeconds'] as num?)?.toInt() ?? 3,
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
  final int baseEnergyProduction;
  final int baseEnergyConsumption;
  final Map<ResourceType, double> baseProductionPerHour;
  final Map<ResourceType, double> baseConsumptionPerHour;
  final double baseStorageBonus;
  final double baseHousingBonus;
  final double baseJobSlots;
  final double creditPerWorkerPerHour;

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
      baseEnergyProduction: (json['baseEnergyProduction'] as num?)?.toInt() ?? 0,
      baseEnergyConsumption:
          (json['baseEnergyConsumption'] as num?)?.toInt() ?? 0,
      baseProductionPerHour: parseResourceMap(json['baseProductionPerHour']),
      baseConsumptionPerHour: parseResourceMap(json['baseConsumptionPerHour']),
      baseStorageBonus: (json['baseStorageBonus'] as num?)?.toDouble() ?? 0,
      baseHousingBonus: (json['baseHousingBonus'] as num?)?.toDouble() ?? 0,
      baseJobSlots: (json['baseJobSlots'] as num?)?.toDouble() ?? 0,
      creditPerWorkerPerHour:
          (json['creditPerWorkerPerHour'] as num?)?.toDouble() ?? 0,
    );
  }
}

class EconomyCoefficients {
  final GlobalEconomyRules rules;
  final Map<BuildingType, BuildingSpec> buildings;

  const EconomyCoefficients({
    required this.rules,
    required this.buildings,
  });

  /// Catálogo padrão espelhado do `BuildingCatalog` v0.2.0 do servidor.
  static const EconomyCoefficients defaultCatalog = EconomyCoefficients(
    rules: GlobalEconomyRules(),
    buildings: {
      BuildingType.administrativeCenter: BuildingSpec(
        type: BuildingType.administrativeCenter,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 120,
          ResourceType.minerals: 40,
        },
        baseCreditCost: 100,
        baseBuildSeconds: 30,
        costMultiplier: 1.50,
        timeMultiplier: 1.40,
        baseEnergyConsumption: 5,
        baseStorageBonus: 1000,
        baseJobSlots: 50,
        creditPerWorkerPerHour: 0.15,
      ),
      BuildingType.housing: BuildingSpec(
        type: BuildingType.housing,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 60,
          ResourceType.minerals: 10,
        },
        baseCreditCost: 40,
        baseBuildSeconds: 20,
        costMultiplier: 1.42,
        timeMultiplier: 1.32,
        baseEnergyConsumption: 4,
        baseHousingBonus: 250,
      ),
      BuildingType.powerPlant: BuildingSpec(
        type: BuildingType.powerPlant,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 70,
          ResourceType.minerals: 30,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyProduction: 40,
      ),
      BuildingType.waterTreatmentPlant: BuildingSpec(
        type: BuildingType.waterTreatmentPlant,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 65,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 45,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseProductionPerHour: {ResourceType.water: 60},
      ),
      BuildingType.hydroponicFarm: BuildingSpec(
        type: BuildingType.hydroponicFarm,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 75,
          ResourceType.minerals: 15,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseProductionPerHour: {ResourceType.food: 60},
        baseConsumptionPerHour: {ResourceType.water: 15},
      ),
      BuildingType.miningComplex: BuildingSpec(
        type: BuildingType.miningComplex,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 80,
          ResourceType.minerals: 25,
        },
        baseCreditCost: 60,
        baseBuildSeconds: 30,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 8,
        baseProductionPerHour: {ResourceType.minerals: 55},
      ),
      BuildingType.materialFactory: BuildingSpec(
        type: BuildingType.materialFactory,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 90,
          ResourceType.minerals: 35,
        },
        baseCreditCost: 70,
        baseBuildSeconds: 30,
        costMultiplier: 1.45,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 10,
        baseProductionPerHour: {ResourceType.constructionMaterials: 45},
        baseConsumptionPerHour: {ResourceType.minerals: 20},
      ),
      BuildingType.warehouse: BuildingSpec(
        type: BuildingType.warehouse,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 85,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 50,
        baseBuildSeconds: 25,
        costMultiplier: 1.48,
        timeMultiplier: 1.30,
        baseEnergyConsumption: 2,
        baseStorageBonus: 1500,
      ),
      BuildingType.market: BuildingSpec(
        type: BuildingType.market,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 100,
          ResourceType.minerals: 20,
        },
        baseCreditCost: 120,
        baseBuildSeconds: 35,
        costMultiplier: 1.48,
        timeMultiplier: 1.35,
        baseEnergyConsumption: 6,
        baseConsumptionPerHour: {
          ResourceType.food: 8,
          ResourceType.water: 8,
        },
        baseJobSlots: 120,
        creditPerWorkerPerHour: 0.25,
      ),
      BuildingType.industry: BuildingSpec(
        type: BuildingType.industry,
        baseResourceCosts: {
          ResourceType.constructionMaterials: 140,
          ResourceType.minerals: 60,
        },
        baseCreditCost: 150,
        baseBuildSeconds: 45,
        costMultiplier: 1.50,
        timeMultiplier: 1.38,
        baseEnergyConsumption: 14,
        baseConsumptionPerHour: {ResourceType.minerals: 15},
        baseJobSlots: 200,
        creditPerWorkerPerHour: 0.45,
      ),
    },
  );

  BuildingSpec specFor(BuildingType type) {
    return buildings[type] ?? defaultCatalog.buildings[type]!;
  }

  /// Desserializa coeficientes enviados futuramente pelo endpoint do servidor.
  /// Faz fallback por construção para o catálogo padrão caso algum item falte.
  factory EconomyCoefficients.fromJson(Map<String, dynamic> json) {
    final merged = Map<BuildingType, BuildingSpec>.from(defaultCatalog.buildings);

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
          final mapWithType = <String, dynamic>{
            'type': entry.key,
            ...value,
          };
          final spec = BuildingSpec.fromJson(mapWithType);
          merged[spec.type] = spec;
        }
      }
    }

    return EconomyCoefficients(
      rules: GlobalEconomyRules.fromJson(json['rules'] as Map<String, dynamic>?),
      buildings: Map.unmodifiable(merged),
    );
  }
}