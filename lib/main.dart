import 'dart:async' show unawaited;
import 'package:material_ui/material_ui.dart';
import 'l10n/l10n.dart';
import 'core/push_notifications.dart';
import 'core/session_store.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'theme/pavio_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Before the first frame, so a person who chose a language never sees a flash of English.
  await AppLanguage.instance.load();
  runApp(const PavioTenantApp());
}

class PavioTenantApp extends StatelessWidget {
  const PavioTenantApp({super.key, this.authRepository});

  /// For tests; the app makes its own.
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.instance,
      builder: (context, locale, _) => MaterialApp(
        title: 'Pavio',
        theme: PavioTheme.light(language: locale.languageCode),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        // Built-in widgets (date pickers, tooltips) come from material_ui's own translations, which
        // are not the ones in AppLocalizations.localizationsDelegates.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: _SessionGate(authRepository),
      ),
    );
  }
}

/// Decides between sign-in and Home from the session saved on the phone, without the
/// network, so a renter who is already signed in never sees the login screen, whether
/// their access token is good, has run out, or cannot be renewed right now (no signal,
/// or a service down). Home gets a working token itself, and draws what it kept while it
/// waits; if the session has truly ended it sends the renter to sign in.
class _SessionGate extends StatefulWidget {
  const _SessionGate(this.authRepository);

  final AuthRepository? authRepository;

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final Future<Session?> _stored = _auth.storedSession();

  @override
  void initState() {
    super.initState();
    // Re-registers on every cold start with an existing session (not just right
    // after login/signup) — the app's FCM token can rotate independently of the
    // Pavio session, so this is how a rotated token gets picked back up.
    _stored.then((session) {
      // Removes copies left by an earlier version of the app, or by a sign-out that the
      // app was closed in the middle of.
      unawaited(_auth.purgeSavedData(keep: session?.user.userId));
      if (session != null) unawaited(_registerPush());
    }, onError: (_) {});
  }

  /// Best effort, like every push call: waits for a token that works, and gives up quietly
  /// when there is none (offline, or the session has ended).
  Future<void> _registerPush() async {
    try {
      final session = await _auth.currentSession();
      if (session != null) {
        await PushNotifications().register(session.accessToken);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _stored,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final session = snapshot.data;
        if (session == null) return LoginScreen(authRepository: _auth);
        return HomeScreen(authRepository: _auth);
      },
    );
  }
}
