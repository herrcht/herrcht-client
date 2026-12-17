import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/models/api_problem.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/services/server_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('HerrchtApiClient.normalizeBaseUrl', () {
    test('adds http scheme and strips trailing slashes', () {
      expect(
        HerrchtApiClient.normalizeBaseUrl('  localhost:8080///  '),
        'http://localhost:8080',
      );
      expect(
        HerrchtApiClient.normalizeBaseUrl('https://s1.herrcht.io/'),
        'https://s1.herrcht.io',
      );
    });
  });

  group('HerrchtApiClient HTTP calls', () {
    test('fetchServerStatus parses status, links, docs and measures ping', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/status') {
          return http.Response(
            jsonEncode({
              'serverName': 'Alpha Realm',
              'online': true,
              'registrationEnabled': false,
              'mailEnabled': true,
              'links': {
                'homepageUrl': 'https://herrcht.org',
                'termsOfServiceUrl': null,
                'codeOfConductUrl': 'https://herrcht.org/coc',
              },
              'docs': {
                'welcome': '# Welcome',
                'motd': 'Maintenance tonight',
                'rules': '1. Fair play',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/ping') {
          return http.Response(
            jsonEncode({
              'clientTimestamp': 1733500000000,
              'serverReceivedAt': '2026-12-06T23:00:00Z',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final api = HerrchtApiClient(mockHttp);
      final status = await api.fetchServerStatus('http://localhost:8080');

      expect(status.serverName, 'Alpha Realm');
      expect(status.online, isTrue);
      expect(status.registrationEnabled, isFalse);
      expect(status.mailEnabled, isTrue);
      expect(status.links.homepageUrl, 'https://herrcht.org');
      expect(status.links.termsOfServiceUrl, isNull);
      expect(status.links.codeOfConductUrl, 'https://herrcht.org/coc');
      expect(status.docs.welcome, '# Welcome');
      expect(status.docs.motd, 'Maintenance tonight');
      expect(status.docs.rules, '1. Fair play');
      expect(status.pingMs, isNotNull);
    });

    test('fetchServerStatus throws ApiProblem on RFC 9457 error response', () async {
      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'type': '/errors/rate-limit-exceeded',
            'title': 'Too Many Requests',
            'status': 429,
            'detail': 'Too many requests. Please slow down and try again later.',
            'code': 'RATE_LIMIT_EXCEEDED',
          }),
          429,
          headers: {'content-type': 'application/problem+json'},
        );
      });

      final api = HerrchtApiClient(mockHttp);

      expect(
        () => api.fetchServerStatus('http://localhost:8080'),
        throwsA(
          isA<ApiProblem>()
              .having((e) => e.status, 'status', 429)
              .having((e) => e.code, 'code', 'RATE_LIMIT_EXCEEDED'),
        ),
      );
    });
  });

  group('ServerStorage', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('persists, updates and removes servers', () async {
      final storage = ServerStorage();
      const entry = ServerEntry(
        id: 'srv-1',
        baseUrl: 'http://localhost:8080',
        cachedName: 'Lab Server',
      );

      await storage.upsertServer(entry);
      var loaded = await storage.loadServers();
      expect(loaded, hasLength(1));
      expect(loaded.first.cachedName, 'Lab Server');

      await storage.upsertServer(entry.copyWith(cachedName: 'Lab Server v2'));
      loaded = await storage.loadServers();
      expect(loaded, hasLength(1));
      expect(loaded.first.cachedName, 'Lab Server v2');

      await storage.removeServer('srv-1');
      loaded = await storage.loadServers();
      expect(loaded, isEmpty);
    });
  });

  test('fetchServerStatus sends language query parameter when provided', () async {
    Uri? capturedUri;
    final mockHttp = MockClient((request) async {
      capturedUri = request.url;
      return http.Response(
        jsonEncode({
          'serverName': 'Primus',
          'online': true,
          'registrationEnabled': true,
          'links': {},
          'docs': {'welcome': '# Bem-vindo', 'motd': '', 'rules': ''},
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = HerrchtApiClient(mockHttp);
    final status = await api.fetchServerStatus(
      'http://localhost:8080',
      includePing: false,
      language: 'pt',
    );

    expect(capturedUri?.queryParameters['language'], 'pt');
    expect(status.docs.welcome, '# Bem-vindo');
  });
}
