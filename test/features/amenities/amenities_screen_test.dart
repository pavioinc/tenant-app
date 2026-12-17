import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_entry.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_repository.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_screen.dart';
import 'package:pavio_tenant_app/features/amenities/slot_times.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

Future<AuthRepository> _auth() async {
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

// 11:30 in India on 9 January 2027.
final _now = DateTime.utc(2027, 1, 9, 6);

const _washer = {
  'amenity_id': 'washer',
  'name': 'Washing machine',
  'description': null,
  'price': 5000,
  'advance_days': 2,
  'cancel_cutoff_minutes': 60,
  'late_cancel_fee': 2000,
  'no_show_fee': 0,
  'grace_minutes': 15,
  'free_left_this_month': 0,
};

Map<String, dynamic> _overview({
  String? message,
  List<Map<String, dynamic>> amenities = const [_washer],
}) => {
  'can_book': message == null,
  'reason': message == null ? null : 'no_rent_billing',
  'message': message,
  'credit': {'limit': 200000, 'owed': 6500},
  'amenities': amenities,
};

Map<String, dynamic> _booking({
  String status = 'booked',
  bool canStart = true,
  bool canCancel = true,
  int cancelFee = 0,
}) => {
  'booking_id': 'b1',
  'amenity_name': 'Washing machine',
  'unit_label': 'Machine 1',
  'starts_at': '2027-01-09T06:00:00.000Z',
  'ends_at': '2027-01-09T07:00:00.000Z',
  'price': 5000,
  'status': status,
  'start_by': status == 'booked' ? '2027-01-09T06:15:00.000Z' : null,
  'can_start': canStart,
  'can_cancel': canCancel,
  'cancel_fee': cancelFee,
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// Answers as amenity-service would, and records what was sent.
class _Server {
  _Server({
    Map<String, dynamic>? overview,
    this.bookings = const [],
    this.onPost,
    this.slots,
  }) : overview = overview ?? _overview();

  final Map<String, dynamic> overview;
  final List<Map<String, dynamic>> bookings;
  final http.Response Function(http.Request request)? onPost;
  final List<Map<String, dynamic>>? slots;
  final posts = <http.Request>[];

  AmenitiesRepository get repository => AmenitiesRepository(
    apiClient: ApiClient(
      httpClient: MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST') {
          posts.add(request);
          return onPost?.call(request) ?? _json(_booking(), 201);
        }
        if (path.endsWith('/slots')) {
          return _json({
            'date': request.url.queryParameters['date'],
            'open': true,
            'price': 5000,
            'slots':
                slots ??
                [
                  {
                    'starts_at': '2027-01-09T08:30:00.000Z',
                    'ends_at': '2027-01-09T09:30:00.000Z',
                    'mine': false,
                    'units': [
                      {'unit_id': 'u1', 'label': 'Machine 1'},
                    ],
                  },
                  {
                    'starts_at': '2027-01-09T09:30:00.000Z',
                    'ends_at': '2027-01-09T10:30:00.000Z',
                    'mine': false,
                    'units': <Object>[],
                  },
                ],
          });
        }
        if (path.endsWith('/bookings')) return _json({'bookings': bookings});
        if (path.endsWith('/orders')) return _json({'orders': <Object>[]});
        return _json(overview);
      }),
    ),
  );
}

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  MachineScanner? scanner,
}) async {
  _useTallSurface(tester);
  final auth = await _auth();
  await tester.pumpWidget(
    MaterialApp(
      theme: PavioTheme.light(),
      home: AmenitiesScreen(
        auth: auth,
        repository: server.repository,
        scanner: scanner ?? (_) async => null,
        clock: () => _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('shows slot times and days in India time', () {
    final instant = DateTime.parse('2027-01-09T18:45:00.000Z');
    expect(indiaDay(instant), '2027-01-10');
    expect(clockTime(instant), '12:15 AM');
    expect(dayLabel('2027-01-09', _now), 'Today');
    expect(dayLabel('2027-01-10', _now), 'Tomorrow');
    expect(dayLabel('2027-01-11', _now), 'Mon 11');
  });

  testWidgets('puts the next booking on a pass, with the time left to scan', (
    tester,
  ) async {
    await _pump(tester, _Server(bookings: [_booking()]));

    expect(find.text('Washing machine, Machine 1'), findsOneWidget);
    expect(find.text('11:30 AM'), findsOneWidget);
    expect(find.text('Today, until 12:30 PM'), findsOneWidget);
    expect(find.text('15 min left to scan'), findsOneWidget);
    expect(find.text('Scan to start'), findsOneWidget);
    expect(
      find.text('₹65 of your ₹2,000 limit for extras is in use'),
      findsOneWidget,
    );
  });

  testWidgets('draws what is left of today and names the next free time', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _Server());

    expect(find.text('Next free today at 2:00 PM'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('1 of 2 times free today')),
      findsOneWidget,
    );
    expect(find.text('₹50'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('says how long until a later booking, and still offers to scan', (
    tester,
  ) async {
    final later = _booking(canStart: false)
      ..['starts_at'] = '2027-01-09T08:10:00.000Z'
      ..['ends_at'] = '2027-01-09T09:10:00.000Z'
      ..['start_by'] = '2027-01-09T08:25:00.000Z';
    await _pump(tester, _Server(bookings: [later]));

    expect(find.text('Starts in 2 h 10 min'), findsOneWidget);
    expect(find.text('Scan to start'), findsNothing);
    expect(find.text('Scan a machine'), findsOneWidget);
  });

  testWidgets('keeps past bookings closed until asked for', (tester) async {
    await _pump(
      tester,
      _Server(bookings: [_booking(status: 'completed', canStart: false)]),
    );

    expect(find.text('Used'), findsNothing);
    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    expect(find.text('Used'), findsOneWidget);
  });

  testWidgets('says why booking is not possible and does not open the times', (
    tester,
  ) async {
    await _pump(
      tester,
      _Server(
        overview: _overview(
          message: 'Ask the hostel to set up your rent billing before booking.',
        ),
      ),
    );

    expect(
      find.text('Ask the hostel to set up your rent billing before booking.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Washing machine'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('counts the last free machine where there are several', (
    tester,
  ) async {
    Map<String, dynamic> slot(String start, List<String> units) => {
      'starts_at': '2027-01-09T$start:00.000Z',
      'ends_at': '2027-01-09T12:00:00.000Z',
      'mine': false,
      'units': [
        for (final unit in units) {'unit_id': unit, 'label': unit},
      ],
    };
    await _pump(
      tester,
      _Server(
        slots: [
          slot('08:30', ['u1']),
          slot('09:30', ['u1', 'u2']),
        ],
      ),
    );

    await tester.tap(find.text('Washing machine'));
    await tester.pumpAndSettle();
    expect(find.text('1 free'), findsOneWidget);
    expect(find.text('2 free'), findsOneWidget);
  });

  testWidgets('shows the price and the rules before booking a slot', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server);

    await tester.tap(find.text('Washing machine'));
    await tester.pumpAndSettle();
    expect(
      find.text('₹50 a time, added to your next invoice. Each is 1 h.'),
      findsOneWidget,
    );
    expect(find.text('Afternoon'), findsOneWidget);
    expect(find.text('Full'), findsOneWidget);

    await tester.tap(find.text('2:00 PM'));
    await tester.pumpAndSettle();
    expect(
      find.text('₹50 goes on your next invoice once you start.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Free to cancel until 60 minutes before. After that the fee is ₹20.',
      ),
      findsOneWidget,
    );
    expect(server.posts, isEmpty);

    await tester.tap(find.text('Book for ₹50'));
    await tester.pumpAndSettle();

    final body = jsonDecode(server.posts.single.body) as Map<String, dynamic>;
    expect(body['amenity_id'], 'washer');
    expect(body['unit_id'], 'u1');
    expect(body['starts_at'], '2027-01-09T08:30:00.000Z');
    expect((body['idempotency_key'] as String).length, 32);
    expect(
      find.text('Booked'),
      findsOneWidget,
    ); // the confirmation, back on the list
  });

  testWidgets(
    'keeps the sheet open with the reason when a booking is refused',
    (tester) async {
      final server = _Server(
        onPost: (_) => _json({
          'error': 'slot_taken',
          'message': 'Someone has just taken that slot.',
        }, 409),
      );
      await _pump(tester, server);
      await tester.tap(find.text('Washing machine'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2:00 PM'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Book for ₹50'));
      await tester.pumpAndSettle();
      expect(find.text('Someone has just taken that slot.'), findsOneWidget);

      // Trying again sends the same key, so it cannot book twice.
      await tester.tap(find.text('Book for ₹50'));
      await tester.pumpAndSettle();
      final keys = server.posts
          .map((p) => (jsonDecode(p.body) as Map)['idempotency_key'])
          .toSet();
      expect(server.posts, hasLength(2));
      expect(keys, hasLength(1));
    },
  );

  testWidgets('starts the booking from the code on the machine', (
    tester,
  ) async {
    final server = _Server(
      bookings: [_booking()],
      onPost: (_) => _json(_booking(status: 'in_use', canStart: false)),
    );
    await _pump(tester, server, scanner: (_) async => 'pavio-unit:abc123');

    await tester.tap(find.text('Scan to start'));
    await tester.pumpAndSettle();

    expect(server.posts.single.url.path, endsWith('/machine-scan'));
    expect(jsonDecode(server.posts.single.body), {'code': 'pavio-unit:abc123'});
    expect(find.text('Started on Machine 1'), findsOneWidget);
  });

  testWidgets('sends nothing when the camera is closed without a code', (
    tester,
  ) async {
    final server = _Server(bookings: [_booking()]);
    await _pump(tester, server);

    await tester.tap(find.text('Scan to start'));
    await tester.pumpAndSettle();

    expect(server.posts, isEmpty);
  });

  testWidgets('warns of the fee before a late cancellation', (tester) async {
    final server = _Server(
      bookings: [_booking(canStart: false, cancelFee: 2000)],
    );
    await _pump(tester, server);

    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    expect(
      find.text('It is late to cancel: a ₹20 fee goes on your next invoice.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(server.posts, isEmpty);

    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel booking').last);
    await tester.pumpAndSettle();
    expect(server.posts.single.url.path, endsWith('/bookings/b1/cancel'));
  });

  Future<void> pumpEntry(WidgetTester tester, _Server server) async {
    final auth = await _auth();
    await tester.pumpWidget(
      MaterialApp(
        theme: PavioTheme.light(),
        home: Scaffold(
          body: AmenitiesEntry(auth: auth, repository: server.repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Home offers amenities only where there is something to see', (
    tester,
  ) async {
    await pumpEntry(tester, _Server());
    expect(find.text('Amenities'), findsOneWidget);
  });

  testWidgets('Home hides amenities at a hostel that has none', (tester) async {
    await pumpEntry(tester, _Server(overview: _overview(amenities: const [])));
    expect(find.text('Amenities'), findsNothing);
  });

  testWidgets('Home keeps the way to a booking made before the plan lapsed', (
    tester,
  ) async {
    await pumpEntry(
      tester,
      _Server(
        overview: _overview(amenities: const [], message: 'Not offered.'),
        bookings: [_booking()],
      ),
    );
    expect(find.text('Amenities'), findsOneWidget);
  });
}
