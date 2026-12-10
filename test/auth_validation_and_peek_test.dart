import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/l10n/app_localizations.dart';
import 'package:herrcht_client/models/server_entry.dart';
import 'package:herrcht_client/models/server_status.dart';
import 'package:herrcht_client/screens/auth_screen.dart';
import 'package:herrcht_client/services/herrcht_api_client.dart';
import 'package:herrcht_client/services/server_storage.dart';
import 'package:herrcht_client/utils/naming_and_password_validator.dart';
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
  group('InputValidators (aligned with NamingRules.java)', () {
    test('validates nicknames with Unicode letters, digits, single spaces, - and _', () {
      expect(InputValidators.isValidNickname('Commander_One'), isTrue);
      expect(InputValidators.isValidNickname('Capitão Estelar-9'), isTrue);
      expect(InputValidators.isValidNickname('A' * 3), isTrue);
      expect(InputValidators.isValidNickname('A' * 50), isTrue);

      // Rejeitados
      expect(InputValidators.isValidNickname('Ab'), isFalse); // < 3
      expect(InputValidators.isValidNickname('A' * 51), isFalse); // > 50
      expect(InputValidators.isValidNickname('_Leader'), isFalse); // começa com _
      expect(InputValidators.isValidNickname('Leader-'), isFalse); // termina com -
      expect(InputValidators.isValidNickname('Two  Spaces'), isFalse); // espaço duplo
      expect(InputValidators.isValidNickname("O'Connor"), isFalse); // apóstrofo proibido em nickname
    });

    test('validates colony names with Unicode letters, digits, single spaces, - and apostrophe', () {
      expect(InputValidators.isValidColonyName('Primeira Colônia'), isTrue);
      expect(InputValidators.isValidColonyName("Kepler's Haven-2"), isTrue);
      expect(InputValidators.isValidColonyName('A' * 3), isTrue);
      expect(InputValidators.isValidColonyName('A' * 40), isTrue);

      // Rejeitados
      expect(InputValidators.isValidColonyName('Ab'), isFalse); // < 3
      expect(InputValidators.isValidColonyName('A' * 41), isFalse); // > 40
      expect(InputValidators.isValidColonyName('Under_Score'), isFalse); // _ proibido em colônia
      expect(InputValidators.isValidColonyName('Nova  Terra'), isFalse); // espaço duplo
    });

    test('evaluates password strength levels progressively', () {
      expect(
        InputValidators.evaluatePasswordStrength('').level,
        PasswordStrengthLevel.empty,
      );
      expect(
        InputValidators.evaluatePasswordStrength('12345').level,
        PasswordStrengthLevel.weak,
      );
      expect(
        InputValidators.evaluatePasswordStrength('abcdef').level,
        PasswordStrengthLevel.weak,
      );
      expect(
        InputValidators.evaluatePasswordStrength('Abcdef').level,
        PasswordStrengthLevel.fair,
      );
      expect(
        InputValidators.evaluatePasswordStrength('Abcdef12').level,
        PasswordStrengthLevel.good,
      );
      expect(
        InputValidators.evaluatePasswordStrength('Abcdef12!@#').level,
        PasswordStrengthLevel.strong,
      );
    });
  });

  group('AuthScreen UX & validation', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    final status = ServerStatus(
      serverName: 'Primus Realm',
      online: true,
      registrationEnabled: true,
      links: const ServerLinks(),
      docs: const ServerDocs(welcome: '', motd: '', rules: ''),
      pingMs: 18,
      checkedAt: DateTime.now(),
    );

    const server = ServerEntry(
      id: 'srv-1',
      baseUrl: 'http://localhost:8080',
      cachedName: 'Primus Realm',
    );

    testWidgets('hold-to-peek toggles password visibility only while pressed',
        (tester) async {
      await tester.pumpWidget(
        _wrapWithL10n(
          AuthScreen(
            server: server,
            status: status,
            storage: ServerStorage(),
            onServerUpdated: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final passwordFieldFinder = find.byType(TextFormField).at(1);
      await tester.enterText(passwordFieldFinder, 'Secret123!');
      await tester.pump();

      EditableText editable = tester.widget<EditableText>(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isTrue);

      final peekIcon = find.byIcon(Icons.visibility_off_outlined);
      final gesture = await tester.startGesture(tester.getCenter(peekIcon));
      await tester.pump();

      editable = tester.widget<EditableText>(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isFalse);

      await gesture.up();
      await tester.pump();

      editable = tester.widget<EditableText>(
        find.descendant(
          of: passwordFieldFinder,
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.obscureText, isTrue);
    });

    testWidgets(
        'register validates confirmation, displays strength, and flags 409 EMAIL_ALREADY_IN_USE on field',
        (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/auth/register') {
          return http.Response(
            jsonEncode({
              'status': 409,
              'title': 'Conflict',
              'code': 'EMAIL_ALREADY_IN_USE',
              'detail': 'The provided email address is already in use.',
            }),
            409,
            headers: {'content-type': 'application/problem+json'},
          );
        }
        return http.Response('Not found', 404);
      });

      await tester.pumpWidget(
        _wrapWithL10n(
          AuthScreen(
            server: server,
            status: status,
            apiClient: HerrchtApiClient(mockHttp),
            storage: ServerStorage(),
            onServerUpdated: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Alterna para aba Register
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Pilot_Alpha');
      await tester.enterText(fields.at(1), 'taken@herrcht.io');
      await tester.enterText(fields.at(2), 'StrongPass1!');
      await tester.pump();

      // Indicador visual de força exibido
      expect(find.text('Strong'), findsOneWidget);

      // Senha de confirmação divergente mantém botão Create Account desabilitado
      await tester.enterText(fields.at(3), 'DifferentPass1!');
      await tester.pump();

      var submitButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      expect(submitButton.onPressed, isNull);

      // Confirmação idêntica habilita o botão
      await tester.enterText(fields.at(3), 'StrongPass1!');
      await tester.pump();

      submitButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      expect(submitButton.onPressed, isNotNull);

      // Submete e recebe 409 EMAIL_ALREADY_IN_USE -> exibe erro no campo e desabilita botão
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('This email address is already in use.'), findsOneWidget);
      submitButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      expect(submitButton.onPressed, isNull);
    });
  });
}