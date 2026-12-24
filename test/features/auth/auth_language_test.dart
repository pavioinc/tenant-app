import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/auth/forgot_password_screen.dart';
import 'package:pavio_tenant_app/features/auth/login_screen.dart';
import 'package:pavio_tenant_app/features/auth/reset_password_screen.dart';
import 'package:pavio_tenant_app/features/auth/signup_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/main.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_language_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

http.Response _json(Map<String, dynamic> body, int status) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

AuthRepository _repo([Future<http.Response> Function(http.Request)? handler]) => AuthRepository(
  apiClient: ApiClient(httpClient: MockClient(handler ?? (_) async => _json({}, 200))),
  sessionStore: SessionStore(storage: _InMemorySecureStore()),
);

/// The example addresses in the email fields, and what a server wrote.
const _data = ['you@example.com', 'example@email.com'];

void _narrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget screen, String code) async {
  _narrow(tester);
  await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: screen), code);
}

Future<void> _tapPrimary(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ElevatedButton));
  await tester.pump();
}

void _expectTranslated(WidgetTester tester, {List<Pattern> data = const []}) {
  expect(latinLeftovers(tester, data: [..._data, ...data]), isEmpty);
}

void main() {
  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final words = lookupAppLocalizations(Locale(code));

    testWidgets('$code: sign-in, its errors and its loading button', (tester) async {
      final gate = Completer<void>();
      var fail = true;
      final repo = _repo((_) async {
        if (fail) throw Exception('offline');
        await gate.future;
        return _json({'error': 'invalid_credentials', 'message': 'incorrect email or password'}, 401);
      });
      await _pump(tester, LoginScreen(authRepository: repo), code);
      expect(find.byType(PavioLanguageButton), findsOneWidget);
      expect(find.text(words.authWelcomeBack), findsOneWidget);
      _expectTranslated(tester);

      await _tapPrimary(tester);
      expect(find.text(words.authEnterEmailPassword), findsOneWidget);
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField).first, 'amit@example.com');
      await tester.enterText(find.byType(TextField).last, 'secret');
      await _tapPrimary(tester);
      expect(find.text(words.authNetworkError), findsOneWidget);
      _expectTranslated(tester);

      fail = false;
      await _tapPrimary(tester);
      expect(find.text(words.authLoggingIn), findsOneWidget);
      _expectTranslated(tester);
      gate.complete();
      await tester.pumpAndSettle();
      // The server's own message stays as it was sent.
      expect(find.text('incorrect email or password'), findsOneWidget);
    });

    testWidgets('$code: sign-up and each thing it checks', (tester) async {
      await _pump(tester, SignupScreen(authRepository: _repo()), code);
      expect(find.byType(PavioLanguageButton), findsOneWidget);
      expect(find.text(words.authLeaseEmailNote), findsOneWidget);
      _expectTranslated(tester);

      Future<void> submitExpecting(String message) async {
        await _tapPrimary(tester);
        expect(find.text(message), findsOneWidget);
        _expectTranslated(tester);
      }

      await submitExpecting(words.authInvalidEmail);
      await tester.enterText(find.byType(TextField).at(0), 'amit@example.com');
      await submitExpecting(words.authEnterFirstName);
      await tester.enterText(find.byType(TextField).at(1), 'Amit');
      await submitExpecting(words.authEnterLastName);
      await tester.enterText(find.byType(TextField).at(2), 'Kumar');
      await submitExpecting(words.authWeakPassword);
    });

    testWidgets('$code: forgot password, then reset password', (tester) async {
      var resetFails = true;
      final repo = _repo((request) async {
        if (request.url.path.endsWith('/password/reset') && resetFails) {
          return _json({'error': 'invalid_token', 'message': 'bad token'}, 400);
        }
        return _json({}, 200);
      });
      await _pump(tester, ForgotPasswordScreen(authRepository: repo), code);
      expect(find.byType(PavioLanguageButton), findsOneWidget);
      _expectTranslated(tester);

      await _tapPrimary(tester);
      expect(find.text(words.authInvalidEmail), findsOneWidget);
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField), 'amit@example.com');
      await _tapPrimary(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.text(words.authResetCodeSent), findsOneWidget);
      expect(find.byType(PavioLanguageButton), findsOneWidget);
      _expectTranslated(tester);
      // Let the snack bar go, so it does not cover the button.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(2), 'x');
      await _tapPrimary(tester);
      await tester.pumpAndSettle();
      expect(find.text(words.authEnterResetCode), findsOneWidget);
      expect(find.text(words.authWeakPassword), findsOneWidget);
      expect(find.text(words.authPasswordMismatch), findsOneWidget);
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField).at(0), '123456');
      await tester.enterText(find.byType(TextField).at(1), 'Correct-Horse-1!');
      await tester.enterText(find.byType(TextField).at(2), 'Correct-Horse-1!');
      await _tapPrimary(tester);
      await tester.pumpAndSettle();
      expect(find.text(words.authInvalidResetCode), findsOneWidget);
      _expectTranslated(tester);

      resetFails = false;
      await _tapPrimary(tester);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(words.authPasswordResetDone), findsOneWidget);
      _expectTranslated(tester);
    });
  }

  testWidgets('choosing a language on sign-in redraws it, with the error already shown', (tester) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(AppLanguage.instance.reset);
    _narrow(tester);
    await tester.pumpWidget(PavioTenantApp(authRepository: _repo()));
    await tester.pumpAndSettle();
    await _tapPrimary(tester);
    expect(find.text('Enter your email and password'), findsOneWidget);

    await tester.tap(find.byType(PavioLanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ் (வரைவு)'));
    await tester.pumpAndSettle();

    final tamil = lookupAppLocalizations(const Locale('ta'));
    expect(find.text(tamil.authEnterEmailPassword), findsOneWidget);
    expect(find.text(tamil.authWelcomeBack), findsOneWidget);
    expect(find.text('Enter your email and password'), findsNothing);
  });
}
