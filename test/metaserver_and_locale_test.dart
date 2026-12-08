import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/controllers/locale_controller.dart';
import 'package:herrcht_client/models/directory_server.dart';
import 'package:herrcht_client/services/metaserver_service.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MetaserverService & Directory filtering', () {
    test('fetches servers.json and measures ping latency', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.toString() ==
            'https://herrcht.github.io/herrcht-metaserver/servers.json') {
          return http.Response(
            jsonEncode({
              'schemaVersion': 1,
              'count': 1,
              'servers': [
                {
                  'id': 'primus',
                  'name': 'Primus',
                  'baseUrl': 'https://primus-herrcht.fgd-sys.site/',
                  'region': 'SA',
                  'languages': ['en-US', 'pt-BR'],
                  'official': true,
                  'description': 'Servidor oficial.',
                  'tags': ['official'],
                },
              ],
            }),
            200,
          );
        }
        if (request.url.toString() ==
            'https://primus-herrcht.fgd-sys.site/api/v1/ping') {
          return http.Response(
            jsonEncode({'clientTimestamp': 123}),
            200,
          );
        }
        return http.Response('Not Found', 404);
      });

      final service = MetaserverService(client: mockHttp);
      final entries = await service.fetchPublicDirectory();

      expect(entries, hasLength(1));
      expect(entries.first.id, 'primus');
      expect(entries.first.baseUrl, 'https://primus-herrcht.fgd-sys.site');
      expect(entries.first.official, isTrue);
      expect(entries.first.languages, ['en-US', 'pt-BR']);

      final ping = await service.measurePingMs(entries.first.baseUrl);
      expect(ping, isNotNull);
    });

    test('filters by region and language and sorts by ping or alphabetically',
        () {
      const items = [
        DiscoveredServerItem(
          entry: DirectoryServerEntry(
            id: 'zeta',
            name: 'Zeta EU',
            baseUrl: 'https://zeta.example.com',
            region: 'EU',
            languages: ['en-US', 'de-DE'],
            official: false,
          ),
          isChecking: false,
          isOnline: true,
          latencyMs: 140,
        ),
        DiscoveredServerItem(
          entry: DirectoryServerEntry(
            id: 'primus',
            name: 'Primus',
            baseUrl: 'https://primus.example.com',
            region: 'SA',
            languages: ['en-US', 'pt-BR'],
            official: true,
          ),
          isChecking: false,
          isOnline: true,
          latencyMs: 35,
        ),
      ];

      final filteredPt = ServerDirectoryFilterHelper.apply(
        items: items,
        selectedLanguage: 'pt-BR',
      );
      expect(filteredPt.map((e) => e.entry.id), ['primus']);

      final sortedAlpha = ServerDirectoryFilterHelper.apply(
        items: items,
        sortBy: ServerSortOption.alphabetical,
      );
      expect(sortedAlpha.map((e) => e.entry.id), ['primus', 'zeta']);

      final sortedPing = ServerDirectoryFilterHelper.apply(
        items: items,
        sortBy: ServerSortOption.ping,
      );
      expect(sortedPing.map((e) => e.entry.id), ['primus', 'zeta']);
    });
  });

  group('LocaleController', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('falls back to English when system locale is unsupported', () {
      final resolved = LocaleController.resolveLocale(
        const Locale('ja', 'JP'),
        AppLocalizations.supportedLocales,
      );
      expect(resolved.languageCode, 'en');
    });

    test('resolves supported language and persists user choice', () async {
      final controller = LocaleController();
      await controller.load();
      expect(controller.selectedLocale, isNull);

      await controller.setLocaleCode('pt');
      expect(controller.selectedLocale?.languageCode, 'pt');

      final reloaded = LocaleController();
      await reloaded.load();
      expect(reloaded.selectedLocale?.languageCode, 'pt');

      await reloaded.setLocaleCode('system');
      expect(reloaded.selectedLocale, isNull);
    });
  });
}