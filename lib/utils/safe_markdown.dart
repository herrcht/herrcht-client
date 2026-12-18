class SafeMarkdown {
  static final RegExp _leadingBlockquoteEntity =
      RegExp(r'^(\s*)&gt;', multiLine: true);

  // Blocos fechados de alto risco (remove conteúdo + tag)
  static final RegExp _dangerousBlockTags = RegExp(
    r'<\s*/?\s*(script|style|iframe|object|embed|svg|math|template|noscript|xmp|plaintext|base|meta|link|form|input|button|textarea|select)\b[^>]*>([\s\S]*?<\s*/\s*\1\s*>)?',
    caseSensitive: false,
  );

  // Comentários HTML e diretivas
  static final RegExp _htmlCommentsAndDirectives = RegExp(
    r'<!--[\s\S]*?-->|<!\[CDATA\[[\s\S]*?\]\]>|<!DOCTYPE[^>]*>',
    caseSensitive: false,
  );

  // Qualquer tag HTML restante (abertura, fechamento ou auto-contida)
  static final RegExp _anyHtmlTag = RegExp(
    r'</?[a-zA-Z][^>]*>',
  );

  // Atributos perigosos caso algum texto pareça HTML solto
  static final RegExp _eventHandlerAttr = RegExp(
    r'\bon[a-zA-Z]+\s*=',
    caseSensitive: false,
  );

  // Links/imagens Markdown: [label](url) ou ![alt](url)
  static final RegExp _markdownLinkOrImage = RegExp(
    r'(!?\[[^\]]*\])\(([^)]+)\)',
  );

  // Caracteres de controle / whitespace usados para burlar esquemas (ex: java\nscript:)
  static final RegExp _controlAndSpaceChars = RegExp(r'[\x00-\x20\x7F]+');

  static final RegExp _namedEntity = RegExp(r'&([a-zA-Z]+);');
  static final RegExp _numericEntity = RegExp(r'&#(x?[0-9a-fA-F]+);');

  static const Map<String, String> _basicEntities = {
    'lt': '<',
    'gt': '>',
    'amp': '&',
    'quot': '"',
    'apos': "'",
    '#39': "'",
  };

  /// Prepara o Markdown vindo do servidor para renderização segura:
  /// - Remove blocos/tags HTML perigosas (scripts, iframes, SVGs, event handlers).
  /// - Neutraliza URIs perigosas em links/imagens Markdown (`javascript:`, `data:`, `vbscript:`).
  /// - Restaura `&gt;` apenas no início de linha para habilitar blockquotes (`>`).
  static String prepareForRendering(String rawServerMarkdown) {
    if (rawServerMarkdown.isEmpty) return '';

    var text = rawServerMarkdown;

    // 1. Neutraliza tentativas óbvias de ofuscação via entidades antes da varredura
    text = _decodeEntitiesForInspection(text);

    // 2. Remove comentários HTML, CDATA e blocos de tags perigosas
    text = text.replaceAll(_htmlCommentsAndDirectives, '');
    text = text.replaceAll(_dangerousBlockTags, '');

    // 3. Escapa qualquer outra tag HTML para não virar markup ativo
    text = text.replaceAllMapped(_anyHtmlTag, (match) {
      final tag = match.group(0) ?? '';
      return _escapeAngleBrackets(tag);
    });

    // 4. Neutraliza event handlers residuais se houver texto malformado
    text = text.replaceAllMapped(_eventHandlerAttr, (match) {
      return 'blocked_${match.group(0)}';
    });

    // 5. Sanitiza URLs em links e imagens Markdown
    text = text.replaceAllMapped(_markdownLinkOrImage, (match) {
      final prefix = match.group(1)!; // ex: [texto] ou ![alt]
      final rawTarget = match.group(2)!.trim();
      final safeTarget = _sanitizeMarkdownTarget(rawTarget);
      if (safeTarget == null) {
        // Mantém o texto visível, mas remove o link/URI executável
        return prefix.startsWith('!') ? prefix.substring(1) : prefix;
      }
      return '$prefix($safeTarget)';
    });

    // 6. Restaura `&gt;` apenas no início de linha para blockquotes (`>`)
    text = text.replaceAllMapped(
      _leadingBlockquoteEntity,
      (match) => '${match.group(1)}>',
    );

    return text;
  }

  static String _decodeEntitiesForInspection(String input) {
    var out = input.replaceAllMapped(_numericEntity, (match) {
      final raw = match.group(1)!;
      final isHex = raw.toLowerCase().startsWith('x');
      final code = int.tryParse(isHex ? raw.substring(1) : raw, radix: isHex ? 16 : 10);
      if (code == null || code < 0 || code > 0x10FFFF) return match.group(0)!;
      final ch = String.fromCharCode(code);
      // Só decodifica caracteres estruturais/perigosos para inspeção; mantém entidades seguras
      if (ch == '<' || ch == '>' || ch == '&' || ch == '"' || ch == "'") {
        return ch;
      }
      return match.group(0)!;
    });

    out = out.replaceAllMapped(_namedEntity, (match) {
      final name = match.group(1)!.toLowerCase();
      final mapped = _basicEntities[name];
      return mapped ?? match.group(0)!;
    });

    return out;
  }

  static String _escapeAngleBrackets(String input) {
    return input.replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  }

  static String? _sanitizeMarkdownTarget(String rawTarget) {
    // Suporta formato opcional: url "título"
    String urlPart = rawTarget;
    String titlePart = '';

    final titleMatch = RegExp(r'^(\S+)\s+((?:"[^"]*"|\x27[^\x27]*\x27))$').firstMatch(rawTarget);
    if (titleMatch != null) {
      urlPart = titleMatch.group(1)!;
      titlePart = ' ${titleMatch.group(2)!}';
    }

    // Remove <...> ao redor da URL se existir
    if (urlPart.startsWith('<') && urlPart.endsWith('>') && urlPart.length > 2) {
      urlPart = urlPart.substring(1, urlPart.length - 1).trim();
    }

    final compact = urlPart.replaceAll(_controlAndSpaceChars, '').toLowerCase();

    if (compact.startsWith('javascript:') ||
        compact.startsWith('data:') ||
        compact.startsWith('vbscript:') ||
        compact.startsWith('file:')) {
      return null;
    }

    final uri = Uri.tryParse(urlPart);
    if (uri == null) return null;

    if (!uri.hasScheme) {
      // Caminho relativo seguro (evita //host malicioso se quiser restringir)
      if (urlPart.startsWith('//')) return null;
      return '$urlPart$titlePart';
    }

    const allowedSchemes = {'http', 'https', 'mailto'};
    if (!allowedSchemes.contains(uri.scheme.toLowerCase())) {
      return null;
    }

    return '$urlPart$titlePart';
  }
}