import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/user_profile.dart';
import 'package:herrcht_client/screens/iam_staff_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/widgets/nickname_history_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Widget _localizedApp(Widget home) => MaterialApp(
  locale: const Locale('pt'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  const baseUrl = 'https://server.example';
  const token = 'test-token';
  const userId = '22222222-2222-2222-2222-222222222222';

  testWidgets('loads and displays the target user nickname history', (
    tester,
  ) async {
    var requestedHistory = false;
    final api = HerrchtApiClient(
      MockClient((request) async {
        expect(request.url.path, '/api/iam/users/$userId/nickname-history');
        expect(request.headers['X-Auth-Token'], token);
        requestedHistory = true;
        return http.Response(
          jsonEncode([
            {
              'id': '11111111-1111-1111-1111-111111111111',
              'userId': userId,
              'oldNickname': 'OldPilot',
              'newNickname': 'NewPilot',
              'administrative': true,
              'changedAt': '2026-12-10T09:05:00Z',
              'quarantineUntil': '2027-03-10T09:05:00Z',
            },
          ]),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      _localizedApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => NicknameHistoryDialog.show(
              context,
              apiClient: api,
              baseUrl: baseUrl,
              authToken: token,
              targetUserId: userId,
            ),
            child: const Text('Abrir histórico'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir histórico'));
    await tester.pumpAndSettle();

    expect(requestedHistory, isTrue);
    expect(find.text('OldPilot → NewPilot'), findsOneWidget);
    expect(find.textContaining('Alterado em:'), findsOneWidget);
    expect(find.textContaining('Reservado até:'), findsOneWidget);
    expect(find.textContaining('T09:'), findsNothing);
  });

  testWidgets('role form keeps its text controllers alive through dismissal', (
    tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        IamStaffScreen(
          apiClient: HerrchtApiClient(
            MockClient((_) async => http.Response('[]', 200)),
          ),
          baseUrl: baseUrl,
          authToken: token,
          currentUser: const UserProfile(
            id: 'staff-id',
            nickname: 'Staff',
            email: 'staff@example.com',
            permissions: ['ROLE_MANAGE'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Novo Cargo'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(4));

    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('localizes nickname rename API errors in Portuguese', (
    tester,
  ) async {
    final api = HerrchtApiClient(
      MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/iam/users') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': userId,
                  'nickname': 'OldPilot',
                  'email': 'pilot@example.com',
                  'role': 'PLAYER',
                  'permissions': [],
                },
              ],
              'totalElements': 1,
              'totalPages': 1,
              'number': 0,
              'size': 20,
              'first': true,
              'last': true,
            }),
            200,
          );
        }
        if (request.method == 'PATCH' &&
            request.url.path == '/api/iam/users/$userId/nickname') {
          return http.Response(
            jsonEncode({
              'status': 409,
              'title': 'Conflict',
              'detail': 'The provided nickname is already in use.',
              'code': 'NICKNAME_ALREADY_IN_USE',
            }),
            409,
            headers: {'content-type': 'application/problem+json'},
          );
        }
        return http.Response('Not Found', 404);
      }),
    );

    await tester.pumpWidget(
      _localizedApp(
        IamStaffScreen(
          apiClient: api,
          baseUrl: baseUrl,
          authToken: token,
          currentUser: const UserProfile(
            id: 'staff-id',
            nickname: 'Staff',
            email: 'staff@example.com',
            permissions: ['USER_VIEW_DETAILS', 'USER_RENAME_OVERRIDE'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alterar nickname'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'TakenPilot');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Este nickname já está em uso.'), findsOneWidget);
    expect(find.text('The provided nickname is already in use.'), findsNothing);
  });
}
