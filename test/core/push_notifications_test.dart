import 'dart:async';
import 'dart:convert';
import 'dart:ui' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/push_notifications.dart';
import 'package:pavio_tenant_app/core/resident_data.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SecureStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _NoResidentData implements ResidentData {
  @override
  Future<void> purge({String? keep}) async {}
}

/// Firebase Cloud Messaging on one phone: it has at most one token at a time, and needs a
/// connection to make one or to delete it.
class _Messaging implements PushMessaging {
  String? token;
  var _made = 0;
  bool online = true;
  bool permitted = true;
  int deletions = 0;
  Completer<void>? holdReady;
  Completer<void>? holdPermission;
  Completer<void>? holdToken;
  Completer<void>? holdDelete;

  @override
  Future<bool> ready() async {
    await holdReady?.future;
    return true;
  }

  @override
  Future<bool> requestPermission() async {
    await holdPermission?.future;
    return permitted;
  }

  @override
  Future<String?> getToken() async {
    await holdToken?.future;
    if (token == null) {
      if (!online) throw StateError('no connection');
      token = 'token-${++_made}';
    }
    return token;
  }

  @override
  Future<void> deleteToken() async {
    await holdDelete?.future;
    if (!online) throw StateError('no connection');
    deletions++;
    token = null;
  }
}

/// notification-service's table (a token belongs to whoever registered it last), and enough
/// of auth-service to sign in and out.
class _Server {
  final owners = <String, String>{};
  final asked = <String>[];
  bool online = true;
  int refreshStatus = 200;
  bool loseRegisterAnswer = false;
  Completer<void>? holdRegister;
  Completer<void>? holdEverything;

  Future<http.Response> handle(http.Request request) async {
    await holdEverything?.future;
    if (!online) throw http.ClientException('offline');
    final path = request.url.path;
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    asked.add('${request.method} $path');
    if (path.endsWith('/device-tokens')) {
      final who = request.headers['Authorization']!.split('access-').last;
      final token = body['fcm_token'] as String;
      if (request.method == 'POST') {
        await holdRegister?.future;
        owners[token] = who;
        if (loseRegisterAnswer) throw http.ClientException('no answer');
      } else if (owners[token] == who) {
        owners.remove(token);
      }
      return _json({});
    }
    if (path.endsWith('/login')) {
      final who = (body['email'] as String).split('@').first;
      return _json({
        'access_token': 'access-$who',
        'refresh_token': 'refresh-$who',
        'expires_at': DateTime(2099).toIso8601String(),
        'user': {
          'user_id': who,
          'name': who,
          'role': 'tenant',
          'connected': false,
        },
      });
    }
    if (path.endsWith('/refresh')) return _json({}, refreshStatus);
    return _json({});
  }

  static http.Response _json(Map<String, dynamic> body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);
}

class _Phone {
  final store = _SecureStore();
  final messaging = _Messaging();
  final server = _Server();

  /// A new one each time, as after the app has been closed and opened again.
  AuthRepository app() {
    final api = ApiClient(httpClient: MockClient(server.handle));
    final sessions = SessionStore(storage: store);
    return AuthRepository(
      apiClient: api,
      sessionStore: sessions,
      pushNotifications: PushNotifications(
        apiClient: api,
        sessionStore: sessions,
        messaging: messaging,
      ),
      residentData: _NoResidentData(),
    );
  }

  Future<void> signIn(String who, {AuthRepository? on}) async {
    await (on ?? app()).login(email: '$who@example.com', password: 'password');
    await pumpEventQueue();
  }

  Future<void> signOut() async {
    await app().logout();
    await pumpEventQueue();
  }

  Future<void> reopen() async {
    await app().removeLeftoverPushToken();
    await pumpEventQueue();
  }

  /// Whose notifications reach this phone.
  String? get receivesFor => server.owners[messaging.token];

  void connection(bool up) {
    server.online = up;
    messaging.online = up;
  }
}

void main() {
  late _Phone phone;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = _Phone();
  });

  test('signing in registers the phone', () async {
    await phone.signIn('asha');

    expect(phone.receivesFor, 'asha');
  });

  test('signing out tells the server and deletes the token on the phone', () async {
    await phone.signIn('asha');

    await phone.signOut();

    expect(phone.messaging.token, isNull);
    expect(phone.server.owners, isEmpty);
    expect(phone.server.asked, contains('DELETE /api/notification/v1/device-tokens'));
  });

  test('the token stops working even when the server was not told', () async {
    await phone.signIn('asha');
    phone.server.online = false;

    await phone.signOut();

    expect(phone.server.owners, {'token-1': 'asha'});
    expect(phone.messaging.token, isNull);
  });

  test('signing out does not wait for the server or for Firebase', () async {
    await phone.signIn('asha');
    phone.server.holdEverything = Completer<void>();
    phone.messaging.holdDelete = Completer<void>();
    final auth = phone.app();

    await auth.logout().timeout(const Duration(seconds: 1));

    expect(await auth.storedSession(), isNull);
    phone.server.holdEverything!.complete();
    phone.messaging.holdDelete!.complete();
    await pumpEventQueue();
    expect(phone.messaging.token, isNull);
  });

  test('a deletion with no connection is done when the app is next opened', () async {
    await phone.signIn('asha');
    phone.connection(false);
    await phone.signOut();
    expect(phone.messaging.token, 'token-1');

    await phone.reopen();
    expect(phone.messaging.token, 'token-1', reason: 'still no connection');

    phone.connection(true);
    await phone.reopen();
    expect(phone.messaging.token, isNull);

    await phone.reopen();
    expect(phone.messaging.deletions, 1, reason: 'nothing is owed any more');
  });

  test('a deletion the app was closed before making is done at the next start', () async {
    await phone.signIn('asha');
    // Signed out, and closed before anything else happened.
    phone.store.values.clear();

    await phone.reopen();

    expect(phone.messaging.token, isNull);
  });

  test('coming back to the app while signed in keeps the token', () async {
    await phone.signIn('asha');

    await phone.reopen();

    expect(phone.receivesFor, 'asha');
    expect(phone.messaging.deletions, 0);
  });

  test('a refused refresh token deletes the token too', () async {
    await phone.signIn('asha');
    phone.store.values['pavio.access_token_expires_at'] = DateTime(2000).toIso8601String();
    phone.server.refreshStatus = 401;

    expect(await phone.app().currentSession(), isNull);
    await pumpEventQueue();

    expect(phone.messaging.token, isNull);
  });

  test('a start of the app registers a signed-in resident again', () async {
    await phone.signIn('asha');
    phone.server.owners.clear();

    await phone.app().registerPush();

    expect(phone.receivesFor, 'asha');
  });

  group('a sign-out while the registration is still on its way', () {
    test('waiting on the permission prompt: nothing is registered', () async {
      phone.messaging.holdPermission = Completer<void>();
      await phone.signIn('asha');

      await phone.signOut();
      phone.messaging.holdPermission!.complete();
      await pumpEventQueue();

      expect(phone.server.asked, isNot(contains('POST /api/notification/v1/device-tokens')));
      expect(phone.messaging.token, isNull);
    });

    test('waiting on Firebase for the token: nothing is registered', () async {
      phone.messaging.holdToken = Completer<void>();
      await phone.signIn('asha');

      await phone.signOut();
      phone.messaging.holdToken!.complete();
      await pumpEventQueue();

      expect(phone.server.asked, isNot(contains('POST /api/notification/v1/device-tokens')));
      expect(phone.messaging.token, isNull);
    });

    test('waiting on the server: the token is deleted after it', () async {
      phone.server.holdRegister = Completer<void>();
      await phone.signIn('asha');

      await phone.signOut();
      expect(phone.messaging.token, 'token-1', reason: 'the deletion waits its turn');
      phone.server.holdRegister!.complete();
      await pumpEventQueue();

      expect(phone.messaging.token, isNull);
    });
  });

  group('the next sign-in keeps its token', () {
    test('when the last deletion is slow', () async {
      await phone.signIn('asha');
      phone.messaging.holdDelete = Completer<void>();
      await phone.signOut();

      await phone.signIn('bina');
      phone.messaging.holdDelete!.complete();
      await pumpEventQueue();

      expect(phone.messaging.token, 'token-2');
      expect(phone.receivesFor, 'bina');
    });

    test('when a retry is still running as they sign in', () async {
      await phone.signIn('asha');
      phone.connection(false);
      await phone.signOut();
      phone.connection(true);
      phone.messaging.holdDelete = Completer<void>();
      unawaited(phone.app().removeLeftoverPushToken());
      await pumpEventQueue();

      await phone.signIn('bina');
      phone.messaging.holdDelete!.complete();
      await pumpEventQueue();

      expect(phone.receivesFor, 'bina');
      expect(phone.messaging.deletions, 1);
    });

    test('when the deletion was still owed: the old token goes first', () async {
      await phone.signIn('asha');
      phone.connection(false);
      await phone.signOut();
      phone.connection(true);

      await phone.signIn('bina');
      await phone.reopen();

      expect(phone.messaging.token, 'token-2');
      expect(phone.receivesFor, 'bina');
    });

    test('when the token still cannot be deleted: the server moves it to them', () async {
      await phone.signIn('asha');
      phone.connection(false);
      await phone.signOut();
      // The server can be reached; Firebase cannot.
      phone.server.online = true;

      await phone.signIn('bina');
      expect(phone.receivesFor, 'bina');

      phone.messaging.online = true;
      await phone.reopen();
      await phone.app().registerPush();

      expect(phone.receivesFor, 'bina');
      expect(phone.messaging.deletions, 0);
    });

    test('when the same resident signs in again before the deletion ran', () async {
      await phone.signIn('asha');
      final late = phone.messaging.holdReady = Completer<void>();
      await phone.signOut();
      phone.messaging.holdReady = null;

      await phone.signIn('asha');
      late.complete();
      await pumpEventQueue();

      expect(phone.messaging.deletions, 0);
      expect(phone.messaging.token, 'token-1');
      expect(phone.receivesFor, 'asha');
    });

    test('when the same resident is back and not yet registered again', () async {
      await phone.signIn('asha');
      final late = phone.messaging.holdReady = Completer<void>();
      await phone.signOut();
      phone.messaging.holdReady = null;
      // The retry gets there first, so nothing is noted any more.
      await phone.reopen();
      expect(phone.messaging.deletions, 1);

      phone.messaging.holdPermission = Completer<void>();
      await phone.signIn('asha');
      late.complete();
      await pumpEventQueue();

      expect(phone.messaging.deletions, 1);
      phone.messaging.holdPermission!.complete();
      await pumpEventQueue();
      expect(phone.receivesFor, 'asha');
    });

    test('when they have registered before the last deletion runs', () async {
      await phone.signIn('asha');
      final late = phone.messaging.holdReady = Completer<void>();
      await phone.signOut();
      phone.messaging.holdReady = null;

      await phone.signIn('bina');
      late.complete();
      await pumpEventQueue();

      expect(phone.messaging.deletions, 1, reason: "asha's token only");
      expect(phone.messaging.token, 'token-2');
      expect(phone.receivesFor, 'bina');
    });

    test('when the same resident signs in again while the deletion is running', () async {
      await phone.signIn('asha');
      phone.messaging.holdToken = Completer<void>();
      await phone.signOut();

      await phone.signIn('asha');
      phone.messaging.holdToken!.complete();
      await pumpEventQueue();

      expect(phone.receivesFor, 'asha');
    });
  });

  test('declining notifications still deletes the token left by another resident', () async {
    await phone.signIn('asha');
    phone.connection(false);
    await phone.signOut();
    phone.connection(true);
    phone.messaging.permitted = false;

    await phone.signIn('bina');

    expect(phone.messaging.token, isNull);
  });

  testWidgets('coming back to the app on the sign-in screen retries the deletion', (tester) async {
    // Outside the test's clock, which does not move on its own.
    await tester.runAsync(() async {
      await phone.signIn('asha');
      phone.connection(false);
      await phone.signOut();
    });
    await tester.pumpWidget(PavioTenantApp(authRepository: phone.app()));
    await tester.pumpAndSettle();
    expect(phone.messaging.token, 'token-1');

    phone.connection(true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(phone.messaging.token, isNull);
  });

  testWidgets('opening the app with nobody signed in retries the deletion', (tester) async {
    SharedPreferences.setMockInitialValues({'pavio.push.registered_for': 'asha'});
    phone.messaging.token = 'token-1';

    await tester.pumpWidget(PavioTenantApp(authRepository: phone.app()));
    await tester.pumpAndSettle();

    expect(phone.messaging.token, isNull);
  });

  test('a phone with nothing noted still owes the deletion after an offline sign-out', () async {
    await phone.signIn('asha');
    // As on a phone registered by a version of the app that noted nothing.
    await (await SharedPreferences.getInstance()).remove('pavio.push.registered_for');
    phone.connection(false);
    await phone.signOut();

    phone.connection(true);
    await phone.reopen();

    expect(phone.messaging.token, isNull);
  });

  test('a registration that got no answer is still deleted later', () async {
    phone.server.loseRegisterAnswer = true;
    await phone.signIn('asha');
    expect(phone.receivesFor, 'asha');

    // The session goes without a sign-out, which would have noted it too.
    phone.store.values.clear();
    await phone.reopen();

    expect(phone.messaging.token, isNull);
  });

  // Last, as a turn that never ends would hold up every test after it.
  testWidgets('a server that never answers does not hold up the deletion', (tester) async {
    final answer = phone.server.holdRegister = Completer<void>();
    unawaited(phone.signIn('asha'));
    await tester.pump();
    unawaited(phone.signOut());
    await tester.pump();
    expect(phone.messaging.token, 'token-1', reason: 'the deletion waits its turn');

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();

    expect(phone.messaging.token, isNull);
    answer.complete();
    await tester.pump();
  });
}
