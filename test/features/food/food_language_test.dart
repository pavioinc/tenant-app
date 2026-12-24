import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_repository.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/food/food_repository.dart';
import 'package:pavio_tenant_app/features/food/food_screen.dart';
import 'package:pavio_tenant_app/features/food/food_times.dart';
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

// 11:30 AM in India on Saturday 9 January 2027.
final _now = DateTime.utc(2027, 1, 9, 6);

/// What a person or the server wrote, and intl's own AM and PM.
final _data = <Pattern>[
  'Breakfast',
  'Lunch',
  'Snacks',
  'Supper',
  'Dinner',
  'Idli and sambar',
  'Rice and dal',
  'Chapati and paneer',
  'Egg curry',
  'Curd',
  'Payasam',
  'Full board',
  'Ordering is paused for your account.',
  'You have used your skips.',
  RegExp(r'\b(AM|PM|am|pm)\b'),
];

Map<String, dynamic> _meal(
  String name, {
  String date = '2027-01-09',
  bool open = true,
  bool covered = true,
  bool skipped = false,
  bool paused = false,
  bool collected = false,
  String? dishes = 'Rice and dal',
  bool veg = true,
  List<Map<String, dynamic>> orders = const [],
  List<Map<String, dynamic>> extras = const [],
}) => {
  'meal_id': name.toLowerCase(),
  'name': name,
  'serves_from': '12:30',
  'serves_to': '14:00',
  'cutoff_at': '${date}T12:30:00.000Z',
  'open': open,
  'dishes': dishes,
  'veg': dishes == null ? null : veg,
  'covered': covered,
  'paused': paused,
  'skipped': skipped,
  'collected': collected,
  'orders': orders,
  'extras': extras,
};

Map<String, dynamic> _extra(String name, int? left, {bool veg = true}) => {
  'item_id': name,
  'name': name,
  'price': 4000,
  'veg': veg,
  'left': left,
};

const _preorder = {
  'preorder_id': 'p1',
  'item_name': 'Egg curry',
  'quantity': 2,
  'amount': 8000,
  'can_cancel': true,
};

Map<String, dynamic> _plan({
  bool compulsory = false,
  String? endsOn,
  String startsOn = '2027-01-01',
  int? maxSkips = 8,
  int skipCredit = 4000,
  int skipsUsed = 1,
}) => {
  'plan_id': 'full',
  'name': 'Full board',
  'price': 300000,
  'starts_on': startsOn,
  'ends_on': endsOn,
  'compulsory': compulsory,
  'meal_ids': ['breakfast', 'lunch', 'dinner'],
  'skip_credit': skipCredit,
  'skips_used': skipsUsed,
  'max_skips': maxSkips,
  'earliest_pause': '2027-01-11',
  'pauses': [
    {'pause_id': 'z1', 'from': '2027-01-20', 'to': '2027-01-22'},
    {'pause_id': 'z2', 'from': '2027-01-08', 'to': '2027-01-09'},
  ],
};

Map<String, dynamic> _offer({
  bool compulsory = false,
  int skipCredit = 4000,
  int? maxSkips = 8,
}) => {
  'plan_id': 'full',
  'name': 'Full board',
  'price': 300000,
  'compulsory': compulsory,
  'skip_credit': skipCredit,
  'max_skips': maxSkips,
  'meals': ['Breakfast', 'Lunch', 'Dinner'],
  'starts_on': '2027-01-10',
};

List<Map<String, dynamic>> _meals() => [
  _meal('Breakfast', open: false, collected: true, dishes: 'Idli and sambar'),
  _meal(
    'Lunch',
    veg: false,
    orders: [_preorder],
    extras: [
      _extra('Egg curry', 2, veg: false),
      _extra('Curd', null),
      _extra('Payasam', 0),
    ],
  ),
  _meal('Snacks', skipped: true, dishes: null),
  _meal('Supper', paused: true),
  _meal('Dinner', covered: false),
];

Map<String, dynamic> _overview({
  Map<String, dynamic>? plan,
  List<Map<String, dynamic>> offers = const [],
  List<Map<String, dynamic>>? today,
  String? message,
  bool available = true,
}) => {
  'available': available,
  'can_order': message == null,
  'reason': null,
  'message': message,
  'reminders': false,
  'credit': {'limit': 200000, 'owed': 4000},
  'plan': plan,
  'plans': offers,
  'days': [
    {'date': '2027-01-09', 'meals': today ?? _meals()},
    {
      'date': '2027-01-10',
      'meals': [
        _meal('Dinner', date: '2027-01-10', dishes: 'Chapati and paneer'),
      ],
    },
    {'date': '2027-01-11', 'meals': <Object>[]},
  ],
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

class _Server {
  _Server(this.overview);

  Map<String, dynamic> overview;
  bool offline = false;
  bool changesFail = false;
  String? refusal;

  /// The body of the last change asked for.
  String? sent;

  FoodRepository get repository => FoodRepository(
    apiClient: ApiClient(
      httpClient: MockClient((request) async {
        if (request.method == 'GET') {
          if (offline) throw const FormatException('offline');
          return _json(overview);
        }
        sent = request.body;
        if (changesFail) throw const FormatException('offline');
        if (refusal != null) {
          return _json({'error': 'x', 'message': refusal}, 409);
        }
        return _json(overview);
      }),
    ),
  );

  AmenitiesRepository get codes => AmenitiesRepository(
    apiClient: ApiClient(
      httpClient: MockClient(
        (request) async => _json({
          'code': '482131',
          'qr_payload': 'pavio-resident:token',
          'expires_at': '2027-01-09T06:02:00.000Z',
        }, 201),
      ),
    ),
  );
}

Future<void> _show(WidgetTester tester, _Server server, String code) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpInLanguage(
    tester,
    // The app's theme, so buttons and fields have their real size.
    Theme(
      data: PavioTheme.light(),
      child: FoodScreen(
        key: UniqueKey(),
        auth: await _auth(),
        repository: server.repository,
        codes: server.codes,
        clock: () => _now,
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

void _clean(WidgetTester tester) {
  expect(latinLeftovers(tester, data: _data), isEmpty);
}

/// The screen's own list: the first that scrolls downwards.
Finder get _list => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Looks at the whole of the screen, a phone's height at a time.
Future<void> _sweep(WidgetTester tester) async {
  final position = tester.state<ScrollableState>(_list).position;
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

/// Scrolls to [finder] from the top and taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    tester.state<ScrollableState>(_list).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 200, scrollable: _list);
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// The label of the OK button of the open date picker.
String _ok(WidgetTester tester) => MaterialLocalizations.of(tester.element(find.byType(Dialog))).okButtonLabel;

/// Takes the snack bar down, so that the next one is not queued behind it.
Future<void> _dismiss(WidgetTester tester) async {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .removeCurrentSnackBar();
  await tester.pumpAndSettle();
}

/// The snack bar says [words] and nothing on screen is left in English.
Future<void> _said(WidgetTester tester, String words) async {
  expect(find.text(words), findsOneWidget);
  _clean(tester);
  await _dismiss(tester);
}

void main() {
  setUpAll(loadAppFonts);

  test('English words for times and lists are as before', () {
    expect(mealTime('19:30'), '7:30 PM');
    expect(mealTime('00:05'), '12:05 AM');
    expect(
      cutoffWords(DateTime.utc(2027, 1, 9, 15, 30), _now),
      '9:00 PM today',
    );
    expect(dayRange('2026-12-24', '2026-12-28'), '24 Dec to 28 Dec 2026');
    expect(listWords(['Breakfast']), 'Breakfast');
    expect(listWords(['Breakfast', 'Lunch']), 'Breakfast and Lunch');
  });

  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: the day, the plan and its meals', (tester) async {
      final handle = tester.ensureSemantics();
      await _show(tester, _Server(_overview(plan: _plan())), code);
      expect(find.text(l10n.foodTitle), findsOneWidget);
      expect(find.text(l10n.commonToday), findsOneWidget);
      expect(find.text(l10n.amenitiesTomorrow), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(l10n.foodVegetarian)), findsWidgets);
      await _sweep(tester);
      for (final words in [
        l10n.foodStandingPaused,
        l10n.foodStandingSkipped,
        l10n.foodMenuNotSet,
        l10n.foodEatAfterAll,
        l10n.foodSkipsUsed(1, 8),
        l10n.foodCancelPause,
        l10n.foodEndPause,
        l10n.foodPauseSomeDays,
        l10n.foodLeaveThePlan,
        l10n.foodRemindMe,
        l10n.amenitiesLimitUsed('₹40', '₹2,000'),
      ]) {
        tester.state<ScrollableState>(_list).position.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(words),
          150,
          scrollable: _list,
        );
      }
      handle.dispose();
    });

    testWidgets('$code: the other ways a plan can stand', (tester) async {
      for (final plan in [
        _plan(compulsory: true, endsOn: '2027-01-31', maxSkips: null),
        _plan(startsOn: '2027-02-01', skipCredit: 0),
        _plan(skipCredit: 0, maxSkips: null, skipsUsed: 0),
        _plan(maxSkips: null),
      ]) {
        await _show(tester, _Server(_overview(plan: plan)), code);
        await _sweep(tester);
      }
    });

    testWidgets('$code: skipping, reminders and pauses', (tester) async {
      final server = _Server(_overview(plan: _plan()));
      await _show(tester, server, code);
      final today = l10n.amenitiesDayToday;

      await _tap(tester, find.text(l10n.foodSkipThisMeal));
      await _said(tester, l10n.foodMealSkippedCredit('Lunch', today, '₹40'));
      await _tap(tester, find.text(l10n.foodEatAfterAll));
      await _said(tester, l10n.foodMealBackOn('Snacks', today));
      await _tap(tester, find.byType(Switch));
      await _said(tester, l10n.foodRemindersOn);
      await _tap(tester, find.text(l10n.foodCancelPause));
      await _said(tester, l10n.foodPauseEnded);

      await _tap(tester, find.text(l10n.foodPauseSomeDays));
      // Telugu picks both days in one range picker.
      expect(find.text(code == 'te' ? l10n.foodAwayDays : l10n.foodFirstDayAway), findsOneWidget);
      _clean(tester);
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();
      if (code != 'te') {
        await tester.tap(find.text(_ok(tester)));
        await tester.pumpAndSettle();
        expect(find.text(l10n.foodLastDayAway), findsOneWidget);
      }
      expect(find.text(l10n.foodPause), findsOneWidget);
      _clean(tester);
      await tester.tap(find.text('22').first);
      await tester.pumpAndSettle();
      _clean(tester);
      await tester.tap(find.text(l10n.foodPause));
      await tester.pumpAndSettle();
      final range = find.textContaining(l10n.foodMealsPaused(''));
      expect(range, findsOneWidget);
      _clean(tester);
      await _dismiss(tester);

      server.refusal = 'You have used your skips.';
      await _tap(tester, find.text(l10n.foodSkipThisMeal));
      await _said(tester, 'You have used your skips.');
      server
        ..refusal = null
        ..changesFail = true;
      await _tap(tester, find.text(l10n.foodSkipThisMeal));
      await _said(tester, l10n.amenitiesActionFailed);
    });

    testWidgets('$code: cancelling an order and leaving the plan', (
      tester,
    ) async {
      await _show(tester, _Server(_overview(plan: _plan())), code);

      await _tap(tester, find.widgetWithText(TextButton, l10n.commonCancel));
      expect(find.text(l10n.foodCancelItemTitle('Egg curry')), findsOneWidget);
      expect(find.text(l10n.amenitiesNoCharge), findsOneWidget);
      _clean(tester);
      await _tap(tester, find.text(l10n.foodCancelOrder));
      await _said(tester, l10n.foodOrderCancelled);

      await _tap(tester, find.text(l10n.foodLeaveThePlan));
      expect(find.text(l10n.foodLeaveBody), findsOneWidget);
      _clean(tester);
      // The card behind has a button that may read the same.
      await _tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, l10n.foodLeavePlan),
        ),
      );
      await _said(tester, l10n.foodLeft);
    });

    testWidgets('$code: ordering an extra', (tester) async {
      final server = _Server(_overview(plan: _plan()));
      await _show(tester, server, code);

      await _tap(tester, find.text(l10n.foodOrderExtra));
      expect(
        find.text(l10n.foodExtraWith('Lunch', l10n.amenitiesDayToday)),
        findsOneWidget,
      );
      expect(find.text(l10n.foodChooseItem), findsOneWidget);
      expect(find.text(l10n.foodSoldOut), findsOneWidget);
      expect(find.text(l10n.foodLeftCount(2)), findsOneWidget);
      _clean(tester);
      await _tap(tester, find.text('Egg curry').last);
      expect(find.byTooltip(l10n.foodOneMore), findsOneWidget);
      expect(find.byTooltip(l10n.foodOneLess), findsOneWidget);
      final order = find.text(l10n.foodOrderFor('₹40'));
      server.changesFail = true;
      await _tap(tester, order);
      expect(find.text(l10n.foodOrderFailed), findsOneWidget);
      _clean(tester);
      server.changesFail = false;
      await _tap(tester, order);
      await _said(tester, l10n.foodOrdered);
    });

    testWidgets('$code: joining a plan', (tester) async {
      for (final offer in [
        _offer(),
        _offer(compulsory: true, skipCredit: 0, maxSkips: null),
      ]) {
        // Nothing coming today, so the offer is at the top.
        await _show(
          tester,
          _Server(
            _overview(offers: [offer], today: [_meal('Lunch', covered: false)]),
          ),
          code,
        );
        expect(find.text(l10n.foodMealPlans), findsOneWidget);
        await _sweep(tester);
        await _tap(tester, find.text(l10n.foodJoinNamed('Full board')));
        expect(find.text(l10n.foodJoinTitle('Full board')), findsOneWidget);
        _clean(tester);
        await _tap(tester, find.text(l10n.foodJoinPlan));
        await _said(tester, l10n.foodYouAreOn('Full board'));
      }
      await _show(
        tester,
        _Server(_overview(plan: _plan(), offers: [_offer()])),
        code,
      );
      await _sweep(tester);
    });

    testWidgets('$code: the code for collecting food', (tester) async {
      await _show(tester, _Server(_overview(plan: _plan())), code);
      await _tap(tester, find.text(l10n.amenitiesShowMyCode));
      expect(find.text(l10n.foodCodeHint), findsOneWidget);
      _clean(tester);
    });

    testWidgets('$code: not allowed, no meals and no connection', (
      tester,
    ) async {
      await _show(
        tester,
        _Server(
          _overview(
            message: 'Ordering is paused for your account.',
            today: [_meal('Lunch', covered: false)],
          ),
        ),
        code,
      );
      await _sweep(tester);

      await _show(tester, _Server(_overview(available: false)), code);
      expect(find.text(l10n.foodNoMealsHere), findsOneWidget);
      _clean(tester);

      await _show(tester, _Server(_overview())..offline = true, code);
      expect(find.text(l10n.amenitiesLoadFailed), findsOneWidget);
      expect(find.text(l10n.amenitiesTryAgain), findsOneWidget);
      _clean(tester);
    });
  }

  // Flutter's date pickers give their header one line for each part.
  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    // English and Telugu pick both days in one range picker. The other languages pick one day at a
    // time, as the range picker's header has no room for their words.
    final dayByDay = !const ['en', 'te'].contains(code);
    final l10n = lookupAppLocalizations(Locale(code));

    Future<void> press(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('$code: every word of the pause date picking is whole', (tester) async {
      final server = _Server(_overview(plan: _plan()));
      for (final width in [360.0, 320.0]) {
        await _show(tester, server, code);
        tester.view.physicalSize = Size(width, 690);
        await tester.pumpAndSettle();
        // At 320 px the range picker's own "End Date" is cut, in English as it always was.
        void whole() {
          if (code != 'en' || width == 360) expect(textFaults(tester, find.byType(Dialog)), isEmpty, reason: '$width');
        }

        await _tap(tester, find.text(l10n.foodPauseSomeDays));
        expect(find.byType(DateRangePickerDialog), dayByDay ? findsNothing : findsOneWidget);
        whole();
        await press(tester, find.text('20').first);
        whole();
        if (dayByDay) {
          await press(tester, find.text(_ok(tester)));
          whole();
        }
        await press(tester, find.text('22').first);
        whole();
        await press(tester, find.text(l10n.foodPause));
        expect(jsonDecode(server.sent!), {'from': '2027-01-20', 'to': '2027-01-22'});
        await _dismiss(tester);
      }
    });

    testWidgets('$code: no pause without both days chosen', (tester) async {
      final server = _Server(_overview(plan: _plan()));
      await _show(tester, server, code);
      Future<void> open() => _tap(tester, find.text(l10n.foodPauseSomeDays));
      void nothing() {
        expect(find.byType(Dialog), findsNothing);
        expect(server.sent, isNull);
      }

      if (!dayByDay) {
        // Save does nothing with no day, or with the first day only.
        await open();
        await press(tester, find.text(l10n.foodPause));
        await press(tester, find.text('20').first);
        await press(tester, find.text(l10n.foodPause));
        expect(find.byType(DateRangePickerDialog), findsOneWidget);
        expect(server.sent, isNull);
        await press(tester, find.byType(CloseButton));
        nothing();
        return;
      }

      String cancel() => MaterialLocalizations.of(tester.element(find.byType(Dialog))).cancelButtonLabel;
      void toldNothingHappened() {
        nothing();
        expect(find.text(l10n.foodNotPaused), findsOneWidget);
      }

      // OK with nothing tapped.
      await open();
      await press(tester, find.text(_ok(tester)));
      toldNothingHappened();

      // The first day chosen, then OK with no last day tapped.
      await open();
      await press(tester, find.text('20').first);
      await press(tester, find.text(_ok(tester)));
      await press(tester, find.text(l10n.foodPause));
      toldNothingHappened();

      // Cancelled at either step, even with a day tapped.
      await open();
      await press(tester, find.text('20').first);
      await press(tester, find.text(cancel()));
      toldNothingHappened();
      await open();
      await press(tester, find.text('20').first);
      await press(tester, find.text(_ok(tester)));
      await press(tester, find.text('22').first);
      await press(tester, find.text(cancel()));
      toldNothingHappened();
    });

    if (dayByDay) {
      testWidgets('$code: the calendar opens on the first month that can be picked', (tester) async {
        // Today is 9 January, and the plan can first be paused in February.
        final server = _Server(_overview(plan: {..._plan(), 'earliest_pause': '2027-02-03'}));
        await _show(tester, server, code);
        await _tap(tester, find.text(l10n.foodPauseSomeDays));
        final material = MaterialLocalizations.of(tester.element(find.byType(Dialog)));
        expect(find.text(material.formatMonthYear(DateTime(2027, 2))), findsOneWidget);
        await press(tester, find.text('5').first);
        await press(tester, find.text(_ok(tester)));
        expect(find.text(material.formatMonthYear(DateTime(2027, 2))), findsOneWidget);
        await press(tester, find.text('6').first);
        await press(tester, find.text(l10n.foodPause));
        expect(jsonDecode(server.sent!), {'from': '2027-02-05', 'to': '2027-02-06'});
      });
    }
  }
}
