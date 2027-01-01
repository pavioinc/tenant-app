import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/report_dialog.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/auth/login_screen.dart';
import 'package:pavio_tenant_app/features/auth/reset_password_screen.dart';
import 'package:pavio_tenant_app/features/auth/signup_screen.dart';
import 'package:pavio_tenant_app/features/complaints/complaint_detail_screen.dart';
import 'package:pavio_tenant_app/features/complaints/complaints_repository.dart';
import 'package:pavio_tenant_app/features/complaints/complaints_screen.dart';
import 'package:pavio_tenant_app/features/kyc/kyc_repository.dart';
import 'package:pavio_tenant_app/features/profile/account_details_screen.dart';
import 'package:pavio_tenant_app/features/profile/change_password_screen.dart';
import 'package:pavio_tenant_app/features/profile/emergency_contacts_repository.dart';
import 'package:pavio_tenant_app/features/profile/emergency_contacts_screen.dart';
import 'package:pavio_tenant_app/features/profile/profile_repository.dart';
import 'package:pavio_tenant_app/features/rental/agreement_sign_screen.dart';
import 'package:pavio_tenant_app/features/rental/rental_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_fit.dart';

import '../helpers/l10n.dart';
import '../helpers/layout.dart';

// The hints of the app's own fields, on its own screens, with the fonts it ships.
// A single-line field shows one line of hint, so each has to fit; a multiline field shows as many
// lines as it has.

class _Store implements SecureStore, CacheStore {
  final _values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

Future<AuthRepository> _auth() async {
  final store = _Store();
  await store.write('pavio.access_token', 'access-token');
  await store.write('pavio.refresh_token', 'refresh-token');
  await store.write('pavio.access_token_expires_at', DateTime.now().add(const Duration(minutes: 30)).toIso8601String());
  await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': true}));
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

ApiClient _api() => ApiClient(
  httpClient: MockClient((request) async {
    final path = request.url.path;
    final Object body = path.endsWith('/kyc/status')
        ? {'status': 'not_started'}
        : path.endsWith('/rental')
        ? {'bed': null, 'agreement': null}
        : path.contains('billing-profile')
        ? {'billing_profile': null}
        : {
            'tenant_id': 'tenant-1',
            'property_id': 'prop-1',
            'name': 'Amit Kumar',
            'phone': '+919876543210',
            'language': 'en',
            'status': 'active',
            'emergency_contacts': <Object>[],
            'complaints': <Object>[],
            'notes': <Object>[],
          };
    return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
  }),
);

/// Each screen with a hint, and what to tap to reach its fields.
Map<String, (Future<Widget> Function(), Finder?)> _screens() => {
  'sign in': (() async => const LoginScreen(), null),
  'sign up': (() async => const SignupScreen(), null),
  'reset password': (() async => const ResetPasswordScreen(), null),
  'change password': (() async => const ChangePasswordScreen(), null),
  'account details': (
    () async => AccountDetailsScreen(
      authRepository: await _auth(),
      profileRepository: ProfileRepository(apiClient: _api()),
      kycRepository: KycRepository(apiClient: _api()),
      cacheStore: _Store(),
    ),
    null,
  ),
  'emergency contact': (
    () async => EmergencyContactsScreen(
      authRepository: await _auth(),
      emergencyContactsRepository: EmergencyContactsRepository(apiClient: _api()),
      cacheStore: _Store(),
    ),
    find.byType(FloatingActionButton),
  ),
  'sign agreement': (
    () async => AgreementSignScreen(
      agreement: const Agreement(
        agreementId: 'a1',
        status: 'draft',
        monthlyRent: 800000,
        securityDeposit: 1600000,
        startDate: '2026-07-01',
        endDate: '2027-07-01',
        terms: 'Clause one.',
      ),
      authRepository: await _auth(),
      rentalRepository: RentalRepository(apiClient: _api()),
    ),
    null,
  ),
  'complaint reply': (
    () async => ComplaintDetailScreen(
      complaint: const Complaint(
        complaintId: 'c1',
        category: 'Plumbing',
        description: 'Dripping tap',
        status: 'open',
        createdAt: '2026-12-01T00:00:00Z',
      ),
      authRepository: await _auth(),
      complaintsRepository: ComplaintsRepository(apiClient: _api()),
    ),
    null,
  ),
  'new complaint': (
    () async => ComplaintsScreen(
      authRepository: await _auth(),
      complaintsRepository: ComplaintsRepository(apiClient: _api()),
      rentalRepository: RentalRepository(apiClient: _api()),
      cacheStore: _Store(),
    ),
    find.byIcon(Icons.add),
  ),
  'report a problem': (
    () async => Scaffold(
      body: Builder(
        builder: (context) => TextButton(onPressed: () => askWhatIsWrong(context), child: const Icon(Icons.add)),
      ),
    ),
    find.byType(TextButton),
  ),
};

Future<void> _show(WidgetTester tester, String name, String code, double width, double scale) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final (screen, open) = _screens()[name]!;
  await tester.pumpWidget(const SizedBox());
  await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: await screen()), code);
  await tester.pumpAndSettle();
  if (open != null) {
    // A bottom sheet or a dialog takes its theme from above the screen, as the app's does.
    await tester.tap(open);
    await tester.pumpAndSettle();
  }
}

bool _multiline(TextField field) => field.maxLines != 1;

String? _hint(TextField field) => field.decoration?.hintText ?? (field.decoration?.hint as PavioHint?)?.text;

void main() {
  setUpAll(loadAppFonts);

  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    testWidgets('$code: every single-line hint is whole on a 360 px phone', (tester) async {
      final faults = <String>[];
      var seen = 0;
      for (final name in _screens().keys) {
        await _show(tester, name, code, 360, 1);
        for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
          final hint = _hint(field);
          if (hint == null || _multiline(field)) continue;
          seen++;
          faults.addAll(textFaults(tester, find.text(hint)).map((fault) => '$name: $fault'));
        }
      }
      expect(seen, greaterThan(10));
      expect(faults, isEmpty);
    });

    testWidgets('$code: a shrunk hint stays readable, at every text size', (tester) async {
      final faults = <String>[];
      for (final (width, scale) in [(360.0, 1.0), (320.0, 1.0), (360.0, 2.0), (320.0, 2.0)]) {
        for (final name in _screens().keys) {
          await _show(tester, name, code, width, scale);
          for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
            final hint = _hint(field);
            if (hint == null || _multiline(field)) continue;
            for (final element in find.text(hint).evaluate()) {
              final box = element.renderObject! as RenderBox;
              final onScreen = box.localToGlobal(Offset(box.size.width, 0)) - box.localToGlobal(Offset.zero);
              final ratio = onScreen.dx / box.size.width;
              if (ratio < PavioShrink.floor - 0.001) faults.add('$name $width x$scale $hint: $ratio');
            }
          }
        }
      }
      expect(faults, isEmpty);
    });

    // A limit on hint lines in the theme would override the number of lines these fields have.
    testWidgets('$code: a multiline field shows as many lines of hint as it has', (tester) async {
      final faults = <String>[];
      var seen = 0;
      // The sizes at which every one of these hints fits in its field's own lines. With still larger
      // text a word of Malayalam or Tamil is wider than the dialog, whatever the limit.
      for (final (width, scale) in [(360.0, 1.0), (320.0, 1.0), (360.0, 1.3), (320.0, 1.3), if (code == 'en') (360.0, 2.0)]) {
        for (final name in _screens().keys) {
          await _show(tester, name, code, width, scale);
          for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
            final hint = _hint(field);
            if (hint == null || !_multiline(field)) continue;
            seen++;
            faults.addAll([
              for (final fault in textFaults(tester, find.text(hint)))
                if (!fault.startsWith('broken word')) '$name $width x$scale: $fault',
            ]);
          }
        }
      }
      expect(seen, greaterThan(0));
      expect(faults, isEmpty);
    });

    testWidgets('$code: typing does not change the height of a field', (tester) async {
      final faults = <String>[];
      for (final name in _screens().keys) {
        for (final scale in [1.0, 1.3]) {
          await _show(tester, name, code, 360, scale);
          final fields = find.byType(TextField);
          for (var i = 0; i < fields.evaluate().length; i++) {
            final field = tester.widget<TextField>(fields.at(i));
            if (_hint(field) == null || _multiline(field)) continue;
            final height = tester.getSize(fields.at(i)).height;
            field.controller!.text = 'abc';
            await tester.pumpAndSettle();
            final typed = tester.getSize(fields.at(i)).height;
            if (typed != height) faults.add('$name x$scale ${_hint(field)}: $height to $typed');
          }
        }
      }
      expect(faults, isEmpty);
    });
  }
}
