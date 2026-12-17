import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/planet_state.dart';
import '../../utils/building_catalog_projection.dart';

String resourceLabel(AppLocalizations l10n, ResourceType type) {
  return switch (type) {
    ResourceType.food => l10n.resourceFood,
    ResourceType.water => l10n.resourceWater,
    ResourceType.constructionMaterials => l10n.resourceConstructionMaterials,
    ResourceType.minerals => l10n.resourceMinerals,
  };
}

IconData resourceIcon(ResourceType type) {
  return switch (type) {
    ResourceType.food => Icons.eco_outlined,
    ResourceType.water => Icons.water_drop_outlined,
    ResourceType.constructionMaterials => Icons.architecture_outlined,
    ResourceType.minerals => Icons.diamond_outlined,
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

String formatDuration(Duration d) {
  final totalSecs = d.inSeconds;
  final hours = totalSecs ~/ 3600;
  final mins = (totalSecs % 3600) ~/ 60;
  final secs = totalSecs % 60;
  if (hours > 0) {
    return '${hours}h ${mins.toString().padLeft(2, '0')}m ${secs.toString().padLeft(2, '0')}s';
  }
  if (mins > 0) {
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
  return '${secs}s';
}

String formatRate(double rate) {
  final sign = rate >= 0 ? '+' : '';
  return '$sign${rate.toStringAsFixed(1)}';
}

String describeLevelImpact(
  AppLocalizations l10n,
  BuildingLevelProjection proj,
  double acceleration,
) {
  final parts = <String>[];

  if (proj.energyProduction > 0) {
    parts.add(l10n.buildingImpactEnergyProd(proj.energyProduction));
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
