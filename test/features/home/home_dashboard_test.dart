import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pavio_tenant_app/features/payments/payments_screen.dart';
import 'home_fixtures.dart';

Future<void> _pump(WidgetTester tester, HomeServer server) async {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(await server.app());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows what is owed, when, and the way to pay it', (
    tester,
  ) async {
    await _pump(tester, HomeServer());

    expect(find.text('Due Friday 15 January'), findsOneWidget);
    expect(find.text('₹7,500'), findsOneWidget);
    expect(find.text('All paid up'), findsNothing);
    expect(find.text('Room 204'), findsOneWidget);
    expect(find.text('Bed C'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Pay ₹7,500'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentsScreen), findsOneWidget);
  });

  testWidgets('says a late bill is overdue', (tester) async {
    await _pump(tester, HomeServer(dueDate: '2027-01-05'));

    expect(find.text('Overdue since Tuesday 5 January'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('a paid-up resident is offered nothing to pay', (tester) async {
    await _pump(tester, HomeServer(totalDue: 0));

    expect(find.text('All paid up'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('a rent service that is down never reads as paid up', (
    tester,
  ) async {
    final server = HomeServer(rentDown: true);
    await _pump(tester, server);

    expect(find.text('Could not load your rent.'), findsOneWidget);
    expect(find.text('All paid up'), findsNothing);

    server.rentDown = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('₹7,500'), findsOneWidget);
  });

  testWidgets('lines up meals and bookings by time, soonest first', (
    tester,
  ) async {
    await _pump(tester, HomeServer());

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget);
    expect(
      find.text('Rice, sambar and thoran\nServing until 2:00 PM'),
      findsOneWidget,
    );
    expect(find.text('4:00 PM'), findsOneWidget);
    expect(find.text('Machine 2'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Lunch')).dy,
      lessThan(tester.getTopLeft(find.text('Machine 2')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Machine 2')).dy,
      lessThan(tester.getTopLeft(find.text('Dinner')).dy),
    );
    // Breakfast was served before 1:00 PM.
    expect(find.text('Idli and chutney'), findsNothing);
  });

  testWidgets('raises what is waiting on the resident', (tester) async {
    await _pump(
      tester,
      HomeServer(leaseEnds: '2027-01-30', orderStatus: 'ready'),
    );

    expect(find.text('Ironing is ready to collect'), findsOneWidget);
    expect(find.text('Your lease ends in 21 days'), findsOneWidget);
  });

  testWidgets('leaves out food and amenities at a hostel with neither', (
    tester,
  ) async {
    await _pump(tester, HomeServer(food: false, amenities: false));

    expect(find.text('Food'), findsNothing);
    expect(find.text('Amenities'), findsNothing);
    expect(find.text('Coming up'), findsNothing);
    expect(find.text('Maintenance'), findsOneWidget);
  });

  testWidgets('keeps the way to a booking made before the plan lapsed', (
    tester,
  ) async {
    await _pump(
      tester,
      HomeServer(food: false, amenities: false, booked: true),
    );

    expect(find.text('Amenities'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      await HomeServer(orderStatus: 'ready', dueDate: '2027-01-05').app(),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Your account'), 200);

    // An overflow would have failed the test by now.
    expect(tester.takeException(), isNull);
  });
}
