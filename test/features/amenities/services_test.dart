import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_repository.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_screen.dart';
import 'package:pavio_tenant_app/features/amenities/code_screen.dart';
import 'package:pavio_tenant_app/features/amenities/service_request_sheet.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

class _Store implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

Future<AuthRepository> _auth() async {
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
      'org_id': 'org-1',
      'property_id': 'prop-1',
      'tenant_id': 'tenant-1',
    }),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

// 11:30 AM in India on Saturday 9 January 2027.
final _now = DateTime.utc(2027, 1, 9, 6);

const _ironing = {
  'amenity_id': 'iron',
  'name': 'Ironing',
  'description': null,
  'opens_at': '09:00',
  'closes_at': '18:00',
  // Sunday.
  'weekly_off_days': [0],
  'advance_days': 2,
  'turnaround_hours': 24,
  'items': [
    {'item_id': 'i1', 'name': 'Shirt', 'unit': 'piece', 'price': 1000},
    {'item_id': 'i2', 'name': 'Bedding', 'unit': 'bag', 'price': 8000},
  ],
};

Map<String, dynamic> _order({
  String status = 'requested',
  bool canCancel = false,
  bool canReport = false,
  Map<String, dynamic>? report,
}) {
  final counted = status != 'requested';
  return {
    'order_id': 'o1',
    'amenity_id': 'iron',
    'amenity_name': 'Ironing',
    'status': status,
    'drop_off_date': '2027-01-09',
    'estimated_count': 4,
    'note': null,
    'lines': counted
        ? [
            {'name': 'Shirt', 'unit': 'piece', 'quantity': 3, 'amount': 3000},
          ]
        : <Object>[],
    'total': counted ? 3000 : 0,
    'expected_ready_at': counted ? '2027-01-10T06:00:00.000Z' : null,
    'ready_at': null,
    'collected_at': status == 'collected' ? '2027-01-09T05:00:00.000Z' : null,
    'charged': status == 'collected',
    'can_cancel': canCancel,
    'can_report': canReport,
    'report': report,
  };
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// Answers as amenity-service would, and records what was sent.
class _Server {
  _Server({this.orders = const [], this.onPost});

  final List<Map<String, dynamic>> orders;
  final http.Response Function(http.Request request)? onPost;
  final posts = <http.Request>[];
  var codes = 0;

  AmenitiesRepository get repository => AmenitiesRepository(
    apiClient: ApiClient(
      httpClient: MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST') {
          posts.add(request);
          if (path.endsWith('/code')) {
            codes++;
            return _json({
              'code': '48213$codes',
              'qr_payload': 'pavio-resident:token-$codes',
              'expires_at': '2027-01-09T06:02:00.000Z',
            }, 201);
          }
          return onPost?.call(request) ?? _json(_order(), 201);
        }
        if (path.endsWith('/orders')) return _json({'orders': orders});
        if (path.endsWith('/bookings')) return _json({'bookings': <Object>[]});
        return _json({
          'can_book': true,
          'reason': null,
          'message': null,
          'credit': {'limit': 200000, 'owed': 3000},
          'amenities': <Object>[],
          'services': [_ironing],
        });
      }),
    ),
  );
}

Future<void> _pump(WidgetTester tester, _Server server) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final auth = await _auth();
  await tester.pumpWidget(
    MaterialApp(
      theme: PavioTheme.light(),
      home: AmenitiesScreen(
        auth: auth,
        repository: server.repository,
        clock: () => _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('offers only the days it is open, and today only before it closes', () {
    final service = Service.fromJson(_ironing);
    expect(dropOffDays(service, _now), ['2027-01-09', '2027-01-11']);
    // 6:30 PM in India.
    expect(dropOffDays(service, DateTime.utc(2027, 1, 9, 13)), ['2027-01-11']);
  });

  testWidgets('asks for a drop-off with the day, count and note', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server);
    expect(find.text('from ₹10'), findsOneWidget);
    expect(find.text('Show my code'), findsNothing);

    await tester.tap(find.text('Ask for a drop-off'));
    await tester.pumpAndSettle();
    expect(find.text('₹80 a bag'), findsOneWidget);
    expect(find.text('Tomorrow'), findsNothing);
    await tester.tap(find.text('Mon 11'));
    await tester.tap(find.byTooltip('More'));
    await tester.enterText(find.byType(TextField), 'Starch the collars');
    await tester.tap(find.text('Ask for drop-off'));
    await tester.pumpAndSettle();

    final sent = jsonDecode(server.posts.single.body) as Map<String, dynamic>;
    expect(sent, containsPair('amenity_id', 'iron'));
    expect(sent, containsPair('drop_off_date', '2027-01-11'));
    expect(sent, containsPair('estimated_count', 6));
    expect(sent, containsPair('note', 'Starch the collars'));
    expect(sent['idempotency_key'], isNotEmpty);
    expect(find.text('Asked. Take your things to the desk.'), findsOneWidget);
  });

  testWidgets('keeps the sheet open, saying why, when the day is refused', (
    tester,
  ) async {
    final server = _Server(
      onPost: (_) => _json({
        'error': 'day_full',
        'message': 'That day is full. Choose another.',
      }, 409),
    );
    await _pump(tester, server);
    await tester.tap(find.text('Ask for a drop-off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask for drop-off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask for drop-off'));
    await tester.pumpAndSettle();

    expect(find.text('That day is full. Choose another.'), findsOneWidget);
    // Trying again asks for the same thing, not a second one.
    final keys = server.posts.map(
      (p) => (jsonDecode(p.body) as Map)['idempotency_key'],
    );
    expect(keys.toSet(), hasLength(1));
  });

  testWidgets('shows where an order has got to, and cancels a request', (
    tester,
  ) async {
    final server = _Server(orders: [_order(canCancel: true)]);
    await _pump(tester, server);
    expect(find.text('Drop off today, about 4 things'), findsOneWidget);

    await tester.tap(find.text('Cancel request'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel request').last);
    await tester.pumpAndSettle();
    expect(server.posts.single.url.path, endsWith('/orders/o1/cancel'));
  });

  testWidgets('gives the count and when it will be ready', (tester) async {
    await _pump(tester, _Server(orders: [_order(status: 'received')]));
    expect(find.text('Ready by tomorrow, 11:30 AM'), findsOneWidget);
    expect(find.text('3 × Shirt'), findsOneWidget);
    expect(find.text('₹30'), findsOneWidget);
    expect(find.text('Cancel request'), findsNothing);
  });

  testWidgets('sends what is wrong after collecting', (tester) async {
    final server = _Server(
      orders: [_order(status: 'collected', canReport: true)],
    );
    await _pump(tester, server);
    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'One shirt is missing');
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(server.posts.single.url.path, endsWith('/orders/o1/report'));
    expect(jsonDecode(server.posts.single.body), {
      'message': 'One shirt is missing',
    });
  });

  testWidgets('shows the answer to a report, with any credit', (tester) async {
    await _pump(
      tester,
      _Server(
        orders: [
          _order(
            status: 'collected',
            report: {
              'message': 'One shirt is missing',
              'status': 'resolved',
              'resolution_note': 'Found it, sorry',
              'credit_amount': 1000,
            },
          ),
        ],
      ),
    );
    expect(find.text('Reply: Found it, sorry\n₹10 credited.'), findsOneWidget);
  });

  testWidgets('shows the code, and fetches a new one before it runs out', (
    tester,
  ) async {
    var now = _now;
    final server = _Server();
    final auth = await _auth();
    await tester.pumpWidget(
      MaterialApp(
        theme: PavioTheme.light(),
        home: CodeScreen(
          auth: auth,
          repository: server.repository,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('482 131'), findsOneWidget);

    now = now.add(const Duration(seconds: 116));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('482 132'), findsOneWidget);
    expect(server.codes, 2);
  });
}
