import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> confirmAndLaunchExternalUrl(
  BuildContext context, {
  required String label,
  required String rawUrl,
}) async {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link externo inválido ou inseguro.')),
      );
    }
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      icon: const Icon(Icons.open_in_new, color: Colors.amber),
      title: const Text('Redirecionamento Externo'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Você está prestes a sair do cliente Herrcht e abrir "$label" no navegador externo.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Este endereço é fornecido e mantido sob responsabilidade exclusiva da administração do servidor de terceiro:',
              style: TextStyle(fontSize: 12, color: Colors.amber),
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
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(dialogCtx, true),
          icon: const Icon(Icons.open_in_browser),
          label: const Text('Confirmar e Abrir'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível abrir o navegador para: $uri'),
        ),
      );
    }
  }
}