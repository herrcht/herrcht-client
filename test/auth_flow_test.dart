import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/models/server_status.dart';
import 'package:herrcht_client/screens/auth_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithL10n(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  const sampleServer = ServerEntry(
    id: 'srv-test',
    baseUrl: 'http://localhost:8080',
    cachedName: 'Test Realm',
  );

  testWidgets('Hides registration option when registrationEnabled is false',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final closedStatus = ServerStatus(
      serverName: 'Closed Realm',
      online: true,
      registrationEnabled: false,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        AuthScreen(
          server: sampleServer,
          status: closedStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );

    expect(find.text('Register'), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Shows registration option when registrationEnabled is true',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final openStatus = ServerStatus(
      serverName: 'Open Realm',
      online: true,
      registrationEnabled: true,
      mailEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        AuthScreen(
          server: sampleServer,
          status: openStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );

    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
  });

  testWidgets(
      'Prefills lastLoginNickname on login and global defaults on register',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'herrcht.identity.last_nickname.v1': 'GlobalNick',
      'herrcht.identity.last_email.v1': 'global@herrcht.io',
    });

    const serverWithLastNickname = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Realm One',
      lastLoginNickname: 'RealmOneCommander',
    );

    final openStatus = ServerStatus(
      serverName: 'Realm One',
      online: true,
      registrationEnabled: true,
      mailEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        AuthScreen(
          server: serverWithLastNickname,
          status: openStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RealmOneCommander'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('GlobalNick'), findsOneWidget);
    expect(find.text('global@herrcht.io'), findsOneWidget);
  });

  testWidgets('Hides registration email field when mail delivery is disabled',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final status = ServerStatus(
      serverName: 'Realm without mail',
      online: true,
      registrationEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        AuthScreen(
          server: sampleServer,
          status: status,
          onServerUpdated: (_) async {},
        ),
      ),
    );
    expect(find.text('Forgot password?'), findsNothing);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Email (optional)'), findsNothing);
  });

  test('HerrchtApiClient executes login, fetchMe with X-Auth-Token and logout',
      () async {
    String? receivedAuthHeader;
    Map<String, dynamic>? receivedLoginBody;

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        receivedLoginBody =
            jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 'user-123',
            'nickname': 'Imperador',
            'email': 'imp@herrcht.io',
          }),
          200,
          headers: {
            'content-type': 'application/json',
            'x-auth-token': 'tok-abc-999',
          },
        );
      }
      if (request.url.path == '/api/auth/me') {
        receivedAuthHeader = request.headers['X-Auth-Token'];
        return http.Response(
          jsonEncode({
            'id': 'user-123',
            'nickname': 'Imperador',
            'email': 'imp@herrcht.io',
            'createdAt': '2026-12-06T22:00:00Z',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/auth/logout') {
        return http.Response('', 204);
      }
      return http.Response('Not Found', 404);
    });

    final api = HerrchtApiClient(mockHttp);
    final token = await api.login(
      baseUrl: 'http://localhost:8080',
      nickname: 'Imperador',
      password: 'password12345',
    );
    expect(token, 'tok-abc-999');
    expect(receivedLoginBody, {
      'nickname': 'Imperador',
      'password': 'password12345',
    });

    final profile = await api.fetchMe(
      baseUrl: 'http://localhost:8080',
      authToken: token,
    );
    expect(receivedAuthHeader, 'tok-abc-999');
    expect(profile.nickname, 'Imperador');
    expect(profile.email, 'imp@herrcht.io');

    await api.logout(baseUrl: 'http://localhost:8080', authToken: token);
  });
}
