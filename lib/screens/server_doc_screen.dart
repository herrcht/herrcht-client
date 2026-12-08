import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../l10n/app_localizations.dart';
import '../utils/safe_markdown.dart';
import '../widgets/external_link_dialog.dart';

class ServerDocScreen extends StatelessWidget {
  final String serverName;
  final String docTitle;
  final String rawMarkdown;

  const ServerDocScreen({
    super.key,
    required this.serverName,
    required this.docTitle,
    required this.rawMarkdown,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preparedMarkdown = SafeMarkdown.prepareForRendering(rawMarkdown);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(docTitle, style: const TextStyle(fontSize: 17)),
            Text(
              serverName,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: preparedMarkdown.trim().isEmpty
          ? Center(
              child: Text(l10n.emptyDocumentMessage),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: MarkdownBody(
                    data: preparedMarkdown,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                      p: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        height: 1.5,
                      ),
                      h1: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      h2: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      h3: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      listBullet: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                      blockquote: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                      blockquoteDecoration: BoxDecoration(
                        color: const Color(0xFF1F2430),
                        border: Border(
                          left: BorderSide(
                            color: theme.colorScheme.primary,
                            width: 4,
                          ),
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      blockquotePadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      code: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.amberAccent,
                        backgroundColor: const Color(0xFF1F2430),
                        fontFamily: 'monospace',
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: const Color(0xFF1F2430),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onTapLink: (text, href, title) {
                      if (href != null && href.isNotEmpty) {
                        confirmAndLaunchExternalUrl(
                          context,
                          label: text.isNotEmpty
                              ? text
                              : l10n.documentLinkFallbackLabel,
                          rawUrl: href,
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
    );
  }
}