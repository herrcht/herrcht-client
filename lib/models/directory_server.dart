enum ServerSortOption {
  ping,
  alphabetical,
  // reputation, // Reservado para implementação futura no metaserver
}

class DirectoryServerEntry {
  final String id;
  final String name;
  final String baseUrl;
  final String region;
  final List<String> languages;
  final bool official;
  final String? description;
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
    this.tags = const [],
    this.reputation,
  });

  factory DirectoryServerEntry.fromJson(Map<String, dynamic> json) {
    final rawUrl = (json['baseUrl'] as String? ?? '').trim();
    final cleanUrl = rawUrl.endsWith('/') ? rawUrl.substring(0, rawUrl.length - 1) : rawUrl;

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
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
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