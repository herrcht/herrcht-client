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

Widget _wrapWithL10n(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

Future<void> _expectLocalizedNicknameError(
  WidgetTester tester, {
  required ServerEntry server,
  required String code,
  required String detail,
  required int status,
  required String expectedMessage,
  bool expectRemainingDuration = false,
}) async {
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
      return http.Response(
        jsonEncode({
          'status': status,
          'title': 'Nickname change failed',
          'code': code,
          'detail': detail,
        }),
        status,
        headers: {'content-type': 'application/problem+json'},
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
      locale: const Locale('pt'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'NewCommander');
  await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
  await tester.pumpAndSettle();

  expect(find.textContaining(expectedMessage), findsOneWidget);
  if (expectRemainingDuration) {
    expect(find.textContaining('3 dias'), findsOneWidget);
    expect(find.textContaining('2026-12-19T'), findsNothing);
  }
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

  testWidgets('localizes the nickname quarantine error for the current user', (
    tester,
  ) async {
    await _expectLocalizedNicknameError(
      tester,
      server: server,
      code: 'NICKNAME_IN_QUARANTINE',
      detail: 'This nickname is currently in quarantine and cannot be used yet.',
      status: 409,
      expectedMessage:
          'Este nickname está temporariamente reservado e ainda não pode ser usado.',
    );
  });

  testWidgets(
    'localizes cooldown as remaining time until the next change',
    (tester,
  ) async {
    await _expectLocalizedNicknameError(
      tester,
      server: server,
      code: 'NICKNAME_CHANGE_COOLDOWN',
      detail: 'You can change your nickname again after ${DateTime.now().toUtc().add(const Duration(days: 3)).toIso8601String()}.',
      status: 429,
      expectedMessage: 'Você poderá alterar seu nickname novamente em 3 dias.',
      expectRemainingDuration: true,
    );
  });

  testWidgets('shows status, code and detail for an unknown nickname error', (
    tester,
  ) async {
    await _expectLocalizedNicknameError(
      tester,
      server: server,
      code: 'PROFILE_STORAGE_FAILURE',
      detail: 'Nickname service is temporarily unavailable.',
      status: 503,
      expectedMessage:
          'HTTP 503 - PROFILE_STORAGE_FAILURE - Nickname service is temporarily unavailable.',
    );
  });
}
