import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/api_problem.dart';
import '../models/moderation_models.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';
import '../utils/moderation_messaging_validators.dart';
import '../widgets/dialog_text_controller_owner.dart';
import 'iam_staff_screen.dart';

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
  // Denúncias
  List<ModerationReport> _reports = const [];
  ReportStatus? _reportStatusFilter = ReportStatus.open;
  bool _loadingReports = false;
  String? _reportsError;

  // Sanções
  List<ModerationSanction> _sanctions = const [];
  SanctionStatus? _sanctionStatusFilter = SanctionStatus.active;
  bool _loadingSanctions = false;
  String? _sanctionsError;

  // Broadcast
  final _broadcastRoleController = TextEditingController();
  final _broadcastSubjectController = TextEditingController();
  final _broadcastBodyController = TextEditingController();
  bool _sendingBroadcast = false;

  bool get _hasReportsTab => widget.currentUser.canManageReports;
  bool get _hasSanctionsTab => widget.currentUser.canIssueSanctions;
  bool get _hasBroadcastTab => widget.currentUser.canSendSystemBroadcast;

  @override
  void initState() {
    super.initState();
    if (_hasReportsTab) {
      _loadReports();
    }
    if (_hasSanctionsTab) {
      _loadSanctions();
    }
  }

  @override
  void dispose() {
    _broadcastRoleController.dispose();
    _broadcastSubjectController.dispose();
    _broadcastBodyController.dispose();
    super.dispose();
  }

  Future<T?> _showDialogWithControllers<T>({
    required List<TextEditingController> controllers,
    required WidgetBuilder builder,
  }) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => DialogTextControllerOwner(
        controllers: controllers,
        child: builder(dialogContext),
      ),
    );
  }

  Future<void> _loadReports() async {
    if (!_hasReportsTab) return;
    setState(() {
      _loadingReports = true;
      _reportsError = null;
    });
    try {
      final items = await widget.apiClient.fetchModerationReports(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        status: _reportStatusFilter,
      );
      if (!mounted) return;
      setState(() {
        _reports = items;
        _loadingReports = false;
      });
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _reportsError = e.displayMessage;
        _loadingReports = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reportsError = e.toString();
        _loadingReports = false;
      });
    }
  }

  Future<void> _loadSanctions() async {
    if (!_hasSanctionsTab) return;
    setState(() {
      _loadingSanctions = true;
      _sanctionsError = null;
    });
    try {
      final items = await widget.apiClient.fetchModerationSanctions(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
        status: _sanctionStatusFilter,
      );
      if (!mounted) return;
      setState(() {
        _sanctions = items;
        _loadingSanctions = false;
      });
    } on ApiProblem catch (e) {
      if (!mounted) return;
      setState(() {
        _sanctionsError = e.displayMessage;
        _loadingSanctions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sanctionsError = e.toString();
        _loadingSanctions = false;
      });
    }
  }

  Future<void> _showReviewReportDialog(ModerationReport report) async {
    final l10n = AppLocalizations.of(context);
    ReportStatus nextStatus = report.status == ReportStatus.open
        ? ReportStatus.underReview
        : ReportStatus.resolved;
    final noteController = TextEditingController();
    final sanctionIdController = TextEditingController();
    bool saving = false;
    String? dialogError;

    final updated = await _showDialogWithControllers<bool>(
      controllers: [noteController, sanctionIdController],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isNoteValid =
              ModerationMessagingValidators.isValidResolutionNote(
                noteController.text,
              );
          return AlertDialog(
            title: Text(l10n.staffReviewReportTitle(report.targetNickname)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<ReportStatus>(
                    initialValue: nextStatus,
                    decoration: InputDecoration(
                      labelText: l10n.staffReportNextStatusLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items:
                        const [
                              ReportStatus.underReview,
                              ReportStatus.resolved,
                              ReportStatus.dismissed,
                            ]
                            .map(
                              (st) => DropdownMenuItem(
                                value: st,
                                child: Text(_reportStatusLabel(l10n, st)),
                              ),
                            )
                            .toList(),
                    onChanged: saving
                        ? null
                        : (val) {
                            if (val != null) {
                              setDialogState(() => nextStatus = val);
                            }
                          },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    enabled: !saving,
                    maxLines: 3,
                    maxLength: ModerationMessagingValidators
                        .reviewResolutionNoteMaxLength,
                    decoration: InputDecoration(
                      labelText: l10n.staffResolutionNoteLabel,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setDialogState(() => dialogError = null),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: sanctionIdController,
                    enabled: !saving,
                    decoration: InputDecoration(
                      labelText: l10n.staffResultingSanctionIdLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      dialogError!,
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
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: !saving && isNoteValid
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.reviewModerationReport(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            reportId: report.id,
                            status: nextStatus,
                            resolutionNote: noteController.text,
                            resultingSanctionId: sanctionIdController.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (p) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = p.displayMessage;
                          });
                        } catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.toString();
                          });
                        }
                      }
                    : null,
                child: Text(l10n.saveButton),
              ),
            ],
          );
        },
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.staffReportReviewedSnack)));
      await _loadReports();
    }
  }

  Future<void> _showIssueSanctionDialog({
    String? prefillNickname,
    String? prefillReportId,
  }) async {
    final l10n = AppLocalizations.of(context);
    final nickController = TextEditingController(text: prefillNickname ?? '');
    final durationController = TextEditingController(text: '60');
    final reasonController = TextEditingController();
    final internalNoteController = TextEditingController();
    final reportIdController = TextEditingController(
      text: prefillReportId ?? '',
    );
    SanctionType selectedType = SanctionType.warning;
    bool saving = false;
    String? dialogError;

    final issued = await _showDialogWithControllers<bool>(
      controllers: [
        nickController,
        durationController,
        reasonController,
        internalNoteController,
        reportIdController,
      ],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final needsDuration = ModerationMessagingValidators.requiresDuration(
            selectedType,
          );
          final parsedDuration = needsDuration
              ? int.tryParse(durationController.text.trim())
              : null;

          final isNickValid =
              ModerationMessagingValidators.isValidTargetNickname(
                nickController.text,
              );
          final isDurationValid =
              ModerationMessagingValidators.isValidSanctionDuration(
                selectedType,
                parsedDuration,
              );
          final isReasonValid =
              ModerationMessagingValidators.isValidSanctionReason(
                reasonController.text,
              );
          final isInternalValid =
              ModerationMessagingValidators.isValidSanctionInternalNote(
                internalNoteController.text,
              );

          final canSubmit =
              isNickValid &&
              isDurationValid &&
              isReasonValid &&
              isInternalValid &&
              !saving;

          return AlertDialog(
            title: Text(l10n.staffIssueSanctionTitle),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nickController,
                      enabled: !saving,
                      maxLength: 50,
                      decoration: InputDecoration(
                        labelText: l10n.staffTargetNicknameLabel,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) =>
                          setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<SanctionType>(
                      initialValue: selectedType,
                      decoration: InputDecoration(
                        labelText: l10n.staffSanctionTypeLabel,
                        border: const OutlineInputBorder(),
                      ),
                      items: SanctionType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(_sanctionTypeLabel(l10n, t)),
                            ),
                          )
                          .toList(),
                      onChanged: saving
                          ? null
                          : (val) {
                              if (val != null) {
                                setDialogState(() {
                                  selectedType = val;
                                  dialogError = null;
                                });
                              }
                            },
                    ),
                    if (needsDuration) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: durationController,
                        enabled: !saving,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.staffSanctionDurationMinutesLabel,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (_) =>
                            setDialogState(() => dialogError = null),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonController,
                      enabled: !saving,
                      maxLines: 3,
                      maxLength:
                          ModerationMessagingValidators.sanctionReasonMaxLength,
                      decoration: InputDecoration(
                        labelText: l10n.staffSanctionReasonLabel,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) =>
                          setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: internalNoteController,
                      enabled: !saving,
                      maxLines: 2,
                      maxLength: ModerationMessagingValidators
                          .sanctionInternalNoteMaxLength,
                      decoration: InputDecoration(
                        labelText: l10n.staffInternalNoteLabel,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) =>
                          setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reportIdController,
                      enabled: !saving,
                      decoration: InputDecoration(
                        labelText: l10n.staffRelatedReportIdLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: canSubmit
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.issueModerationSanction(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            targetNickname: nickController.text,
                            type: selectedType,
                            durationMinutes: parsedDuration,
                            reason: reasonController.text,
                            internalNote: internalNoteController.text,
                            reportId: reportIdController.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (p) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = p.displayMessage;
                          });
                        } catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.toString();
                          });
                        }
                      }
                    : null,
                child: Text(l10n.staffIssueSanctionAction),
              ),
            ],
          );
        },
      ),
    );

    if (issued == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.staffSanctionIssuedSnack)));
      await _loadSanctions();
      if (_hasReportsTab && prefillReportId != null) {
        await _loadReports();
      }
    }
  }

  Future<void> _showRevokeSanctionDialog(ModerationSanction sanction) async {
    final l10n = AppLocalizations.of(context);
    final reasonController = TextEditingController();
    bool saving = false;
    String? dialogError;

    final revoked = await _showDialogWithControllers<bool>(
      controllers: [reasonController],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isReasonValid =
              ModerationMessagingValidators.isValidRevokeReason(
                reasonController.text,
              );
          return AlertDialog(
            title: Text(l10n.staffRevokeSanctionTitle(sanction.targetNickname)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: reasonController,
                  enabled: !saving,
                  maxLines: 3,
                  maxLength:
                      ModerationMessagingValidators.revokeReasonMaxLength,
                  decoration: InputDecoration(
                    labelText: l10n.staffRevokeReasonLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setDialogState(() => dialogError = null),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelButton),
              ),
              FilledButton(
                onPressed: isReasonValid && !saving
                    ? () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await widget.apiClient.revokeModerationSanction(
                            baseUrl: widget.baseUrl,
                            authToken: widget.authToken,
                            sanctionId: sanction.id,
                            reason: reasonController.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiProblem catch (p) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = p.displayMessage;
                          });
                        } catch (e) {
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            saving = false;
                            dialogError = e.toString();
                          });
                        }
                      }
                    : null,
                child: Text(l10n.staffRevokeAction),
              ),
            ],
          );
        },
      ),
    );

    if (revoked == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.staffSanctionRevokedSnack)));
      await _loadSanctions();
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

    if (!roleValid || !subjectValid || !bodyValid || _sendingBroadcast) return;

    setState(() => _sendingBroadcast = true);
    try {
      final result = await widget.apiClient.sendSystemBroadcast(
        baseUrl: widget.baseUrl,
        authToken: widget.authToken,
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
    } finally {
      if (mounted) {
        setState(() => _sendingBroadcast = false);
      }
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

  String _reportStatusLabel(AppLocalizations l10n, ReportStatus status) {
    return switch (status) {
      ReportStatus.open => l10n.reportStatusOpen,
      ReportStatus.underReview => l10n.reportStatusUnderReview,
      ReportStatus.resolved => l10n.reportStatusResolved,
      ReportStatus.dismissed => l10n.reportStatusDismissed,
    };
  }

  String _sanctionTypeLabel(AppLocalizations l10n, SanctionType type) {
    return switch (type) {
      SanctionType.warning => l10n.sanctionTypeWarning,
      SanctionType.chatMute => l10n.sanctionTypeChatMute,
      SanctionType.temporaryBan => l10n.sanctionTypeTemporaryBan,
      SanctionType.permanentBan => l10n.sanctionTypePermanentBan,
    };
  }

  String _sanctionStatusLabel(AppLocalizations l10n, SanctionStatus status) {
    return switch (status) {
      SanctionStatus.active => l10n.sanctionStatusActive,
      SanctionStatus.expired => l10n.sanctionStatusExpired,
      SanctionStatus.revoked => l10n.sanctionStatusRevoked,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <Tab>[
      if (_hasReportsTab) Tab(text: l10n.staffReportsTab),
      if (_hasSanctionsTab) Tab(text: l10n.staffSanctionsTab),
      if (_hasBroadcastTab) Tab(text: l10n.staffBroadcastTab),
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
            if (_hasReportsTab) _buildReportsTab(l10n),
            if (_hasSanctionsTab) _buildSanctionsTab(l10n),
            if (_hasBroadcastTab) _buildBroadcastTab(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsTab(AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<ReportStatus?>(
                  initialValue: _reportStatusFilter,
                  decoration: InputDecoration(
                    labelText: l10n.staffFilterStatusLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem<ReportStatus?>(
                      value: null,
                      child: Text(l10n.staffFilterAll),
                    ),
                    ...ReportStatus.values.map(
                      (s) => DropdownMenuItem<ReportStatus?>(
                        value: s,
                        child: Text(_reportStatusLabel(l10n, s)),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _reportStatusFilter = val);
                    _loadReports();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.refreshDataTooltip,
                icon: const Icon(Icons.refresh),
                onPressed: _loadingReports ? null : _loadReports,
              ),
            ],
          ),
        ),
        Expanded(
          child: _loadingReports
              ? const Center(child: CircularProgressIndicator())
              : _reportsError != null
              ? Center(child: Text(_reportsError!))
              : _reports.isEmpty
              ? Center(child: Text(l10n.staffNoReportsMessage))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reports.length,
                  itemBuilder: (context, idx) {
                    final r = _reports[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${r.targetNickname} (${r.category.name})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    _reportStatusLabel(l10n, r.status),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            Text(
                              l10n.staffReportedByLine(
                                r.reporterNickname,
                                r.sourceType?.name ?? 'OTHER',
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(r.description),
                            if (r.resolutionNote != null &&
                                r.resolutionNote!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${l10n.staffResolutionNoteLabel}: ${r.resolutionNote}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (!r.isClosed) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _showReviewReportDialog(r),
                                    child: Text(l10n.staffReviewReportAction),
                                  ),
                                  if (_hasSanctionsTab)
                                    FilledButton.tonal(
                                      onPressed: () => _showIssueSanctionDialog(
                                        prefillNickname: r.targetNickname,
                                        prefillReportId: r.id,
                                      ),
                                      child: Text(
                                        l10n.staffIssueSanctionAction,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSanctionsTab(AppLocalizations l10n) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<SanctionStatus?>(
                  initialValue: _sanctionStatusFilter,
                  decoration: InputDecoration(
                    labelText: l10n.staffFilterStatusLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem<SanctionStatus?>(
                      value: null,
                      child: Text(l10n.staffFilterAll),
                    ),
                    ...SanctionStatus.values.map(
                      (s) => DropdownMenuItem<SanctionStatus?>(
                        value: s,
                        child: Text(_sanctionStatusLabel(l10n, s)),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _sanctionStatusFilter = val);
                    _loadSanctions();
                  },
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _showIssueSanctionDialog(),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.staffIssueSanctionAction),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loadingSanctions
              ? const Center(child: CircularProgressIndicator())
              : _sanctionsError != null
              ? Center(child: Text(_sanctionsError!))
              : _sanctions.isEmpty
              ? Center(child: Text(l10n.staffNoSanctionsMessage))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _sanctions.length,
                  itemBuilder: (context, idx) {
                    final s = _sanctions[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${s.targetNickname} • ${_sanctionTypeLabel(l10n, s.type)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    _sanctionStatusLabel(l10n, s.status),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(s.reason),
                            if (s.internalNote != null &&
                                s.internalNote!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${l10n.staffInternalNoteLabel}: ${s.internalNote}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (s.status == SanctionStatus.active) ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () => _showRevokeSanctionDialog(s),
                                  icon: const Icon(Icons.undo, size: 16),
                                  label: Text(l10n.staffRevokeAction),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildBroadcastTab(AppLocalizations l10n) {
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _broadcastRoleController,
                enabled: !_sendingBroadcast,
                maxLength:
                    ModerationMessagingValidators.targetRoleCodeMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.staffBroadcastTargetRoleLabel,
                  hintText: l10n.staffBroadcastTargetRoleHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _broadcastSubjectController,
                enabled: !_sendingBroadcast,
                maxLength:
                    ModerationMessagingValidators.defaultSubjectMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.dmSubjectLabel,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _broadcastBodyController,
                enabled: !_sendingBroadcast,
                maxLines: 6,
                maxLength: ModerationMessagingValidators.defaultBodyMaxLength,
                decoration: InputDecoration(
                  labelText: l10n.dmBodyLabel,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed:
                    roleValid && subjectValid && bodyValid && !_sendingBroadcast
                    ? _sendBroadcast
                    : null,
                icon: _sendingBroadcast
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.campaign_outlined),
                label: Text(l10n.staffBroadcastSendAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
