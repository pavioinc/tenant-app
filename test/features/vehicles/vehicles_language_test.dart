import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/vehicles/vehicles_repository.dart';
import 'package:pavio_tenant_app/features/vehicles/vehicles_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';

const _codes = ['ml', 'ta', 'hi', 'te'];

/// What people or the server wrote.
final _data = <Pattern>[
  RegExp(r'KA01AB\d{4}'),
  'White',
  'No room',
  'Ask the hostel to set up your rent billing first.',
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

http.Response _json(Object body) => http.Response(
  jsonEncode(body),
  200,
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
    child: VehiclesScreen(
      authRepository: AuthRepository(
        sessionStore: SessionStore(storage: store),
      ),
      vehiclesRepository: VehiclesRepository(
        apiClient: ApiClient(httpClient: client),
      ),
      cacheStore: cache ?? _Store(),
    ),
  );
}

Map<String, Object?> _vehicle(int i, [String type = 'car', String? color]) => {
  'vehicle_id': 'v$i',
  'plate_number': 'KA01AB${1000 + i}',
  'vehicle_type': type,
  'color': color,
};

/// One vehicle and its parking. Anything that changes something fails, as it would offline.
http.Client _server(
  Map<String, Object?> parking, {
  bool full = false,
  bool canRequest = true,
  String? message,
  int price = 30000,
  String type = 'car',
}) => MockClient((request) async {
  if (request.method != 'GET') throw http.ClientException('down');
  if (request.url.path.endsWith('/parking')) {
    return _json({
      'can_request': canRequest,
      'message': message,
      'types': [
        {'vehicle_type': type, 'full': full},
      ],
      'vehicles': [
        {'vehicle_id': 'v1', 'price': price, ...parking},
      ],
    });
  }
  return _json({
    'vehicles': [_vehicle(1, type, 'White')],
  });
});

void _noEnglish(WidgetTester tester) =>
    expect(latinLeftovers(tester, data: _data), isEmpty);

Future<void> _show(WidgetTester tester, http.Client client, String code) async {
  await tester.pumpWidget(const SizedBox());
  await pumpInLanguage(tester, await _screen(client), code);
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pumpAndSettle();
  _noEnglish(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
  _noEnglish(tester);
}

void main() {
  for (final code in _codes) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: no vehicles, and adding one', (tester) async {
      _phone(tester);
      final client = MockClient((request) async {
        if (request.method == 'POST') throw http.ClientException('down');
        return _json({'vehicles': []});
      });
      await _show(tester, client, code);
      expect(find.text(l10n.vehiclesEmpty), findsOneWidget);
      _noEnglish(tester);

      await _tap(tester, find.text(l10n.vehiclesAddRow));
      await _tap(tester, find.byType(DropdownButtonFormField<String>));
      await _tap(tester, find.text(l10n.vehiclesTypeBike).last);
      await _tap(tester, find.text(l10n.vehiclesAdd));
      expect(find.text(l10n.vehiclesEnterPlate), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'KA01AB1234');
      await _tap(tester, find.text(l10n.vehiclesAdd));
      expect(find.text(l10n.vehiclesAddFailed), findsOneWidget);
    });

    testWidgets('$code: every kind of parking', (tester) async {
      _phone(tester);
      for (final parking in <Map<String, Object?>>[
        {'state': 'none'},
        {'state': 'active', 'pass_id': 'p', 'space_label': '4'},
        {'state': 'scheduled', 'space_label': '4', 'starts_on': '2027-01-10'},
        {'state': 'ending', 'space_label': '4', 'ends_on': '2027-01-31'},
        {'state': 'requested', 'pass_id': 'p'},
        {'state': 'declined', 'reject_reason': 'No room'},
      ]) {
        await _show(tester, _server(parking, type: 'bike'), code);
        _noEnglish(tester);
      }
      await _show(
        tester,
        _server({'state': 'active'}, price: 0, type: 'other'),
        code,
      );
      _noEnglish(tester);
      await _show(tester, _server({'state': 'none'}, full: true), code);
      expect(find.text(l10n.vehiclesNoSpace), findsOneWidget);
      _noEnglish(tester);
      await _show(
        tester,
        _server(
          {'state': 'none'},
          canRequest: false,
          message: 'Ask the hostel to set up your rent billing first.',
        ),
        code,
      );
      _noEnglish(tester);
    });

    testWidgets('$code: asking for parking', (tester) async {
      _phone(tester);
      for (final price in [30000, 0]) {
        await _show(tester, _server({'state': 'none'}, price: price), code);
        await _tap(
          tester,
          find.text(
            price > 0
                ? l10n.vehiclesRequestParkingPaid('₹300')
                : l10n.vehiclesRequestParkingFree,
          ),
        );
        expect(find.text(l10n.vehiclesRequestTitle), findsOneWidget);
        await _tap(tester, find.text(l10n.vehiclesSendRequest));
        expect(find.text(l10n.vehiclesSendFailed), findsOneWidget);
      }
    });

    testWidgets('$code: withdrawing and stopping', (tester) async {
      _phone(tester);
      await _show(
        tester,
        _server({'state': 'requested', 'pass_id': 'p'}),
        code,
      );
      await _openMenu(tester);
      await _tap(tester, find.text(l10n.vehiclesMenuWithdraw));
      expect(find.text(l10n.vehiclesWithdrawTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.commonCancel));
      await _openMenu(tester);
      await _tap(tester, find.text(l10n.vehiclesMenuDelete));
      expect(find.text(l10n.vehiclesWithdrawFirst), findsOneWidget);

      for (final startsOn in ['2027-01-10', '2027-03-01']) {
        await _show(
          tester,
          _server({
            'state': 'active',
            'pass_id': 'p',
            'starts_on': startsOn,
            'stop_last_day': '2027-01-31',
          }),
          code,
        );
        await _openMenu(tester);
        await _tap(tester, find.text(l10n.vehiclesMenuStop));
        expect(find.text(l10n.vehiclesStopTitle), findsOneWidget);
        await _tap(tester, find.text(l10n.commonCancel));
      }
    });

    testWidgets('$code: removing a vehicle', (tester) async {
      _phone(tester);
      await _show(tester, _server({'state': 'none'}), code);
      await _openMenu(tester);
      await _tap(tester, find.text(l10n.vehiclesMenuDelete));
      expect(find.text(l10n.vehiclesRemoveTitle), findsOneWidget);
      await _tap(tester, find.text(l10n.vehiclesRemove));
      expect(find.text(l10n.vehiclesRemoveFailed), findsOneWidget);
    });

    testWidgets('$code: parking not loading, and nothing loading', (
      tester,
    ) async {
      _phone(tester);
      await _show(
        tester,
        MockClient((request) async {
          if (request.url.path.endsWith('/parking')) {
            throw http.ClientException('down');
          }
          return _json({
            'vehicles': [_vehicle(1)],
          });
        }),
        code,
      );
      expect(find.text(l10n.vehiclesParkingLoadFailed), findsOneWidget);
      _noEnglish(tester);

      final down = MockClient((_) async => throw http.ClientException('down'));
      await _show(tester, down, code);
      expect(find.text(l10n.vehiclesLoadFailed), findsOneWidget);
      _noEnglish(tester);

      // Narrow, but tall: the shared stale banner gives its message little width beside
      // Retry, which the square test font turns into more lines than a phone would.
      tester.view.physicalSize = const Size(360, 1600);
      final cache = _Store();
      await cache.write(
        'u.account-1.vehicles',
        jsonEncode({
          'data': [_vehicle(1)],
          'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
        }),
      );
      await tester.pumpWidget(const SizedBox());
      await pumpInLanguage(tester, await _screen(down, cache: cache), code);
      await tester.pumpAndSettle();
      _noEnglish(tester);
    });
  }

  test('an unknown vehicle type is shown as it is', () {
    final l10n = lookupAppLocalizations(const Locale('ta'));
    expect(vehicleTypeLabel(l10n, 'scooter'), 'scooter');
    expect(vehicleTypes, ['car', 'bike', 'other']);
  });
}
