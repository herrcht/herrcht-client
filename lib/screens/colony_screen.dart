import 'package:flutter/material.dart';

import '../controllers/colony_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/planet_state.dart';
import '../models/server_entry.dart';
import '../services/herrcht_api_client.dart';
import '../services/social_session_controller.dart';
import '../widgets/player_avatar.dart';
import 'chat_screen.dart';
import 'colony/active_construction_card.dart';
import 'colony/building_details_page.dart';
import 'colony/colony_building_card.dart';
import 'colony/colony_overview_card.dart';
import 'colony/colony_rename_dialog.dart';
import 'colony/colony_resources_grid.dart';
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
  late final ColonyController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ColonyController(
      server: widget.server,
      apiClient: widget.apiClient,
      socialController: widget.socialController,
      onServerUpdated: widget.onServerUpdated,
      onSessionUnauthorized: () {
        if (!mounted) return;
        Navigator.pop(context);
        widget.onSessionExpired?.call();
      },
    )..addListener(_onControllerChanged);
    _controller.start();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _showRenameColonyDialog() async {
    final state = _controller.state;
    if (state == null) return;

    final l10n = AppLocalizations.of(context);

    final updatedState = await showDialog<PlanetState>(
      context: context,
      builder: (_) => RenameColonyDialog(
        currentName: state.planet.name,
        l10n: l10n,
        onSave: _controller.renameColony,
      ),
    );

    if (updatedState == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.colonyRenamedSnack(updatedState.planet.name)),
      ),
    );
  }

  Future<void> _handleUpgrade(BuildingInfo building) async {
    final error = await _controller.upgradeBuilding(building);
    if (!mounted || error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error)),
    );
  }

  void _openChat() {
    final server = _controller.currentServer;
    final token = server.authToken;
    if (token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          socialController: _controller.socialController,
          apiClient: _controller.api,
          baseUrl: server.baseUrl,
          authToken: token,
          currentUserId: _controller.profile?.id ?? '',
          onOpenDirectMessage: (targetNickname) {
            Navigator.pop(context);
            _openInbox(initialRecipientNickname: targetNickname);
          },
        ),
      ),
    );
  }

  void _openInbox({String? initialRecipientNickname}) {
    final server = _controller.currentServer;
    final token = server.authToken;
    if (token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InboxScreen(
          apiClient: _controller.api,
          baseUrl: server.baseUrl,
          authToken: token,
          currentUserId: _controller.profile?.id ?? '',
          socialController: _controller.socialController,
          initialDirectRecipientNickname: initialRecipientNickname,
        ),
      ),
    );
  }

  void _openStaffModeration() {
    final server = _controller.currentServer;
    final token = server.authToken;
    final profile = _controller.profile;
    if (token == null || token.isEmpty || profile == null || !profile.isStaff) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModerationStaffScreen(
          apiClient: _controller.api,
          baseUrl: server.baseUrl,
          authToken: token,
          currentUser: profile,
        ),
      ),
    );
  }

  void _openIamStaff() {
    final server = _controller.currentServer;
    final token = server.authToken;
    final profile = _controller.profile;
    if (token == null ||
        token.isEmpty ||
        profile == null ||
        !profile.hasAnyIamStaffAccess) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IamStaffScreen(
          apiClient: _controller.api,
          baseUrl: server.baseUrl,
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
          server: _controller.currentServer,
          apiClient: _controller.api,
          onServerUpdated: (updated) async {
            await _controller.updateServer(updated);
            if (!updated.isAuthenticated && mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = _controller.state;
    final server = _controller.currentServer;
    final profile = _controller.profile;
    final loading = _controller.loading;
    final error = _controller.error;
    final unreadCount = _controller.socialController.unreadMessagesCount;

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
                                server.cachedName ??
                                server.baseUrl,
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
          if (profile?.isStaff == true)
            IconButton(
              tooltip: l10n.colonyStaffModerationTooltip,
              icon: const Icon(Icons.shield_outlined),
              onPressed: _openStaffModeration,
            ),
          if (profile?.hasAnyIamStaffAccess == true)
            IconButton(
              tooltip: l10n.colonyIamStaffTooltip,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: _openIamStaff,
            ),
          IconButton(
            tooltip: l10n.refreshDataTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: loading ? null : () => _controller.loadCapital(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Tooltip(
              message: l10n.playerProfileTooltip,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _openProfile,
                child: PlayerAvatar(
                  email: server.lastLoginEmail ?? '',
                  nickname: profile?.nickname ?? server.cachedName ?? 'P',
                  radius: 17,
                ),
              ),
            ),
          ),
        ],
      ),
      body: loading && state == null
          ? const Center(child: CircularProgressIndicator())
          : error != null && state == null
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
                        Text(error, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => _controller.loadCapital(),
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
    final now = _controller.now;
    final liveCredits = state.currentCreditsAt(now);
    final activeBuild = state.activeBuildingEvent;
    final remainingBuild = state.remainingBuildTimeAt(now);

    return RefreshIndicator(
      onRefresh: () => _controller.loadCapital(silent: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ColonyOverviewCard(
            l10n: l10n,
            state: state,
            liveCredits: liveCredits,
            rules: _controller.economyRules,
          ),
          const SizedBox(height: 12),
          ColonyResourcesGrid(
            l10n: l10n,
            state: state,
            now: now,
            rules: _controller.economyRules,
            projectAmount: _controller.projectResourceAmount,
            projectNetPerHour: _controller.estimatedResourceNetPerHour,
          ),
          const SizedBox(height: 16),
          if (activeBuild != null) ...[
            ActiveConstructionCard(
              l10n: l10n,
              activeBuild: activeBuild,
              remaining: remainingBuild,
              serverNow: state.serverNow,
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
            (b) => ColonyBuildingCard(
              l10n: l10n,
              state: state,
              building: b,
              liveCredits: liveCredits,
              now: now,
              upgradingBuilding: _controller.upgradingBuilding,
              hasActiveBuild: activeBuild != null,
              onTap: () => openBuildingDetailsPage(
                context,
                l10n: l10n,
                state: state,
                building: b,
                coefficients: _controller.coefficients,
              ),
              onUpgrade: () => _handleUpgrade(b),
            ),
          ),
        ],
      ),
    );
  }
}
