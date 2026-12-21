import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

Future<bool> confirmAndLaunchExternalUrl(
  BuildContext context, {
  required String label,
  required String rawUrl,
}) async {
  final l10n = AppLocalizations.of(context);
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidExternalLinkError)),
      );
    }
    return false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogCtx) => AlertDialog(
      icon: const Icon(Icons.open_in_new, color: Colors.amber),
      title: Text(l10n.externalRedirectTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.externalRedirectBody(label)),
            const SizedBox(height: 12),
            Text(
              l10n.externalRedirectWarning,
              style: const TextStyle(fontSize: 12, color: Colors.amber),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(dialogCtx).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                uri.toString(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogCtx, true),
          icon: const Icon(Icons.open_in_browser),
          label: Text(l10n.confirmAndOpenButton),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;

  final launched = await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.openBrowserFailedError(uri.toString())),
      ),
    );
  }
  return launched;
}