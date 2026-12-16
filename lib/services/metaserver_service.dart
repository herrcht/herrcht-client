import 'dart:convert';
import 'dart:ui';
import 'package:http/http.dart' as http;
import '../models/directory_server.dart';

class MetaserverService {
  static const String defaultDirectoryUrl = String.fromEnvironment(
    'METASERVER_URL',
    defaultValue: 'https://meta.fgd-sys.site/servers.json',
  );

  final http.Client _client;
  final String directoryUrl;

  MetaserverService({
    http.Client? client,
    this.directoryUrl = defaultDirectoryUrl,
  }) : _client = client ?? http.Client();

  Future<List<DirectoryServerEntry>> fetchPublicDirectory({
    Locale? locale,
  }) async {
    final uri = Uri.parse(directoryUrl);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (locale != null)
        'Accept-Language':
            (locale.countryCode != null && locale.countryCode!.isNotEmpty)
                ? '${locale.languageCode}-${locale.countryCode}, ${locale.languageCode};q=0.9, en;q=0.8'
                : '${locale.languageCode}, en;q=0.8',
    };

    final response = await _client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load metaserver directory (HTTP ${response.statusCode})',
      );
    }

    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final serversJson = decoded['servers'] as List<dynamic>? ?? const [];

   return serversJson
    .whereType<Map<String, dynamic>>()
    .map(DirectoryServerEntry.fromJson)
    .toList();
        
  }

  /// Mede a latência real chamando GET {baseUrl}/api/v1/ping
  Future<int?> measurePingMs(String baseUrl) async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/api/v1/ping'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));
      stopwatch.stop();
      if (response.statusCode == 200) {
        return stopwatch.elapsedMilliseconds;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

class ServerDirectoryFilterHelper {
  static List<DiscoveredServerItem> apply({
    required List<DiscoveredServerItem> items,
    String? selectedRegion,
    String? selectedLanguage,
    String searchQuery = '',
    ServerSortOption sortBy = ServerSortOption.ping,
    Locale? locale,
  }) {
    final query = searchQuery.trim().toLowerCase();

    final filtered = items.where((item) {
      final entry = item.entry;

      if (selectedRegion != null &&
          selectedRegion.isNotEmpty &&
          entry.region != selectedRegion.toUpperCase()) {
        return false;
      }

      if (selectedLanguage != null &&
          selectedLanguage.isNotEmpty &&
          !entry.languages.any(
            (lang) => lang.toLowerCase() == selectedLanguage.toLowerCase(),
          )) {
        return false;
      }

      if (query.isNotEmpty) {
        final matchName = entry.name.toLowerCase().contains(query);
        final localizedDesc =
            (entry.localizedDescription(locale) ?? '').toLowerCase();
        final matchLocalizedDesc = localizedDesc.contains(query);
        final matchAnyDesc = entry.descriptions.values.any(
          (d) => d.toLowerCase().contains(query),
        );
        final matchTags = entry.tags.any((t) => t.toLowerCase().contains(query));
        if (!matchName && !matchLocalizedDesc && !matchAnyDesc && !matchTags) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      if (sortBy == ServerSortOption.alphabetical) {
        return a.entry.name.toLowerCase().compareTo(b.entry.name.toLowerCase());
      }

      final aPing = a.latencyMs;
      final bPing = b.latencyMs;
      if (aPing != null && bPing != null) {
        return aPing.compareTo(bPing);
      }
      if (aPing != null) return -1;
      if (bPing != null) return 1;
      if (a.isChecking != b.isChecking) {
        return a.isChecking ? -1 : 1;
      }
      return a.entry.name.toLowerCase().compareTo(b.entry.name.toLowerCase());
    });

    return filtered;
  }
}