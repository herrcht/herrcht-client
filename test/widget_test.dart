import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/main.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/services/server_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Renders disclaimer banner and trust warning in add server dialog',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const HerrchtApp());
    await tester.pumpAndSettle();

    expect(find.text('Herrcht — Instâncias'), findsOneWidget);
    expect(find.textContaining('inteira responsabilidade da equipe administrativa'),
        findsOneWidget);
    expect(find.text('Nenhum servidor adicionado.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Adicionar Servidor'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Adicione somente servidores de terceiros em que você confie'),
        findsOneWidget);
    expect(find.text('URL do Servidor'), findsOneWidget);
  });

  testWidgets('Loads and displays persisted server entries', (tester) async {
    const saved = ServerEntry(
      id: '1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Herrcht Lab Server',
    );
    SharedPreferences.setMockInitialValues({
      'herrcht.servers.v1': jsonEncode([saved.toJson()]),
    });

    await tester.pumpWidget(const HerrchtApp());
    await tester.pump();

    expect(find.text('Herrcht Lab Server'), findsOneWidget);
    expect(find.text('http://localhost:8080'), findsOneWidget);

    await ServerStorage().removeServer('1');
  });
}