import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/home/home_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';
import 'home_fixtures.dart';

const _codes = ['ml', 'ta', 'hi', 'te'];

/// What people or the server wrote, plus the words the meal and slot helpers (another part of
/// the app) put on a time.
final _data = <Pattern>[
  'amit@example.com',
  'Amit',
  'Washing machine',
  'Machine 2',
  'Idli and chutney',
  'Rice, sambar and thoran',
  'Chapati and dal',
  'Breakfast',
  'Lunch',
  'Dinner',
  'Ironing',
  'Today',
  'Tomorrow',
  // Hindi, Tamil and others write the half of the day this way.
  RegExp(r'\b(AM|PM|am|pm)\b'),
];

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// HomeScreen on the fixtures' server, without their English-only app around it.
Future<Widget> _home(HomeServer server, {bool tokenExpired = false}) async {
  final app = await server.app(tokenExpired: tokenExpired) as MaterialApp;
  return Theme(data: PavioTheme.light(), child: app.home!);
}

Future<void> _show(WidgetTester tester, Widget screen, String code) async {
  await tester.pumpWidget(const SizedBox());
  await pumpInLanguage(tester, screen, code);
}

/// Looks at every part of the screen, a phone's height at a time.
Future<void> _expectNoEnglish(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(list).position;
  position.jumpTo(0);
  await tester.pump();
  while (true) {
    expect(latinLeftovers(tester, data: _data), isEmpty);
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + 300).clamp(0, position.maxScrollExtent).toDouble(),
    );
    await tester.pump();
  }
  position.jumpTo(0);
  await tester.pump();
}

/// A resident who has signed up and is not connected. [me] answers the connection check.
Future<Widget> _unconnected({
  String? email,
  required Future<http.Response> Function() me,
}) async {
  final store = _Store();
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
      'connected': false,
      'email': ?email,
    }),
  );
  final client = MockClient((request) async {
    if (request.url.path.endsWith('/auth/v1/refresh')) {
      return _json({
        'access_token': 'new-access',
        'refresh_token': 'new-refresh',
        'expires_at': DateTime.now()
            .add(const Duration(minutes: 30))
            .toIso8601String(),
      });
    }
    if (request.url.path.endsWith('/auth/v1/tenant/me')) return me();
    return _json({});
  });
  return Theme(
    data: PavioTheme.light(),
    child: HomeScreen(
      authRepository: AuthRepository(
        apiClient: ApiClient(httpClient: client),
        sessionStore: SessionStore(storage: store),
      ),
    ),
  );
}

http.Response _json(Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json'},
);

http.Response _me({required bool connected, String? email}) => _json({
  'user_id': 'account-1',
  'email': ?email,
  'name': 'Amit Kumar',
  'role': 'tenant',
  'connected': connected,
  if (connected) 'org_id': 'org-1',
  if (connected) 'property_id': 'prop-1',
  if (connected) 'tenant_id': 'tenant-1',
});

class _Store implements SecureStore {
  final _values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

void main() {
  final connected = <String, HomeServer Function()>{
    'rent due, a signed lease ending soon, laundry ready': () =>
        HomeServer(leaseEnds: '2027-01-30', orderStatus: 'ready', documents: 2),
    'overdue, two bills, a lease to sign, drop off today': () => HomeServer(
      dueDate: '2027-01-05',
      bills: 2,
      leaseStatus: 'draft',
      orderStatus: 'requested',
      dropOffDate: '2027-01-09',
      documents: 1,
      complaints: 2,
    ),
    'due today, a lease ending today, a machine in use': () => HomeServer(
      dueDate: '2027-01-09',
      leaseEnds: '2027-01-09',
      bookingStatus: 'in_use',
      orderStatus: 'in_progress',
      readyAt: '2027-01-09T09:00:00.000Z',
      complaints: 0,
    ),
    'paid up, a lease ending tomorrow, a booking ready to start': () =>
        HomeServer(totalDue: 0, leaseEnds: '2027-01-10', canStart: true),
    'no food or amenities, a terminated lease': () =>
        HomeServer(food: false, amenities: false, leaseStatus: 'terminated'),
  };

  for (final code in _codes) {
    for (final MapEntry(key: name, value: server) in connected.entries) {
      testWidgets('$code: $name', (tester) async {
        _phone(tester);
        await _show(tester, await _home(server()), code);
        await tester.pumpAndSettle();
        await _expectNoEnglish(tester);
      });
    }

    testWidgets('$code: checking the rent, and the rent not loading', (
      tester,
    ) async {
      _phone(tester);
      final server = HomeServer(rentDown: true)..hold = Completer<void>();
      await _show(tester, await _home(server), code);
      await tester.pump();
      await tester.pump();
      expect(latinLeftovers(tester, data: _data), isEmpty);

      server.hold!.complete();
      await tester.pumpAndSettle();
      await _expectNoEnglish(tester);
    });

    testWidgets('$code: the kept copy, while updating and when it cannot', (
      tester,
    ) async {
      _phone(tester);
      final server = HomeServer();
      await _show(tester, await _home(server), code);
      await tester.pumpAndSettle();

      server.hold = Completer<void>();
      await _show(tester, await _home(server), code);
      await tester.pump();
      await tester.pump();
      await _expectNoEnglish(tester);
      server.hold!.complete();
      await tester.pumpAndSettle();

      server
        ..hold = null
        ..offline = true;
      await _show(tester, await _home(server), code);
      await tester.pumpAndSettle();
      await _expectNoEnglish(tester);
    });

    for (final email in ['amit@example.com', null]) {
      testWidgets('$code: not connected yet, ${email ?? 'no email'}', (
        tester,
      ) async {
        _phone(tester);
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        var answer = () async => _me(connected: false, email: email);
        await _show(
          tester,
          await _unconnected(email: email, me: () => answer()),
          code,
        );
        await tester.pumpAndSettle();
        await _expectNoEnglish(tester);
        final l10n = lookupAppLocalizations(Locale(code));

        Future<void> say(Finder button, String message) async {
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text(message), findsOneWidget);
          expect(latinLeftovers(tester, data: _data), isEmpty);
          tester
              .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
              .removeCurrentSnackBar();
          await tester.pumpAndSettle();
        }

        if (email != null) {
          await say(find.text(l10n.homeCopyEmail), l10n.homeEmailCopied);
        }
        final check = find.text(l10n.homeCheckAgain);
        await say(check, l10n.homeNotConnectedYet);
        answer = () async => throw http.ClientException('offline');
        await say(check, l10n.homeConnectionCheckFailed);
        answer = () async => _me(connected: true, email: email);
        await say(check, l10n.homeConnected);
      });
    }
  }

  testWidgets('a new language shows on Home at once, without asking again', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer(leaseEnds: '2027-01-30', orderStatus: 'ready');
    final home = await _home(server);
    addTearDown(AppLanguage.instance.reset);
    // As PavioTenantApp builds it.
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: AppLanguage.instance,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coming up'), findsOneWidget);
    final asked = server.requests.length;

    for (final code in _codes) {
      AppLanguage.instance.value = Locale(code);
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(Locale(code));
      expect(find.text(l10n.homeComingUp), findsOneWidget);
      expect(find.text(l10n.homeReadyToCollect('Ironing')), findsOneWidget);
      expect(find.text(l10n.homeLeaseEndsInDays(21)), findsOneWidget);
      await _expectNoEnglish(tester);
    }
    expect(server.requests.length, asked);
  });

  testWidgets('what was kept in English is drawn in the new language', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer(leaseEnds: '2027-01-30', orderStatus: 'ready');
    await _show(tester, await _home(server), 'en');
    await tester.pumpAndSettle();

    // Only the saved copy can be on screen: the server does not answer.
    server.hold = Completer<void>();
    await _show(tester, await _home(server), 'ta');
    await tester.pump();
    await tester.pump();
    final l10n = lookupAppLocalizations(const Locale('ta'));
    expect(find.text(l10n.homeUpdating), findsOneWidget);
    expect(find.text(l10n.homeReadyToCollect('Ironing')), findsOneWidget);
    await _expectNoEnglish(tester);
    server.hold!.complete();
    await tester.pumpAndSettle();
  });
}
