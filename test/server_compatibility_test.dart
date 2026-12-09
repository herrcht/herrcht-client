import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/screens/servers_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/utils/server_compatibility.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ServerCompatibilityPolicy.evaluate', () {
    test('treats "dev" as experimental and allowed', () {
      final result = ServerCompatibilityPolicy.evaluate(
        'dev',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );

      expect(result.status, ServerCompatibilityStatus.experimental);
      expect(result.serverVersion, 'dev');
      expect(result.isExperimental, isTrue);
      expect(result.isAllowed, isTrue);
    });

    test('accepts versions within [minVersion, maxVersion]', () {
      final atMin = ServerCompatibilityPolicy.evaluate(
        '0.3.0',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );
      final inRange = ServerCompatibilityPolicy.evaluate(
        'v0.3.12',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );
      final atMax = ServerCompatibilityPolicy.evaluate(
        '0.3.99',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );

      expect(atMin.status, ServerCompatibilityStatus.compatible);
      expect(atMin.isAllowed, isTrue);
      expect(inRange.status, ServerCompatibilityStatus.compatible);
      expect(inRange.serverVersion, '0.3.12');
      expect(inRange.isAllowed, isTrue);
      expect(atMax.status, ServerCompatibilityStatus.compatible);
      expect(atMax.isAllowed, isTrue);
    });

    test('rejects versions below minVersion as outdatedServer', () {
      final result = ServerCompatibilityPolicy.evaluate(
        '0.2.5',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );

      expect(result.status, ServerCompatibilityStatus.outdatedServer);
      expect(result.serverVersion, '0.2.5');
      expect(result.isAllowed, isFalse);
    });

    test('rejects versions above maxVersion as outdatedClient', () {
      final result = ServerCompatibilityPolicy.evaluate(
        '0.4.0',
        minVersion: '0.3.0',
        maxVersion: '0.3.99',
      );

      expect(result.status, ServerCompatibilityStatus.outdatedClient);
      expect(result.serverVersion, '0.4.0');
      expect(result.isAllowed, isFalse);
    });

    test('rejects null, empty or malformed versions as unknown', () {
      expect(
        ServerCompatibilityPolicy.evaluate(null).status,
        ServerCompatibilityStatus.unknown,
      );
      expect(
        ServerCompatibilityPolicy.evaluate('   ').status,
        ServerCompatibilityStatus.unknown,
      );
      expect(
        ServerCompatibilityPolicy.evaluate('invalid-ver').isAllowed,
        isFalse,
      );
    });
  });

  group('HerrchtApiClient.fetchServerVersion', () {
    test('parses version from GET /api/version', () async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/version') {
          return http.Response(
            jsonEncode({'version': '0.3.0'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final api = HerrchtApiClient(mockHttp);
      final version = await api.fetchServerVersion('http://localhost:8080');

      expect(version, '0.3.0');
    });

    test('returns null when /api/version returns 404 or invalid payload',
        () async {
      final mockHttp = MockClient((_) async => http.Response('Not Found', 404));
      final api = HerrchtApiClient(mockHttp);

      final version = await api.fetchServerVersion('http://localhost:8080');
      expect(version, isNull);
    });
  });

  group('ServersScreen version compatibility enforcement', () {
    testWidgets('blocks entry and shows incompatible dialog for outdated server',
        (tester) async {
      const saved = ServerEntry(
        id: 'srv-old',
        baseUrl: 'http://localhost:8080',
        cachedName: 'Legacy Realm',
      );
      SharedPreferences.setMockInitialValues({
        'herrcht.servers.v1': jsonEncode([saved.toJson()]),
      });

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/status')) {
          return http.Response(
            jsonEncode({
              'serverName': 'Legacy Realm',
              'online': true,
              'registrationEnabled': true,
              'links': {},
              'docs': {'welcome': '', 'motd': '', 'rules': ''},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/ping')) {
          return http.Response(
            jsonEncode({'clientTimestamp': 12345}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/version')) {
          return http.Response(
            jsonEncode({'version': '0.2.0'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ServersScreen(
            apiClient: HerrchtApiClient(mockHttp),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Incompatible (v0.2.0)'), findsOneWidget);

      await tester.tap(find.text('Legacy Realm'));
      await tester.pumpAndSettle();

      expect(find.text('Incompatible Server Version'), findsOneWidget);
    });

    testWidgets('allows entry when server version is "dev" (Experimental)',
        (tester) async {
      const saved = ServerEntry(
        id: 'srv-dev',
        baseUrl: 'http://localhost:8080',
        cachedName: 'Dev Realm',
      );
      SharedPreferences.setMockInitialValues({
        'herrcht.servers.v1': jsonEncode([saved.toJson()]),
      });

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/status')) {
          return http.Response(
            jsonEncode({
              'serverName': 'Dev Realm',
              'online': true,
              'registrationEnabled': true,
              'links': {},
              'docs': {'welcome': '', 'motd': '', 'rules': ''},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/ping')) {
          return http.Response(
            jsonEncode({'clientTimestamp': 12345}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/version')) {
          return http.Response(
            jsonEncode({'version': 'dev'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ServersScreen(
            apiClient: HerrchtApiClient(mockHttp),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Experimental (dev)'), findsOneWidget);

      await tester.tap(find.text('Dev Realm'));
      await tester.pumpAndSettle();

      expect(find.text('Incompatible Server Version'), findsNothing);
    });
  });
  test('supports "*" wildcard in PATCH position (e.g., 0.3.*)', () {
      final patchZero = ServerCompatibilityPolicy.evaluate(
        '0.3.0',
        minVersion: '0.3.0',
        maxVersion: '0.3.*',
      );
      final patchHigh = ServerCompatibilityPolicy.evaluate(
        '0.3.250',
        minVersion: '0.3.0',
        maxVersion: '0.3.*',
      );
      final nextMinor = ServerCompatibilityPolicy.evaluate(
        '0.4.0',
        minVersion: '0.3.0',
        maxVersion: '0.3.*',
      );
      final prevMinor = ServerCompatibilityPolicy.evaluate(
        '0.2.99',
        minVersion: '0.3.0',
        maxVersion: '0.3.*',
      );

      expect(patchZero.status, ServerCompatibilityStatus.compatible);
      expect(patchZero.isAllowed, isTrue);

      expect(patchHigh.status, ServerCompatibilityStatus.compatible);
      expect(patchHigh.serverVersion, '0.3.250');
      expect(patchHigh.isAllowed, isTrue);

      expect(nextMinor.status, ServerCompatibilityStatus.outdatedClient);
      expect(nextMinor.isAllowed, isFalse);

      expect(prevMinor.status, ServerCompatibilityStatus.outdatedServer);
      expect(prevMinor.isAllowed, isFalse);
    });

    test('supports "*" wildcard in minVersion PATCH position as 0', () {
      final result = ServerCompatibilityPolicy.evaluate(
        '0.3.0',
        minVersion: '0.3.*',
        maxVersion: '0.3.*',
      );

      expect(result.status, ServerCompatibilityStatus.compatible);
      expect(result.isAllowed, isTrue);
    });

    test('rejects "*" in server reported version as unknown', () {
      final result = ServerCompatibilityPolicy.evaluate(
        '0.3.*',
        minVersion: '0.3.0',
        maxVersion: '0.3.*',
      );

      expect(result.status, ServerCompatibilityStatus.unknown);
      expect(result.isAllowed, isFalse);
    });
}