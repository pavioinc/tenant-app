import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/guests/guests_repository.dart';
import 'package:pavio_tenant_app/features/guests/guests_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';

const _codes = ['ml', 'ta', 'hi', 'te'];

/// What people or the server wrote.
final _data = <Pattern>[
  'Priya Friend',
  'PF',
  'Brings lunch',
  'Guest has already arrived',
  'Too many guests',
  // Hindi and others write the half of the day this way.
  RegExp(r'\b(AM|PM|am|pm)\b'),
];

class _Store implements SecureStore, CacheStore {
  final _values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<Widget> _screen(http.Client client, {CacheStore? cache}) async {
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
      'connected': true,
    }),
  );
  return Theme(
    data: PavioTheme.light(),
    child: GuestsScreen(
      authRepository: AuthRepository(
        sessionStore: SessionStore(storage: store),
      ),
      guestsRepository: GuestsRepository(
        apiClient: ApiClient(httpClient: client),
      ),
      cacheStore: cache ?? _Store(),
    ),
  );
}

Map<String, Object?> _guest(
  int i, [
  String status = 'expected',
  Map<String, Object?> more = const {},
]) => {
  'guest_id': 'g$i',
  'name': 'Priya Friend',
  'phone': '+91988888888$i',
  'visit_date': '2026-08-20',
  'status': status,
  ...more,
};

void _noEnglish(WidgetTester tester) =>
    expect(latinLeftovers(tester, data: _data), isEmpty);

Future<void> _show(
  WidgetTester tester,
  http.Client client,
  String code, {
  CacheStore? cache,
}) async {
  await tester.pumpWidget(const SizedBox());
  await pumpInLanguage(tester, await _screen(client, cache: cache), code);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
  _noEnglish(tester);
}

void main() {
  for (final code in _codes) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: no guests, and adding one', (tester) async {
      _phone(tester);
      var refused = false;
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          if (refused) {
            return _json({
              'error': 'refused',
              'message': 'Too many guests',
            }, 400);
          }
          throw http.ClientException('down');
        }
        return _json({'guests': []});
      });
      await _show(tester, client, code);
      expect(find.text(l10n.guestsTitle), findsOneWidget);
      expect(find.text(l10n.guestsEmptyTitle), findsOneWidget);
      expect(find.text(l10n.guestsEmptyMessage), findsOneWidget);
      _noEnglish(tester);

      await _tap(tester, find.text(l10n.guestsAddAGuest));
      expect(find.text(l10n.guestsAddTitle), findsWidgets);
      await _tap(tester, find.text(l10n.guestsAdd));
      expect(find.text(l10n.guestsEnterName), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Priya Friend');
      await _tap(tester, find.text(l10n.guestsAdd));
      expect(find.text(l10n.guestsPickDate), findsNWidgets(2));

      await tester.tap(find.text(l10n.guestsPickDate).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(
          MaterialLocalizations.of(
            tester.element(find.byType(DatePickerDialog)),
          ).okButtonLabel,
        ),
      );
      await tester.pumpAndSettle();
      _noEnglish(tester);

      await _tap(tester, find.text(l10n.guestsAdd));
      expect(find.text(l10n.guestsAddFailed), findsOneWidget);

      // What the service says stays as it said it.
      refused = true;
      await _tap(tester, find.text(l10n.guestsAdd));
      expect(find.text('Too many guests'), findsOneWidget);
    });

    testWidgets('$code: every status of a visit', (tester) async {
      _phone(tester);
      // Tall, so that the whole list is built.
      tester.view.physicalSize = const Size(360, 1600);
      await _show(
        tester,
        MockClient(
          (_) async => _json({
            'guests': [
              _guest(1, 'expected', {'notes': 'Brings lunch'}),
              _guest(2, 'arrived', {'arrived_at': '2026-08-20T09:05:00.000Z'}),
              _guest(3, 'arrived'),
              _guest(4, 'departed', {
                'departed_at': '2026-08-20T19:45:00.000Z',
              }),
              _guest(5, 'departed'),
              _guest(6, 'denied'),
            ],
          }),
        ),
        code,
      );
      expect(find.text(l10n.guestsNotArrived), findsOneWidget);
      expect(find.text(l10n.guestsInside), findsOneWidget);
      expect(find.text(l10n.guestsDeparted), findsOneWidget);
      expect(find.text(l10n.guestsDenied), findsOneWidget);
      expect(find.byTooltip(l10n.guestsDelete), findsOneWidget);
      expect(find.text(l10n.guestsAddAGuest), findsOneWidget);
      _noEnglish(tester);
    });

    testWidgets('$code: removing a guest', (tester) async {
      _phone(tester);
      var refused = false;
      await _show(
        tester,
        MockClient((request) async {
          if (request.method == 'DELETE') {
            if (refused) {
              return _json({
                'error': 'refused',
                'message': 'Guest has already arrived',
              }, 409);
            }
            throw http.ClientException('down');
          }
          return _json({
            'guests': [_guest(1)],
          });
        }),
        code,
      );
      await _tap(tester, find.byIcon(Icons.delete_outline));
      expect(find.text(l10n.guestsRemoveTitle), findsOneWidget);
      expect(find.text(l10n.guestsRemoveBody('Priya Friend')), findsOneWidget);
      await _tap(tester, find.text(l10n.commonCancel));

      await _tap(tester, find.byIcon(Icons.delete_outline));
      await _tap(tester, find.text(l10n.guestsRemove));
      expect(find.text(l10n.guestsRemoveFailed), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      refused = true;
      await _tap(tester, find.byIcon(Icons.delete_outline));
      await _tap(tester, find.text(l10n.guestsRemove));
      expect(find.text('Guest has already arrived'), findsOneWidget);
    });

    testWidgets('$code: nothing loading, and saved data', (tester) async {
      _phone(tester);
      final down = MockClient((_) async => throw http.ClientException('down'));
      await _show(tester, down, code);
      expect(find.text(l10n.guestsLoadFailed), findsOneWidget);
      expect(find.text(l10n.guestsTryAgain), findsOneWidget);
      _noEnglish(tester);

      // Narrow, but tall: the shared stale banner gives its message little width beside
      // Retry, which the square test font turns into more lines than a phone would.
      tester.view.physicalSize = const Size(360, 1600);
      final cache = _Store();
      await cache.write(
        'guests',
        jsonEncode({
          'data': [_guest(1)],
          'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
        }),
      );
      await _show(tester, down, code, cache: cache);
      expect(find.text(l10n.guestsNotArrived), findsOneWidget);
      _noEnglish(tester);
    });
  }

  testWidgets('English still shows the time the way it did', (tester) async {
    _phone(tester);
    final arrived = DateTime(2026, 8, 20, 14, 5);
    final departed = DateTime(2026, 8, 20, 0, 7);
    await _show(
      tester,
      MockClient(
        (_) async => _json({
          'guests': [
            _guest(1, 'arrived', {
              'arrived_at': arrived.toUtc().toIso8601String(),
            }),
            _guest(2, 'departed', {
              'departed_at': departed.toUtc().toIso8601String(),
            }),
          ],
        }),
      ),
      'en',
    );
    expect(find.text('Inside since 2:05 PM'), findsOneWidget);
    expect(find.text('Departed 12:07 AM'), findsOneWidget);
  });
}
