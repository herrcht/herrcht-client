import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/server_compatibility.dart';

class ServerVersionChip extends StatelessWidget {
  final AppLocalizations l10n;
  final ServerCompatibilityResult compat;

  const ServerVersionChip({
    super.key,
    required this.l10n,
    required this.compat,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (compat.status) {
      ServerCompatibilityStatus.experimental => (
          l10n.serverVersionExperimentalBadge,
          Colors.amber,
        ),
      ServerCompatibilityStatus.compatible => (
          l10n.serverVersionBadge(compat.serverVersion!),
          Colors.blue,
        ),
      ServerCompatibilityStatus.outdatedServer ||
      ServerCompatibilityStatus.outdatedClient =>
        (
          '${l10n.serverIncompatibleBadge} (v${compat.serverVersion})',
          Colors.red,
        ),
      ServerCompatibilityStatus.unknown => (
          l10n.serverIncompatibleBadge,
          Colors.red,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
