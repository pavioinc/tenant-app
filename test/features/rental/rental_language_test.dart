import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/rental/agreement_sign_screen.dart';
import 'package:pavio_tenant_app/features/rental/rental_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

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

Future<AuthRepository> _auth({bool signedIn = true}) async {
  final store = _InMemorySecureStore();
  if (signedIn) {
    await store.write('pavio.access_token', 'access-token');
    await store.write('pavio.refresh_token', 'refresh-token');
    await store.write(
      'pavio.access_token_expires_at',
      DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
    );
    await store.write(
      'pavio.user',
      jsonEncode({
        'user_id': 'account-1',
        'name': 'Amit Kumar',
        'role': 'tenant',
        'connected': true,
        'org_id': 'org-1',
        'tenant_id': 'tenant-1',
      }),
    );
  }
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

Future<void> _signAndExpectAnError(
  WidgetTester tester,
  String code, {
  required bool signedIn,
}) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final client = MockClient(
    (_) async => throw const SocketException('offline'),
  );
  await pumpInLanguage(
    tester,
    Theme(
      data: PavioTheme.light(),
      child: AgreementSignScreen(
        // No end date: the term reads "since".
        agreement: const Agreement(
          agreementId: 'agreement-1',
          status: 'draft',
          monthlyRent: 800000,
          securityDeposit: 1600000,
          startDate: '2026-07-01',
          endDate: null,
          terms: 'Clause one.',
        ),
        authRepository: await _auth(signedIn: signedIn),
        rentalRepository: RentalRepository(
          apiClient: ApiClient(httpClient: client),
        ),
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
  expect(latinLeftovers(tester, data: ['Clause one.']), isEmpty);

  await tester.enterText(find.byType(TextField), 'Amit Kumar');
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  await tester.ensureVisible(find.byType(ElevatedButton));
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
  expect(latinLeftovers(tester, data: ['Clause one.']), isEmpty);
}

void main() {
  for (final code in ['ml', 'ta', 'hi', 'te']) {
    testWidgets('$code: signing fails while offline', (tester) async {
      await _signAndExpectAnError(tester, code, signedIn: true);
    });

    testWidgets('$code: signing with an expired session', (tester) async {
      await _signAndExpectAnError(tester, code, signedIn: false);
    });
  }
}
