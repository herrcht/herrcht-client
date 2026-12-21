import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const baseUrl = 'http://localhost:8080';
  const token = 'test-session-token';

  test('fetchChatChannels parses accessible channels', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.toString(), '$baseUrl/api/chat/channels');
      expect(request.headers['X-Auth-Token'], token);
      return http.Response(
        jsonEncode([
          {'code': 'global', 'name': 'Global', 'staffOnly': false},
          {'code': 'staff', 'name': 'Staff', 'staffOnly': true},
        ]),
        200,
      );
    });

    final api = HerrchtApiClient(mockClient);
    final channels = await api.fetchChatChannels(
      baseUrl: baseUrl,
      authToken: token,
    );

    expect(channels, hasLength(2));
    expect(channels.first.code, 'global');
    expect(channels.last.staffOnly, isTrue);
  });

  test('fetchOwnNicknameHistory parses entries and quarantine dates', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.toString(), '$baseUrl/api/auth/me/nickname-history');
      return http.Response(
        jsonEncode([
          {
            'id': '11111111-1111-1111-1111-111111111111',
            'userId': '22222222-2222-2222-2222-222222222222',
            'oldNickname': 'OldCmdr',
            'newNickname': 'NewCmdr',
            'administrative': false,
            'changedAt': '2026-12-01T10:00:00Z',
            'quarantineUntil': '2027-03-01T10:00:00Z',
          },
        ]),
        200,
      );
    });

    final api = HerrchtApiClient(mockClient);
    final history = await api.fetchOwnNicknameHistory(
      baseUrl: baseUrl,
      authToken: token,
    );

    expect(history, hasLength(1));
    expect(history.single.oldNickname, 'OldCmdr');
    expect(history.single.newNickname, 'NewCmdr');
    expect(history.single.administrative, isFalse);
  });

  test(
    'fetchInbox and startDirectThread parse paged and detail payloads',
    () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/messages/inbox') {
          expect(request.url.queryParameters['channelType'], 'DIRECT');
          expect(request.url.queryParameters['archived'], 'false');
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 'thread-1',
                  'channelType': 'DIRECT',
                  'status': 'OPEN',
                  'subject': 'Aliança',
                  'unreadCount': 2,
                  'lastMessageAt': '2026-12-12T10:00:00Z',
                  'createdAt': '2026-12-12T09:00:00Z',
                  'participants': [
                    {'userId': 'u1', 'nickname': 'Alpha', 'archived': false},
                    {'userId': 'u2', 'nickname': 'Beta', 'archived': false},
                  ],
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

        if (request.url.path == '/api/messages/direct') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['recipientNickname'], 'Beta');
          return http.Response(
            jsonEncode({
              'thread': {
                'id': 'thread-1',
                'channelType': 'DIRECT',
                'status': 'OPEN',
                'subject': body['subject'],
                'unreadCount': 0,
                'lastMessageAt': '2026-12-12T10:00:00Z',
                'createdAt': '2026-12-12T10:00:00Z',
                'participants': [],
              },
              'messages': {
                'content': [
                  {
                    'id': 'msg-1',
                    'threadId': 'thread-1',
                    'senderUserId': 'u1',
                    'senderNickname': 'Alpha',
                    'systemGenerated': false,
                    'body': body['body'],
                    'createdAt': '2026-12-12T10:00:00Z',
                  },
                ],
                'page': {
                  'number': 0,
                  'size': 30,
                  'totalElements': 1,
                  'totalPages': 1,
                },
              },
            }),
            201,
          );
        }

        return http.Response('Not Found', 404);
      });

      final api = HerrchtApiClient(mockClient);
      final inbox = await api.fetchInbox(
        baseUrl: baseUrl,
        authToken: token,
        channel: 'DIRECT',
      );
      expect(inbox.content, hasLength(1));
      expect(inbox.content.single.unreadCount, 2);

      final created = await api.startDirectThread(
        baseUrl: baseUrl,
        authToken: token,
        recipientNickname: 'Beta',
        subject: 'Aliança',
        body: 'Vamos negociar?',
      );
      expect(created.thread.id, 'thread-1');
      expect(created.messages.content.single.body, 'Vamos negociar?');
    },
  );

  test(
    'submitReport and fetchMySanctions handle moderation payloads',
    () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/moderation/reports') {
          return http.Response(
            jsonEncode({
              'id': 'rep-1',
              'reporterUserId': 'u1',
              'reporterNickname': 'Alpha',
              'targetUserId': 'u2',
              'targetNickname': 'Spammer',
              'category': 'SPAM',
              'sourceType': 'CHAT',
              'description': 'Flooding global chat repeatedly',
              'status': 'OPEN',
              'createdAt': '2026-12-12T10:00:00Z',
            }),
            201,
          );
        }

        if (request.url.path == '/api/moderation/sanctions/me') {
          return http.Response(
            jsonEncode({
              'content': [
                {
                  'id': 'san-1',
                  'type': 'CHAT_MUTE',
                  'status': 'ACTIVE',
                  'reason': 'Spam in global chat',
                  'appealThreadId': 'appeal-thread-1',
                  'expiresAt': '2026-12-13T10:00:00Z',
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

        return http.Response('Not Found', 404);
      });

      final api = HerrchtApiClient(mockClient);
      final report = await api.submitReport(
        baseUrl: baseUrl,
        authToken: token,
        targetNickname: 'Spammer',
        category: 'SPAM',
        sourceType: 'CHAT',
        description: 'Flooding global chat repeatedly',
      );
      expect(report.id, 'rep-1');
      expect(report.status.apiValue, 'OPEN');

      final sanctions = await api.fetchMySanctions(
        baseUrl: baseUrl,
        authToken: token,
      );
      expect(sanctions.content.single.type.apiValue, 'CHAT_MUTE');
      expect(sanctions.content.single.appealThreadId, 'appeal-thread-1');
    },
  );
}
