import 'dart:async' show Completer;
import 'dart:io' show Platform;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';
import 'session_store.dart';

/// What [PushNotifications] needs from Firebase Cloud Messaging, so that tests can stand
/// in for it.
abstract class PushMessaging {
  /// False where Firebase is not configured.
  Future<bool> ready();

  /// False when the person has declined notifications.
  Future<bool> requestPermission();

  Future<String?> getToken();

  /// Makes the phone's token stop working. Needs a connection, and throws without one.
  Future<void> deleteToken();
}

class FirebasePushMessaging implements PushMessaging {
  const FirebasePushMessaging();

  static bool? _firebaseReady;

  @override
  Future<bool> ready() async {
    if (_firebaseReady != null) return _firebaseReady!;
    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
    } catch (_) {
      _firebaseReady = false;
    }
    return _firebaseReady!;
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    return settings.authorizationStatus != AuthorizationStatus.denied;
  }

  @override
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  Future<void> deleteToken() => FirebaseMessaging.instance.deleteToken();
}

/// Requests push permission, registers this device's FCM token with
/// notification-service, and removes it when the resident's session ends — see
/// notification-service/src/routes/deviceTokens.ts.
///
/// Telling the server is not enough on its own, as it cannot be told without a
/// connection to it: the token is also deleted on the phone, which makes the server's
/// copy stop working. The phone notes whose resident the token was registered for until
/// that deletion succeeds, and tries again when the app next starts or comes back with
/// nobody signed in.
///
/// Registering and deleting take turns, and each looks at who is signed in when its turn
/// comes, so that a late registration does nothing after a sign-out and a late deletion
/// leaves the token of a newer sign-in alone.
///
/// Firebase isn't configured in every environment (no google-services.json /
/// GoogleService-Info.plist until a real Firebase project is set up — see
/// tenant-app/README.md's "Push notifications" section for the one-time setup this
/// needs). Every method here is best-effort: it must never throw into a caller on the
/// login/signup/logout path, since push is a supplementary channel, not a requirement to
/// use the app. It is not a promise of another channel: WhatsApp/SMS rent-due reminders
/// depend on the property's plan.
class PushNotifications {
  PushNotifications({
    ApiClient? apiClient,
    SessionStore? sessionStore,
    PushMessaging? messaging,
    this.serverTimeout = const Duration(seconds: 15),
  }) : _api = apiClient ?? ApiClient(),
       _sessions = sessionStore ?? SessionStore(),
       _messaging = messaging ?? const FirebasePushMessaging();

  final ApiClient _api;
  final SessionStore _sessions;
  final PushMessaging _messaging;

  /// How long a turn waits for notification-service before the next one may go.
  final Duration serverTimeout;

  /// The id of the resident the phone's token may be registered for. There until the token
  /// is deleted. Not under the saved copies' prefix, so purging them leaves it (see
  /// resident_data.dart).
  static const _registeredForKey = 'pavio.push.registered_for';

  static const _path = '/api/notification/v1/device-tokens';

  /// Set while a turn is under way. Shared by all instances, as in [SessionStore].
  static Future<void>? _busy;

  static Future<void> _inTurn(Future<void> Function() change) async {
    while (_busy != null) {
      await _busy;
    }
    final done = Completer<void>();
    _busy = done.future;
    try {
      await change();
    } finally {
      _busy = null;
      done.complete();
    }
  }

  String get _platform => !kIsWeb && Platform.isIOS ? 'ios' : 'android';

  /// Call after a successful login/signup, and again on app relaunch with an existing
  /// session (see main.dart) — safe to call repeatedly, the backend upserts by token
  /// (see deviceTokens.ts). No-ops quietly if Firebase isn't configured yet, the user
  /// declines the permission prompt, or [session]'s resident has since signed out.
  Future<void> register(Session session) async {
    final resident = session.user.userId;
    try {
      if (!await _messaging.ready()) return;
      // A token left from another resident is deleted first, so that this one gets a new
      // token. Done whatever the answer to the permission prompt.
      await _inTurn(() async {
        if (await _signedIn() != resident) return;
        final registeredFor = await _registeredFor();
        if (registeredFor != null && registeredFor != resident) {
          await _deleteToken();
        }
      });
      // Outside the turns: the prompt stays up until it is answered.
      if (!await _messaging.requestPermission()) return;
      await _inTurn(() async {
        if (await _signedIn() != resident) return;
        final token = await _messaging.getToken();
        if (token == null || await _signedIn() != resident) return;
        final before = await _registeredFor();
        // Noted before asking: the request can arrive even if no answer comes back.
        if (before == null) await _noteRegisteredFor(resident);
        await _api
            .post(_path, {
              'fcm_token': token,
              'platform': _platform,
            }, token: session.accessToken)
            .timeout(serverTimeout);
        // The server moves the token to this resident only once it has the request.
        if (before != resident) await _noteRegisteredFor(resident);
      });
    } catch (_) {
      // Best-effort — see class doc comment.
    }
  }

  /// Call before [residentId]'s session is cleared, so that the token is still known to
  /// need deleting if the app is closed before that happens. Local only.
  Future<void> sessionEnding(String residentId) async {
    if (await _registeredFor() == null) await _noteRegisteredFor(residentId);
  }

  /// Call on sign-out, once the session is cleared: deletes the token on the phone and
  /// asks the server to forget it.
  Future<void> unregister(Session session) async {
    final resident = session.user.userId;
    try {
      if (!await _messaging.ready()) return;
      await _inTurn(() async {
        final current = await _signedIn();
        // Signed in again meanwhile: the token is theirs now.
        if (current == resident) return;
        if (current != null && await _registeredFor() == current) return;
        String? token;
        try {
          token = await _messaging.getToken();
        } catch (_) {}
        await Future.wait([
          _deleteToken(),
          if (token != null) _tellServer(session.accessToken, token),
        ]);
      });
    } catch (_) {
      // Best-effort — see class doc comment.
    }
  }

  /// Deletes a token still noted although nobody is signed in: the deletion failed (no
  /// connection), the app was closed before it ran, or the session ended some other way.
  /// Does nothing while someone is signed in, as [register] sees to that.
  Future<void> removeLeftoverToken() async {
    try {
      if (await _registeredFor() == null) return;
      if (!await _messaging.ready()) return;
      await _inTurn(() async {
        if (await _signedIn() != null) return;
        if (await _registeredFor() != null) await _deleteToken();
      });
    } catch (_) {
      // Best-effort — see class doc comment.
    }
  }

  Future<String?> _signedIn() async => (await _sessions.read())?.user.userId;

  Future<void> _deleteToken() async {
    try {
      await _messaging.deleteToken();
    } catch (_) {
      return; // Stays noted, to be tried again.
    }
    await _forgetRegisteredFor();
  }

  Future<void> _tellServer(String accessToken, String token) async {
    try {
      await _api
          .delete(_path, token: accessToken, body: {'fcm_token': token})
          .timeout(serverTimeout);
    } catch (_) {}
  }

  static Future<String?> _registeredFor() async {
    try {
      return (await SharedPreferences.getInstance()).getString(
        _registeredForKey,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> _noteRegisteredFor(String residentId) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _registeredForKey,
        residentId,
      );
    } catch (_) {}
  }

  static Future<void> _forgetRegisteredFor() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_registeredForKey);
    } catch (_) {}
  }
}
