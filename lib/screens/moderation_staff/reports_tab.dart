import 'package:flutter/material.dart';

import '../../controllers/moderation_staff_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/moderation_models.dart';
import 'moderation_labels.dart';

class ModerationReportsTab extends StatelessWidget {
  final ModerationStaffController controller;
  final ValueChanged<ReportStatus?> onFilterChanged;
  final VoidCallback onRefresh;
  final ValueChanged<ModerationReport> onReviewReport;
  final void Function({String? prefillNickname, String? prefillReportId})
  onIssueSanction;

  const ModerationReportsTab({
    super.key,
    required this.controller,
    required this.onFilterChanged,
    required this.onRefresh,
    required this.onReviewReport,
    required this.onIssueSanction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reports = controller.reports;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<ReportStatus?>(
                  initialValue: controller.reportStatusFilter,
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
                        child: Text(reportStatusLabel(l10n, s)),
                      ),
                    ),
                  ],
                  onChanged: onFilterChanged,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.refreshDataTooltip,
                icon: const Icon(Icons.refresh),
                onPressed: controller.loadingReports ? null : onRefresh,
              ),
            ],
          ),
        ),
        Expanded(
          child: controller.loadingReports
              ? const Center(child: CircularProgressIndicator())
              : controller.reportsError != null
              ? Center(child: Text(controller.reportsError!))
              : reports.isEmpty
              ? Center(child: Text(l10n.staffNoReportsMessage))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reports.length,
                  itemBuilder: (context, idx) {
                    final r = reports[idx];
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
                                    reportStatusLabel(l10n, r.status),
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
                                    onPressed: () => onReviewReport(r),
                                    child: Text(l10n.staffReviewReportAction),
                                  ),
                                  if (controller.hasSanctionsTab)
                                    FilledButton.tonal(
                                      onPressed: () => onIssueSanction(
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
}
