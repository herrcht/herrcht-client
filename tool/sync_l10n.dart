import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final checkOnly = args.contains('--check');
  final pruneUnused = args.contains('--prune-unused');

  final l10nDir = Directory('lib/l10n');
  final templateFile = File('lib/l10n/app_en.arb');

  if (!templateFile.existsSync()) {
    stderr.writeln('Erro: lib/l10n/app_en.arb não encontrado.');
    exit(1);
  }

  final allArbFiles = l10nDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  // 1. Verificar chaves duplicadas no JSON bruto de TODOS os arquivos .arb
  bool hasDuplicateErrors = false;
  for (final file in allArbFiles) {
    final duplicates = _findTopLevelDuplicateJsonKeys(file.readAsStringSync());
    if (duplicates.isNotEmpty) {
      hasDuplicateErrors = true;
      final filename = file.uri.pathSegments.last;
      stderr.writeln('❌ Chaves duplicadas detectadas em $filename:');
      for (final dup in duplicates) {
        stderr.writeln(
          '   • "${dup.key}" (linhas ${dup.firstLine} e ${dup.duplicateLine})',
        );
      }
    }
  }

  if (hasDuplicateErrors) {
    stderr.writeln(
      '\nCorrija as chaves duplicadas acima antes de continuar (jsonDecode sobrescreve duplicatas).',
    );
    exit(1);
  }
  stdout.writeln('✅ Nenhuma chave duplicada encontrada nos arquivos .arb.');

  // 2. Carregar template mestre (app_en.arb)
  final templateRaw = templateFile.readAsStringSync().trim();
  final Map<String, dynamic> template =
      templateRaw.isEmpty ? {} : jsonDecode(templateRaw) as Map<String, dynamic>;

  final templateMessageKeys = template.keys
      .where((k) => k != '@@locale' && !k.startsWith('@'))
      .toList();

  // 3. Auditar uso das chaves em lib/ (excluindo arquivos gerados em lib/l10n/)
  final unusedKeys = _findUnusedKeys(
    libDir: Directory('lib'),
    l10nDirPath: l10nDir.path,
    definedKeys: templateMessageKeys,
  );

  if (unusedKeys.isEmpty) {
    stdout.writeln(
      '✅ Todas as ${templateMessageKeys.length} chaves de app_en.arb estão em uso no código.',
    );
  } else {
    stdout.writeln(
      '\n⚠️  ${unusedKeys.length} chave(s) definida(s) em app_en.arb sem uso detectado em lib/:',
    );
    for (final key in unusedKeys) {
      stdout.writeln('   • $key');
    }

    if (pruneUnused && !checkOnly) {
      final prunedTemplate = <String, dynamic>{};
      for (final entry in template.entries) {
        final k = entry.key;
        final baseKey =
            k.startsWith('@') && !k.startsWith('@@') && !k.startsWith('@_')
                ? k.substring(1)
                : k;
        if (unusedKeys.contains(baseKey)) continue;
        prunedTemplate[k] = entry.value;
      }
      const encoder = JsonEncoder.withIndent('  ');
      templateFile.writeAsStringSync('${encoder.convert(prunedTemplate)}\n');
      template
        ..clear()
        ..addAll(prunedTemplate);
      stdout.writeln(
        '🧹 Removida(s) ${unusedKeys.length} chave(s) não utilizada(s) de app_en.arb.',
      );
    }
  }

  // 4. Sincronizar demais arquivos .arb com o template limpo
  const encoder = JsonEncoder.withIndent('  ');
  final targetArbFiles = allArbFiles
      .where((f) => !f.path.endsWith('app_en.arb'))
      .toList();

  bool hasSyncDrift = false;

  for (final file in targetArbFiles) {
    final filename = file.uri.pathSegments.last;
    final localeMatch =
        RegExp(r'^app_([a-zA-Z0-9_]+)\.arb$').firstMatch(filename);
    final inferredLocale = localeMatch?.group(1) ?? 'en';

    final raw = file.readAsStringSync().trim();
    final Map<String, dynamic> current =
        raw.isEmpty ? {} : jsonDecode(raw) as Map<String, dynamic>;

    final Map<String, dynamic> synced = {};
    synced['@@locale'] = current['@@locale'] ?? inferredLocale;

    int addedCount = 0;

    final currentMessageKeys = current.keys
        .where((k) => k != '@@locale' && !k.startsWith('@'))
        .toSet();
    final templateValidSet = template.keys
        .where((k) => k != '@@locale' && !k.startsWith('@'))
        .toSet();

    final removedCount = currentMessageKeys.difference(templateValidSet).length;

    for (final entry in template.entries) {
      final key = entry.key;
      if (key == '@@locale') continue;

      // Copia marcadores de seção (@_SECTION_...) diretamente do template
      if (key.startsWith('@_')) {
        synced[key] = entry.value;
        continue;
      }

      if (key.startsWith('@')) continue;

      if (current.containsKey(key) &&
          current[key] != null &&
          current[key].toString().trim().isNotEmpty) {
        synced[key] = current[key];
        if (current.containsKey('@$key')) {
          synced['@$key'] = current['@$key'];
        }
      } else {
        synced[key] = entry.value;
        synced['@$key'] = {
          'x-needs-translation': true,
        };
        addedCount++;
      }
    }

    final formatted = '${encoder.convert(synced)}\n';
    final originalNormalized = raw.isEmpty ? '' : '$raw\n';

    if (formatted != originalNormalized) {
      hasSyncDrift = true;
      if (!checkOnly) {
        file.writeAsStringSync(formatted);
      }
    }

    stdout.writeln(
      '${checkOnly ? "Verificado" : "Sincronizado"} $filename '
      '(+$addedCount adicionada(s), -$removedCount removida(s)).',
    );
  }

  if (checkOnly && (hasSyncDrift || unusedKeys.isNotEmpty)) {
    stderr.writeln(
      '\n❌ Falha na verificação de l10n (--check): existem chaves não utilizadas ou arquivos dessincronizados.',
    );
    exit(1);
  }
}

class _DuplicateKeyReport {
  final String key;
  final int firstLine;
  final int duplicateLine;

  const _DuplicateKeyReport({
    required this.key,
    required this.firstLine,
    required this.duplicateLine,
  });
}

List<_DuplicateKeyReport> _findTopLevelDuplicateJsonKeys(String source) {
  final duplicates = <_DuplicateKeyReport>[];
  final seenAtLine = <String, int>{};

  int braceDepth = 0;
  int bracketDepth = 0;
  bool inString = false;
  bool escaping = false;
  int line = 1;

  final stringBuffer = StringBuffer();
  int stringStartLine = 1;

  for (int i = 0; i < source.length; i++) {
    final ch = source[i];
    if (ch == '\n') {
      line++;
    }

    if (inString) {
      if (escaping) {
        escaping = false;
        stringBuffer.write(ch);
      } else if (ch == r'\') {
        escaping = true;
        stringBuffer.write(ch);
      } else if (ch == '"') {
        inString = false;
        final token = stringBuffer.toString();
        stringBuffer.clear();

        if (braceDepth == 1 && bracketDepth == 0) {
          int lookahead = i + 1;
          while (lookahead < source.length &&
              (source[lookahead] == ' ' ||
                  source[lookahead] == '\t' ||
                  source[lookahead] == '\r' ||
                  source[lookahead] == '\n')) {
            lookahead++;
          }
          if (lookahead < source.length && source[lookahead] == ':') {
            if (seenAtLine.containsKey(token)) {
              duplicates.add(
                _DuplicateKeyReport(
                  key: token,
                  firstLine: seenAtLine[token]!,
                  duplicateLine: stringStartLine,
                ),
              );
            } else {
              seenAtLine[token] = stringStartLine;
            }
          }
        }
      } else {
        stringBuffer.write(ch);
      }
      continue;
    }

    if (ch == '"') {
      inString = true;
      stringStartLine = line;
      stringBuffer.clear();
    } else if (ch == '{') {
      braceDepth++;
    } else if (ch == '}') {
      braceDepth--;
    } else if (ch == '[') {
      bracketDepth++;
    } else if (ch == ']') {
      bracketDepth--;
    }
  }

  return duplicates;
}

List<String> _findUnusedKeys({
  required Directory libDir,
  required String l10nDirPath,
  required List<String> definedKeys,
}) {
  const alwaysKeep = {'languageNativeName'};

  if (!libDir.existsSync()) return const [];

  final normalizedL10nPrefix =
      l10nDirPath.endsWith('/') ? l10nDirPath : '$l10nDirPath/';

  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.startsWith(normalizedL10nPrefix))
      .toList();

  final accessedIdentifiers = <String>{};
  final memberAccessPattern = RegExp(r'\.\s*([a-zA-Z_][a-zA-Z0-9_]*)');

  for (final file in dartFiles) {
    final content = file.readAsStringSync();
    for (final match in memberAccessPattern.allMatches(content)) {
      final id = match.group(1);
      if (id != null) {
        accessedIdentifiers.add(id);
      }
    }
  }

  return definedKeys
      .where(
        (key) => !alwaysKeep.contains(key) && !accessedIdentifiers.contains(key),
      )
      .toList();
}