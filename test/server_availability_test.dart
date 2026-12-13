import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/controllers/locale_controller.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/directory_server.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/models/server_status.dart';
import 'package:herrcht_client/screens/servers_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/services/metaserver_service.dart';
import 'package:herrcht_client/widgets/discovered_server_card.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithL10n(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  testWidgets(
      'DiscoveredServerCard renders starting state and disables connect button',
      (tester) async {
    var detailsOpened = false;
    var connectTriggered = false;

    const entry = DirectoryServerEntry(
      id: 'srv-pub-1',
      name: 'Primus Alpha',
      baseUrl: 'https://primus.herrcht.io',
      region: 'SA',
      languages: ['en', 'pt'],
      official: true,
    );

    const item = DiscoveredServerItem(
      entry: entry,
      isChecking: false,
      isOnline: true,
      latencyMs: 24,
    );

    final startingStatus = ServerStatus(
      serverName: 'Primus Alpha',
      online: false,
      registrationEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(
        welcome: '',
        motd: 'World sync in progress',
        rules: '',
      ),
      pingMs: 24,
      checkedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      _wrapWithL10n(
        Scaffold(
          body: DiscoveredServerCard(
            item: item,
            publicStatus: startingStatus,
            compatibility: null,
            normalizedUrl: 'https://primus.herrcht.io',
            onShowDetails: () => detailsOpened = true,
            onSaveToMyServers: () {},
            onConnect: () => connectTriggered = true,
          ),
        ),
      ),
    );

    expect(
      find.textContaining('Starting up / Maintenance'),
      findsAtLeastNWidgets(1),
    );

    final connectButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(connectButton.onPressed, isNull);
    expect(connectTriggered, isFalse);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pump();
    expect(detailsOpened, isTrue);
  });

  testWidgets(
      'ServersScreen shows starting status for saved server and keeps docs readable while blocking login',
      (tester) async {
    const saved = ServerEntry(
      id: 'srv-starting',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Maintenance Realm',
    );
    SharedPreferences.setMockInitialValues({
      'herrcht.servers.v1': jsonEncode([saved.toJson()]),
    });

    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/status')) {
        return http.Response(
          jsonEncode({
            'serverName': 'Maintenance Realm',
            'online': false,
            'registrationEnabled': true,
            'links': {},
            'docs': {
              'welcome': '# Welcome',
              'motd': 'Recalculating world economy...',
              'rules': '1. Be respectful',
            },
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
          jsonEncode({'version': '0.3.0'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.toString() == MetaserverService.defaultDirectoryUrl) {
        return http.Response(
          jsonEncode({'schemaVersion': 1, 'count': 0, 'servers': []}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not Found', 404);
    });

    final localeController = LocaleController();
    await localeController.load();

    await tester.pumpWidget(
      _wrapWithL10n(
        ServersScreen(
          localeController: localeController,
          apiClient: HerrchtApiClient(mockHttp),
          metaserverService: MetaserverService(client: mockHttp),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Maintenance Realm'), findsOneWidget);
    expect(find.textContaining('Starting up / Maintenance'), findsOneWidget);

    await tester.tap(find.text('Maintenance Realm'));
    await tester.pumpAndSettle();

    expect(find.text('Message of the Day (MOTD)'), findsOneWidget);
    final actionButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Starting up / Maintenance'),
    );
    expect(actionButton.onPressed, isNull);
  });

  testWidgets(
      'ServersScreen blocks connecting to public server when /status returns online: false',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    final mockHttp = MockClient((request) async {
      if (request.url.toString() == MetaserverService.defaultDirectoryUrl) {
        return http.Response(
          jsonEncode({
            'schemaVersion': 1,
            'count': 1,
            'servers': [
              {
                'id': 'pub-maint',
                'name': 'Public Maintenance Realm',
                'baseUrl': 'http://localhost:8080',
                'region': 'SA',
                'languages': ['en'],
                'tags': [],
                'official': false,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/status')) {
        return http.Response(
          jsonEncode({
            'serverName': 'Public Maintenance Realm',
            'online': false,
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
          jsonEncode({'version': '0.3.0'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not Found', 404);
    });

    await tester.pumpWidget(
      _wrapWithL10n(
        ServersScreen(
          apiClient: HerrchtApiClient(mockHttp),
          metaserverService: MetaserverService(client: mockHttp),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Public Maintenance Realm'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Public Maintenance Realm'), findsOneWidget);
    expect(
      find.textContaining('Starting up / Maintenance'),
      findsAtLeastNWidgets(1),
    );
  });
}