import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/url_opener.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/kyc/kyc_repository.dart';
import 'package:pavio_tenant_app/features/profile/account_details_screen.dart';
import 'package:pavio_tenant_app/features/profile/app_feedback_screen.dart';
import 'package:pavio_tenant_app/features/profile/change_password_screen.dart';
import 'package:pavio_tenant_app/features/profile/emergency_contacts_repository.dart';
import 'package:pavio_tenant_app/features/profile/emergency_contacts_screen.dart';
import 'package:pavio_tenant_app/features/profile/legal_screens.dart';
import 'package:pavio_tenant_app/features/profile/notifications_screen.dart';
import 'package:pavio_tenant_app/features/profile/profile_repository.dart';
import 'package:pavio_tenant_app/features/profile/user_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_menu_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/layout.dart';

class _NothingOpens implements UrlOpener {
  @override
  Future<bool> open(String url) async => false;
}

class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _InMemoryCacheStore implements CacheStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

typedef _Handler = Future<http.Response> Function(http.Request);

http.Response _json(Map<String, dynamic> body, int status) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

Future<AuthRepository> _auth({bool connected = true, _Handler? handler}) async {
  final store = _InMemorySecureStore();
  await store.write('pavio.access_token', 'access-token');
  await store.write('pavio.refresh_token', 'refresh-token');
  await store.write('pavio.access_token_expires_at', DateTime.now().add(const Duration(minutes: 30)).toIso8601String());
  await store.write(
    'pavio.user',
    jsonEncode({
      'user_id': 'account-1',
      'name': 'Amit Kumar',
      'email': 'amit@example.com',
      'role': 'tenant',
      'connected': connected,
    }),
  );
  return AuthRepository(
    apiClient: handler == null ? null : ApiClient(httpClient: MockClient(handler)),
    sessionStore: SessionStore(storage: store),
  );
}

Map<String, dynamic> _profile({String? email = 'amit@example.com', String? property = 'Sunrise Residency'}) => {
  'tenant_id': 'tenant-1',
  'property_id': 'prop-1',
  'property_name': property,
  'property_city': property == null ? null : 'Bengaluru',
  'property_address': '12 MG Road',
  'name': 'Amit Kumar',
  'phone': '+919876543210',
  'email': email,
  'language': 'en',
  'status': 'active',
  'permanent_address': null,
};

/// What people and the server wrote.
const _data = [
  'Amit Kumar',
  'amit@example.com',
  'Sunrise Residency',
  'Bengaluru',
  '12 MG Road',
  'support@pavio.tech',
];

/// A narrow phone. [height] is made tall where a lazy list has to build all of itself.
Future<void> _pump(WidgetTester tester, Widget screen, String code, {double height = 690}) async {
  tester.view.physicalSize = Size(360, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: screen), code);
  await tester.pumpAndSettle();
}

void _expectTranslated(WidgetTester tester, {List<Pattern> data = const []}) {
  expect(latinLeftovers(tester, data: [..._data, ...data]), isEmpty);
}

Future<void> _dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<UserScreen> _userScreen(_Handler handler, {bool connected = true}) async {
  final api = ApiClient(httpClient: MockClient(handler));
  return UserScreen(
    authRepository: await _auth(connected: connected),
    profileRepository: ProfileRepository(apiClient: api),
    kycRepository: KycRepository(apiClient: api),
    cacheStore: _InMemoryCacheStore(),
  );
}

Future<AccountDetailsScreen> _accountDetails(_Handler handler) async {
  final api = ApiClient(httpClient: MockClient(handler));
  return AccountDetailsScreen(
    authRepository: await _auth(),
    profileRepository: ProfileRepository(apiClient: api),
    kycRepository: KycRepository(apiClient: api),
    cacheStore: _InMemoryCacheStore(),
  );
}

Future<EmergencyContactsScreen> _emergencyContacts(_Handler handler) async => EmergencyContactsScreen(
  authRepository: await _auth(),
  emergencyContactsRepository: EmergencyContactsRepository(apiClient: ApiClient(httpClient: MockClient(handler))),
  cacheStore: _InMemoryCacheStore(),
);

void main() {
  setUpAll(loadAppFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Pavio',
      packageName: 'tech.pavio.tenant',
      version: '1.2.0',
      buildNumber: '7',
      buildSignature: '',
    );
  });

  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final words = lookupAppLocalizations(Locale(code));

    testWidgets('$code: the account menu, its language sheet and the sign-out question', (tester) async {
      final screen = await _userScreen((request) async {
        if (request.method == 'PATCH') throw Exception('offline');
        if (request.url.path.endsWith('/kyc/status')) return _json({'status': 'failed'}, 200);
        return _json(_profile(), 200);
      });
      await _pump(tester, screen, code, height: 1800);
      expect(find.text(words.profileAccountTitle), findsOneWidget);
      expect(find.text(words.profileActionNeeded), findsOneWidget);
      expect(find.text(words.languageLabel), findsOneWidget);
      expect(find.text(words.profileLanguageRow(words.profileLanguageEnglish)), findsOneWidget);
      expect(find.text(words.profileVersion('1.2.0', '7')), findsOneWidget);
      _expectTranslated(tester);

      // Back to a phone's height for the sheet and the dialog.
      tester.view.physicalSize = const Size(360, 690);
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text(words.profileLanguageRow(words.profileLanguageEnglish)));
      expect(find.text(words.profilePreferredLanguage), findsOneWidget);
      // The sheet's own row: in Tamil the app-language row behind it says the same word.
      final tamil = find.widgetWithText(ListTile, words.profileLanguageTamil);
      expect(tamil, findsOneWidget);
      _expectTranslated(tester);
      await tester.tap(tamil);
      await tester.pumpAndSettle();
      expect(find.text(words.profileLanguageUpdateFailed), findsOneWidget);
      _expectTranslated(tester);
      await _dismissSnackBar(tester);

      await tester.scrollUntilVisible(find.text(words.profileSignOutRow), 200, scrollable: find.byType(Scrollable).first);
      await _tapVisible(tester, find.text(words.profileSignOutRow));
      expect(find.text(words.profileSignOutTitle), findsOneWidget);
      expect(find.text(words.profileSignOutBody), findsOneWidget);
      expect(find.text(words.commonCancel), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: the account menu before a manager connects the resident', (tester) async {
      final screen = await _userScreen((_) async => throw StateError('no request expected'), connected: false);
      await _pump(tester, screen, code);
      expect(find.text(words.profileUnconnected), findsOneWidget);
      expect(find.text(words.languageLabel), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: the account menu that could not be loaded', (tester) async {
      await _pump(tester, await _userScreen((_) async => throw Exception('offline')), code);
      expect(find.text(words.profileLoadFailedRetry), findsOneWidget);
      expect(find.text(words.profileTryAgain), findsOneWidget);
      expect(find.text(words.languageLabel), findsOneWidget);
      _expectTranslated(tester);
    });

    // A cut "Not verified" can read as "Verified", so the badge may never be cut.
    testWidgets('$code: the verification badge is whole, with large text too', (tester) async {
      final faults = <String>[];
      for (final (status, label) in [
        ('verified', words.profileVerified),
        ('pending', words.profilePending),
        ('failed', words.profileActionNeeded),
        ('not_started', words.profileNotVerified),
      ]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          final screen = await _userScreen((request) async {
            if (request.url.path.endsWith('/kyc/status')) return _json({'status': status}, 200);
            return _json(_profile(), 200);
          });
          tester.view.physicalSize = const Size(320, 3000);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(const SizedBox());
          await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: screen), code);
          await tester.pumpAndSettle();
          faults.addAll([
            for (final fault in textFaults(tester, find.text(label)))
              if (!fault.startsWith('broken word')) '$status x$scale $fault',
          ]);
        }
      }
      expect(faults, isEmpty);
    });

    testWidgets('$code: account details, saving, and each verification state', (tester) async {
      var kyc = <String, dynamic>{'status': 'not_started'};
      var saveFails = false;
      final gate = Completer<void>();
      Future<http.Response> handler(http.Request request) async {
        if (request.url.path.endsWith('/kyc/status')) return _json(kyc, 200);
        if (request.method == 'PATCH') {
          if (saveFails) throw Exception('offline');
          await gate.future;
        }
        return _json(_profile(), 200);
      }

      await _pump(tester, await _accountDetails(handler), code);
      expect(find.text(words.profileAccountDetails), findsOneWidget);
      expect(find.text(words.profileNotVerified), findsOneWidget);
      expect(find.text(words.profileVerifyNow), findsOneWidget);
      _expectTranslated(tester);

      await tester.ensureVisible(find.text(words.commonSave));
      await tester.tap(find.text(words.commonSave));
      await tester.pump();
      expect(find.text(words.profileSaving), findsOneWidget);
      _expectTranslated(tester);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(words.profileDetailsSaved), findsOneWidget);
      _expectTranslated(tester);
      await _dismissSnackBar(tester);

      saveFails = true;
      await _tapVisible(tester, find.text(words.commonSave));
      expect(find.text(words.profileSaveFailed), findsOneWidget);
      _expectTranslated(tester);

      for (final (status, label) in [
        ('verified', words.profileVerified),
        ('pending', words.profileVerificationInProgress),
        ('failed', words.profileVerificationFailed),
        ('expired', words.profileOtpExpired),
      ]) {
        kyc = {'status': status, 'aadhaar_last4': '1234'};
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, await _accountDetails(handler), code);
        expect(find.text(label), findsOneWidget);
        _expectTranslated(tester);
      }
    });

    testWidgets('$code: account details with nothing on file, and not loaded', (tester) async {
      await _pump(tester, await _accountDetails((request) async {
        if (request.url.path.endsWith('/kyc/status')) return _json({'status': 'not_started'}, 200);
        return _json(_profile(email: null), 200);
      }), code);
      expect(find.text(words.profileNoEmail), findsOneWidget);
      _expectTranslated(tester);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, await _accountDetails((_) async => throw Exception('offline')), code);
      expect(find.text(words.profileLoadFailedRetry), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: app feedback and its two complaints', (tester) async {
      await _pump(tester, AppFeedbackScreen(urlOpener: _NothingOpens()), code);
      expect(find.text(words.profileAppFeedback), findsOneWidget);
      _expectTranslated(tester);

      await _tapVisible(tester, find.byType(ElevatedButton));
      expect(find.text(words.profileWriteMessage), findsOneWidget);
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField), 'hello');
      await _tapVisible(tester, find.byType(ElevatedButton));
      expect(find.text(words.contactsNoEmailApp('support@pavio.tech')), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: change password', (tester) async {
      var wrong = true;
      final auth = await _auth(handler: (_) async {
        if (wrong) return _json({'error': 'invalid_password', 'message': 'wrong'}, 400);
        return _json({}, 200);
      });
      // Opened from another page, so there is somewhere to go back to when it is done.
      await _pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => ChangePasswordScreen(authRepository: auth)),
              ),
              child: const Icon(Icons.add),
            ),
          ),
        ),
        code,
      );
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField).at(2), 'x');
      await _tapVisible(tester, find.byType(ElevatedButton));
      expect(find.text(words.profileEnterCurrentPassword), findsOneWidget);
      expect(find.text(words.profilePasswordTooShort), findsOneWidget);
      expect(find.text(words.authPasswordMismatch), findsOneWidget);
      _expectTranslated(tester);

      await tester.enterText(find.byType(TextField).at(0), 'old-password');
      await tester.enterText(find.byType(TextField).at(1), 'new-password');
      await tester.enterText(find.byType(TextField).at(2), 'new-password');
      await _tapVisible(tester, find.byType(ElevatedButton));
      expect(find.text(words.profileCurrentPasswordWrong), findsOneWidget);
      _expectTranslated(tester);

      wrong = false;
      await _tapVisible(tester, find.byType(ElevatedButton));
      expect(find.text(words.profilePasswordUpdated), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: emergency contacts, the add and edit sheets and the failures', (tester) async {
      await _pump(tester, await _emergencyContacts((request) async {
        if (request.method != 'GET') throw Exception('offline');
        return _json({
          'emergency_contacts': [
            {'contact_id': 'c1', 'name': 'Meera Kumar', 'phone': '+919800000001', 'relationship': 'Mother', 'is_primary': true},
            {'contact_id': 'c2', 'name': 'Arun Das', 'phone': '+919800000002', 'is_primary': false},
          ],
        }, 200);
      }), code);
      const data = ['Meera Kumar', 'Mother', 'Arun Das'];
      expect(find.text(words.profileEmergencyContacts), findsOneWidget);
      expect(find.text(words.profilePrimary), findsOneWidget);
      expect(find.byTooltip(words.profileDelete), findsNWidgets(2));
      _expectTranslated(tester, data: data);

      await tester.tap(find.text(words.profileSetPrimary));
      await tester.pumpAndSettle();
      expect(find.text(words.profileUpdateFailed), findsOneWidget);
      _expectTranslated(tester, data: data);
      await _dismissSnackBar(tester);

      await tester.tap(find.byTooltip(words.profileDelete).first);
      await tester.pumpAndSettle();
      expect(find.text(words.profileRemoveFailed), findsOneWidget);
      _expectTranslated(tester, data: data);
      await _dismissSnackBar(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text(words.profileRelationship), findsOneWidget);
      _expectTranslated(tester, data: data);
      await _tapVisible(tester, find.widgetWithText(ElevatedButton, words.profileAdd));
      expect(find.text(words.profileNamePhoneRequired), findsOneWidget);
      _expectTranslated(tester, data: data);
      await tester.enterText(find.byType(TextField).at(0), 'Meera');
      await tester.enterText(find.byType(TextField).at(1), '98000');
      await _tapVisible(tester, find.widgetWithText(ElevatedButton, words.profileAdd));
      expect(find.text(words.profileContactSaveFailed), findsOneWidget);
      _expectTranslated(tester, data: data);
      Navigator.of(tester.element(find.byType(TextField).first)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Arun Das'));
      await tester.pumpAndSettle();
      expect(find.text(words.profileEditContact), findsOneWidget);
      expect(find.text(words.commonSave), findsOneWidget);
      _expectTranslated(tester, data: data);
    });

    testWidgets('$code: no emergency contacts, and a list that could not be loaded', (tester) async {
      await _pump(tester, await _emergencyContacts((_) async => _json({'emergency_contacts': []}, 200)), code);
      expect(find.text(words.profileNoEmergencyContacts), findsOneWidget);
      expect(find.text(words.profileAddContact), findsOneWidget);
      _expectTranslated(tester);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, await _emergencyContacts((_) async => throw Exception('offline')), code);
      expect(find.text(words.profileContactsLoadFailed), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: notifications', (tester) async {
      await _pump(tester, const NotificationsScreen(), code, height: 1400);
      expect(find.text(words.profileNotifications), findsOneWidget);
      expect(find.text(words.profileMessagesBody), findsOneWidget);
      _expectTranslated(tester);
    });

    testWidgets('$code: the legal pages have a translated title and date, and English texts', (tester) async {
      for (final (screen, title, heading) in [
        (const PrivacyPolicyScreen(), words.profilePrivacyPolicy, 'Information we collect'),
        (const TermsScreen(), words.profileTerms, 'Using the app'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, screen, code);
        expect(find.text(title), findsOneWidget);
        expect(find.textContaining('Last updated'), findsNothing);
        expect(find.textContaining('2026'), findsOneWidget);
        expect(find.text(heading), findsOneWidget);
      }
    });
  }

  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    for (final status in ['not_started', 'verified', 'pending', 'failed', 'expired']) {
      Future<http.Response> handler(http.Request request) async => request.url.path.endsWith('/kyc/status')
          ? _json({'status': status, 'aadhaar_last4': '1234'}, 200)
          : _json(_profile(), 200);

      testWidgets('$code: no word of the account menu is broken, KYC $status', (tester) async {
        await _pump(tester, await _userScreen(handler), code, height: 1800);
        expect(textFaults(tester, find.byType(UserScreen)), isEmpty);
      });

      testWidgets('$code: no word of account details is broken, KYC $status', (tester) async {
        await _pump(tester, await _accountDetails(handler), code, height: 1800);
        expect(textFaults(tester, find.byType(AccountDetailsScreen)), isEmpty);
      });
    }
  }

  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    testWidgets('$code: the verification card is as wide as the page, whatever it says', (tester) async {
      final words = lookupAppLocalizations(Locale(code));
      for (final (status, label) in [
        ('not_started', words.profileNotVerified),
        ('verified', words.profileVerified),
        ('pending', words.profileVerificationInProgress),
        ('failed', words.profileVerificationFailed),
        ('expired', words.profileOtpExpired),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, await _accountDetails((request) async => request.url.path.endsWith('/kyc/status')
            ? _json({'status': status, 'aadhaar_last4': '1234'}, 200)
            : _json(_profile(), 200)), code, height: 1800);
        final card = find.ancestor(of: find.text(label), matching: find.byType(Container)).first;
        // The page less its padding on both sides.
        expect(tester.getSize(card).width, 360 - 48, reason: status);
        // In English the button is beside the status, as it always was.
        if (code == 'en' && status != 'verified') {
          expect(
            tester.getCenter(find.byType(TextButton).last).dy,
            moreOrLessEquals(tester.getCenter(find.text(label)).dy, epsilon: 1),
            reason: status,
          );
        }
      }
    });
  }

  for (final width in [360.0, 320.0]) {
    testWidgets('en: the KYC badge stays beside Account Details at $width px', (tester) async {
      for (final (status, badge) in [
        ('not_started', 'Not verified'),
        ('verified', 'Verified'),
        ('pending', 'Pending'),
        ('failed', 'Action needed'),
        ('expired', 'Action needed'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        final screen = await _userScreen((request) async => request.url.path.endsWith('/kyc/status')
            ? _json({'status': status}, 200)
            : _json(_profile(), 200));
        await _pump(tester, screen, 'en', height: 1800);
        tester.view.physicalSize = Size(width, 1800);
        await tester.pumpAndSettle();
        final row = find.widgetWithText(PavioMenuRow, 'Account Details');
        final label = tester.getRect(find.text('Account Details'));
        final pill = tester.getRect(find.ancestor(of: find.text(badge), matching: find.byType(Container)).first);
        final chevron = tester.getRect(find.descendant(of: row, matching: find.byIcon(Icons.chevron_right)));
        expect(pill.left, greaterThanOrEqualTo(label.right), reason: status);
        expect(pill.center.dy, moreOrLessEquals(label.center.dy, epsilon: 1), reason: status);
        expect(chevron.left - pill.right, moreOrLessEquals(8, epsilon: 0.1), reason: status);
      }
    });
  }

  testWidgets('the account menu names the app language and follows a new choice', (tester) async {
    addTearDown(AppLanguage.instance.reset);
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final screen = await _userScreen((_) async => _json(_profile(), 200));
    // The app's own wiring: the language is the MaterialApp's locale.
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: AppLanguage.instance,
        builder: (context, locale, _) => MaterialApp(
          theme: PavioTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Version 1.2.0 (7)'), findsOneWidget);

    await tester.tap(find.text('App language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी (मसौदा)'));
    await tester.pumpAndSettle();

    final hindi = lookupAppLocalizations(const Locale('hi'));
    expect(find.text(hindi.languageLabel), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    expect(find.text(hindi.profileVersion('1.2.0', '7')), findsOneWidget);
    expect(find.text(hindi.profileLanguageRow(hindi.profileLanguageEnglish)), findsOneWidget);
  });
}
