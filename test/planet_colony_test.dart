import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/planet_state.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/screens/colony_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:herrcht_client/services/chat_websocket_service.dart';

Map<String, dynamic> _samplePlanetPayload({
  double foodAmount = 300.0,
  double credits = 500.0,
  List<Map<String, dynamic>> pendingEvents = const [],
}) {
  return {
    'civilization': {
      'userId': 'user-1',
      'credits': credits,
      'capitalPlanetId': 'planet-1',
    },
    'planet': {
      'id': 'planet-1',
      'name': 'Primeira Colônia',
      'isCapital': true,
      'population': 100.0,
      'morale': 75.0,
      'corruption': 0.0,
      'lastUpdatedAt': '2026-12-08T12:00:00Z',
    },
    'acceleration': 1.0,
    'energy': {
      'production': 40,
      'consumption': 39,
      'net': 1,
      'efficiency': 1.0,
    },
    'workforce': {
      'housingCapacity': 250.0,
      'totalJobSlots': 50.0,
      'employedPopulation': 50.0,
      'employmentRate': 0.5,
      'grossCreditsPerHour': 7.5,
      'netCreditsPerHour': 360.0, // 0.1/s para facilitar verificação
    },
    'resources': [
      {
        'type': 'FOOD',
        'amount': foodAmount,
        'productionPerHour': 3600.0,
        'consumptionPerHour': 0.0,
        'netPerHour': 3600.0, // +1/s
        'storageCapacity': 1000.0,
      },
      {
        'type': 'CONSTRUCTION_MATERIALS',
        'amount': 120.0,
        'productionPerHour': 180.0,
        'consumptionPerHour': 0.0,
        'netPerHour': 180.0,
        'storageCapacity': 1000.0,
      },
      {
        'type': 'MINERALS',
        'amount': 50.0,
        'productionPerHour': 90.0,
        'consumptionPerHour': 0.0,
        'netPerHour': 90.0,
        'storageCapacity': 1000.0,
      },
    ],
    'buildings': [
      {
        'type': 'WAREHOUSE',
        'currentLevel': 0,
        'nextLevel': 1,
        'upgradeCreditCost': 50,
        'upgradeResourceCosts': {
          'CONSTRUCTION_MATERIALS': 85,
          'MINERALS': 20,
        },
        'upgradeDurationSeconds': 23,
      },
    ],
    'pendingEvents': pendingEvents,
    'serverNow': '2026-12-08T12:00:00Z',
  };
}

void main() {
  setUpAll(() {
    ChatWebSocketService.disableNetworkInTests = true;
  });

  test('PlanetState projects resources and credits with storage cap', () {
    final baseTime = DateTime(2026, 12, 8, 12, 0, 0);
    final state = PlanetState(
      civilization: const CivilizationSummary(
        userId: 'u1',
        credits: 500.0,
        capitalPlanetId: 'p1',
      ),
      planet: PlanetInfo(
        id: 'p1',
        name: 'Alpha',
        isCapital: true,
        population: 100,
        morale: 75,
        corruption: 0,
        lastUpdatedAt: baseTime,
      ),
      acceleration: 2.0,
      energy: const EnergyBalance(
        production: 40,
        consumption: 30,
        net: 10,
        efficiency: 1.0,
      ),
      workforce: const WorkforceInfo(
        housingCapacity: 250,
        totalJobSlots: 50,
        employedPopulation: 50,
        employmentRate: 0.5,
        grossCreditsPerHour: 3600,
        netCreditsPerHour: 3600, // 1/s * 2x accel = 2/s
      ),
      resources: const [
        PlanetResource(
          type: ResourceType.food,
          amount: 990,
          productionPerHour: 3600,
          consumptionPerHour: 0,
          netPerHour: 3600, // 1/s * 2x = 2/s
          storageCapacity: 1000,
        ),
      ],
      buildings: const [],
      pendingEvents: const [],
      serverNow: baseTime,
      receivedAtLocal: baseTime,
    );

    final afterTenSeconds = baseTime.add(const Duration(seconds: 10));
    // 500 + 2 * 10 = 520
    expect(state.currentCreditsAt(afterTenSeconds), closeTo(520.0, 0.001));
    // 990 + 2 * 10 = 1010 -> clamped at 1000
    expect(
      state.currentResourceAmountAt(ResourceType.food, afterTenSeconds),
      closeTo(1000.0, 0.001),
    );
  });

  testWidgets('ColonyScreen loads capital and triggers building upgrade',
      (tester) async {
    bool upgradedCalled = false;

    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/planets/capital') {
        return http.Response(
          jsonEncode(_samplePlanetPayload()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path ==
          '/api/planets/planet-1/buildings/WAREHOUSE/upgrade') {
        upgradedCalled = true;
        return http.Response(
          jsonEncode(
            _samplePlanetPayload(
              credits: 450.0,
              pendingEvents: [
                {
                  'id': 'ev-1',
                  'eventType': 'BUILDING_COMPLETE',
                  'payload': jsonEncode({
                    'buildingType': 'WAREHOUSE',
                    'targetLevel': 1,
                  }),
                  'executeAt': '2026-12-08T12:00:23Z',
                },
              ],
            ),
          ),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });

    const server = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Test Realm',
      authToken: 'tok-123',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ColonyScreen(
          server: server,
          apiClient: HerrchtApiClient(mockHttp),
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Primeira Colônia'), findsOneWidget);
    expect(find.text('Warehouse'), findsOneWidget);

    await tester.tap(find.text('Upgrade to Lv. 1'));
    await tester.pump();

    expect(upgradedCalled, isTrue);
    expect(find.text('Upgrading Warehouse to Level 1'), findsOneWidget);
  });

  testWidgets(
      'ColonyScreen rename dialog closes without API call when name is unchanged',
      (tester) async {
    bool patchCalled = false;

    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/planets/capital')) {
        return http.Response(
          jsonEncode(_samplePlanetPayload()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/planets/planet-1')) {
        patchCalled = true;
        return http.Response('{}', 200);
      }
      return http.Response('Not found', 404);
    });

    const server = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Test Realm',
      authToken: 'tok-123',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ColonyScreen(
          server: server,
          apiClient: HerrchtApiClient(mockHttp),
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Rename Colony'), findsOneWidget);
    
    // Mantém o mesmo nome e toca em Save -> deve fechar sem chamar PATCH
    final saveButton = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Rename Colony'), findsNothing);
    expect(patchCalled, isFalse);
    
  });

  testWidgets(
      'ColonyScreen rename dialog validates name and sends PATCH when valid and changed',
      (tester) async {
    String? sentName;

    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/planets/capital')) {
        return http.Response(
          jsonEncode(_samplePlanetPayload()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/planets/planet-1')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        sentName = body['name'] as String?;
        final updated = _samplePlanetPayload();
        (updated['planet'] as Map<String, dynamic>)['name'] = sentName;
        return http.Response(
          jsonEncode(updated),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });

    const server = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Test Realm',
      authToken: 'tok-123',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ColonyScreen(
          server: server,
          apiClient: HerrchtApiClient(mockHttp),
          onServerUpdated: (_) async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    // Insere nome inválido (1 caractere) -> botão Save deve ficar desabilitado
    await tester.enterText(find.byType(TextField), 'A');
    await tester.pump();

    final disabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(disabledSave.onPressed, isNull);

    // Insere nome válido e diferente -> botão Save habilita e envia PATCH
    await tester.enterText(find.byType(TextField), 'Nova Terra');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(sentName, 'Nova Terra');
    expect(find.text('Nova Terra'), findsOneWidget);
  });
}