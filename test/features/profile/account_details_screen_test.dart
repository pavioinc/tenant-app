import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/kyc/kyc_repository.dart';
import 'package:pavio_tenant_app/features/profile/account_details_screen.dart';
import 'package:pavio_tenant_app/features/profile/profile_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_skeleton.dart';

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

http.Response _json(Map<String, dynamic> body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Widget _wrap(Widget child) =>
    MaterialApp(theme: PavioTheme.light(), home: child);

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Map<String, dynamic> _kycStatusJson({
  String status = 'not_started',
  String? aadhaarLast4,
  String? verifiedAt,
}) => {
  'status': status,
  'aadhaar_last4': aadhaarLast4,
  'verified_at': verifiedAt,
};

Map<String, dynamic> _profileJson({
  String phone = '+919876543210',
  String? permanentAddress,
  String? propertyName = 'Sunrise Residency',
  String? propertyCity = 'Bengaluru',
  String? propertyAddress = '12 MG Road',
}) => {
  'tenant_id': 'tenant-1',
  'property_id': 'prop-1',
  'property_name': propertyName,
  'property_city': propertyCity,
  'property_address': propertyAddress,
  'name': 'Amit Kumar',
  'phone': phone,
  'email': 'amit@example.com',
  'language': 'en',
  'status': 'active',
  'permanent_address': permanentAddress,
  'emergency_contact_name': null,
  'emergency_contact_phone': null,
  'emergency_contact_relationship': null,
  'account_full_name': 'Amit Kumar',
  'account_email': 'amit@pavio.tech',
};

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

Widget _accountDetailsScreen({
  required AuthRepository auth,
  required http.Client client,
  CacheStore? cacheStore,
}) {
  final apiClient = ApiClient(httpClient: client);
  return AccountDetailsScreen(
    authRepository: auth,
    profileRepository: ProfileRepository(apiClient: apiClient),
    kycRepository: KycRepository(apiClient: apiClient),
    cacheStore: cacheStore ?? _InMemoryCacheStore(),
  );
}

void main() {
  testWidgets(
    'shows a shimmer skeleton while loading, not a bare spinner (1l mock)',
    (tester) async {
      final auth = await _connectedAuth();
      final gate = Completer<void>();
      final client = MockClient((request) async {
        await gate.future;
        if (request.url.path == '/api/tenants/v1/tenant/me' &&
            request.method == 'GET') {
          return _json(_profileJson(), 200);
        }
        if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
          return _json(_kycStatusJson(), 200);
        }
        throw StateError(
          'unexpected request: ${request.method} ${request.url.path}',
        );
      });

      await tester.pumpWidget(
        _wrap(_accountDetailsScreen(auth: auth, client: client)),
      );
      await tester.pump();

      expect(find.byType(PavioSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Amit Kumar'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Amit Kumar'), findsOneWidget);
    },
  );

  testWidgets('loads and displays name, email, property, and phone', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json(_kycStatusJson(), 200);
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amit Kumar'), findsOneWidget);
    expect(find.text('amit@example.com'), findsOneWidget);
    expect(find.widgetWithText(TextField, '+919876543210'), findsOneWidget);
    expect(find.text('Sunrise Residency, Bengaluru'), findsOneWidget);
    expect(find.text('12 MG Road'), findsOneWidget);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Verify now'), findsOneWidget);
  });

  testWidgets(
    'saves an updated phone and permanent address, without touching language or emergency contact',
    (tester) async {
      _useTallSurface(tester);
      final auth = await _connectedAuth();
      var patchedBody = <String, dynamic>{};
      final client = MockClient((request) async {
        if (request.url.path == '/api/tenants/v1/tenant/me' &&
            request.method == 'GET') {
          return _json(_profileJson(), 200);
        }
        if (request.url.path == '/api/tenants/v1/tenant/me' &&
            request.method == 'PATCH') {
          patchedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return _json(
            _profileJson(
              phone: '+919999999999',
              permanentAddress: '221B Baker Street',
            ),
            200,
          );
        }
        if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
          return _json(_kycStatusJson(), 200);
        }
        throw StateError(
          'unexpected request: ${request.method} ${request.url.path}',
        );
      });

      await tester.pumpWidget(
        _wrap(_accountDetailsScreen(auth: auth, client: client)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, '+919876543210'),
        '+919999999999',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Optional'),
        '221B Baker Street',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(patchedBody['phone'], '+919999999999');
      expect(patchedBody['permanent_address'], '221B Baker Street');
      expect(patchedBody.containsKey('language'), isFalse);
      expect(patchedBody.containsKey('emergency_contact_name'), isFalse);
      expect(find.text('Account details updated'), findsOneWidget);
    },
  );

  testWidgets('shows an error state when the fetch fails', (tester) async {
    final auth = await _connectedAuth();
    final client = MockClient(
      (request) async =>
          _json({'error': 'internal_error', 'message': 'boom'}, 500),
    );

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('shows cached data with a stale banner when offline', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final cache = _InMemoryCacheStore();
    await cache.write(
      'u.account-1.profile',
      jsonEncode({
        'data': _profileJson(phone: '+919000000000'),
        'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
      }),
    );
    final client = MockClient(
      (request) async => throw const SocketException('no route to host'),
    );

    await tester.pumpWidget(
      _wrap(
        _accountDetailsScreen(auth: auth, client: client, cacheStore: cache),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, '+919000000000'), findsOneWidget);
    expect(find.textContaining('Showing saved data from'), findsOneWidget);
  });

  testWidgets('shows Verified and no button once KYC is verified', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json(
          _kycStatusJson(
            status: 'verified',
            aadhaarLast4: '9012',
            verifiedAt: '2026-08-21T12:00:00Z',
          ),
          200,
        );
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verified'), findsOneWidget);
    expect(find.textContaining('Aadhaar •••• 9012'), findsOneWidget);
    expect(find.text('Verify now'), findsNothing);
  });

  testWidgets('tapping Verify now opens the KYC screen', (tester) async {
    _useTallSurface(tester);
    final auth = await _connectedAuth();
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json(_kycStatusJson(), 200);
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify now'));
    await tester.pumpAndSettle();

    expect(find.text('Verify with Aadhaar'), findsOneWidget);
  });

  testWidgets('tapping Change password opens ChangePasswordScreen', (
    tester,
  ) async {
    _useTallSurface(tester);
    final auth = await _connectedAuth();
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json(_kycStatusJson(), 200);
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();

    expect(find.text('Current password'), findsOneWidget);
  });

  testWidgets('does not invite verification where it is unavailable', (
    tester,
  ) async {
    _useTallSurface(tester);
    final auth = await _connectedAuth();
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json({..._kycStatusJson(), 'available': false}, 200);
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amit Kumar'), findsOneWidget);
    expect(find.text('Identity verification'), findsNothing);
    expect(find.text('Not verified'), findsNothing);
    expect(find.text('Verify now'), findsNothing);
  });

  testWidgets(
    'a verified resident still sees Verified where it is unavailable',
    (tester) async {
      _useTallSurface(tester);
      final auth = await _connectedAuth();
      final client = MockClient((request) async {
        if (request.url.path == '/api/tenants/v1/tenant/me' &&
            request.method == 'GET') {
          return _json(_profileJson(), 200);
        }
        if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
          return _json({
            ..._kycStatusJson(status: 'verified', aadhaarLast4: '9012'),
            'available': false,
          }, 200);
        }
        throw StateError(
          'unexpected request: ${request.method} ${request.url.path}',
        );
      });

      await tester.pumpWidget(
        _wrap(_accountDetailsScreen(auth: auth, client: client)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verified'), findsOneWidget);
      expect(find.textContaining('Aadhaar •••• 9012'), findsOneWidget);
      expect(find.text('Verify now'), findsNothing);
    },
  );

  testWidgets('drops Verify now after the KYC screen is refused', (
    tester,
  ) async {
    _useTallSurface(tester);
    final auth = await _connectedAuth();
    var available = true;
    final client = MockClient((request) async {
      if (request.url.path == '/api/tenants/v1/tenant/me' &&
          request.method == 'GET') {
        return _json(_profileJson(), 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/status') {
        return _json({..._kycStatusJson(), 'available': available}, 200);
      }
      if (request.url.path == '/api/tenants/v1/tenant/me/kyc/request-otp') {
        available = false;
        return _json({
          'error': 'not_in_plan',
          'message':
              'Your property does not offer Aadhaar verification in the app.',
        }, 402);
      }
      throw StateError(
        'unexpected request: ${request.method} ${request.url.path}',
      );
    });

    await tester.pumpWidget(
      _wrap(_accountDetailsScreen(auth: auth, client: client)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify now'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('aadhaar-field')),
      '234567890123',
    );
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Amit Kumar'), findsOneWidget);
    expect(find.text('Verify now'), findsNothing);
  });
}
