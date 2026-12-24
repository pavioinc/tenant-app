import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/url_opener.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/lease/lease_screen.dart';
import 'package:pavio_tenant_app/features/renewal/renewal_repository.dart';
import 'package:pavio_tenant_app/features/rental/rental_repository.dart';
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

class _InMemoryCacheStore implements CacheStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _FailingUrlOpener implements UrlOpener {
  @override
  Future<bool> open(String url) async => throw StateError('no browser');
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

String _date(int daysFromNow) => DateTime.now()
    .add(Duration(days: daysFromNow))
    .toIso8601String()
    .split('T')
    .first;

Map<String, dynamic> _rental(String status, {int endsIn = 300}) => {
  'tenant_id': 'tenant-1',
  'allocation': {'check_in_date': '2026-06-15'},
  'bed': {'label': 'B', 'room_name': '204', 'floor_name': 'Floor 1'},
  'agreement': {
    'agreement_id': 'agreement-1',
    'status': status,
    'monthly_rent': 800000,
    'security_deposit': 1600000,
    'start_date': '2026-07-01',
    'end_date': _date(endsIn),
    'terms': 'Clause one.\nClause two.',
  },
};

const _nothing = {
  'tenant_id': 'tenant-1',
  'allocation': null,
  'bed': null,
  'agreement': null,
};

const _history = [
  {'status': 'pending', 'created_at': '2026-08-14T00:00:00Z'},
  {
    'status': 'acknowledged',
    'created_at': '2026-05-02T00:00:00Z',
    'requested_end_date': '2027-09-30',
  },
  {'status': 'acknowledged', 'created_at': '2026-02-02T00:00:00Z'},
];

http.Client _client({
  required Map<String, dynamic> rental,
  List<Map<String, dynamic>> requests = const [],
  String? cycle = 'monthly',
  int postStatus = 201,
}) => MockClient((request) async {
  final path = request.url.path;
  if (path.endsWith('/tenant/me/rental')) return _json(rental, 200);
  if (path.endsWith('/billing-profile')) {
    return _json({
      'billing_profile': cycle == null
          ? null
          : {'amount': 800000, 'cycle_type': cycle},
    }, 200);
  }
  if (path.endsWith('/document')) {
    return _json({'download_url': 'https://example.test/a.pdf'}, 200);
  }
  if (request.method == 'POST') {
    if (postStatus == 0) throw const SocketException('no route to host');
    return _json(
      postStatus == 201
          ? {'status': 'pending', 'created_at': '2026-08-14T00:00:00Z'}
          : {'error': 'conflict', 'message': 'already pending'},
      postStatus,
    );
  }
  return _json({'renewal_requests': requests}, 200);
});

Future<void> _show(
  WidgetTester tester,
  String code,
  http.Client client, {
  CacheStore? cache,
}) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = await _connectedAuth();
  await pumpInLanguage(
    tester,
    Theme(
      data: PavioTheme.light(),
      child: LeaseScreen(
        key: UniqueKey(),
        authRepository: auth,
        rentalRepository: RentalRepository(
          apiClient: ApiClient(httpClient: client),
        ),
        renewalRepository: RenewalRepository(
          apiClient: ApiClient(httpClient: client),
        ),
        cacheStore: cache ?? _InMemoryCacheStore(),
        urlOpener: _FailingUrlOpener(),
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

const _data = <Pattern>['Clause one.', 'Clause two.'];

/// Reads the screen from top to bottom, a screenful at a time.
Future<void> _expectTranslated(
  WidgetTester tester, {
  List<Pattern> data = _data,
}) async {
  expect(latinLeftovers(tester, data: data), isEmpty);
  final scrollable = find.byType(Scrollable);
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable.first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(latinLeftovers(tester, data: data), isEmpty);
  }
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// The test font draws every code point a full em wide, which leaves the shared offline banner's
/// text a few letters per line and overflows the screen. The fonts the app ships show what a phone
/// does.
Future<void> _loadAppFonts() async {
  for (final (family, file) in [
    ('Noto Sans', 'NotoSans'),
    ('Noto Sans Mono', 'NotoSansMono'),
    ('Noto Sans Malayalam', 'NotoSansMalayalam'),
    ('Noto Sans Tamil', 'NotoSansTamil'),
    ('Noto Sans Telugu', 'NotoSansTelugu'),
  ]) {
    final bytes = File('assets/fonts/$file-Variable.ttf').readAsBytesSync();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

/// The offline banner's time keeps intl's AM and PM, in Latin letters, in these languages.
final _amPm = RegExp(r'\b(AM|PM|am|pm)\b');

void main() {
  setUpAll(_loadAppFonts);

  for (final code in ['ml', 'ta', 'hi', 'te']) {
    group(code, () {
      for (final (status, endsIn, cycle) in [
        ('signed', 300, 'monthly'),
        ('signed', 20, 'weekly'),
        ('signed', -1, 'daily'),
        ('terminated', 300, 'monthly'),
      ]) {
        testWidgets('$status, ending in $endsIn days', (tester) async {
          await _show(
            tester,
            code,
            _client(
              rental: _rental(status, endsIn: endsIn),
              requests: _history,
              cycle: cycle,
            ),
          );
          await _expectTranslated(tester);
        });
      }

      testWidgets('nothing set up yet', (tester) async {
        await _show(tester, code, _client(rental: _nothing, cycle: null));
        await _expectTranslated(tester);
      });

      testWidgets('a draft agreement, and the signing screen', (tester) async {
        await _show(tester, code, _client(rental: _rental('draft')));
        expect(latinLeftovers(tester), isEmpty);
        await tester.tap(find.byType(ElevatedButton).first);
        await tester.pumpAndSettle();
        expect(find.byType(Checkbox, skipOffstage: false), findsOneWidget);
        await _expectTranslated(tester);
      });

      testWidgets('asking for a renewal says so', (tester) async {
        await _show(tester, code, _client(rental: _rental('signed')));
        final button = find.byType(ElevatedButton);
        await _scrollTo(tester, button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('a renewal already pending', (tester) async {
        await _show(
          tester,
          code,
          _client(rental: _rental('signed'), postStatus: 409),
        );
        final button = find.byType(ElevatedButton);
        await _scrollTo(tester, button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('a renewal that could not be sent', (tester) async {
        await _show(
          tester,
          code,
          _client(rental: _rental('signed'), postStatus: 0),
        );
        final button = find.byType(ElevatedButton);
        await _scrollTo(tester, button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        await _expectTranslated(tester);
      });

      testWidgets('an agreement that would not open', (tester) async {
        await _show(tester, code, _client(rental: _rental('signed')));
        final row = find.byIcon(Icons.picture_as_pdf_outlined);
        await _scrollTo(tester, row);
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('saved data while offline', (tester) async {
        final cache = _InMemoryCacheStore();
        for (final (key, data) in [
          ('rental_info', _rental('signed') as Object),
          ('renewal_requests', <Object>[]),
        ]) {
          await cache.write(
            key,
            jsonEncode({
              'data': data,
              'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
            }),
          );
        }
        await _show(
          tester,
          code,
          MockClient((_) async => throw const SocketException('offline')),
          cache: cache,
        );
        await _expectTranslated(tester, data: [..._data, _amPm]);
      });

      testWidgets('could not load', (tester) async {
        await _show(
          tester,
          code,
          MockClient((_) async => throw const SocketException('offline')),
        );
        expect(latinLeftovers(tester), isEmpty);
      });
    });
  }
}
