import 'package:flutter/material.dart';

import '../controllers/moderation_staff_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/moderation_models.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';
import 'iam_staff_screen.dart';
import 'moderation_staff/broadcast_tab.dart';
import 'moderation_staff/issue_sanction_dialog.dart';
import 'moderation_staff/reports_tab.dart';
import 'moderation_staff/revoke_sanction_dialog.dart';
import 'moderation_staff/review_report_dialog.dart';
import 'moderation_staff/sanctions_tab.dart';

class ModerationStaffScreen extends StatefulWidget {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final UserProfile currentUser;

  const ModerationStaffScreen({
    super.key,
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUser,
  });

  @override
  State<ModerationStaffScreen> createState() => _ModerationStaffScreenState();
}

class _ModerationStaffScreenState extends State<ModerationStaffScreen> {
  final _broadcastRoleController = TextEditingController();
  final _broadcastSubjectController = TextEditingController();
  final _broadcastBodyController = TextEditingController();
  late final ModerationStaffController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = ModerationStaffController(
      apiClient: widget.apiClient,
      baseUrl: widget.baseUrl,
      authToken: widget.authToken,
      currentUser: widget.currentUser,
    )..addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (_controller.hasReportsTab) {
        _controller.loadReports();
      }
      if (_controller.hasSanctionsTab) {
        _controller.loadSanctions();
      }
    }
  }

  @override
  void dispose() {
    _broadcastRoleController.dispose();
    _broadcastSubjectController.dispose();
    _broadcastBodyController.dispose();
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _showReviewReportDialog(ModerationReport report) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => ReviewReportDialog(
        report: report,
        onReview:
            ({
              required ReportStatus status,
              required String resolutionNote,
              required String resultingSanctionId,
            }) async {
              await _controller.reviewReport(
                reportId: report.id,
                status: status,
                resolutionNote: resolutionNote,
                resultingSanctionId: resultingSanctionId,
              );
            },
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.staffReportReviewedSnack)));
      await _controller.loadReports();
    }
  }

  Future<void> _showIssueSanctionDialog({
    String? prefillNickname,
    String? prefillReportId,
  }) async {
    final l10n = AppLocalizations.of(context);
    final issued = await showDialog<bool>(
      context: context,
      builder: (_) => IssueSanctionDialog(
        prefillNickname: prefillNickname,
        prefillReportId: prefillReportId,
        canSearchUsers: _controller.currentUser.canViewUsers,
        onSearchUsers: _controller.searchUsers,
        onIssue:
            ({
              required String targetNickname,
              required SanctionType type,
              required int? durationMinutes,
              required String reason,
              required String internalNote,
              required String reportId,
            }) async {
              await _controller.issueSanction(
                targetNickname: targetNickname,
                type: type,
                durationMinutes: durationMinutes,
                reason: reason,
                internalNote: internalNote,
                reportId: reportId,
              );
            },
      ),
    );

    if (issued == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.staffSanctionIssuedSnack)));
      await _controller.loadSanctions();
      if (_controller.hasReportsTab && prefillReportId != null) {
        await _controller.loadReports();
      }
    }
  }

  Future<void> _showRevokeSanctionDialog(ModerationSanction sanction) async {
    final l10n = AppLocalizations.of(context);
    final revoked = await showDialog<bool>(
      context: context,
      builder: (_) => RevokeSanctionDialog(
        sanction: sanction,
        onRevoke: ({required String reason}) async {
          await _controller.revokeSanction(
            sanctionId: sanction.id,
            reason: reason,
          );
        },
      ),
    );

    if (revoked == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.staffSanctionRevokedSnack)));
      await _controller.loadSanctions();
    }
  }

  Future<void> _sendBroadcast() async {
    final l10n = AppLocalizations.of(context);
    final roleValid =
        ModerationMessagingValidators.isValidBroadcastTargetRoleCode(
          _broadcastRoleController.text,
        );
    final subjectValid = ModerationMessagingValidators.isValidSubject(
      _broadcastSubjectController.text,
    );
    final bodyValid = ModerationMessagingValidators.isValidBody(
      _broadcastBodyController.text,
    );

    if (!roleValid || !subjectValid || !bodyValid || _controller.sendingBroadcast) {
      return;
    }

    try {
      final result = await _controller.sendBroadcast(
        targetRoleCode: _broadcastRoleController.text,
        subject: _broadcastSubjectController.text,
        body: _broadcastBodyController.text,
      );
      if (!mounted) return;
      _broadcastRoleController.clear();
      _broadcastSubjectController.clear();
      _broadcastBodyController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.staffBroadcastSentSnack(result.deliveredCount)),
        ),
      );
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  void _openIamStaff() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IamStaffScreen(
          apiClient: widget.apiClient,
          baseUrl: widget.baseUrl,
          authToken: widget.authToken,
          currentUser: widget.currentUser,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <Tab>[
      if (_controller.hasReportsTab) Tab(text: l10n.staffReportsTab),
      if (_controller.hasSanctionsTab) Tab(text: l10n.staffSanctionsTab),
      if (_controller.hasBroadcastTab) Tab(text: l10n.staffBroadcastTab),
    ];

    if (tabs.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.staffModerationTitle),
          actions: [
            if (widget.currentUser.hasAnyIamStaffAccess)
              IconButton(
                tooltip: l10n.profileIamStaffButton,
                icon: const Icon(Icons.admin_panel_settings_outlined),
                onPressed: _openIamStaff,
              ),
          ],
        ),
        body: Center(child: Text(l10n.staffNoPermissionsMessage)),
      );
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.staffModerationTitle),
          actions: [
            if (widget.currentUser.hasAnyIamStaffAccess)
              IconButton(
                tooltip: l10n.profileIamStaffButton,
                icon: const Icon(Icons.admin_panel_settings_outlined),
                onPressed: _openIamStaff,
              ),
          ],
          bottom: TabBar(tabs: tabs),
        ),
        body: TabBarView(
          children: [
            if (_controller.hasReportsTab)
              ModerationReportsTab(
                controller: _controller,
                onFilterChanged: (val) =>
                    _controller.changeReportStatusFilter(val),
                onRefresh: _controller.loadReports,
                onReviewReport: _showReviewReportDialog,
                onIssueSanction: ({
                  String? prefillNickname,
                  String? prefillReportId,
                }) => _showIssueSanctionDialog(
                  prefillNickname: prefillNickname,
                  prefillReportId: prefillReportId,
                ),
              ),
            if (_controller.hasSanctionsTab)
              ModerationSanctionsTab(
                controller: _controller,
                onFilterChanged: (val) =>
                    _controller.changeSanctionStatusFilter(val),
                onIssueSanction: () => _showIssueSanctionDialog(),
                onRevokeSanction: _showRevokeSanctionDialog,
              ),
            if (_controller.hasBroadcastTab)
              ModerationBroadcastTab(
                roleController: _broadcastRoleController,
                subjectController: _broadcastSubjectController,
                bodyController: _broadcastBodyController,
                sending: _controller.sendingBroadcast,
                onChanged: () => setState(() {}),
                onSend: _sendBroadcast,
              ),
          ],
        ),
      ),
    );
  }
}
