import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/screens/my_sessions_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('renders localized session details and sends the auth token', (
    tester,
  ) async {
    var fetchedSessions = false;
    final api = HerrchtApiClient(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/auth/sessions');
        expect(request.headers['X-Auth-Token'], 'test-token');
        fetchedSessions = true;
        return http.Response(
          jsonEncode([
            {
              'sessionId': 'session-current',
              'creationTime': '2026-12-12T09:00:00Z',
              'lastAccessedTime': '2026-12-12T10:00:00Z',
              'maxInactiveIntervalSeconds': 3600,
              'current': true,
            },
          ]),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MySessionsScreen(
          apiClient: api,
          baseUrl: 'https://example.test',
          authToken: 'test-token',
          onCurrentSessionRevoked: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fetchedSessions, isTrue);
    expect(find.text('Sessões Ativas'), findsOneWidget);
    expect(find.text('Atual'), findsOneWidget);
    expect(find.textContaining('Criada em:'), findsOneWidget);
    expect(find.textContaining('Último acesso:'), findsOneWidget);
    expect(find.textContaining('Expira em:'), findsOneWidget);
  });
}
