import 'package:flutter/material.dart';

import '../../controllers/moderation_staff_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/moderation_models.dart';
import 'moderation_labels.dart';

class ModerationSanctionsTab extends StatelessWidget {
  final ModerationStaffController controller;
  final ValueChanged<SanctionStatus?> onFilterChanged;
  final VoidCallback onIssueSanction;
  final ValueChanged<ModerationSanction> onRevokeSanction;

  const ModerationSanctionsTab({
    super.key,
    required this.controller,
    required this.onFilterChanged,
    required this.onIssueSanction,
    required this.onRevokeSanction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sanctions = controller.sanctions;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<SanctionStatus?>(
                  initialValue: controller.sanctionStatusFilter,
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
                        child: Text(sanctionStatusLabel(l10n, s)),
                      ),
                    ),
                  ],
                  onChanged: onFilterChanged,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: onIssueSanction,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.staffIssueSanctionAction),
              ),
            ],
          ),
        ),
        Expanded(
          child: controller.loadingSanctions
              ? const Center(child: CircularProgressIndicator())
              : controller.sanctionsError != null
              ? Center(child: Text(controller.sanctionsError!))
              : sanctions.isEmpty
              ? Center(child: Text(l10n.staffNoSanctionsMessage))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sanctions.length,
                  itemBuilder: (context, idx) {
                    final s = sanctions[idx];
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
                                    '${s.targetNickname} • ${sanctionTypeLabel(l10n, s.type)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    sanctionStatusLabel(l10n, s.status),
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
                                  onPressed: () => onRevokeSanction(s),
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
}
