import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/directory_server.dart';

class MetaserverService {
  static const String defaultDirectoryUrl = String.fromEnvironment(
    'METASERVER_URL',
    defaultValue: 'https://herrcht.github.io/herrcht-metaserver/servers.json',
  );

  final http.Client _client;
  final String directoryUrl;

  MetaserverService({
    http.Client? client,
    this.directoryUrl = defaultDirectoryUrl,
  }) : _client = client ?? http.Client();

  Future<List<DirectoryServerEntry>> fetchPublicDirectory() async {
    final uri = Uri.parse(directoryUrl);
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to load metaserver directory (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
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
          .get(Uri.parse('$baseUrl/api/v1/ping'), headers: {'Accept': 'application/json'})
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
          !entry.languages.any((lang) => lang.toLowerCase() == selectedLanguage.toLowerCase())) {
        return false;
      }

      if (query.isNotEmpty) {
        final matchName = entry.name.toLowerCase().contains(query);
        final matchDesc = (entry.description ?? '').toLowerCase().contains(query);
        final matchTags = entry.tags.any((t) => t.toLowerCase().contains(query));
        if (!matchName && !matchDesc && !matchTags) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      // Oficiais sempre no topo quando os demais critérios empatam
      if (sortBy == ServerSortOption.alphabetical) {
        return a.entry.name.toLowerCase().compareTo(b.entry.name.toLowerCase());
      }

      // Ordenação por Ping: online primeiro (menor ms), depois verificando, depois offline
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