import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/remembered.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';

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

void main() {
  group('AuthRepository.signup', () {
    test('saves an unconnected session and returns it', () async {
      final store = _InMemorySecureStore();
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/v1/tenant/signup');
        expect(jsonDecode(request.body), {
          'first_name': 'Amit',
          'last_name': 'Kumar',
          'email': 'amit@example.com',
          'password': 'Correct-Horse-1!',
        });
        return _json({
          'access_token': 'access-token',
          'refresh_token': 'refresh-token',
          'expires_at': DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'user': {'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': false},
        }, 201);
      });
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: store));

      final session = await repo.signup(firstName: 'Amit', lastName: 'Kumar', email: 'amit@example.com', password: 'Correct-Horse-1!');

      expect(session.user.connected, false);
      expect(await store.read('pavio.access_token'), 'access-token');
    });

    test('includes birthdate only when given', () async {
      final client = MockClient((request) async {
        expect(jsonDecode(request.body), {
          'first_name': 'Amit',
          'last_name': 'Kumar',
          'email': 'amit@example.com',
          'password': 'Correct-Horse-1!',
          'birthdate': '1995-06-15',
        });
        return _json({
          'access_token': 'access-token',
          'refresh_token': 'refresh-token',
          'expires_at': DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'user': {'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': false},
        }, 201);
      });
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: _InMemorySecureStore()));

      await repo.signup(
        firstName: 'Amit',
        lastName: 'Kumar',
        email: 'amit@example.com',
        password: 'Correct-Horse-1!',
        birthdate: '1995-06-15',
      );
    });

    test('surfaces email_taken as an ApiException', () async {
      final client = MockClient((request) async => _json({'error': 'email_taken', 'message': 'an account with this email already exists'}, 409));
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: _InMemorySecureStore()));

      await expectLater(
        repo.signup(firstName: 'Amit', lastName: 'Kumar', email: 'amit@example.com', password: 'Correct-Horse-1!'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'email_taken')),
      );
    });
  });

  group('AuthRepository.login', () {
    test('saves a connected session, including org/property/tenant ids', () async {
      final store = _InMemorySecureStore();
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/v1/tenant/login');
        return _json({
          'access_token': 'access-token',
          'refresh_token': 'refresh-token',
          'expires_at': DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          'user': {
            'user_id': 'account-1',
            'name': 'Amit Kumar',
            'role': 'tenant',
            'connected': true,
            'org_id': 'org-1',
            'property_id': 'prop-1',
            'tenant_id': 'tenant-1',
          },
        }, 200);
      });
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: store));

      final session = await repo.login(email: 'amit@example.com', password: 'correct-horse-battery-staple');

      expect(session.user.connected, true);
      expect(session.user.orgId, 'org-1');
      final persisted = await repo.currentSession();
      expect(persisted?.user.tenantId, 'tenant-1');
    });

    test('surfaces invalid_credentials as an ApiException', () async {
      final client = MockClient((request) async => _json({'error': 'invalid_credentials', 'message': 'incorrect email or password'}, 401));
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: _InMemorySecureStore()));

      await expectLater(
        repo.login(email: 'amit@example.com', password: 'wrong'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
    });
  });

  group('AuthRepository.refreshConnectionStatus', () {
    test('rotates the refresh token then re-reads /tenant/me, persisting the merged session', () async {
      final store = _InMemorySecureStore();
      await store.write('pavio.access_token', 'old-access');
      await store.write('pavio.refresh_token', 'old-refresh');
      await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': false}));

      final client = MockClient((request) async {
        if (request.url.path == '/api/auth/v1/refresh') {
          expect(jsonDecode(request.body), {'refresh_token': 'old-refresh'});
          return _json({
            'access_token': 'new-access',
            'refresh_token': 'new-refresh',
            'expires_at': DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
          }, 200);
        }
        if (request.url.path == '/api/auth/v1/tenant/me') {
          expect(request.headers['Authorization'], 'Bearer new-access');
          return _json({
            'user_id': 'account-1',
            'name': 'Amit Kumar',
            'role': 'tenant',
            'connected': true,
            'org_id': 'org-1',
            'property_id': 'prop-1',
            'tenant_id': 'tenant-1',
          }, 200);
        }
        throw StateError('unexpected request: ${request.url.path}');
      });
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: store));

      final session = await repo.refreshConnectionStatus();

      expect(session.accessToken, 'new-access');
      expect(session.user.connected, true);
      expect(session.user.propertyId, 'prop-1');
      expect(await store.read('pavio.access_token'), 'new-access');
    });

    test('throws StateError when there is no active session', () async {
      final client = MockClient((request) async => _json({}, 200));
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: _InMemorySecureStore()));

      await expectLater(repo.refreshConnectionStatus(), throwsA(isA<StateError>()));
    });
  });

  group('AuthRepository.currentSession', () {
    /// A signed-in resident whose access token ran out ten minutes ago.
    Future<_InMemorySecureStore> expiredSession() async {
      final store = _InMemorySecureStore();
      await store.write('pavio.access_token', 'old-access');
      await store.write('pavio.refresh_token', 'refresh');
      await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit', 'role': 'tenant', 'connected': true}));
      await store.write('pavio.access_token_expires_at', DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String());
      return store;
    }

    AuthRepository repoFor(_InMemorySecureStore store, MockClient client, {CacheStore? cache}) => AuthRepository(
      apiClient: ApiClient(httpClient: client),
      sessionStore: SessionStore(storage: store),
      cacheStore: cache ?? _InMemoryCacheStore(),
    );

    test('storedSession reads the session without asking the network, even when it has expired', () async {
      var asked = 0;
      final repo = repoFor(await expiredSession(), MockClient((request) async {
        asked++;
        return http.Response('{}', 200);
      }));

      final session = await repo.storedSession();

      expect(session!.user.userId, 'account-1');
      expect(session.user.connected, isTrue);
      expect(asked, 0);
    });

    test('storedSession is null when nobody is signed in', () async {
      final repo = repoFor(_InMemorySecureStore(), MockClient((request) async => http.Response('{}', 200)));

      expect(await repo.storedSession(), isNull);
    });

    test('with no connection it fails but keeps the session', () async {
      final store = await expiredSession();
      final repo = repoFor(store, MockClient((request) async => throw http.ClientException('offline')));

      await expectLater(repo.currentSession(), throwsA(isA<http.ClientException>()));

      expect((await repo.storedSession())!.user.userId, 'account-1');
    });

    for (final status in [500, 502, 503, 504, 429]) {
      test('keeps the session when the refresh gets a $status, which says nothing about the session', () async {
        final store = await expiredSession();
        final repo = repoFor(store, MockClient((request) async => _json({'error': 'bad_gateway', 'message': 'upstream service unavailable'}, status)));

        await expectLater(repo.currentSession(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', status)));

        expect((await repo.storedSession())!.user.userId, 'account-1');
      });
    }

    for (final status in [400, 401, 403]) {
      test('ends the session when the refresh token is refused with a $status', () async {
        final store = await expiredSession();
        final repo = repoFor(store, MockClient((request) async => _json({'error': 'invalid_refresh_token', 'message': 'refresh token is invalid, expired, or already used'}, status)));

        expect(await repo.currentSession(), isNull);

        expect(await repo.storedSession(), isNull);
      });
    }

    test('forgets what Home kept for a resident whose session has ended', () async {
      final store = await expiredSession();
      final cache = _InMemoryCacheStore();
      for (final name in Memory.sections) {
        cache.values['home.account-1.$name'] = '{}';
        cache.values['home.account-2.$name'] = '{}';
      }
      final repo = repoFor(store, MockClient((request) async => _json({'error': 'invalid_refresh_token', 'message': 'x'}, 401)), cache: cache);

      await repo.currentSession();
      await pumpEventQueue();

      expect(cache.values.keys.where((k) => k.startsWith('home.account-1.')), isEmpty);
      expect(cache.values.keys.where((k) => k.startsWith('home.account-2.')), hasLength(Memory.sections.length));
    });

    test('gives the session back without asking while the token is still good', () async {
      final store = await expiredSession();
      await store.write('pavio.access_token_expires_at', DateTime.now().add(const Duration(minutes: 20)).toIso8601String());
      var asked = 0;
      final repo = repoFor(store, MockClient((request) async {
        asked++;
        return http.Response('{}', 200);
      }));

      final session = await repo.currentSession();

      expect(session!.accessToken, 'old-access');
      expect(asked, 0);
    });
  });

  group('AuthRepository.logout', () {
    test('clears the stored session even if the network call fails', () async {
      final store = _InMemorySecureStore();
      await store.write('pavio.access_token', 'a');
      await store.write('pavio.refresh_token', 'r');
      await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit', 'role': 'tenant', 'connected': false}));

      final client = MockClient((request) async => http.Response('', 500));
      final repo = AuthRepository(apiClient: ApiClient(httpClient: client), sessionStore: SessionStore(storage: store));

      await repo.logout();

      expect(await repo.currentSession(), isNull);
    });

    test('forgets what Home kept for that resident, and only that resident', () async {
      final store = _InMemorySecureStore();
      await store.write('pavio.access_token', 'a');
      await store.write('pavio.refresh_token', 'r');
      await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit', 'role': 'tenant', 'connected': true}));
      final cache = _InMemoryCacheStore();
      for (final name in Memory.sections) {
        cache.values['home.account-1.$name'] = '{}';
        cache.values['home.account-2.$name'] = '{}';
      }

      final client = MockClient((request) async => http.Response('{}', 200));
      final repo = AuthRepository(
        apiClient: ApiClient(httpClient: client),
        sessionStore: SessionStore(storage: store),
        cacheStore: cache,
      );

      await repo.logout();
      await pumpEventQueue();

      expect(cache.values.keys.where((k) => k.startsWith('home.account-1.')), isEmpty);
      expect(cache.values.keys.where((k) => k.startsWith('home.account-2.')), hasLength(Memory.sections.length));
    });

    test('signs out even when the saved copies cannot be cleared', () async {
      final store = _InMemorySecureStore();
      await store.write('pavio.access_token', 'a');
      await store.write('pavio.refresh_token', 'r');
      await store.write('pavio.user', jsonEncode({'user_id': 'account-1', 'name': 'Amit', 'role': 'tenant', 'connected': true}));

      final client = MockClient((request) async => http.Response('{}', 200));
      final repo = AuthRepository(
        apiClient: ApiClient(httpClient: client),
        sessionStore: SessionStore(storage: store),
        cacheStore: _BrokenCacheStore(),
      );

      await repo.logout();

      expect(await repo.currentSession(), isNull);
    });
  });
}

class _InMemoryCacheStore implements CacheStore {
  final values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// A store that fails, or never answers.
class _BrokenCacheStore implements CacheStore {
  @override
  Future<void> write(String key, String value) async => throw StateError('broken');
  @override
  Future<String?> read(String key) async => throw StateError('broken');
  @override
  Future<void> delete(String key) => Completer<void>().future;
}
