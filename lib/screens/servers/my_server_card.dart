import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/server_entry.dart';
import '../../models/server_status.dart';
import '../../utils/server_compatibility.dart';
import 'server_version_chip.dart';

class MyServerCard extends StatelessWidget {
  final ServerEntry server;
  final ServerStatus? status;
  final ServerCompatibilityResult? compatibility;
  final bool isChecking;
  final VoidCallback onEnter;
  final VoidCallback onCheck;
  final VoidCallback onShowDetails;
  final VoidCallback onRemove;

  const MyServerCard({
    super.key,
    required this.server,
    required this.status,
    required this.compatibility,
    required this.isChecking,
    required this.onEnter,
    required this.onCheck,
    required this.onShowDetails,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myCompat = compatibility;
    final isOnline = status?.online ?? false;
    final isStarting = status != null && !status!.online;

    final statusLabel = isOnline
        ? (status?.pingMs != null
            ? l10n.onlineWithPing(status!.pingMs!)
            : l10n.onlineStatus)
        : isStarting
            ? l10n.serverStartingStatus
            : l10n.offlineStatus;

    final Color statusColor = isOnline
        ? Colors.greenAccent
        : (isStarting ? Colors.amber : Colors.redAccent);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: isChecking
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Icon(
                isOnline ? Icons.dns : Icons.dns_outlined,
                color: statusColor,
              ),
        title: Text(
          status?.serverName ?? server.cachedName ?? server.baseUrl,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(server.baseUrl),
            const SizedBox(height: 2),
            Text(
              '$statusLabel${server.isAuthenticated ? l10n.activeSessionTag : ""}',
            ),
            if (isOnline && myCompat != null) ...[
              const SizedBox(height: 4),
              ServerVersionChip(l10n: l10n, compat: myCompat),
            ],
          ],
        ),
        isThreeLine: true,
        onTap: isOnline
            ? onEnter
            : isStarting
                ? onShowDetails
                : onCheck,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOnline || isStarting)
              IconButton(
                tooltip: l10n.serverInfoTooltip,
                icon: const Icon(Icons.info_outline),
                onPressed: onShowDetails,
              ),
            IconButton(
              tooltip: l10n.removeFromMyServersTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
