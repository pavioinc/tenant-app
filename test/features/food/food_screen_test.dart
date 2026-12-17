import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/food/food_entry.dart';
import 'package:pavio_tenant_app/features/food/food_repository.dart';
import 'package:pavio_tenant_app/features/food/food_screen.dart';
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
      'name': 'Meera Nair',
      'role': 'tenant',
      'connected': true,
      'org_id': 'org-1',
      'property_id': 'prop-1',
      'tenant_id': 'tenant-1',
    }),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

// 11:30 AM in India on Saturday 9 January 2027: breakfast is over, lunch is next.
final _now = DateTime.utc(2027, 1, 9, 6);

Map<String, dynamic> _meal(
  String name,
  String from,
  String to, {
  String date = '2027-01-09',
  bool open = true,
  bool covered = false,
  bool skipped = false,
  String? dishes,
  List<Map<String, dynamic>> orders = const [],
  List<Map<String, dynamic>> extras = const [],
}) => {
  'meal_id': name.toLowerCase(),
  'name': name,
  'serves_from': from,
  'serves_to': to,
  // 6 PM in India that day.
  'cutoff_at': '${date}T12:30:00.000Z',
  'open': open,
  'dishes': dishes,
  'veg': dishes == null ? null : true,
  'covered': covered,
  'paused': false,
  'skipped': skipped,
  'collected': false,
  'orders': orders,
  'extras': extras,
};

const _egg = {
  'item_id': 'egg',
  'name': 'Egg curry',
  'price': 4000,
  'veg': false,
  'left': 2,
};

const _offer = {
  'plan_id': 'full',
  'name': 'Full board',
  'price': 300000,
  'compulsory': false,
  'skip_credit': 4000,
  'max_skips': 8,
  'meals': ['Breakfast', 'Lunch', 'Dinner'],
  'starts_on': '2027-01-10',
};

Map<String, dynamic> _plan({List<Map<String, dynamic>> pauses = const []}) => {
  'plan_id': 'full',
  'name': 'Full board',
  'price': 300000,
  'starts_on': '2027-01-01',
  'ends_on': null,
  'compulsory': false,
  'meal_ids': ['breakfast', 'lunch', 'dinner'],
  'skip_credit': 4000,
  'skips_used': 1,
  'max_skips': 8,
  'earliest_pause': '2027-01-11',
  'pauses': pauses,
};

Map<String, dynamic> _overview({
  Map<String, dynamic>? plan,
  List<Map<String, dynamic>> offers = const [],
  List<Map<String, dynamic>>? today,
  String? message,
  bool available = true,
  bool reminders = false,
}) => {
  'available': available,
  'can_order': message == null,
  'reason': message == null ? null : 'booking_paused',
  'message': message,
  'reminders': reminders,
  'credit': {'limit': 200000, 'owed': 4000},
  'plan': plan,
  'plans': offers,
  'days': [
    {
      'date': '2027-01-09',
      'meals':
          today ??
          [
            _meal(
              'Breakfast',
              '07:30',
              '09:30',
              open: false,
              covered: plan != null,
              dishes: 'Idli and sambar',
            ),
            _meal(
              'Lunch',
              '12:30',
              '14:00',
              covered: plan != null,
              dishes: 'Rice and dal',
              extras: [_egg],
            ),
          ],
    },
    {
      'date': '2027-01-10',
      'meals': [
        _meal(
          'Dinner',
          '20:00',
          '21:30',
          date: '2027-01-10',
          covered: plan != null,
          dishes: 'Chapati and paneer',
        ),
      ],
    },
  ],
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// Answers as amenity-service would, and records what was sent.
class _Server {
  _Server(this.overview, {this.onChange});

  Map<String, dynamic> overview;
  final http.Response Function(http.Request request)? onChange;
  final changes = <http.Request>[];

  FoodRepository get repository => FoodRepository(
    apiClient: ApiClient(
      httpClient: MockClient((request) async {
        if (request.method == 'GET') return _json(overview);
        changes.add(request);
        return onChange?.call(request) ?? _json(overview);
      }),
    ),
  );

  String get sent {
    final last = changes.last;
    return '${last.method} ${last.url.path.split('/me/food').last} ${last.body}';
  }
}

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: PavioTheme.light(), home: child));
  await tester.pumpAndSettle();
}

Future<void> _screen(WidgetTester tester, _Server server) async => _show(
  tester,
  FoodScreen(
    auth: await _auth(),
    repository: server.repository,
    clock: () => _now,
  ),
);

void main() {
  testWidgets('shows the menu, what is closed and until when it can change', (
    tester,
  ) async {
    await _screen(tester, _Server(_overview(plan: _plan())));

    expect(find.text('Idli and sambar'), findsOneWidget);
    expect(find.text('12:30 PM – 2:00 PM'), findsOneWidget);
    expect(find.text('Closed for changes'), findsOneWidget);
    expect(find.text('Change until 6:00 PM today'), findsOneWidget);
    // Only the open meal can be skipped.
    expect(find.text('Skip this meal'), findsOneWidget);
    expect(find.text('Show my code'), findsOneWidget);
    expect(find.text('1 of 8 skips used this billing period'), findsOneWidget);
  });

  testWidgets('skips a meal and says what comes back', (tester) async {
    final server = _Server(_overview(plan: _plan()));
    await _screen(tester, server);

    await tester.tap(find.text('Skip this meal'));
    await tester.pumpAndSettle();

    expect(
      server.sent,
      'PUT /skips {"meal_id":"lunch","date":"2027-01-09","skipped":true}',
    );
    expect(
      find.text('Lunch today skipped. ₹40 comes off your next invoice'),
      findsOneWidget,
    );
  });

  testWidgets('shows why a change was refused', (tester) async {
    final server = _Server(
      _overview(plan: _plan()),
      onChange: (_) => _json({
        'error': 'skip_limit',
        'message': 'You have used your skips for this period.',
      }, 409),
    );
    await _screen(tester, server);

    await tester.tap(find.text('Skip this meal'));
    await tester.pumpAndSettle();

    expect(
      find.text('You have used your skips for this period.'),
      findsOneWidget,
    );
  });

  testWidgets('orders an extra, keeping the same key when tried again', (
    tester,
  ) async {
    var attempts = 0;
    late _Server server;
    server = _Server(
      _overview(plan: _plan()),
      onChange: (_) => ++attempts == 1
          ? _json({'error': 'x', 'message': 'Try once more'}, 500)
          : _json(server.overview),
    );
    await _screen(tester, server);

    await tester.tap(find.text('Order extra'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Egg curry'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('One more'));
    await tester.pumpAndSettle();
    // Two are left, so there is no third.
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byIcon(Icons.add_circle_outline),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Order for ₹80'));
    await tester.pumpAndSettle();
    expect(find.text('Try once more'), findsOneWidget);
    await tester.tap(find.text('Order for ₹80'));
    await tester.pumpAndSettle();

    final bodies = server.changes
        .map((r) => jsonDecode(r.body) as Map<String, dynamic>)
        .toList();
    expect(bodies, hasLength(2));
    expect(bodies[0]['quantity'], 2);
    expect(bodies[0]['date'], '2027-01-09');
    expect(bodies[1]['idempotency_key'], bodies[0]['idempotency_key']);
    expect(find.text('Ordered'), findsOneWidget);
  });

  testWidgets('cancels an order only after being sure', (tester) async {
    final server = _Server(
      _overview(
        today: [
          _meal(
            'Lunch',
            '12:30',
            '14:00',
            orders: [
              {
                'preorder_id': 'p1',
                'item_name': 'Egg curry',
                'quantity': 2,
                'amount': 8000,
                'can_cancel': true,
              },
            ],
          ),
        ],
      ),
    );
    await _screen(tester, server);

    expect(find.textContaining('Egg curry × 2'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.changes, isEmpty);
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();

    expect(server.sent, 'POST /orders/p1/cancel {}');
  });

  testWidgets('offers a plan first to someone on none, and joins it', (
    tester,
  ) async {
    final server = _Server(_overview(offers: [_offer]));
    await _screen(tester, server);

    expect(find.text('₹3,000 a month'), findsOneWidget);
    expect(find.text('Breakfast, Lunch and Dinner, every day'), findsOneWidget);
    expect(find.text('Show my code'), findsNothing);
    await tester.tap(find.text('Join Full board'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join plan'));
    await tester.pumpAndSettle();

    expect(server.sent, 'POST /plan {"plan_id":"full"}');
  });

  testWidgets('leaves a plan and ends a pause', (tester) async {
    final server = _Server(
      _overview(
        plan: _plan(
          pauses: [
            {'pause_id': 'z1', 'from': '2027-01-20', 'to': '2027-01-22'},
          ],
        ),
      ),
    );
    await _screen(tester, server);

    expect(find.text('Paused 20 Jan to 22 Jan 2027'), findsOneWidget);
    await tester.tap(find.text('Cancel pause'));
    await tester.pumpAndSettle();
    expect(server.sent, 'POST /pauses/z1/end {}');

    await tester.tap(find.text('Leave the plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave plan'));
    await tester.pumpAndSettle();
    expect(server.changes.last.method, 'DELETE');
    expect(server.changes.last.url.path, endsWith('/me/food/plan'));
  });

  testWidgets('turns reminders on and moves to another day', (tester) async {
    final server = _Server(_overview(plan: _plan()));
    await _screen(tester, server);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(server.sent, 'PUT /reminders {"enabled":true}');

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(find.text('Chapati and paneer'), findsOneWidget);
    expect(find.text('Idli and sambar'), findsNothing);
    expect(find.text('Change until 6:00 PM tomorrow'), findsOneWidget);
  });

  testWidgets('says why ordering is not possible', (tester) async {
    await _screen(
      tester,
      _Server(
        _overview(
          message: 'Ordering is paused for your account.',
          today: [_meal('Lunch', '12:30', '14:00', dishes: 'Rice and dal')],
        ),
      ),
    );

    expect(find.text('Ordering is paused for your account.'), findsOneWidget);
    expect(find.text('Order extra'), findsNothing);
  });

  testWidgets('Home says what is next to eat', (tester) async {
    await _show(
      tester,
      Scaffold(
        body: FoodEntry(
          auth: await _auth(),
          repository: _Server(_overview(plan: _plan())).repository,
          clock: () => _now,
        ),
      ),
    );

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Lunch today: Rice and dal'), findsOneWidget);
  });

  testWidgets('Home shows nothing where no meals are served', (tester) async {
    await _show(
      tester,
      Scaffold(
        body: FoodEntry(
          auth: await _auth(),
          repository: _Server(_overview(available: false)).repository,
        ),
      ),
    );

    expect(find.text('Food'), findsNothing);
  });
}
