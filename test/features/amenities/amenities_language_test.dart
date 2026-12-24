import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_repository.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_screen.dart';
import 'package:pavio_tenant_app/features/amenities/code_screen.dart';
import 'package:pavio_tenant_app/features/amenities/scan_screen.dart';
import 'package:pavio_tenant_app/features/amenities/slot_times.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';
import '../../helpers/layout.dart';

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

/// 2:00 PM in India.
final _twoPm = DateTime.utc(2027, 1, 9, 8, 30);

/// What a person or the server wrote, and intl's own AM and PM.
final _data = <Pattern>[
  'Washing machine',
  'Machine 1',
  'Machine 2',
  'Ironing',
  'In the basement',
  'Pressed and folded',
  'Bedding',
  'Curtains',
  'Shirt',
  'Wash',
  'One shirt is missing',
  'Found it, sorry',
  'Starch the collars',
  'Ask the hostel to set up your rent billing.',
  'Someone has just taken that slot.',
  RegExp(r'\b(AM|PM|am|pm)\b'),
];

const _washer = {
  'amenity_id': 'washer',
  'name': 'Washing machine',
  'description': 'In the basement',
  'price': 5000,
  'advance_days': 2,
  'cancel_cutoff_minutes': 60,
  'late_cancel_fee': 2000,
  'no_show_fee': 1000,
  'grace_minutes': 15,
  'free_left_this_month': 2,
};

const _ironing = {
  'amenity_id': 'iron',
  'name': 'Ironing',
  'description': 'Pressed and folded',
  'opens_at': '09:00',
  'closes_at': '18:00',
  'weekly_off_days': [0],
  'advance_days': 2,
  'turnaround_hours': 24,
  'items': [
    {'item_id': 'i1', 'name': 'Shirt', 'unit': 'piece', 'price': 1000},
    {'item_id': 'i2', 'name': 'Bedding', 'unit': 'bag', 'price': 8000},
    {'item_id': 'i3', 'name': 'Curtains', 'unit': 'kg', 'price': 6000},
  ],
};

Map<String, dynamic> _booking(
  String id, {
  String status = 'booked',
  String starts = '2027-01-09T06:00:00.000Z',
  String ends = '2027-01-09T07:00:00.000Z',
  String? startBy = '2027-01-09T06:15:00.000Z',
  int cancelFee = 0,
}) => {
  'booking_id': id,
  'amenity_name': 'Washing machine',
  'unit_label': 'Machine 1',
  'starts_at': starts,
  'ends_at': ends,
  'price': 5000,
  'status': status,
  'start_by': startBy,
  'can_start': status == 'booked',
  'can_cancel': status == 'booked',
  'cancel_fee': cancelFee,
};

Map<String, dynamic> _order(
  String id,
  String status, {
  bool canCancel = false,
  bool canReport = false,
  Map<String, dynamic>? report,
  String dropOff = '2027-01-09',
}) => {
  'order_id': id,
  'amenity_id': 'iron',
  'amenity_name': 'Ironing',
  'status': status,
  'drop_off_date': dropOff,
  'estimated_count': 4,
  'note': null,
  'lines': status == 'requested'
      ? <Object>[]
      : [
          {'name': 'Shirt', 'unit': 'piece', 'quantity': 3, 'amount': 3000},
          {'name': 'Bedding', 'unit': 'bag', 'quantity': 1, 'amount': 8000},
          {'name': 'Curtains', 'unit': 'bag', 'quantity': 2, 'amount': 9000},
          {'name': 'Wash', 'unit': 'kg', 'quantity': 2.5, 'amount': 7000},
        ],
  'total': status == 'requested' ? 0 : 27000,
  'expected_ready_at': status == 'requested'
      ? null
      : '2027-01-10T06:00:00.000Z',
  'ready_at': null,
  'collected_at': status == 'collected' ? '2027-01-09T05:00:00.000Z' : null,
  'charged': status != 'requested',
  'can_cancel': canCancel,
  'can_report': canReport,
  'report': report,
};

List<Map<String, dynamic>> _orders() => [
  _order('o1', 'requested', canCancel: true),
  _order('o2', 'received'),
  _order('o3', 'ready'),
  _order('o4', 'collected', canReport: true),
  _order(
    'o5',
    'collected',
    report: {
      'message': 'One shirt is missing',
      'status': 'open',
      'resolution_note': null,
      'credit_amount': 0,
    },
  ),
  _order(
    'o6',
    'collected',
    report: {
      'message': 'One shirt is missing',
      'status': 'resolved',
      'resolution_note': 'Found it, sorry',
      'credit_amount': 1000,
    },
  ),
  _order('o7', 'collected'),
  _order('o8', 'cancelled'),
];

Map<String, dynamic> _slot(
  String from,
  String to,
  List<String> units, {
  bool mine = false,
}) => {
  'starts_at': '2027-01-09T$from:00.000Z',
  'ends_at': '2027-01-09T$to:00.000Z',
  'mine': mine,
  'units': [
    for (final unit in units) {'unit_id': unit, 'label': unit},
  ],
};

List<Map<String, dynamic>> _slots() => [
  _slot('05:00', '06:00', ['Machine 1'], mine: true),
  _slot('07:00', '08:00', []),
  _slot('08:30', '09:30', ['Machine 1', 'Machine 2']),
  _slot('12:30', '13:30', ['Machine 2']),
];

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

class _Server {
  List<Map<String, dynamic>> amenities = [_washer];
  List<Map<String, dynamic>> services = [_ironing];
  List<Map<String, dynamic>> bookings = [];
  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> slots = _slots();
  String? message;
  bool open = true;
  int slotPrice = 5000;

  /// Set to make a read fail the way a lost connection does.
  bool offline = false;
  bool postsFail = false;
  String? refusal;

  AmenitiesRepository get repository => AmenitiesRepository(
    apiClient: ApiClient(
      httpClient: MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'POST') {
          if (postsFail) throw const FormatException('offline');
          if (refusal != null) {
            return _json({'error': 'x', 'message': refusal}, 409);
          }
          if (path.endsWith('/code')) {
            return _json({
              'code': '482131',
              'qr_payload': 'pavio-resident:token',
              'expires_at': '2027-01-09T06:02:00.000Z',
            }, 201);
          }
          if (path.contains('/orders')) {
            return _json(_order('o1', 'requested'), 201);
          }
          return _json(_booking('b1'), 201);
        }
        if (offline) throw const FormatException('offline');
        if (path.endsWith('/slots')) {
          return _json({
            'date': request.url.queryParameters['date'],
            'open': open,
            'price': slotPrice,
            'slots': slots,
          });
        }
        if (path.endsWith('/bookings')) return _json({'bookings': bookings});
        if (path.endsWith('/orders')) return _json({'orders': orders});
        return _json({
          'can_book': message == null,
          'reason': null,
          'message': message,
          'credit': {'limit': 200000, 'owed': 6500},
          'amenities': amenities,
          'services': services,
        });
      }),
    ),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The app's theme over the screen, so buttons and fields have their real size.
Widget _themed(Widget child) => Theme(data: PavioTheme.light(), child: child);

void _clean(WidgetTester tester) {
  expect(latinLeftovers(tester, data: _data), isEmpty);
}

/// Looks at the whole of the screen's list, a phone's height at a time.
Future<void> _sweep(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(list).position;
  position.jumpTo(0);
  await tester.pumpAndSettle();
  _clean(tester);
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo(
      (position.pixels + 400).clamp(0, position.maxScrollExtent).toDouble(),
    );
    await tester.pumpAndSettle();
    _clean(tester);
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final list = find.byType(Scrollable).first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 200, scrollable: list);
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  _Server server,
  String code, {
  MachineScanner? scanner,
}) async {
  _phone(tester);
  await pumpInLanguage(
    tester,
    _themed(
      AmenitiesScreen(
        key: UniqueKey(),
        auth: await _auth(),
        repository: server.repository,
        scanner: scanner ?? (_) async => null,
        clock: () => _now,
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

/// Takes the snack bar down, so that the next one is not queued behind it.
Future<void> _dismiss(WidgetTester tester) async {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .removeCurrentSnackBar();
  await tester.pumpAndSettle();
}

/// Closes whatever sheet, dialog or screen is on top.
Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    testWidgets('$code: no word on a time tile is broken', (tester) async {
      final l10n = lookupAppLocalizations(Locale(code));
      await _show(tester, _Server(), code);
      await _tap(tester, find.text('Washing machine'));
      for (final note in [l10n.amenitiesSlotYours, l10n.amenitiesSlotFull, l10n.amenitiesSlotFree(2)]) {
        expect(textFaults(tester, find.text(note)), isEmpty);
      }
    });
  }

  test('English words for days and lengths of time are as before', () {
    expect(dayLabel('2027-01-11', _now), 'Mon 11');
    expect(dayInWords('2027-01-09', _now), 'today');
    expect(dayInWords('2027-01-10', _now), 'tomorrow');
    expect(dayInWords('2027-01-11', _now), 'Mon 11');
    expect(durationWords(const Duration(minutes: 45)), '45 min');
    expect(durationWords(const Duration(hours: 1)), '1 h');
    expect(durationWords(const Duration(minutes: 130)), '2 h 10 min');
    expect(durationWords(const Duration(days: 3)), '3 days');
  });

  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: bookings, orders, past ones and their dialogs', (
      tester,
    ) async {
      final server = _Server()
        ..orders = _orders()
        ..bookings = [
          _booking('b1', cancelFee: 2000),
          _booking(
            'b2',
            starts: '2027-01-10T06:00:00.000Z',
            ends: '2027-01-10T07:00:00.000Z',
            startBy: '2027-01-10T06:15:00.000Z',
          ),
          for (final status in [
            'completed',
            'cancelled',
            'late_cancelled',
            'no_show',
          ])
            _booking('p-$status', status: status, startBy: null),
        ];
      await _show(tester, server, code);
      expect(find.text(l10n.amenitiesTitle), findsOneWidget);
      expect(find.text(l10n.amenitiesScanToStart), findsOneWidget);
      await _sweep(tester);

      // Opened at the foot of the list, where every past row is then built.
      await _tap(tester, find.text(l10n.amenitiesLast30Days));
      for (final status in [
        l10n.amenitiesStatusUsed,
        l10n.amenitiesStatusCancelledLate,
        l10n.amenitiesStatusMissed,
        l10n.amenitiesCancelled,
        l10n.amenitiesCollected,
      ]) {
        expect(find.text(status, skipOffstage: false), findsWidgets);
      }
      _clean(tester);

      // The late fee, then the free cancellation of the one after.
      await _tap(tester, find.text(l10n.amenitiesCancelBooking));
      expect(find.text(l10n.amenitiesLateCancelBody('₹20')), findsOneWidget);
      _clean(tester);
      await _tap(tester, find.text(l10n.amenitiesKeepIt));
      await _tap(tester, find.widgetWithText(TextButton, l10n.commonCancel));
      expect(find.text(l10n.amenitiesNoCharge), findsOneWidget);
      _clean(tester);
      await _tap(
        tester,
        find.widgetWithText(TextButton, l10n.amenitiesCancelBooking).last,
      );
      expect(find.text(l10n.amenitiesBookingCancelled), findsOneWidget);
      _clean(tester);
      await _dismiss(tester);

      await _tap(tester, find.text(l10n.amenitiesCancelRequest));
      _clean(tester);
      await _tap(tester, find.text(l10n.amenitiesCancelRequest).last);
      expect(find.text(l10n.amenitiesRequestCancelled), findsOneWidget);
      await _dismiss(tester);

      await _tap(tester, find.text(l10n.amenitiesReportProblem));
      _clean(tester);
      await tester.enterText(find.byType(TextField), 'One shirt is missing');
      await tester.pump();
      await _tap(tester, find.text(l10n.amenitiesSend));
      expect(find.text(l10n.amenitiesReportSent), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: the pass before, during and after its time', (
      tester,
    ) async {
      for (final booking in [
        _booking('b1', status: 'in_use', startBy: null),
        _booking(
          'b1',
          starts: '2027-01-09T08:10:00.000Z',
          startBy: '2027-01-09T08:25:00.000Z',
        ),
        _booking(
          'b1',
          starts: '2027-01-12T08:10:00.000Z',
          startBy: '2027-01-12T08:25:00.000Z',
        ),
        _booking(
          'b1',
          starts: '2027-01-09T04:00:00.000Z',
          startBy: '2027-01-09T04:15:00.000Z',
        ),
      ]) {
        await _show(tester, _Server()..bookings = [booking], code);
        await _sweep(tester);
      }
    });

    testWidgets('$code: starting a machine', (tester) async {
      final server = _Server()..bookings = [_booking('b1')];
      await _show(tester, server, code, scanner: (_) async => 'pavio-unit:x');
      await _tap(tester, find.text(l10n.amenitiesScanToStart));
      expect(find.text(l10n.amenitiesStartedOn('Machine 1')), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: nothing to book, not allowed, and no connection', (
      tester,
    ) async {
      await _show(
        tester,
        _Server()
          ..amenities = []
          ..services = [],
        code,
      );
      expect(find.text(l10n.amenitiesNothingToBook), findsOneWidget);
      _clean(tester);

      await _show(
        tester,
        _Server()
          ..message = 'Ask the hostel to set up your rent billing.'
          ..slots = [],
        code,
      );
      await _sweep(tester);

      await _show(tester, _Server()..offline = true, code);
      expect(find.text(l10n.amenitiesLoadFailed), findsOneWidget);
      expect(find.text(l10n.amenitiesTryAgain), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: choosing and booking a time', (tester) async {
      final server = _Server();
      await _show(tester, server, code);
      await _tap(tester, find.text('Washing machine'));
      expect(find.text(l10n.amenitiesSlotYours), findsOneWidget);
      expect(find.text(l10n.amenitiesSlotFull), findsOneWidget);
      expect(find.text(l10n.amenitiesSlotFree(2)), findsOneWidget);
      _clean(tester);

      await tester.tap(find.text(clockTime(_twoPm)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesRuleCancel(60, '₹20')), findsOneWidget);
      expect(find.text(l10n.amenitiesRuleScanFee(15, '₹10')), findsOneWidget);
      _clean(tester);

      server.postsFail = true;
      await _tap(tester, find.text(l10n.amenitiesBookFor('₹50')));
      expect(find.text(l10n.amenitiesBookFailed), findsOneWidget);
      _clean(tester);

      server
        ..postsFail = false
        ..refusal = 'Someone has just taken that slot.';
      await _tap(tester, find.text(l10n.amenitiesBookFor('₹50')));
      expect(find.text('Someone has just taken that slot.'), findsOneWidget);

      server.refusal = null;
      await _tap(tester, find.text(l10n.amenitiesBookFor('₹50')));
      expect(find.text(l10n.amenitiesBooked), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: a free time, a closed day and times that fail', (
      tester,
    ) async {
      final server = _Server()..slotPrice = 0;
      await _show(tester, server, code);
      await _tap(tester, find.text('Washing machine'));
      expect(
        find.text(
          l10n.amenitiesSlotsNoCharge(
            lookupAppLocalizations(Locale(code)).amenitiesDurationHours(1),
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(clockTime(_twoPm)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesRuleNoCharge), findsOneWidget);
      expect(find.text(l10n.amenitiesBook), findsOneWidget);
      _clean(tester);
      await _back(tester);
      await _back(tester);

      server
        ..slots = []
        ..open = false;
      await _tap(tester, find.text('Washing machine'));
      expect(find.text(l10n.amenitiesNotOpenYet), findsOneWidget);
      _clean(tester);
      server.open = true;
      // Tomorrow's pill, which reads the day again.
      await tester.tap(find.text(l10n.amenitiesTomorrow));
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesNoTimesLeft), findsOneWidget);
      _clean(tester);
      server.offline = true;
      await tester.tap(find.text(l10n.commonToday));
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesSlotsLoadFailed), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: asking for a drop-off', (tester) async {
      final server = _Server();
      await _show(tester, server, code);
      await _tap(tester, find.text(l10n.amenitiesAskForADropOff));
      expect(find.text(l10n.amenitiesPricePerBag('₹80')), findsOneWidget);
      expect(find.text(l10n.amenitiesPricePerKg('₹60')), findsOneWidget);
      expect(find.byTooltip(l10n.amenitiesMore), findsOneWidget);
      _clean(tester);

      final send = find.widgetWithText(
        ElevatedButton,
        l10n.amenitiesAskForDropOff,
      );
      server.postsFail = true;
      await _tap(tester, send);
      expect(find.text(l10n.amenitiesActionFailed), findsOneWidget);
      _clean(tester);
      server.postsFail = false;
      await _tap(tester, send);
      expect(find.text(l10n.amenitiesAsked), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: the camera, refused and broken', (tester) async {
      const channel = MethodChannel(
        'dev.steenbakker.mobile_scanner/scanner/method',
      );
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      for (final (failure, words) in [
        ('refused', l10n.amenitiesCameraPermission),
        ('broken', l10n.amenitiesCameraFailed),
      ]) {
        messenger.setMockMethodCallHandler(channel, (call) async {
          // 2 is "denied", 1 is "allowed".
          if (call.method == 'state') return failure == 'refused' ? 2 : 1;
          if (call.method == 'request') return false;
          if (call.method == 'start') throw PlatformException(code: 'x');
          return null;
        });
        _phone(tester);
        await pumpInLanguage(tester, ScanScreen(key: UniqueKey()), code);
        await tester.pumpAndSettle();
        expect(find.text(l10n.amenitiesScanTitle), findsOneWidget);
        expect(find.text(words), findsOneWidget);
        _clean(tester);
      }
    });

    testWidgets('$code: the code to show at the desk', (tester) async {
      final handle = tester.ensureSemantics();
      _phone(tester);
      final server = _Server();
      final auth = await _auth();
      await pumpInLanguage(
        tester,
        _themed(
          CodeScreen(
            auth: auth,
            repository: server.repository,
            clock: () => _now,
          ),
        ),
        code,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesCodeHint), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.amenitiesCodeSemantics('4 8 2 1 3 1')),
        findsOneWidget,
      );
      _clean(tester);

      server.postsFail = true;
      await pumpInLanguage(
        tester,
        _themed(
          CodeScreen(
            key: UniqueKey(),
            auth: auth,
            repository: server.repository,
            clock: () => _now,
          ),
        ),
        code,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.amenitiesCodeFailed), findsOneWidget);
      _clean(tester);
      handle.dispose();
    });
  }
}
