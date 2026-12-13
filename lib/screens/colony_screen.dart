import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/planet_state.dart';
import '../models/server_entry.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';
import '../utils/building_catalog_projection.dart';
import '../utils/naming_and_password_validator.dart';
import '../widgets/player_avatar.dart';
import 'chat_screen.dart';
import 'inbox_screen.dart';
import 'iam_staff_screen.dart';
import 'moderation_staff_screen.dart';
import 'profile_screen.dart';

class ColonyScreen extends StatefulWidget {
  final ServerEntry server;
  final HerrchtApiClient? apiClient;
  final SocialSessionController? socialController;
  final Future<void> Function(ServerEntry updated) onServerUpdated;
  final VoidCallback? onSessionExpired;

  const ColonyScreen({
    super.key,
    required this.server,
    this.apiClient,
    this.socialController,
    required this.onServerUpdated,
    this.onSessionExpired,
  });

  @override
  State<ColonyScreen> createState() => _ColonyScreenState();
}

class _ColonyScreenState extends State<ColonyScreen> {
  late final HerrchtApiClient _api;
  late final SocialSessionController _socialController;
  late final bool _ownsSocialController;

  late ServerEntry _currentServer;
  UserProfile? _profile;
  PlanetState? _state;
  String? _error;
  bool _loading = true;
  bool _syncingCompletion = false;
  BuildingType? _upgradingBuilding;

  Timer? _tickTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _api = widget.apiClient ?? HerrchtApiClient();
    _ownsSocialController = widget.socialController == null;
    _socialController =
        widget.socialController ?? SocialSessionController(apiClient: _api);
    _socialController.addListener(_onSocialUpdated);

    _currentServer = widget.server;
    _initializeSession();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      setState(() => _now = current);
      _checkPendingBuildCompletion(current);
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _socialController.removeListener(_onSocialUpdated);
    if (_ownsSocialController) {
      _socialController.dispose();
    }
    super.dispose();
  }

  void _onSocialUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initializeSession() async {
    await _loadCapital();
    final token = _currentServer.authToken;
    if (!mounted || token == null || token.isEmpty) return;

    try {
      final me = await _api.fetchMe(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
      );
      if (mounted) {
        setState(() => _profile = me);
      }
    } catch (_) {}

    await _socialController.startSession(
      baseUrl: _currentServer.baseUrl,
      authToken: token,
    );
  }

  Future<void> _handleUnauthorized() async {
    _socialController.stopSession();
    final cleared = _currentServer.copyWith(clearAuthToken: true);
    _currentServer = cleared;
    await widget.onServerUpdated(cleared);
    if (!mounted) return;
    Navigator.pop(context);
    widget.onSessionExpired?.call();
  }

  Future<void> _loadCapital({bool silent = false}) async {
    final token = _currentServer.authToken;
    if (token == null || token.isEmpty) return;

    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final fetched = await _api.fetchCapitalPlanet(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
      );
      if (!mounted) return;
      setState(() {
        _state = fetched;
        _now = DateTime.now();
        _loading = false;
        _error = null;
      });
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await _handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() {
        _error = e.displayMessage;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _checkPendingBuildCompletion(DateTime current) {
    final state = _state;
    if (state == null || _syncingCompletion) return;
    final activeBuild = state.activeBuildingEvent;
    if (activeBuild == null) return;

    if (state.remainingBuildTimeAt(current) == Duration.zero) {
      _syncingCompletion = true;
      _loadCapital(silent: true).whenComplete(() {
        _syncingCompletion = false;
      });
    }
  }

  Future<void> _showRenameColonyDialog() async {
    final state = _state;
    final token = _currentServer.authToken;
    if (state == null || token == null || token.isEmpty) return;

    final l10n = AppLocalizations.of(context);

    final updatedState = await showDialog<PlanetState>(
      context: context,
      builder: (_) => _RenameColonyDialog(
        currentName: state.planet.name,
        l10n: l10n,
        onSave: (newName) => _api.renamePlanet(
          baseUrl: _currentServer.baseUrl,
          authToken: token,
          planetId: state.planet.id,
          name: newName,
        ),
      ),
    );

    if (updatedState == null || !mounted) return;

    setState(() {
      _state = updatedState;
      _now = DateTime.now();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.colonyRenamedSnack(updatedState.planet.name)),
      ),
    );
  }

  Future<void> _handleUpgrade(BuildingInfo building) async {
    final state = _state;
    final token = _currentServer.authToken;
    if (state == null || token == null || _upgradingBuilding != null) return;

    setState(() => _upgradingBuilding = building.type);
    try {
      final updated = await _api.upgradeBuilding(
        baseUrl: _currentServer.baseUrl,
        authToken: token,
        planetId: state.planet.id,
        buildingType: building.type,
      );
      if (!mounted) return;
      setState(() {
        _state = updated;
        _now = DateTime.now();
        _upgradingBuilding = null;
      });
    } on ApiProblem catch (e) {
      if (e.status == 401 || e.status == 403) {
        await _handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() => _upgradingBuilding = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.displayMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _upgradingBuilding = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _openChat() {
    final token = _currentServer.authToken;
    if (token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          socialController: _socialController,
          apiClient: _api,
          baseUrl: _currentServer.baseUrl,
          authToken: token,
          currentUserId: _profile?.id ?? '',
          onOpenDirectMessage: (targetNickname) {
            Navigator.pop(context);
            _openInbox(initialRecipientNickname: targetNickname);
          },
        ),
      ),
    );
  }

  void _openInbox({String? initialRecipientNickname}) {
    final token = _currentServer.authToken;
    if (token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InboxScreen(
          apiClient: _api,
          baseUrl: _currentServer.baseUrl,
          authToken: token,
          currentUserId: _profile?.id ?? '',
          socialController: _socialController,
          initialDirectRecipientNickname: initialRecipientNickname,
        ),
      ),
    );
  }

  void _openStaffModeration() {
    final token = _currentServer.authToken;
    final profile = _profile;
    if (token == null || token.isEmpty || profile == null || !profile.isStaff) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModerationStaffScreen(
          apiClient: _api,
          baseUrl: _currentServer.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  void _openIamStaff() {
    final token = _currentServer.authToken;
    final profile = _profile;
    if (token == null || token.isEmpty || profile == null ||
        !profile.hasAnyIamStaffAccess) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IamStaffScreen(
          apiClient: _api,
          baseUrl: _currentServer.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          server: _currentServer,
          apiClient: _api,
          onServerUpdated: (updated) async {
            _currentServer = updated;
            await widget.onServerUpdated(updated);
            if (!updated.isAuthenticated && mounted) {
              _socialController.stopSession();
              Navigator.pop(context);
            } else if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  String _resourceLabel(AppLocalizations l10n, ResourceType type) {
    return switch (type) {
      ResourceType.food => l10n.resourceFood,
      ResourceType.water => l10n.resourceWater,
      ResourceType.constructionMaterials => l10n.resourceConstructionMaterials,
      ResourceType.minerals => l10n.resourceMinerals,
    };
  }

  IconData _resourceIcon(ResourceType type) {
    return switch (type) {
      ResourceType.food => Icons.eco_outlined,
      ResourceType.water => Icons.water_drop_outlined,
      ResourceType.constructionMaterials => Icons.architecture_outlined,
      ResourceType.minerals => Icons.diamond_outlined,
    };
  }

  (String, String, IconData) _buildingMeta(
    AppLocalizations l10n,
    BuildingType type,
  ) {
    return switch (type) {
      BuildingType.administrativeCenter => (
          l10n.buildingAdministrativeCenter,
          l10n.buildingAdministrativeCenterDesc,
          Icons.account_balance_outlined,
        ),
      BuildingType.housing => (
          l10n.buildingHousing,
          l10n.buildingHousingDesc,
          Icons.apartment_outlined,
        ),
      BuildingType.powerPlant => (
          l10n.buildingPowerPlant,
          l10n.buildingPowerPlantDesc,
          Icons.bolt_outlined,
        ),
      BuildingType.waterTreatmentPlant => (
          l10n.buildingWaterTreatmentPlant,
          l10n.buildingWaterTreatmentPlantDesc,
          Icons.water_outlined,
        ),
      BuildingType.hydroponicFarm => (
          l10n.buildingHydroponicFarm,
          l10n.buildingHydroponicFarmDesc,
          Icons.grass_outlined,
        ),
      BuildingType.miningComplex => (
          l10n.buildingMiningComplex,
          l10n.buildingMiningComplexDesc,
          Icons.hardware_outlined,
        ),
      BuildingType.materialFactory => (
          l10n.buildingMaterialFactory,
          l10n.buildingMaterialFactoryDesc,
          Icons.factory_outlined,
        ),
      BuildingType.warehouse => (
          l10n.buildingWarehouse,
          l10n.buildingWarehouseDesc,
          Icons.warehouse_outlined,
        ),
      BuildingType.market => (
          l10n.buildingMarket,
          l10n.buildingMarketDesc,
          Icons.storefront_outlined,
        ),
      BuildingType.industry => (
          l10n.buildingIndustry,
          l10n.buildingIndustryDesc,
          Icons.precision_manufacturing_outlined,
        ),
    };
  }

  String _formatDuration(Duration d) {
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

  String _formatRate(double rate) {
    final sign = rate >= 0 ? '+' : '';
    return '$sign${rate.toStringAsFixed(1)}';
  }

  String _describeLevelImpact(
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
        '+${scaled.toStringAsFixed(1)}/h ${_resourceLabel(l10n, res)}',
      );
    });

    proj.consumptionPerHour.forEach((res, amount) {
      final scaled = amount * acceleration;
      parts.add(
        '-${scaled.toStringAsFixed(1)}/h ${_resourceLabel(l10n, res)}',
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

  void _showBuildingDetailsSheet(
    BuildContext context,
    AppLocalizations l10n,
    PlanetState state,
    BuildingInfo building,
  ) {
    final (name, desc, icon) = _buildingMeta(l10n, building.type);
    final theme = Theme.of(context);

    final adminLevel = state.buildings
        .firstWhere(
          (b) => b.type == BuildingType.administrativeCenter,
          orElse: () => BuildingInfo(
            type: BuildingType.administrativeCenter,
            currentLevel: 1,
            nextLevel: 2,
            upgradeCreditCost: 0,
            upgradeResourceCosts: const {},
            upgradeDurationSeconds: 0,
          ),
        )
        .currentLevel;

    final projections = BuildingCatalogProjection.projectNextLevels(
      type: building.type,
      currentLevel: building.currentLevel,
      adminCenterLevel: adminLevel,
      corruptionRate: state.planet.corruption,
      acceleration: state.acceleration,
      count: 20,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Row(
              children: [
                Icon(icon, size: 30, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.colonyLevelLabel(building.currentLevel),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Text(
                desc,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.buildingNext20LevelsTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                headingRowHeight: 40,
                dataRowMinHeight: 46,
                dataRowMaxHeight: 64,
                border: TableBorder.all(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                columns: [
                  DataColumn(label: Text(l10n.buildingColLevel)),
                  DataColumn(label: Text(l10n.buildingColImpact)),
                  DataColumn(label: Text(l10n.buildingColEnergy)),
                  DataColumn(label: Text(l10n.buildingColCost)),
                  DataColumn(label: Text(l10n.buildingColTime)),
                ],
                rows: projections.map((proj) {
                  final costParts = <String>[
                    '${proj.creditCost.toInt()} Cr',
                    ...proj.resourceCosts.entries.map(
                      (e) =>
                          '${e.value.toInt()} ${_resourceLabel(l10n, e.key)}',
                    ),
                  ];

                  final energyText = proj.energyProduction > 0
                      ? '+${proj.energyProduction}'
                      : '-${proj.energyConsumption}';

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          'Lv. ${proj.targetLevel}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(
                        Text(
                          _describeLevelImpact(
                            l10n,
                            proj,
                            state.acceleration,
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      DataCell(
                        Text(
                          energyText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: proj.energyProduction > 0
                                ? Colors.greenAccent
                                : Colors.amberAccent,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          costParts.join(' • '),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      DataCell(
                        Text(
                          _formatDuration(
                            Duration(seconds: proj.durationSeconds),
                          ),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = _state;
    final unreadCount = _socialController.unreadMessagesCount;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Tooltip(
                message: state != null ? l10n.colonyRenameTooltip : '',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: state != null ? _showRenameColonyDialog : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            state?.planet.name ??
                                _currentServer.cachedName ??
                                _currentServer.baseUrl,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (state != null) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (state?.planet.isCapital == true) ...[
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  l10n.colonyCapitalBadge,
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.colonyChatTooltip,
            icon: const Icon(Icons.forum_outlined),
            onPressed: _openChat,
          ),
          IconButton(
            tooltip: l10n.colonyInboxTooltip,
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.mail_outline),
            ),
            onPressed: () => _openInbox(),
          ),
          if (_profile?.isStaff == true)
            IconButton(
              tooltip: l10n.colonyStaffModerationTooltip,
              icon: const Icon(Icons.shield_outlined),
              onPressed: _openStaffModeration,
            ),
          if (_profile?.hasAnyIamStaffAccess == true)
            IconButton(
              tooltip: l10n.colonyIamStaffTooltip,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: _openIamStaff,
            ),
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : () => _loadCapital(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Tooltip(
              message: l10n.playerProfileTooltip,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _openProfile,
                child: PlayerAvatar(
                  email: _currentServer.lastLoginEmail ?? '',
                  nickname:
                      _profile?.nickname ?? _currentServer.cachedName ?? 'P',
                  radius: 17,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _loading && state == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && state == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _loadCapital(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildColonyContent(context, l10n, state!),
    );
  }

  Widget _buildColonyContent(
    BuildContext context,
    AppLocalizations l10n,
    PlanetState state,
  ) {
    final liveCredits = state.currentCreditsAt(_now);
    final activeBuild = state.activeBuildingEvent;
    final remainingBuild = state.remainingBuildTimeAt(_now);

    return RefreshIndicator(
      onRefresh: () => _loadCapital(silent: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildOverviewCard(context, l10n, state, liveCredits),
          const SizedBox(height: 12),
          _buildResourcesGrid(context, l10n, state),
          const SizedBox(height: 16),
          if (activeBuild != null) ...[
            _buildActiveConstructionCard(
              context,
              l10n,
              activeBuild,
              remainingBuild,
            ),
            const SizedBox(height: 16),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                l10n.colonyBuildingsSectionTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l10n.buildingTapHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...state.buildings.map(
            (b) => _buildBuildingCard(
              context,
              l10n,
              state,
              b,
              liveCredits,
              hasActiveBuild: activeBuild != null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    BuildContext context,
    AppLocalizations l10n,
    PlanetState state,
    double liveCredits,
  ) {
    final energyOk = state.energy.net >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            _MetricBadge(
              icon: Icons.monetization_on_outlined,
              label: l10n.colonyCreditsLabel,
              value: liveCredits.floor().toString(),
              subValue: l10n.colonyPerHourSuffix(
                _formatRate(
                  state.workforce.netCreditsPerHour * state.acceleration,
                ),
              ),
              valueColor: Colors.amberAccent,
            ),
            _MetricBadge(
              icon: Icons.groups_outlined,
              label: l10n.colonyPopulationLabel,
              value:
                  '${state.planet.population.floor()} / ${state.workforce.housingCapacity.floor()}',
              subValue:
                  '${(state.workforce.employmentRate * 100).round()}% emp.',
            ),
            _MetricBadge(
              icon: Icons.sentiment_satisfied_outlined,
              label: l10n.colonyMoraleLabel,
              value: '${state.planet.morale.toStringAsFixed(0)}%',
            ),
            _MetricBadge(
              icon: Icons.bolt,
              label: l10n.colonyEnergyLabel,
              value:
                  '${state.energy.production.toInt()} / ${state.energy.consumption.toInt()}',
              subValue: _formatRate(state.energy.net),
              valueColor: energyOk ? Colors.greenAccent : Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourcesGrid(
    BuildContext context,
    AppLocalizations l10n,
    PlanetState state,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 680 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.resources.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, index) {
            final res = state.resources[index];
            final current = res.projectAmount(
              _now.difference(state.receivedAtLocal).inMilliseconds / 1000.0,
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
                        Icon(_resourceIcon(res.type), size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _resourceLabel(l10n, res.type),
                            style: Theme.of(context).textTheme.labelMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          l10n.colonyPerHourSuffix(
                            _formatRate(res.netPerHour * state.acceleration),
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
                      '${current.floor()} / ${res.storageCapacity.floor()}',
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

  Widget _buildActiveConstructionCard(
    BuildContext context,
    AppLocalizations l10n,
    PendingGameEvent activeBuild,
    Duration remaining,
  ) {
    final bType = activeBuild.buildingType ?? BuildingType.administrativeCenter;
    final (bName, _, bIcon) = _buildingMeta(l10n, bType);
    final targetLevel = activeBuild.targetLevel ?? 1;

    final totalSeconds =
        activeBuild.executeAt.difference(_state!.serverNow).inSeconds;
    final progress = totalSeconds > 0
        ? (1.0 - (remaining.inSeconds / totalSeconds)).clamp(0.0, 1.0)
        : 1.0;

    return Card(
      color: Theme.of(context)
          .colorScheme
          .primaryContainer
          .withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(bIcon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.colonyUpgradingToLevel(bName, targetLevel),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  _formatDuration(remaining),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuildingCard(
    BuildContext context,
    AppLocalizations l10n,
    PlanetState state,
    BuildingInfo building,
    double liveCredits, {
    required bool hasActiveBuild,
  }) {
    final (name, desc, icon) = _buildingMeta(l10n, building.type);

    bool hasEnoughCredits = liveCredits >= building.upgradeCreditCost;
    bool hasEnoughResources = true;
    for (final entry in building.upgradeResourceCosts.entries) {
      final avail = state.currentResourceAmountAt(entry.key, _now);
      if (avail < entry.value) {
        hasEnoughResources = false;
        break;
      }
    }

    final canAfford = hasEnoughCredits && hasEnoughResources;
    final isThisUpgrading = _upgradingBuilding == building.type;
    final canTrigger =
        !hasActiveBuild && canAfford && _upgradingBuilding == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showBuildingDetailsSheet(context, l10n, state, building),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.analytics_outlined,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        Text(
                          desc,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(l10n.colonyLevelLabel(building.currentLevel)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _CostPill(
                    icon: Icons.monetization_on_outlined,
                    label: building.upgradeCreditCost.toInt().toString(),
                    affordable: hasEnoughCredits,
                  ),
                  ...building.upgradeResourceCosts.entries.map((entry) {
                    final avail =
                        state.currentResourceAmountAt(entry.key, _now);
                    return _CostPill(
                      icon: _resourceIcon(entry.key),
                      label:
                          '${_resourceLabel(l10n, entry.key)}: ${entry.value.toInt()}',
                      affordable: avail >= entry.value,
                    );
                  }),
                  _CostPill(
                    icon: Icons.schedule,
                    label: _formatDuration(
                      Duration(seconds: building.upgradeDurationSeconds),
                    ),
                    affordable: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed:
                      canTrigger ? () => _handleUpgrade(building) : null,
                  icon: isThisUpgrading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upgrade, size: 18),
                  label: Text(
                    hasActiveBuild
                        ? l10n.colonyQueueBusy
                        : !canAfford
                            ? l10n.colonyInsufficientFunds
                            : l10n.colonyUpgradeAction(building.nextLevel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? subValue;
  final Color? valueColor;

  const _MetricBadge({
    required this.icon,
    required this.label,
    required this.value,
    this.subValue,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: valueColor,
                  ),
                ),
                if (subValue != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    '($subValue)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _CostPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool affordable;

  const _CostPill({
    required this.icon,
    required this.label,
    required this.affordable,
  });

  @override
  Widget build(BuildContext context) {
    final color = affordable ? null : Colors.redAccent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: affordable ? FontWeight.normal : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RenameColonyDialog extends StatefulWidget {
  final String currentName;
  final AppLocalizations l10n;
  final Future<PlanetState> Function(String newName) onSave;

  const _RenameColonyDialog({
    required this.currentName,
    required this.l10n,
    required this.onSave,
  });

  @override
  State<_RenameColonyDialog> createState() => _RenameColonyDialogState();
}

class _RenameColonyDialogState extends State<_RenameColonyDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final trimmed = _controller.text.trim();
    if (!InputValidators.isValidColonyName(trimmed) || _saving) return;

    if (trimmed == widget.currentName) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _saving = true;
      _submitError = null;
    });

    try {
      final updated = await widget.onSave(trimmed);
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = e.displayMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final trimmed = _controller.text.trim();
    final isValid = InputValidators.isValidColonyName(trimmed);

    return AlertDialog(
      title: Text(l10n.colonyRenameDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              enabled: !_saving,
              autofocus: true,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {
                _submitError = null;
              }),
              onSubmitted: (_) => isValid ? _submit() : null,
              decoration: InputDecoration(
                labelText: l10n.colonyNameLabel,
                border: const OutlineInputBorder(),
                errorText: _controller.text.isNotEmpty && !isValid
                    ? l10n.colonyNameInvalidError
                    : null,
                errorMaxLines: 3,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 10),
              Text(
                _submitError!,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: (!isValid || _saving) ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.saveButton),
        ),
      ],
    );
  }
}
