import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pavio_tenant_app/features/auth/login_screen.dart';
import 'package:pavio_tenant_app/features/guests/guests_screen.dart';
import 'package:pavio_tenant_app/features/payments/payments_screen.dart';
import 'home_fixtures.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _launch(
  WidgetTester tester,
  HomeServer server, {
  Duration refreshAfter = const Duration(minutes: 1),
  String userId = 'account-1',
  bool tokenExpired = false,
}) async {
  // Replaces the whole tree first, so this is a new launch and not the same screen again.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    await server.app(
      refreshAfter: refreshAfter,
      userId: userId,
      tokenExpired: tokenExpired,
    ),
  );
}

/// A launch that has been used once, so the phone has something kept.
Future<void> _launchOnceThenAgain(
  WidgetTester tester,
  HomeServer server,
) async {
  await _launch(tester, server);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('draws what the phone kept before the server answers', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launchOnceThenAgain(tester, server);

    server.hold = Completer<void>();
    await _launch(tester, server);
    await tester.pump();
    await tester.pump();

    expect(find.text('₹7,500'), findsOneWidget);
    expect(find.text('Room 204'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Updating…'), findsOneWidget);

    server.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Updating…'), findsNothing);
    expect(find.text('₹7,500'), findsOneWidget);
  });

  testWidgets('has nothing to draw the first time, and says it is checking', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer()..hold = Completer<void>();
    await _launch(tester, server);
    await tester.pump();
    await tester.pump();

    expect(find.text('Checking your rent…'), findsOneWidget);
    expect(find.text('Updating…'), findsNothing);

    server.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a kept "All paid up" is not passed off as current', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer(totalDue: 0);
    await _launchOnceThenAgain(tester, server);
    expect(find.text('All paid up'), findsOneWidget);

    // A bill was raised while the app was closed.
    server.totalDue = 750000;
    server.hold = Completer<void>();
    await _launch(tester, server);
    await tester.pump();
    await tester.pump();

    expect(find.text('All paid up'), findsOneWidget);
    expect(find.text('Updating…'), findsOneWidget);

    server.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('All paid up'), findsNothing);
    expect(find.text('₹7,500'), findsOneWidget);
    expect(find.text('Updating…'), findsNothing);
  });

  testWidgets('offline, shows what was kept and says when it was checked', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launchOnceThenAgain(tester, server);

    server.offline = true;
    await _launch(tester, server);
    await tester.pumpAndSettle();

    expect(find.text('₹7,500'), findsOneWidget);
    expect(find.textContaining('Last checked'), findsOneWidget);
    expect(find.textContaining('Could not update'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    // Not the "Almost there" face, and not "Could not load your rent".
    expect(find.textContaining('Almost there'), findsNothing);
    expect(find.text('Could not load your rent.'), findsNothing);

    server.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last checked'), findsNothing);
    expect(find.text('₹7,500'), findsOneWidget);
  });

  testWidgets('never draws what was kept for another resident', (tester) async {
    _phone(tester);
    final server = HomeServer();
    await _launchOnceThenAgain(tester, server);

    server.hold = Completer<void>();
    await _launch(tester, server, userId: 'account-2');
    await tester.pump();
    await tester.pump();

    expect(find.text('₹7,500'), findsNothing);
    expect(find.text('Lunch'), findsNothing);
    expect(find.text('Checking your rent…'), findsOneWidget);

    server.hold!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('after Payments, asks again for rent and nothing else', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launch(tester, server);
    await tester.pumpAndSettle();
    expect(server.asked('/complaints'), 1);
    expect(server.asked('/tenant/me/food'), 1);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Pay ₹7,500'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentsScreen), findsOneWidget);

    // Paid on that screen.
    server.totalDue = 0;
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(find.text('All paid up'), findsOneWidget);
    expect(server.asked('/complaints'), 1);
    expect(server.asked('/tenant/me/food'), 1);
    expect(server.asked('/tenant/me/documents'), 1);
    expect(server.asked('/tenant/me/bookings'), 1);
  });

  testWidgets('after Guests, which changes nothing on Home, asks for nothing', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launch(tester, server);
    await tester.pumpAndSettle();
    final before = server.asked('/payments/v1/tenant/me/invoices');

    await tester.tap(find.text('Guests'));
    await tester.pumpAndSettle();
    expect(find.byType(GuestsScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(server.asked('/payments/v1/tenant/me/invoices'), before);
    expect(server.asked('/complaints'), 1);
  });

  testWidgets('coming back to the app asks again once it has been a while', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launch(tester, server, refreshAfter: Duration.zero);
    await tester.pumpAndSettle();
    expect(find.text('₹7,500'), findsOneWidget);

    server.totalDue = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('All paid up'), findsOneWidget);
    expect(server.asked('/complaints'), 2);
  });

  testWidgets('coming back at once does not ask again', (tester) async {
    _phone(tester);
    final server = HomeServer();
    await _launch(tester, server);
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(server.asked('/complaints'), 1);
  });

  testWidgets('a slow answer from before cannot overwrite a newer one', (
    tester,
  ) async {
    _phone(tester);
    final server = HomeServer();
    await _launch(tester, server, refreshAfter: Duration.zero);
    await tester.pumpAndSettle();

    // First come back: the server is slow and still says rent is due.
    server.hold = Completer<void>();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    final slow = server.hold!;

    // Second come back, answered at once with rent paid.
    server.hold = null;
    server.totalDue = 0;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('All paid up'), findsOneWidget);

    slow.complete();
    await tester.pumpAndSettle();
    expect(find.text('All paid up'), findsOneWidget);
    expect(find.text('₹7,500'), findsNothing);
  });

  group('with an access token that has run out', () {
    testWidgets('draws what the phone kept while the token is being renewed', (
      tester,
    ) async {
      _phone(tester);
      final server = HomeServer();
      await _launchOnceThenAgain(tester, server);

      // The renewal, like every request, is waiting on the network.
      server.hold = Completer<void>();
      await _launch(tester, server, tokenExpired: true);
      await tester.pump();
      await tester.pump();

      expect(find.text('₹7,500'), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Updating…'), findsOneWidget);
      expect(server.asked('/auth/v1/refresh'), 1);

      server.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Updating…'), findsNothing);
      expect(find.text('₹7,500'), findsOneWidget);
    });

    testWidgets('offline, still shows the resident\'s own Home', (tester) async {
      _phone(tester);
      final server = HomeServer();
      await _launchOnceThenAgain(tester, server);

      server.offline = true;
      await _launch(tester, server, tokenExpired: true);
      await tester.pumpAndSettle();

      expect(find.text('Amit'), findsOneWidget);
      expect(find.text('₹7,500'), findsOneWidget);
      expect(find.textContaining('Could not update'), findsOneWidget);
      expect(find.textContaining('Almost there'), findsNothing);
      expect(find.byType(LoginScreen), findsNothing);

      server.offline = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not update'), findsNothing);
    });

    testWidgets('an outage during the renewal does not sign the resident out', (
      tester,
    ) async {
      _phone(tester);
      final server = HomeServer()..refreshStatus = 503;
      await _launch(tester, server, tokenExpired: true);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Amit'), findsOneWidget);
      expect(find.text('Could not load your rent.'), findsOneWidget);
    });

    testWidgets('goes to sign-in when the session has really ended', (
      tester,
    ) async {
      _phone(tester);
      final server = HomeServer()..refreshStatus = 401;
      await _launch(tester, server, tokenExpired: true);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Namaskaram'), findsNothing);
    });
  });
}
