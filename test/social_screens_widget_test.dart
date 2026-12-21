import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/user_profile.dart';
import 'package:herrcht_client/screens/chat_screen.dart';
import 'package:herrcht_client/screens/inbox_screen.dart';
import 'package:herrcht_client/screens/moderation_staff_screen.dart';
import 'package:herrcht_client/screens/my_sanctions_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/services/social_session_controller.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Widget _wrapWithL10n(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  const baseUrl = 'http://localhost:8080';
  const token = 'tok-123';

  testWidgets('ChatScreen renders empty channel message and sends input', (
    tester,
  ) async {
    final mockApi = HerrchtApiClient(
      MockClient((_) async => http.Response('[]', 200)),
    );
    final controller = SocialSessionController(apiClient: mockApi);

    await tester.pumpWidget(
      _wrapWithL10n(
        ChatScreen(
          socialController: controller,
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUserId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Communications — Chat'), findsOneWidget);
    expect(
      find.textContaining('No messages in this channel yet'),
      findsOneWidget,
    );

    controller.dispose();
  });

  testWidgets('InboxScreen renders threads and filter chips', (tester) async {
    final mockApi = HerrchtApiClient(
      MockClient((request) async {
        if (request.url.path == '/api/messages/inbox') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 't-100',
                  'channelType': 'SYSTEM',
                  'status': 'OPEN',
                  'subject': 'Welcome to Herrcht 0.3.0',
                  'unreadCount': 1,
                  'lastMessageAt': '2026-12-12T10:00:00Z',
                  'createdAt': '2026-12-12T10:00:00Z',
                  'participants': [],
                },
              ],
              'page': {
                'number': 0,
                'size': 50,
                'totalElements': 1,
                'totalPages': 1,
              },
            }),
            200,
          );
        }
        return http.Response('{"unreadCount":1}', 200);
      }),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        InboxScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUserId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Herrcht 0.3.0'), findsOneWidget);
    expect(find.text('SYSTEM'), findsOneWidget);
  });

  testWidgets('MySanctionsScreen displays active sanction and appeal button', (
    tester,
  ) async {
    final mockApi = HerrchtApiClient(
      MockClient((_) async {
        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 's-1',
                'type': 'CHAT_MUTE',
                'status': 'ACTIVE',
                'reason': 'Excessive spam',
                'appealThreadId': 'thread-appeal-1',
                'createdAt': '2026-12-12T10:00:00Z',
              },
            ],
            'page': {
              'number': 0,
              'size': 50,
              'totalElements': 1,
              'totalPages': 1,
            },
          }),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        MySanctionsScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUserId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chat Mute'), findsOneWidget);
    expect(find.text('Excessive spam'), findsOneWidget);
    expect(find.text('Open appeal thread'), findsOneWidget);
  });

  testWidgets('MySanctionsScreen disables appeal for revoked sanctions', (
    tester,
  ) async {
    final mockApi = HerrchtApiClient(
      MockClient((_) async {
        return http.Response(
          jsonEncode({
            'content': [
              {
                'id': 's-revoked',
                'type': 'WARNING',
                'status': 'REVOKED',
                'reason': 'This sanction was revoked',
                'createdAt': '2026-12-12T10:00:00Z',
              },
            ],
            'page': {
              'number': 0,
              'size': 50,
              'totalElements': 1,
              'totalPages': 1,
            },
          }),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        MySanctionsScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUserId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appealButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Appeal sanction'),
    );
    expect(appealButton.onPressed, isNull);
  });

  testWidgets('MySanctionsScreen submits an appeal for a sanction', (
    tester,
  ) async {
    Map<String, dynamic>? appealRequest;
    final mockApi = HerrchtApiClient(
      MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/moderation/sanctions/me') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 's-appeal',
                  'type': 'WARNING',
                  'status': 'ACTIVE',
                  'reason': 'Please review this warning',
                  'createdAt': '2026-12-12T10:00:00Z',
                },
              ],
              'page': {
                'number': 0,
                'size': 50,
                'totalElements': 1,
                'totalPages': 1,
              },
            }),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/messages/appeals') {
          appealRequest = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'thread': {
                'id': 'appeal-thread-1',
                'channelType': 'MODERATION_APPEAL',
                'status': 'OPEN',
                'subject': 'Appeal: Warning',
                'lastMessageAt': '2026-12-12T10:00:00Z',
                'createdAt': '2026-12-12T10:00:00Z',
              },
              'messages': [],
            }),
            201,
          );
        }
        return http.Response(
          jsonEncode({
            'thread': {
              'id': 'appeal-thread-1',
              'channelType': 'MODERATION_APPEAL',
              'status': 'OPEN',
              'subject': 'Appeal: Warning',
              'lastMessageAt': '2026-12-12T10:00:00Z',
              'createdAt': '2026-12-12T10:00:00Z',
            },
            'messages': [],
          }),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        MySanctionsScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUserId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appeal sanction'), findsOneWidget);
    await tester.tap(find.text('Appeal sanction'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'I would like this warning reviewed.',
    );
    await tester.tap(find.text('Submit appeal'));
    await tester.pumpAndSettle();

    expect(appealRequest?['sanctionId'], 's-appeal');
    expect(appealRequest?['subject'], 'Appeal: Warning');
    expect(appealRequest?['body'], 'I would like this warning reviewed.');
    expect(find.text('Appeal: Warning'), findsOneWidget);
  });

  testWidgets('ModerationStaffScreen renders tabs matching user permissions', (
    tester,
  ) async {
    final mockApi = HerrchtApiClient(
      MockClient((_) async {
        return http.Response(
          jsonEncode({
            'content': [],
            'page': {
              'number': 0,
              'size': 50,
              'totalElements': 0,
              'totalPages': 1,
            },
          }),
          200,
        );
      }),
    );

    const moderator = UserProfile(
      id: 'mod-1',
      nickname: 'ModPrime',
      email: 'mod@herrcht.local',
      role: 'MODERATOR',
      permissions: ['MODERATION_REPORT_MANAGE', 'MODERATION_SANCTION_ISSUE'],
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        ModerationStaffScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUser: moderator,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Sanctions'), findsOneWidget);
    expect(find.text('Broadcast'), findsNothing);
  });

  testWidgets('moderation dialogs keep controllers alive through dismissal', (
    tester,
  ) async {
    final mockApi = HerrchtApiClient(
      MockClient((request) async {
        if (request.url.path == '/api/moderation/staff/reports') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 'report-1',
                  'reporterUserId': 'u2',
                  'reporterNickname': 'Reporter',
                  'targetUserId': 'u3',
                  'targetNickname': 'Target',
                  'category': 'HARASSMENT',
                  'sourceType': 'CHAT_MESSAGE',
                  'referenceId': 'message-1',
                  'description': 'This is a report description.',
                  'status': 'OPEN',
                  'createdAt': '2026-12-12T10:00:00Z',
                },
              ],
              'page': {
                'number': 0,
                'size': 20,
                'totalElements': 1,
                'totalPages': 1,
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'content': [],
            'page': {
              'number': 0,
              'size': 20,
              'totalElements': 0,
              'totalPages': 1,
            },
          }),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        ModerationStaffScreen(
          apiClient: mockApi,
          baseUrl: baseUrl,
          authToken: token,
          currentUser: UserProfile(
            id: 'mod-1',
            nickname: 'Moderator',
            email: 'mod@example.test',
            role: 'MODERATOR',
            permissions: [
              'MODERATION_REPORT_MANAGE',
              'MODERATION_SANCTION_ISSUE',
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Issue sanction'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(4));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
