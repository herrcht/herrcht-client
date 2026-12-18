import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import '../../utils/building_catalog_projection.dart';
import '../../utils/number_formatter.dart';

String resourceLabel(AppLocalizations l10n, ResourceType type) {
  return switch (type) {
    ResourceType.food => l10n.resourceFood,
    ResourceType.water => l10n.resourceWater,
    ResourceType.materials => l10n.resourceMaterials,
    ResourceType.minerals => l10n.resourceMinerals,
    ResourceType.manufacturedProducts => l10n.resourceManufacturedProducts
  };
}

IconData resourceIcon(ResourceType type) {
  return switch (type) {
    ResourceType.food => Icons.eco_outlined,
    ResourceType.water => Icons.water_drop_outlined,
    ResourceType.materials => Icons.architecture_outlined,
    ResourceType.minerals => Icons.diamond_outlined,
    ResourceType.manufacturedProducts => Icons.eco_outlined
  };
}

({String name, String description, IconData icon}) buildingMeta(
  AppLocalizations l10n,
  BuildingType type,
) {
  return switch (type) {
    BuildingType.administrativeCenter => (
        name: l10n.buildingAdministrativeCenter,
        description: l10n.buildingAdministrativeCenterDesc,
        icon: Icons.account_balance_outlined,
      ),
    BuildingType.housing => (
        name: l10n.buildingHousing,
        description: l10n.buildingHousingDesc,
        icon: Icons.apartment_outlined,
      ),
    BuildingType.powerPlant => (
        name: l10n.buildingPowerPlant,
        description: l10n.buildingPowerPlantDesc,
        icon: Icons.bolt_outlined,
      ),
    BuildingType.waterTreatmentPlant => (
        name: l10n.buildingWaterTreatmentPlant,
        description: l10n.buildingWaterTreatmentPlantDesc,
        icon: Icons.water_outlined,
      ),
    BuildingType.hydroponicFarm => (
        name: l10n.buildingHydroponicFarm,
        description: l10n.buildingHydroponicFarmDesc,
        icon: Icons.grass_outlined,
      ),
    BuildingType.miningComplex => (
        name: l10n.buildingMiningComplex,
        description: l10n.buildingMiningComplexDesc,
        icon: Icons.hardware_outlined,
      ),
    BuildingType.materialFactory => (
        name: l10n.buildingMaterialFactory,
        description: l10n.buildingMaterialFactoryDesc,
        icon: Icons.factory_outlined,
      ),
    BuildingType.warehouse => (
        name: l10n.buildingWarehouse,
        description: l10n.buildingWarehouseDesc,
        icon: Icons.warehouse_outlined,
      ),
    BuildingType.market => (
        name: l10n.buildingMarket,
        description: l10n.buildingMarketDesc,
        icon: Icons.storefront_outlined,
      ),
    BuildingType.industry => (
        name: l10n.buildingIndustry,
        description: l10n.buildingIndustryDesc,
        icon: Icons.precision_manufacturing_outlined,
      ),
  };
}

String describeLevelImpact(
  AppLocalizations l10n,
  BuildingLevelProjection proj,
  double acceleration,
) {
  final parts = <String>[];

  if (proj.energyProduction > 0) {
    parts.add(
      l10n.buildingImpactEnergyProd(formatEnergy(proj.energyProduction)),
    );
  }

  proj.productionPerHour.forEach((res, amount) {
    final scaled = amount * acceleration;
    parts.add(
      '+${scaled.toStringAsFixed(1)}/h ${resourceLabel(l10n, res)}',
    );
  });

  proj.consumptionPerHour.forEach((res, amount) {
    final scaled = amount * acceleration;
    parts.add(
      '-${scaled.toStringAsFixed(1)}/h ${resourceLabel(l10n, res)}',
    );
  });

  if (proj.storageBonus > 0) {
    parts.add(l10n.buildingImpactStorage(proj.storageBonus.toInt().toString()));
  }

  if (proj.housingBonus > 0) {
    parts.add(l10n.buildingImpactHousing(proj.housingBonus.toInt().toString()));
  }

  if (proj.jobSlots > 0) {
    final maxCredits =
        proj.jobSlots * proj.creditPerWorkerPerHour * acceleration;
    parts.add(
      l10n.buildingImpactJobs(
        proj.jobSlots.toInt().toString(),
        maxCredits.toStringAsFixed(1),
      ),
    );
  }

  return parts.join(' • ');
}

String describeDeltaImpact(
  AppLocalizations l10n, {
  required BuildingLevelProjection current,
  required BuildingLevelProjection previous,
  required double acceleration,
  required double productionFactor,
}) {
  final parts = <String>[];

  final allRes = <ResourceType>{
    ...current.productionPerHour.keys,
    ...previous.productionPerHour.keys,
  };
  for (final res in allRes) {
    final diff = ((current.productionPerHour[res] ?? 0) -
            (previous.productionPerHour[res] ?? 0)) *
        acceleration *
        productionFactor;
    if (diff.abs() >= 0.05) {
      parts.add(
        l10n.buildingDeltaResourceRate(
          formatRate(diff),
          resourceLabel(l10n, res),
        ),
      );
    }
  }

  final dStorage = current.storageBonus - previous.storageBonus;
  if (dStorage.abs() >= 0.5) {
    parts.add(l10n.buildingDeltaStorage(formatRate(dStorage)));
  }

  final dHousing = current.housingBonus - previous.housingBonus;
  if (dHousing.abs() >= 0.5) {
    parts.add(l10n.buildingDeltaHousing(formatRate(dHousing)));
  }

  final dJobs = current.jobSlots - previous.jobSlots;
  if (dJobs.abs() >= 0.5) {
    parts.add(l10n.buildingDeltaJobs(formatRate(dJobs)));
  }

  return parts.isEmpty ? '—' : parts.join(' • ');
}