import 'dart:convert';

enum BuildingType {
  administrativeCenter('ADMINISTRATIVE_CENTER'),
  housing('HOUSING'),
  powerPlant('POWER_PLANT'),
  waterTreatmentPlant('WATER_TREATMENT_PLANT'),
  hydroponicFarm('HYDROPONIC_FARM'),
  miningComplex('MINING_COMPLEX'),
  materialFactory('MATERIAL_FACTORY'),
  warehouse('WAREHOUSE'),
  market('MARKET'),
  industry('INDUSTRY');

  final String apiValue;
  const BuildingType(this.apiValue);

  static BuildingType fromApi(String raw) => BuildingType.values.firstWhere(
        (value) => value.apiValue == raw,
        orElse: () => BuildingType.administrativeCenter,
      );
}

enum ResourceType {
  food('FOOD'),
  water('WATER'),
  materials('MATERIALS'),
  minerals('MINERALS'),
  manufacturedProducts('MANUFACTURED_PRODUCTS');

  final String apiValue;
  const ResourceType(this.apiValue);

  static ResourceType fromApi(String raw) => ResourceType.values.firstWhere(
        (value) => value.apiValue == raw,
        orElse: () => ResourceType.food,
      );
}

class CivilizationSummary {
  final String userId;
  final double credits;
  final String capitalPlanetId;

  const CivilizationSummary({
    required this.userId,
    required this.credits,
    required this.capitalPlanetId,
  });

  factory CivilizationSummary.fromJson(Map<String, dynamic> json) =>
      CivilizationSummary(
        userId: json['userId'] as String,
        credits: (json['credits'] as num).toDouble(),
        capitalPlanetId: json['capitalPlanetId'] as String,
      );
}

class PlanetInfo {
  final String id;
  final String name;
  final bool isCapital;
  final double population;
  final double morale;
  final double corruption;
  final DateTime lastUpdatedAt;

  const PlanetInfo({
    required this.id,
    required this.name,
    required this.isCapital,
    required this.population,
    required this.morale,
    required this.corruption,
    required this.lastUpdatedAt,
  });

  factory PlanetInfo.fromJson(Map<String, dynamic> json) => PlanetInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        isCapital: json['isCapital'] as bool? ?? false,
        population: (json['population'] as num).toDouble(),
        morale: (json['morale'] as num).toDouble(),
        corruption: (json['corruption'] as num).toDouble(),
        lastUpdatedAt: DateTime.parse(json['lastUpdatedAt'] as String),
      );
}

class EnergyBalance {
  final double production;
  final double consumption;
  final double net;
  final double efficiency;

  const EnergyBalance({
    required this.production,
    required this.consumption,
    required this.net,
    required this.efficiency,
  });

  factory EnergyBalance.fromJson(Map<String, dynamic> json) => EnergyBalance(
        production: (json['production'] as num).toDouble(),
        consumption: (json['consumption'] as num).toDouble(),
        net: (json['net'] as num).toDouble(),
        efficiency: (json['efficiency'] as num).toDouble(),
      );
}

class AdministrativeInfo {
  final double capacity;
  final double complexity;
  final double efficiency;

  const AdministrativeInfo({
    required this.capacity,
    required this.complexity,
    required this.efficiency,
  });

  factory AdministrativeInfo.fromJson(Map<String, dynamic> json) =>
      AdministrativeInfo(
        capacity: (json['capacity'] as num).toDouble(),
        complexity: (json['complexity'] as num).toDouble(),
        efficiency: (json['efficiency'] as num).toDouble(),
      );
}

class WorkforceInfo {
  final double housingCapacity;
  final double totalJobSlots;
  final double employedPopulation;
  final double employmentRate;
  final double grossCreditsPerHour;
  final double netCreditsPerHour;

  const WorkforceInfo({
    required this.housingCapacity,
    required this.totalJobSlots,
    required this.employedPopulation,
    required this.employmentRate,
    required this.grossCreditsPerHour,
    required this.netCreditsPerHour,
  });

  factory WorkforceInfo.fromJson(Map<String, dynamic> json) => WorkforceInfo(
        housingCapacity: (json['housingCapacity'] as num).toDouble(),
        totalJobSlots: (json['totalJobSlots'] as num).toDouble(),
        employedPopulation: (json['employedPopulation'] as num).toDouble(),
        employmentRate: (json['employmentRate'] as num).toDouble(),
        grossCreditsPerHour: (json['grossCreditsPerHour'] as num).toDouble(),
        netCreditsPerHour: (json['netCreditsPerHour'] as num).toDouble(),
      );
}

class PlanetResource {
  final ResourceType type;
  final double amount;
  final double productionPerHour;
  final double effectiveProductionPerHour;
  final double consumptionPerHour;
  final double netPerHour;
  final double supplyRatio;
  final double storageCapacity;

  const PlanetResource({
    required this.type,
    required this.amount,
    required this.productionPerHour,
    required this.effectiveProductionPerHour,
    required this.consumptionPerHour,
    required this.netPerHour,
    required this.supplyRatio,
    required this.storageCapacity,
  });

  double projectAmount(double elapsedSeconds, double acceleration) {
    final delta = (netPerHour * acceleration / 3600.0) * elapsedSeconds;
    return (amount + delta).clamp(0.0, storageCapacity).toDouble();
  }

  factory PlanetResource.fromJson(Map<String, dynamic> json) => PlanetResource(
        type: ResourceType.fromApi(json['type'] as String),
        amount: (json['amount'] as num).toDouble(),
        productionPerHour: (json['productionPerHour'] as num).toDouble(),
        effectiveProductionPerHour:
            (json['effectiveProductionPerHour'] as num).toDouble(),
        consumptionPerHour: (json['consumptionPerHour'] as num).toDouble(),
        netPerHour: (json['netPerHour'] as num).toDouble(),
        supplyRatio: (json['supplyRatio'] as num).toDouble(),
        storageCapacity: (json['storageCapacity'] as num).toDouble(),
      );
}

class BuildingInfo {
  final BuildingType type;
  final int currentLevel;
  final int nextLevel;
  final double upgradeCreditCost;
  final Map<ResourceType, double> upgradeResourceCosts;
  final int upgradeDurationSeconds;

  const BuildingInfo({
    required this.type,
    required this.currentLevel,
    required this.nextLevel,
    required this.upgradeCreditCost,
    required this.upgradeResourceCosts,
    required this.upgradeDurationSeconds,
  });

  factory BuildingInfo.fromJson(Map<String, dynamic> json) {
    final rawCosts =
        json['upgradeResourceCosts'] as Map<String, dynamic>? ?? const {};
    final parsedCosts = <ResourceType, double>{};

    for (final entry in rawCosts.entries) {
      parsedCosts[ResourceType.fromApi(entry.key)] =
          (entry.value as num).toDouble();
    }

    return BuildingInfo(
      type: BuildingType.fromApi(json['type'] as String),
      currentLevel: (json['currentLevel'] as num).toInt(),
      nextLevel: (json['nextLevel'] as num).toInt(),
      upgradeCreditCost: (json['upgradeCreditCost'] as num).toDouble(),
      upgradeResourceCosts: parsedCosts,
      upgradeDurationSeconds:
          (json['upgradeDurationSeconds'] as num).toInt(),
    );
  }
}

class PendingGameEvent {
  final String id;
  final String eventType;
  final Map<String, dynamic> payload;
  final DateTime executeAt;

  const PendingGameEvent({
    required this.id,
    required this.eventType,
    required this.payload,
    required this.executeAt,
  });

  BuildingType? get buildingType {
    final raw = payload['buildingType'];
    return raw is String ? BuildingType.fromApi(raw) : null;
  }

  int? get targetLevel => (payload['targetLevel'] as num?)?.toInt();

  factory PendingGameEvent.fromJson(Map<String, dynamic> json) {
    var parsedPayload = <String, dynamic>{};
    final rawPayload = json['payload'];

    if (rawPayload is String && rawPayload.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPayload);
        if (decoded is Map<String, dynamic>) {
          parsedPayload = decoded;
        }
      } on FormatException {
        // Mantém payload vazio quando o servidor enviar uma string inválida.
      }
    } else if (rawPayload is Map<String, dynamic>) {
      parsedPayload = rawPayload;
    }

    return PendingGameEvent(
      id: json['id'] as String,
      eventType: json['eventType'] as String,
      payload: parsedPayload,
      executeAt: DateTime.parse(json['executeAt'] as String),
    );
  }
}

class PlanetState {
  final CivilizationSummary civilization;
  final PlanetInfo planet;

  /// Multiplicador de velocidade do servidor (passado via GET /api/economy/coefficients).
  final double acceleration;
  final double productionFactor;
  final EnergyBalance energy;
  final AdministrativeInfo administrative;
  final WorkforceInfo workforce;
  final List<PlanetResource> resources;
  final List<BuildingInfo> buildings;
  final List<PendingGameEvent> pendingEvents;
  final DateTime serverNow;

  /// Relógio local no recebimento do payload, usado para projetar valores.
  final DateTime receivedAtLocal;

  PlanetState({
    required this.civilization,
    required this.planet,
    this.acceleration = 1.0,
    required this.productionFactor,
    required this.energy,
    required this.administrative,
    required this.workforce,
    required this.resources,
    required this.buildings,
    required this.pendingEvents,
    required this.serverNow,
    DateTime? receivedAtLocal,
  }) : receivedAtLocal = receivedAtLocal ?? DateTime.now();

  PlanetState copyWith({
    CivilizationSummary? civilization,
    PlanetInfo? planet,
    double? acceleration,
    double? productionFactor,
    EnergyBalance? energy,
    AdministrativeInfo? administrative,
    WorkforceInfo? workforce,
    List<PlanetResource>? resources,
    List<BuildingInfo>? buildings,
    List<PendingGameEvent>? pendingEvents,
    DateTime? serverNow,
    DateTime? receivedAtLocal,
  }) =>
      PlanetState(
        civilization: civilization ?? this.civilization,
        planet: planet ?? this.planet,
        acceleration: acceleration ?? this.acceleration,
        productionFactor: productionFactor ?? this.productionFactor,
        energy: energy ?? this.energy,
        administrative: administrative ?? this.administrative,
        workforce: workforce ?? this.workforce,
        resources: resources ?? this.resources,
        buildings: buildings ?? this.buildings,
        pendingEvents: pendingEvents ?? this.pendingEvents,
        serverNow: serverNow ?? this.serverNow,
        receivedAtLocal: receivedAtLocal ?? this.receivedAtLocal,
      );

  double currentCreditsAt(DateTime nowLocal) {
    final elapsedSeconds =
        nowLocal.difference(receivedAtLocal).inMilliseconds / 1000.0;
    final safeElapsed = elapsedSeconds < 0 ? 0.0 : elapsedSeconds;
    final delta =
        (workforce.netCreditsPerHour * acceleration / 3600.0) * safeElapsed;
    final raw = civilization.credits + delta;
    return raw < 0 ? 0.0 : raw;
  }

  double currentResourceAmountAt(ResourceType type, DateTime nowLocal) {
    final elapsedSeconds =
        nowLocal.difference(receivedAtLocal).inMilliseconds / 1000.0;
    final safeElapsed = elapsedSeconds < 0 ? 0.0 : elapsedSeconds;

    final resource = resources.firstWhere(
      (item) => item.type == type,
      orElse: () => PlanetResource(
        type: type,
        amount: 0,
        productionPerHour: 0,
        effectiveProductionPerHour: 0,
        consumptionPerHour: 0,
        netPerHour: 0,
        supplyRatio: 0,
        storageCapacity: 0,
      ),
    );

    return resource.projectAmount(safeElapsed, acceleration);
  }

  PendingGameEvent? get activeBuildingEvent {
    for (final event in pendingEvents) {
      if (event.eventType == 'BUILDING_COMPLETE') return event;
    }
    return null;
  }

  /// Tempo restante para concluir a construção, usando serverNow como base.
  Duration remainingBuildTimeAt(DateTime nowLocal) {
    final event = activeBuildingEvent;
    if (event == null) return Duration.zero;

    final totalDuration = event.executeAt.difference(serverNow);
    final elapsedLocal = nowLocal.difference(receivedAtLocal);
    final remaining = totalDuration - elapsedLocal;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  factory PlanetState.fromJson(Map<String, dynamic> json) => PlanetState(
        civilization: CivilizationSummary.fromJson(
          json['civilization'] as Map<String, dynamic>,
        ),
        planet: PlanetInfo.fromJson(
          json['planet'] as Map<String, dynamic>,
        ),
        acceleration: (json['acceleration'] as num?)?.toDouble() ?? 1.0,
        productionFactor:
            (json['productionFactor'] as num?)?.toDouble() ?? 0.0,
        energy: EnergyBalance.fromJson(
          json['energy'] as Map<String, dynamic>,
        ),
        administrative: AdministrativeInfo.fromJson(
          json['administrative'] as Map<String, dynamic>,
        ),
        workforce: WorkforceInfo.fromJson(
          json['workforce'] as Map<String, dynamic>,
        ),
        resources: ((json['resources'] as List<dynamic>?) ?? const [])
            .map(
              (item) => PlanetResource.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        buildings: ((json['buildings'] as List<dynamic>?) ?? const [])
            .map(
              (item) => BuildingInfo.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        pendingEvents: ((json['pendingEvents'] as List<dynamic>?) ?? const [])
            .map(
              (item) =>
                  PendingGameEvent.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
        serverNow: DateTime.parse(json['serverNow'] as String),
      );
}