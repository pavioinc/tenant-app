import 'dart:async' show unawaited;
import '../../core/api_client.dart';
import '../../core/push_notifications.dart';
import '../../core/resident_data.dart';
import '../../core/session_store.dart';

/// Renters sign up directly with full name/email/password — a general Pavio platform
/// account, not gated behind a pre-existing `tenants` row (see auth-service's
/// tenantAuth.ts "tenant_accounts vs. tenants" reasoning). A fresh signup is
/// "unconnected" until a property manager adds this same email via tenant-service, at
/// which point [TenantUser.connected] flips to true. Connection status is never cached
/// beyond what's in the current session — [refreshConnectionStatus] is how the app picks
/// up a manager having linked the renter in the meantime.
class AuthRepository {
  AuthRepository({ApiClient? apiClient, SessionStore? sessionStore, PushNotifications? pushNotifications, ResidentData? residentData})
    : _api = apiClient ?? ApiClient(),
      _sessions = sessionStore ?? SessionStore(),
      _push = pushNotifications ?? PushNotifications(apiClient: apiClient, sessionStore: sessionStore),
      _residentData = residentData ?? const ResidentData();

  final ApiClient _api;
  final SessionStore _sessions;
  final PushNotifications _push;
  final ResidentData _residentData;

  Future<Session> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? birthdate,
  }) async {
    final body = await _api.post('/api/auth/v1/tenant/signup', {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'password': password,
      'birthdate': ?birthdate,
    });
    final session = await _saveSession(body);
    // Fire-and-forget — a push-registration failure (declined permission, no Firebase
    // project configured yet) must never block or fail signup/login itself.
    unawaited(_push.register(session));
    return session;
  }

  Future<Session> login({required String email, required String password}) async {
    final body = await _api.post('/api/auth/v1/tenant/login', {'email': email, 'password': password});
    final session = await _saveSession(body);
    unawaited(_push.register(session));
    return session;
  }

  Future<Session> _saveSession(Map<String, dynamic> body) async {
    final session = Session(
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String,
      user: TenantUser.fromJson(body['user'] as Map<String, dynamic>),
      accessTokenExpiresAt: DateTime.parse(body['expires_at'] as String),
    );
    ResidentData.sessionStarted(session.user.userId);
    await _sessions.save(session);
    // Someone else may have been signed in here without ever signing out.
    unawaited(purgeSavedData(keep: session.user.userId));
    return session;
  }

  /// Removes what the phone keeps for anyone but [keep]; with no [keep], for everyone.
  /// Never throws: signing in, signing out and starting the app do not depend on it.
  Future<void> purgeSavedData({String? keep}) async {
    try {
      await _residentData.purge(keep: keep);
    } catch (_) {}
  }

  /// For a start of the app with a session already saved: waits for a token that works, and
  /// gives up quietly when there is none (offline, or the session has ended).
  Future<void> registerPush() async {
    try {
      final session = await currentSession();
      if (session != null) await _push.register(session);
    } catch (_) {}
  }

  /// For a start or a return to the app: see [PushNotifications.removeLeftoverToken].
  Future<void> removeLeftoverPushToken() => _push.removeLeftoverToken();

  Future<Session?>? _refreshInFlight;

  /// The one method every screen calls before making its own API requests — this is
  /// where access-token expiry is handled for the whole app, not per-screen. Access
  /// tokens live 30 minutes (auth-service's ACCESS_TOKEN_TTL_SECONDS); before this
  /// existed, every screen just read whatever token secure storage had and sent it
  /// as-is, so any session older than 30 minutes surfaced "jwt expired" from
  /// api-gateway's JWT verification on essentially every request (the real bug this
  /// fixes — see auth-service's jwt.ts / api-gateway's requireAuth). A session with no
  /// recorded expiry (saved before this field existed) is treated as needing a refresh
  /// too, not as "assume still valid" — the whole point is to heal already-broken
  /// sessions, not just protect new ones. Concurrent callers during the same expiry
  /// window share one in-flight refresh via [_refreshInFlight] rather than each
  /// triggering their own — `/refresh` rotates the refresh token itself, so two
  /// simultaneous calls would make the second one fail with an "already used" refresh
  /// token if they weren't deduped.
  /// The session as it was saved, with no network and no refresh, even if its access
  /// token has run out. For deciding what to draw (sign-in or Home) the moment the app
  /// opens; anything that calls the API must use [currentSession] for a token that works.
  Future<Session?> storedSession() => _sessions.read();

  Future<Session?> currentSession() async {
    final session = await _sessions.read();
    if (session == null) return null;
    if (_isFresh(session)) return session;
    return _refreshInFlight ??= _refreshStaleSession(session).whenComplete(() => _refreshInFlight = null);
  }

  bool _isFresh(Session session) {
    final expiresAt = session.accessTokenExpiresAt;
    if (expiresAt == null) return false;
    return DateTime.now().isBefore(expiresAt.subtract(const Duration(seconds: 30)));
  }

  Future<Session?> _refreshStaleSession(Session stale) async {
    try {
      return await _rotate(stale);
    } on _SessionReplaced {
      return _sessions.read();
    } on ApiException catch (e) {
      // Only a verdict on the refresh token itself ends the session: auth-service
      // answers 401 for one that is invalid, expired or already used, 403 for an account
      // it will not refresh, 400 for a malformed request. Anything else (a 502/503 from
      // the gateway while a service is down, a 429, a timeout) says nothing about the
      // session, so it propagates like a lost connection and the resident stays signed in.
      if (e.statusCode != 400 && e.statusCode != 401 && e.statusCode != 403) rethrow;
      // The session is genuinely gone (past its 7-day TTL, revoked or reused). Clear it
      // so callers' existing "no active session" handling takes over, instead of
      // retrying forever with tokens that will never work, and remove what was saved for
      // that resident.
      final now = await _sessions.read();
      // The refused token is no longer the saved one (signed out, or signed in again
      // meanwhile), so the answer says nothing about the session there is now.
      if (now == null || now.refreshToken != stale.refreshToken) return now;
      if (!await _sessions.clearIf(stale.refreshToken)) return _sessions.read();
      ResidentData.sessionEnded(now.user.userId);
      unawaited(purgeSavedData());
      // The server is not asked to forget the token: nothing is left to ask it with.
      unawaited(_push.sessionEnding(now.user.userId).then((_) => _push.removeLeftoverToken()));
      return null;
    }
    // Any other exception (connectivity failure mid-refresh) intentionally
    // propagates, leaving the stale session in storage untouched — same as this
    // app's existing offline-handling convention, a network hiccup shouldn't force
    // a real logout.
  }

  /// Calls POST /refresh and persists the new token pair against the *current*
  /// session's user — does not re-check connection status (that needs a follow-up
  /// GET /tenant/me, since /refresh alone only returns tokens). See
  /// [refreshConnectionStatus] for the version that also does that.
  Future<Session> rotateTokens() async {
    final current = await _sessions.read();
    if (current == null) {
      throw StateError('no active session to refresh');
    }
    return _rotate(current);
  }

  Future<Session> _rotate(Session current) async {
    final refreshed = await _api.post('/api/auth/v1/refresh', {'refresh_token': current.refreshToken});
    final session = Session(
      accessToken: refreshed['access_token'] as String,
      refreshToken: refreshed['refresh_token'] as String,
      user: current.user,
      accessTokenExpiresAt: DateTime.parse(refreshed['expires_at'] as String),
    );
    await _replace(current.refreshToken, session);
    return session;
  }

  /// Rotates the refresh token (which re-checks the connection fresh server-side, see
  /// auth-service's tokens.ts /refresh handler) and then reads the up-to-date profile via
  /// GET /tenant/me — /refresh alone only returns a token pair, not `connected`/org/
  /// property/tenant fields. Call this from the home screen's "check connection" action
  /// and on app resume, since the backend never pushes this — the client has to ask.
  Future<Session> refreshConnectionStatus() async {
    final rotated = await rotateTokens();
    final me = await _api.get('/api/auth/v1/tenant/me', token: rotated.accessToken);
    final session = Session(
      accessToken: rotated.accessToken,
      refreshToken: rotated.refreshToken,
      user: TenantUser.fromJson(me),
      accessTokenExpiresAt: rotated.accessTokenExpiresAt,
    );
    await _replace(rotated.refreshToken, session);
    return session;
  }

  /// An answer that arrives after sign-out, or after another sign-in, must not put the
  /// old session back.
  Future<void> _replace(String refreshToken, Session session) async {
    if (!await _sessions.replace(refreshToken, session)) throw _SessionReplaced();
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final session = await currentSession();
    if (session == null) throw StateError('no active session');
    await _api.patch(
      '/api/auth/v1/tenant/password',
      {'current_password': currentPassword, 'new_password': newPassword},
      token: session.accessToken,
    );
  }

  /// Public (no session) — auth-service always responds the same way whether or not the
  /// email matches an account, so there's nothing meaningful to return here beyond "the
  /// request went through." See auth-service/src/routes/tenantAuth.ts's POST
  /// /password/forgot for the enumeration-resistance reasoning.
  Future<void> requestPasswordReset(String email) async {
    await _api.post('/api/auth/v1/tenant/password/forgot', {'email': email});
  }

  /// Public (no session) — [token] is the code from the reset email
  /// (auth-service mints it in POST /password/forgot, single-use, time-limited).
  Future<void> resetPassword({required String token, required String newPassword}) async {
    await _api.post('/api/auth/v1/tenant/password/reset', {'token': token, 'new_password': newPassword});
  }

  /// Returns as soon as the phone is signed out: nothing here waits on the network.
  Future<void> logout() async {
    Session? session;
    try {
      session = await _sessions.read();
    } catch (_) {
      // A session that cannot be read is still cleared below.
    }
    if (session != null) {
      ResidentData.sessionEnded(session.user.userId);
      await _push.sessionEnding(session.user.userId);
    }
    // The phone is signed out first, so that closing the app while the server is being
    // told leaves nobody signed in.
    await _sessions.clear();
    // Not waited for: signing out must never depend on it. Each resident's copies are
    // kept apart anyway, and the app purges again when it starts.
    unawaited(purgeSavedData());
    if (session == null) {
      unawaited(_push.removeLeftoverToken());
      return;
    }
    unawaited(_push.unregister(session));
    unawaited(_tellServerSignedOut(session.refreshToken));
  }

  Future<void> _tellServerSignedOut(String refreshToken) async {
    try {
      await _api.post('/api/auth/v1/logout', {'refresh_token': refreshToken});
    } catch (_) {
      // Best-effort — the local session is already gone, same rationale as
      // owner-dashboard's AccountMenu.onLogout.
    }
  }
}

/// The saved session changed while a request for it was on its way.
class _SessionReplaced extends StateError {
  _SessionReplaced() : super('the session has changed');
}
