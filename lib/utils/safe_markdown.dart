class SafeMarkdown {
  static final RegExp _leadingBlockquoteEntity =
      RegExp(r'^(\s*)&gt;', multiLine: true);

  /// Prepara o Markdown escapado pelo servidor para renderização nativa:
  /// - Restaura `&gt;` apenas no início de linha para habilitar blockquotes (`>`).
  /// - Mantém tags HTML escapadas (`&lt;script&gt;`) ou inertes.
  static String prepareForRendering(String rawServerMarkdown) {
    if (rawServerMarkdown.isEmpty) return '';
    return rawServerMarkdown.replaceAllMapped(
      _leadingBlockquoteEntity,
      (match) => '${match.group(1)}>',
    );
  }
}