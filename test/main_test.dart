import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/auth/login_screen.dart';
import 'package:pavio_tenant_app/features/home/home_screen.dart';
import 'package:pavio_tenant_app/main.dart';

class _SecureStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Cache implements CacheStore {
  final values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// A signed-in resident, with the access token good or run out.
Future<_SecureStore> _signedIn({required bool tokenExpired}) async {
  final store = _SecureStore();
  await store.write('pavio.access_token', 'access');
  await store.write('pavio.refresh_token', 'refresh');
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
  await store.write(
    'pavio.access_token_expires_at',
    (tokenExpired
            ? DateTime.now().subtract(const Duration(minutes: 10))
            : DateTime.now().add(const Duration(minutes: 20)))
        .toIso8601String(),
  );
  return store;
}

Future<void> _open(
  WidgetTester tester,
  _SecureStore store,
  Future<http.Response> Function(http.Request) server,
) async {
  final auth = AuthRepository(
    apiClient: ApiClient(httpClient: MockClient(server)),
    sessionStore: SessionStore(storage: store),
    cacheStore: _Cache(),
  );
  await tester.pumpWidget(PavioTenantApp(authRepository: auth));
  await tester.pumpAndSettle();
}

http.Response _refused(int status) => http.Response(
  jsonEncode({'error': 'x', 'message': 'x'}),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  testWidgets('opens sign-in when nobody is signed in', (tester) async {
    await _open(tester, _SecureStore(), (_) async => _refused(401));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('opens Home when the token is good', (tester) async {
    await _open(
      tester,
      await _signedIn(tokenExpired: false),
      (_) async => _refused(503),
    );

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets(
    'opens Home, not sign-in, when the token has run out and there is no connection',
    (tester) async {
      await _open(
        tester,
        await _signedIn(tokenExpired: true),
        (_) async => throw http.ClientException('offline'),
      );

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Amit'), findsOneWidget);
    },
  );

  testWidgets('stays on Home through an outage while the token is renewed', (
    tester,
  ) async {
    final store = await _signedIn(tokenExpired: true);
    await _open(tester, store, (_) async => _refused(503));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(store.values['pavio.refresh_token'], 'refresh');
  });

  testWidgets('ends at sign-in when the refresh token is refused', (
    tester,
  ) async {
    final store = await _signedIn(tokenExpired: true);
    await _open(tester, store, (_) async => _refused(401));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(store.values['pavio.refresh_token'], isNull);
  });

  testWidgets('Home goes to sign-in if the session ended while it was opening', (
    tester,
  ) async {
    // What Home sees when something else asked for a token a moment earlier, was
    // refused, and so cleared the session.
    final auth = AuthRepository(
      apiClient: ApiClient(httpClient: MockClient((_) async => _refused(401))),
      sessionStore: SessionStore(storage: _SecureStore()),
      cacheStore: _Cache(),
    );
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(authRepository: auth)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });
}
