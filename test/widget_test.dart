import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/main.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/controllers/locale_controller.dart';
import 'package:herrcht_client/services/server_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Renders disclaimer banner and trust warning in add server dialog',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final localeController = LocaleController();
    await localeController.load();

    await tester.pumpWidget(HerrchtApp(localeController: localeController));
    await tester.pumpAndSettle();

    expect(find.text('Herrcht — Instances'), findsOneWidget);
    expect(
      find.textContaining('sole responsibility of each instance\'s administrative team'),
      findsOneWidget,
    );
    expect(find.text('You haven\'t saved any personal or favorite servers yet.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Server'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Notice: Each server is operated independently. Moderation, rules, availability, and data security are the sole responsibility of each instance\'s administrative team.'),
      findsOneWidget,
    );
    expect(find.text('Server URL'), findsOneWidget);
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
    final localeController = LocaleController();
    await localeController.load();

    await tester.pumpWidget(HerrchtApp(localeController: localeController));
    await tester.pump();

    expect(find.text('Herrcht Lab Server'), findsOneWidget);
    expect(find.textContaining('http://localhost:8080'), findsOneWidget);

    await ServerStorage().removeServer('1');
  });
}