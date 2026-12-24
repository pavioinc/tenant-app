import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/kyc/kyc_repository.dart';
import 'package:pavio_tenant_app/features/kyc/kyc_screen.dart';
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

http.Response _json(Map<String, dynamic> body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Future<AuthRepository> _connectedAuth() async {
  final store = _InMemorySecureStore();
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
      'property_id': 'prop-1',
      'tenant_id': 'tenant-1',
    }),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

/// [offlineAt] is the call that finds no network.
http.Client _client({bool available = true, String? offlineAt}) =>
    MockClient((request) async {
      final path = request.url.path;
      if (offlineAt != null && path.endsWith(offlineAt)) {
        throw const SocketException('offline');
      }
      if (path.endsWith('/status')) {
        return _json({'status': 'not_started', 'available': available}, 200);
      }
      return _json({'requested': true, 'expires_in_seconds': 300}, 200);
    });

Future<void> _show(WidgetTester tester, String code, http.Client client) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await pumpInLanguage(
    tester,
    Theme(
      data: PavioTheme.light(),
      child: KycScreen(
        authRepository: await _connectedAuth(),
        kycRepository: KycRepository(apiClient: ApiClient(httpClient: client)),
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, Type button) async {
  await tester.ensureVisible(find.byType(button));
  await tester.tap(find.byType(button));
  await tester.pumpAndSettle();
}

Future<void> _sendOtp(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('aadhaar-field')),
    '234567890123',
  );
  await _press(tester, ElevatedButton);
}

void main() {
  for (final code in ['ml', 'ta', 'hi', 'te']) {
    group(code, () {
      testWidgets('the Aadhaar step, with a short number', (tester) async {
        await _show(tester, code, _client());
        expect(latinLeftovers(tester), isEmpty);
        await _press(tester, ElevatedButton);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('the OTP could not be sent', (tester) async {
        await _show(tester, code, _client(offlineAt: '/request-otp'));
        await _sendOtp(tester);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('the OTP step, empty and then unverifiable', (tester) async {
        await _show(tester, code, _client(offlineAt: '/verify-otp'));
        await _sendOtp(tester);
        expect(find.byKey(const Key('otp-field')), findsOneWidget);
        expect(latinLeftovers(tester), isEmpty);
        await _press(tester, ElevatedButton);
        expect(latinLeftovers(tester), isEmpty);
        await tester.enterText(find.byKey(const Key('otp-field')), '123456');
        await _press(tester, ElevatedButton);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('verification not offered', (tester) async {
        await _show(tester, code, _client(available: false));
        expect(find.byType(TextField), findsNothing);
        expect(latinLeftovers(tester), isEmpty);
      });
    });
  }
}
