import 'dart:convert';
import 'dart:io';

void main() {
  final l10nDir = Directory('lib/l10n');
  final templateFile = File('lib/l10n/app_en.arb');

  if (!templateFile.existsSync()) {
    stderr.writeln('Erro: lib/l10n/app_en.arb não encontrado.');
    exit(1);
  }

  final templateRaw = templateFile.readAsStringSync().trim();
  final Map<String, dynamic> template =
      templateRaw.isEmpty ? {} : jsonDecode(templateRaw) as Map<String, dynamic>;

  final encoder = const JsonEncoder.withIndent('  ');

  final arbFiles = l10nDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb') && !f.path.endsWith('app_en.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in arbFiles) {
    final filename = file.uri.pathSegments.last;
    final localeMatch = RegExp(r'^app_([a-zA-Z0-9_]+)\.arb$').firstMatch(filename);
    final inferredLocale = localeMatch?.group(1) ?? 'en';

    final raw = file.readAsStringSync().trim();
    final Map<String, dynamic> current =
        raw.isEmpty ? {} : jsonDecode(raw) as Map<String, dynamic>;

    final Map<String, dynamic> synced = {};
    synced['@@locale'] = current['@@locale'] ?? inferredLocale;

    int addedCount = 0;

    for (final entry in template.entries) {
      final key = entry.key;
      if (key == '@@locale' || key.startsWith('@')) continue;

      if (current.containsKey(key) &&
          current[key] != null &&
          current[key].toString().trim().isNotEmpty) {
        synced[key] = current[key];
        // Preserva metadados existentes se não estiver marcado como pendente
        if (current.containsKey('@$key')) {
          synced['@$key'] = current['@$key'];
        }
      } else {
        // Chave ausente ou arquivo vazio -> preenche fallback do template e marca para tradução
        synced[key] = entry.value;
        synced['@$key'] = {
          'x-needs-translation': true,
        };
        addedCount++;
      }
    }

    file.writeAsStringSync('${encoder.convert(synced)}\n');
    stdout.writeln('Sincronizado $filename (+$addedCount chave(s) adicionada(s)).');
  }
}