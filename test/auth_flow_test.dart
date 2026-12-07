import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/models/server_status.dart';
import 'package:herrcht_client/screens/auth_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const sampleServer = ServerEntry(
    id: 'srv-test',
    baseUrl: 'http://localhost:8080',
    cachedName: 'Test Realm',
  );

  testWidgets('Hides registration option when registrationEnabled is false',
      (tester) async {
    final closedStatus = ServerStatus(
      serverName: 'Closed Realm',
      online: true,
      registrationEnabled: false,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          server: sampleServer,
          status: closedStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );

    expect(find.text('Cadastrar'), findsNothing);
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('Shows registration option when registrationEnabled is true',
      (tester) async {
    final openStatus = ServerStatus(
      serverName: 'Open Realm',
      online: true,
      registrationEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          server: sampleServer,
          status: openStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );

    expect(find.text('Cadastrar'), findsOneWidget);
    expect(find.text('Entrar'), findsNWidgets(2));
  });

  test('HerrchtApiClient executes login, fetchMe with X-Auth-Token and logout',
      () async {
    String? receivedAuthHeader;

    Map<String, dynamic>? capturedLoginBody;

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/v1/auth/login') {
        capturedLoginBody = jsonDecode(request.body) as Map<String, dynamic>;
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
      if (request.url.path == '/api/v1/auth/me') {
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
      if (request.url.path == '/api/v1/auth/logout') {
        return http.Response('', 204);
      }
      return http.Response('Not Found', 404);
    });

    final api = HerrchtApiClient(mockHttp);
    final token = await api.login(
      baseUrl: 'http://localhost:8080',
      email: 'imp@herrcht.io',
      password: 'password123',
    );
    expect(capturedLoginBody, {
      'email': 'imp@herrcht.io',
      'password': 'password123',
    });
    expect(token, 'tok-abc-999');
    final profile = await api.fetchMe(
      baseUrl: 'http://localhost:8080',
      authToken: token,
    );
    expect(receivedAuthHeader, 'tok-abc-999');
    expect(profile.nickname, 'Imperador');
    expect(profile.email, 'imp@herrcht.io');

    await api.logout(baseUrl: 'http://localhost:8080', authToken: token);
  });

  testWidgets('Prefills lastLoginEmail on login and global defaults on register',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'herrcht.identity.last_nickname.v1': 'GlobalNick',
      'herrcht.identity.last_email.v1': 'global@herrcht.io',
    });

    const serverWithLastEmail = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Realm One',
      lastLoginEmail: 'realm1@herrcht.io',
    );

    final openStatus = ServerStatus(
      serverName: 'Realm One',
      online: true,
      registrationEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          server: serverWithLastEmail,
          status: openStatus,
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Na aba Entrar: deve preencher com o último e-mail logado nesse servidor
    expect(find.text('realm1@herrcht.io'), findsOneWidget);

    // Alterna para Cadastrar: deve preencher nickname e e-mail globais (sem senha)
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('GlobalNick'), findsOneWidget);
    expect(find.text('global@herrcht.io'), findsOneWidget);
  });
}