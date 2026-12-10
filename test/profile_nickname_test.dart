import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/screens/profile_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _sampleProfilePayload({
  String nickname = 'Commander_One',
  String email = 'commander@herrcht.io',
}) {
  return {
    'id': 'user-uuid-1',
    'nickname': nickname,
    'email': email,
    'createdAt': '2026-12-08T12:00:00Z',
  };
}

Widget _wrapWithL10n(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  const server = ServerEntry(
    id: 'srv-1',
    baseUrl: 'http://localhost:8080',
    cachedName: 'Primus Realm',
    authToken: 'tok-valid',
    lastLoginEmail: 'commander@herrcht.io',
  );

  testWidgets('ProfileScreen edit nickname dialog closes without API call when unchanged',
      (tester) async {
    bool patchCalled = false;

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/auth/me') {
        return http.Response(
          jsonEncode(_sampleProfilePayload()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path == '/api/auth/me/nickname') {
        patchCalled = true;
        return http.Response('{}', 200);
      }
      return http.Response('Not found', 404);
    });

    await tester.pumpWidget(
      _wrapWithL10n(
        ProfileScreen(
          server: server,
          apiClient: HerrchtApiClient(mockHttp),
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Commander_One'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Change Nickname'), findsOneWidget);

    final saveButton = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Change Nickname'), findsNothing);
    expect(patchCalled, isFalse);
  });

  testWidgets(
      'ProfileScreen edit nickname validates format, handles 409 conflict, and saves valid nickname',
      (tester) async {
    String? sentNickname;
    bool returnConflictOnFirstSave = true;

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/auth/me') {
        return http.Response(
          jsonEncode(_sampleProfilePayload()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path == '/api/auth/me/nickname') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        sentNickname = body['nickname'] as String?;

        if (returnConflictOnFirstSave) {
          returnConflictOnFirstSave = false;
          return http.Response(
            jsonEncode({
              'status': 409,
              'title': 'Conflict',
              'code': 'NICKNAME_ALREADY_IN_USE',
              'detail': 'The provided nickname is already in use.',
            }),
            409,
            headers: {'content-type': 'application/problem+json'},
          );
        }

        return http.Response(
          jsonEncode(_sampleProfilePayload(nickname: sentNickname!)),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });

    await tester.pumpWidget(
      _wrapWithL10n(
        ProfileScreen(
          server: server,
          apiClient: HerrchtApiClient(mockHttp),
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    // 1. Nome inválido (espaço duplo proibido pelo NamingRules) -> botão Save desabilitado
    await tester.enterText(find.byType(TextField), 'Double  Space');
    await tester.pump();

    final disabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(disabledSave.onPressed, isNull);

    // 2. Nome válido já em uso -> recebe 409 NICKNAME_ALREADY_IN_USE e exibe erro no campo
    await tester.enterText(find.byType(TextField), 'TakenAdmiral');
    await tester.pump();

    final saveBtn = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('This nickname is already in use.'), findsOneWidget);
    final conflictDisabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(conflictDisabledSave.onPressed, isNull);

    // 3. Altera para outro nickname válido -> habilita e atualiza perfil
    await tester.enterText(find.byType(TextField), 'Admiral_Prime');
    await tester.pump();

    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(sentNickname, 'Admiral_Prime');
    expect(find.text('Admiral_Prime'), findsOneWidget);
  });
}