import 'dart:ui';

enum ServerSortOption {
  ping,
  alphabetical,
  // reputation, // Reservado para implementação futura no metaserver
}

class DirectoryServerEntry {
  static const List<String> supportedRegions = [
    'NA',
    'SA',
    'EU',
    'AS',
    'OC',
    'AF',
    'ME',
    'GLOBAL',
  ];

  final String id;
  final String name;
  final String baseUrl;
  final String region;
  final List<String> languages;
  final bool official;
  final String? description;
  final Map<String, String> descriptions;
  final List<String> tags;
  final double? reputation; // Reservado (null/neutro por enquanto)

  const DirectoryServerEntry({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.region,
    required this.languages,
    required this.official,
    this.description,
    this.descriptions = const {},
    this.tags = const [],
    this.reputation,
  });

  /// Resolve a descrição no idioma ativo do cliente com fallback automático.
  String? localizedDescription([Locale? locale]) {
    if (descriptions.isEmpty) return description;

    final lowerMap = <String, String>{
      for (final e in descriptions.entries)
        if (e.value.trim().isNotEmpty) e.key.trim().toLowerCase(): e.value.trim(),
    };
    if (lowerMap.isEmpty) return description;

    if (locale != null) {
      final lang = locale.languageCode.trim().toLowerCase();
      final country = locale.countryCode?.trim().toLowerCase();
      final fullTag =
          (country != null && country.isNotEmpty) ? '$lang-$country' : lang;

      // 1. Correspondência exata (ex.: pt-br)
      if (lowerMap.containsKey(fullTag)) {
        return lowerMap[fullTag];
      }
      // 2. Idioma base (ex.: pt)
      if (lowerMap.containsKey(lang)) {
        return lowerMap[lang];
      }
      // 3. Qualquer variante do mesmo idioma base (ex.: pt -> pt-br)
      for (final entry in lowerMap.entries) {
        if (entry.key.split('-').first == lang) {
          return entry.value;
        }
      }
    }

    // 4. Fallback em inglês
    for (final enKey in const ['en-us', 'en', 'en-gb']) {
      if (lowerMap.containsKey(enKey)) {
        return lowerMap[enKey];
      }
    }

    // 5. Fallback padrão
    return description ?? lowerMap.values.first;
  }

  factory DirectoryServerEntry.fromJson(Map<String, dynamic> json) {
    final rawUrl = (json['baseUrl'] as String? ?? '').trim();
    final cleanUrl =
        rawUrl.endsWith('/') ? rawUrl.substring(0, rawUrl.length - 1) : rawUrl;

    final rawDescriptions = json['descriptions'];
    final parsedDescriptions = <String, String>{};
    if (rawDescriptions is Map) {
      for (final entry in rawDescriptions.entries) {
        final key = entry.key?.toString().trim() ?? '';
        final val = entry.value?.toString().trim() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          parsedDescriptions[key] = val;
        }
      }
    }

    return DirectoryServerEntry(
      id: json['id'] as String? ?? cleanUrl,
      name: json['name'] as String? ?? 'Unknown Server',
      baseUrl: cleanUrl,
      region: (json['region'] as String? ?? 'GLOBAL').toUpperCase(),
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['en-US'],
      official: json['official'] as bool? ?? false,
      description: json['description'] as String?,
      descriptions: Map.unmodifiable(parsedDescriptions),
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reputation: (json['reputation'] as num?)?.toDouble(),
    );
  }
}

class DiscoveredServerItem {
  final DirectoryServerEntry entry;
  final bool isChecking;
  final bool isOnline;
  final int? latencyMs;
  final String? serverVersion;
  final bool? registrationEnabled;
  final bool isSavedManually;

  const DiscoveredServerItem({
    required this.entry,
    this.isChecking = true,
    this.isOnline = false,
    this.latencyMs,
    this.serverVersion,
    this.registrationEnabled,
    this.isSavedManually = false,
  });

  DiscoveredServerItem copyWith({
    bool? isChecking,
    bool? isOnline,
    int? latencyMs,
    bool clearLatency = false,
    String? serverVersion,
    bool? registrationEnabled,
    bool? isSavedManually,
  }) {
    return DiscoveredServerItem(
      entry: entry,
      isChecking: isChecking ?? this.isChecking,
      isOnline: isOnline ?? this.isOnline,
      latencyMs: clearLatency ? null : (latencyMs ?? this.latencyMs),
      serverVersion: serverVersion ?? this.serverVersion,
      registrationEnabled: registrationEnabled ?? this.registrationEnabled,
      isSavedManually: isSavedManually ?? this.isSavedManually,
    );
  }
}