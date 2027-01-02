import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/razorpay_checkout.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/url_opener.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/payments/billing_repository.dart';
import 'package:pavio_tenant_app/features/payments/money.dart';
import 'package:pavio_tenant_app/features/payments/payments_repository.dart';
import 'package:pavio_tenant_app/features/payments/payments_screen.dart';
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

class _InMemoryCacheStore implements CacheStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _FakeRazorpayCheckout implements RazorpayCheckout {
  CheckoutOrder? openedWith;
  bool succeed = true;
  String failureMessage = 'Payment cancelled';
  bool answers = true;
  int opened = 0;

  @override
  void open({
    required CheckoutOrder order,
    required String name,
    required String description,
    required void Function() onSuccess,
    required void Function(String message) onError,
  }) {
    openedWith = order;
    opened++;
    if (!answers) return;
    if (succeed) {
      onSuccess();
    } else {
      onError(failureMessage);
    }
  }

  @override
  void dispose() {}
}

http.Response _json(Map<String, dynamic> body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Widget _wrap(Widget child) =>
    MaterialApp(theme: PavioTheme.light(), home: child);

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

const _invoiceJson = {
  'invoice_id': 'invoice-1',
  'amount': 150000,
  'currency': 'INR',
  'due_date': '2026-08-15',
  'status': 'pending',
};

const _emptyTransactions = {'transactions': []};

/// Routes a fake client's responses by path, since the screen now calls two GET
/// endpoints (invoices + transactions) instead of one.
http.Client _clientFor({
  Map<String, dynamic> invoices = const {'invoices': [], 'total_due': 0},
  Map<String, dynamic> transactions = _emptyTransactions,
  Map<String, dynamic>? orderResponse,
  Map<String, dynamic> charges = const {'charges': [], 'unbilled_total': 0},
}) {
  return MockClient((request) async {
    if (request.method == 'POST') {
      return _json(orderResponse!, 201);
    }
    if (request.url.path.endsWith('/charges')) {
      return _json(charges, 200);
    }
    if (request.url.path.endsWith('/transactions')) {
      return _json(transactions, 200);
    }
    return _json(invoices, 200);
  });
}

class _FakeUrlOpener implements UrlOpener {
  String? opened;

  @override
  Future<bool> open(String url) async {
    opened = url;
    return true;
  }
}

const _ironing = {
  'description': 'Ironing',
  'quantity': 5,
  'amount': 5000,
  'service_date': '2026-08-02',
};

/// The resident's billing routes: one invoice with a grouped ironing line and rent.
http.Client _billingClient() {
  const invoice = {
    'invoice_id': 'invoice-1',
    'amount': 804000,
    'due_date': '2026-08-15',
    'status': 'paid',
  };
  return MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/charges')) {
      return _json({
        'charges': [_ironing],
        'unbilled_total': 5000,
      }, 200);
    }
    if (path.endsWith('/tenant/me/invoices')) {
      return _json({
        'invoices': [invoice],
      }, 200);
    }
    if (path.endsWith('/pdf')) {
      return _json({'download_url': 'https://example.test/invoice.pdf'}, 200);
    }
    return _json({
      ...invoice,
      'lines': [
        {'description': 'Rent', 'quantity': 1, 'amount': 800000, 'charges': []},
        {
          'description': 'Washing machine',
          'quantity': 2,
          'amount': 4000,
          'charges': [
            {
              ..._ironing,
              'description': 'Washing machine',
              'quantity': 1,
              'amount': 2000,
              'service_date': '2026-07-03',
            },
            {
              ..._ironing,
              'description': 'Washing machine',
              'quantity': 1,
              'amount': 2000,
              'service_date': '2026-07-09',
            },
          ],
        },
      ],
    }, 200);
  });
}

void main() {
  test('formats paise with Indian grouping, paise only when present', () {
    expect(formatPaise(10304000), '₹1,03,040');
    expect(formatPaise(-16050), '-₹160.50');
    expect(withQuantity('Ironing', 5.0), 'Ironing × 5');
  });

  testWidgets('shows what is not yet billed', (tester) async {
    final auth = await _connectedAuth();
    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: _billingClient()),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ironing × 5'), findsOneWidget);
    expect(find.text('2 Aug 2026'), findsOneWidget);
    expect(
      find.text('Total ₹50. This goes on your next invoice.'),
      findsOneWidget,
    );
  });

  testWidgets('a resident in credit is told so, not promised an invoice', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final client = MockClient(
      (request) async => _json({
        'charges': [
          {
            ..._ironing,
            'description': 'Credit owed after check-out',
            'quantity': 1,
            'amount': -512129,
          },
        ],
        'unbilled_total': -512129,
      }, 200),
    );
    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You are in credit by ₹5,121.29.'), findsOneWidget);
    expect(find.textContaining('next invoice'), findsNothing);
  });

  testWidgets('a paid invoice opens to its lines, each use, and the PDF', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final opener = _FakeUrlOpener();
    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: _billingClient()),
          ),
          cacheStore: _InMemoryCacheStore(),
          urlOpener: opener,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('All invoices'));
    await tester.pumpAndSettle();
    expect(find.text('Due 15 Aug 2026 · Paid'), findsOneWidget);

    await tester.tap(find.text('₹8,040'));
    await tester.pumpAndSettle();
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Washing machine × 2'), findsOneWidget);
    expect(find.text('3 Jul 2026 · Washing machine'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);

    await tester.tap(find.text('Download PDF'));
    await tester.pumpAndSettle();
    expect(opener.opened, 'https://example.test/invoice.pdf');
  });

  testWidgets('shows nothing due and hides the Pay bar with nothing pending', (
    tester,
  ) async {
    final auth = await _connectedAuth();

    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nothing to Pay'), findsOneWidget);
    expect(find.text('No recent activity'), findsOneWidget);
    // No CTA to pay ₹0 — the pinned Pay bar only exists when there's something to pay.
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets(
    'shows the gold rent-due hero, due date, and invoice count (1c mock)',
    (tester) async {
      final auth = await _connectedAuth();
      final client = _clientFor(
        invoices: {
          'invoices': [_invoiceJson],
          'total_due': 150000,
        },
      );

      await tester.pumpWidget(
        _wrap(
          PaymentsScreen(
            authRepository: auth,
            paymentsRepository: PaymentsRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            billingRepository: BillingRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: _InMemoryCacheStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Amount due'), findsOneWidget);
      expect(find.text('₹1,500'), findsOneWidget);
      // 2026-08-15 is a Saturday.
      expect(find.text('Saturday 15 August · 1 invoice'), findsOneWidget);
      expect(find.text('See the 1 invoice'), findsOneWidget);
      expect(find.text('Pay ₹1,500'), findsOneWidget);
    },
  );

  testWidgets('See the invoices reveals the pending invoice in a sheet', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final client = _clientFor(
      invoices: {
        'invoices': [_invoiceJson],
        'total_due': 150000,
      },
    );

    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Due 15 Aug 2026'), findsNothing);

    await tester.tap(find.text('See the 1 invoice'));
    await tester.pumpAndSettle();

    expect(find.text('Due 15 Aug 2026'), findsOneWidget);
    expect(find.text('Pay'), findsOneWidget);
  });

  testWidgets(
    'renders confirmed payments with their billing period and method, excludes pending charges',
    (tester) async {
      final auth = await _connectedAuth();
      final client = _clientFor(
        transactions: {
          'transactions': [
            {
              'transaction_id': 'invoice-1',
              'type': 'charge',
              'title': 'Scheduled Charges',
              'subtitle': null,
              'amount': 179700,
              'currency': 'INR',
              'date': '2026-10-01',
            },
            {
              'transaction_id': 'payment-1',
              'type': 'payment',
              'title': 'Rent · August',
              'subtitle': 'UPI',
              'amount': 330000,
              'currency': 'INR',
              'date': '2026-08-05',
            },
            {
              'transaction_id': 'payment-2',
              'type': 'payment',
              'title': 'Payment',
              'subtitle': null,
              'amount': 660000,
              'currency': 'INR',
              'date': '2026-03-01',
            },
          ],
        },
      );

      await tester.pumpWidget(
        _wrap(
          PaymentsScreen(
            authRepository: auth,
            paymentsRepository: PaymentsRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            billingRepository: BillingRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: _InMemoryCacheStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The recent-payments section is paid history only — pending charges belong to the
      // hero/invoices sheet above, not here (1c's own separation of "due" from "paid").
      expect(find.text('Scheduled Charges'), findsNothing);
      expect(find.text('₹1,797'), findsNothing);

      expect(find.text('Rent · August'), findsOneWidget);
      expect(find.text('Paid 5 Aug 2026 · UPI'), findsOneWidget);
      expect(find.text('₹3,300'), findsOneWidget);

      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('Paid 1 Mar 2026'), findsOneWidget);
      expect(find.text('₹6,600'), findsOneWidget);
    },
  );

  testWidgets(
    'paying creates an order and opens checkout with the right amount',
    (tester) async {
      final auth = await _connectedAuth();
      final client = _clientFor(
        invoices: {
          'invoices': [_invoiceJson],
          'total_due': 150000,
        },
        orderResponse: {
          'payment_id': 'payment-1',
          'invoice_id': 'invoice-1',
          'razorpay_order_id': 'order_123',
          'key_id': 'rzp_test_key',
        },
      );
      final checkout = _FakeRazorpayCheckout();

      await tester.pumpWidget(
        _wrap(
          PaymentsScreen(
            authRepository: auth,
            paymentsRepository: PaymentsRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            billingRepository: BillingRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: _InMemoryCacheStore(),
            checkout: checkout,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pay ₹1,500'));
      await tester.pumpAndSettle();

      expect(checkout.openedWith?.keyId, 'rzp_test_key');
      expect(checkout.openedWith?.razorpayOrderId, 'order_123');
      expect(checkout.openedWith?.amountMinorUnits, 150000);
      expect(find.textContaining('Payment submitted'), findsOneWidget);
    },
  );

  testWidgets('shows an error when checkout fails', (tester) async {
    final auth = await _connectedAuth();
    final client = _clientFor(
      invoices: {
        'invoices': [_invoiceJson],
        'total_due': 150000,
      },
      orderResponse: {
        'payment_id': 'payment-1',
        'invoice_id': 'invoice-1',
        'razorpay_order_id': 'order_123',
        'key_id': 'rzp_test_key',
      },
    );
    final checkout = _FakeRazorpayCheckout()
      ..succeed = false
      ..failureMessage = 'Payment cancelled by user';

    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
          checkout: checkout,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pay ₹1,500'));
    await tester.pumpAndSettle();

    expect(find.text('Payment cancelled by user'), findsOneWidget);
  });

  testWidgets(
    'shows cached data with a stale banner and lets Reconnect retry the fetch when offline',
    (tester) async {
      final auth = await _connectedAuth();
      final cache = _InMemoryCacheStore();
      await cache.write(
        'u.account-1.payments_invoices',
        jsonEncode({
          'data': {
            'invoices': [_invoiceJson],
            'total_due': 150000,
          },
          'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
        }),
      );
      final client = MockClient(
        (request) async => throw const SocketException('no route to host'),
      );

      await tester.pumpWidget(
        _wrap(
          PaymentsScreen(
            authRepository: auth,
            paymentsRepository: PaymentsRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            billingRepository: BillingRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: cache,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Showing saved data from'), findsOneWidget);
      expect(find.text('Reconnect'), findsOneWidget);

      // Enabled (not disabled-with-a-misleading-label) — tapping it actually retries the
      // fetch rather than doing nothing. Still offline, so it falls back to the same
      // cached data again without crashing.
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Reconnect'),
      );
      expect(button.onPressed, isNotNull);

      await tester.tap(find.text('Reconnect'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Showing saved data from'), findsOneWidget);
    },
  );

  testWidgets('a double tap on Download PDF asks for it once', (tester) async {
    final auth = await _connectedAuth();
    final billing = _billingClient();
    var asked = 0;
    final answer = Completer<void>();
    final counting = MockClient((request) async {
      if (request.url.path.endsWith('/pdf')) {
        asked++;
        await answer.future;
      }
      final response = await billing.get(
        request.url,
        headers: request.headers,
      );
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
      );
    });
    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: auth,
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: _clientFor()),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: counting),
          ),
          cacheStore: _InMemoryCacheStore(),
          urlOpener: _FakeUrlOpener(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All invoices'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('₹8,040'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download PDF'));
    await tester.tap(find.text('Download PDF'));
    await tester.pump();
    await tester.tap(find.text('Download PDF'), warnIfMissed: false);
    await tester.pump();
    expect(asked, 1);

    answer.complete();
    await tester.pumpAndSettle();
  });

  const orderJson = {
    'payment_id': 'payment-1',
    'invoice_id': 'invoice-1',
    'razorpay_order_id': 'order_123',
    'key_id': 'rzp_test_key',
  };

  /// One invoice to pay. Each order asked for is answered by [order].
  Future<void> showInvoiceDue(
    WidgetTester tester,
    Future<http.Response> Function() order,
    _FakeRazorpayCheckout checkout, {
    List<Map<String, Object>> invoices = const [_invoiceJson],
  }) async {
    final client = MockClient((request) async {
      if (request.method == 'POST') return order();
      if (request.url.path.endsWith('/charges')) {
        return _json({'charges': [], 'unbilled_total': 0}, 200);
      }
      if (request.url.path.endsWith('/transactions')) {
        return _json(_emptyTransactions, 200);
      }
      return _json({'invoices': invoices, 'total_due': 150000}, 200);
    });
    await tester.pumpWidget(
      _wrap(
        PaymentsScreen(
          authRepository: await _connectedAuth(),
          paymentsRepository: PaymentsRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          billingRepository: BillingRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
          checkout: checkout,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Not pumpAndSettle: the Pay bar's spinner may still be turning.
  Future<void> payFromTheSheet(WidgetTester tester) async {
    await tester.tap(find.text('See the 1 invoice'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Pay'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('no second order from the sheet while one is being made', (
    tester,
  ) async {
    var asked = 0;
    final answer = Completer<http.Response>();
    final checkout = _FakeRazorpayCheckout();
    await showInvoiceDue(tester, () {
      asked++;
      return answer.future;
    }, checkout);

    await tester.tap(find.text('Pay ₹1,500'));
    await tester.pump();
    await payFromTheSheet(tester);
    expect(asked, 1);

    answer.complete(_json(orderJson, 201));
    await tester.pumpAndSettle();
    expect(checkout.opened, 1);
  });

  final failedOrders = <String, Future<http.Response> Function()>{
    'is refused': () async => _json({'message': 'Try later'}, 500),
    'finds no connection': () async => throw const SocketException('offline'),
    'has no key': () async => _json({...orderJson, 'key_id': null}, 201),
  };
  for (final failed in failedOrders.entries) {
    testWidgets('paying works again after an order that ${failed.key}', (
      tester,
    ) async {
      var asked = 0;
      final checkout = _FakeRazorpayCheckout();
      await showInvoiceDue(
        tester,
        () async => ++asked == 1 ? failed.value() : _json(orderJson, 201),
        checkout,
      );

      await tester.tap(find.text('Pay ₹1,500'));
      await tester.pumpAndSettle();
      expect(checkout.opened, 0);
      // The message lies over the Pay bar.
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pay ₹1,500'));
      await tester.pumpAndSettle();
      expect(asked, 2);
      expect(checkout.opened, 1);
    });
  }

  testWidgets('paying works again after a checkout that never answers', (
    tester,
  ) async {
    var asked = 0;
    final checkout = _FakeRazorpayCheckout()..answers = false;
    await showInvoiceDue(tester, () async {
      asked++;
      return _json(orderJson, 201);
    }, checkout);

    await tester.tap(find.text('Pay ₹1,500'));
    await tester.pump();
    await tester.pump();
    expect(checkout.opened, 1);

    await payFromTheSheet(tester);
    expect(asked, 2);
    expect(checkout.opened, 2);
  });

  testWidgets('an order that is never answered does not stop paying', (
    tester,
  ) async {
    var asked = 0;
    final late = Completer<http.Response>();
    final checkout = _FakeRazorpayCheckout();
    await showInvoiceDue(
      tester,
      () async => ++asked == 1 ? late.future : _json(orderJson, 201),
      checkout,
    );

    await tester.tap(find.text('Pay ₹1,500'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(checkout.opened, 0);
    // The message lies over the Pay bar.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pay ₹1,500'));
    await tester.pumpAndSettle();
    expect(asked, 2);
    expect(checkout.opened, 1);

    late.complete(_json(orderJson, 201));
    await tester.pumpAndSettle();
    expect(checkout.opened, 1);
  });

  testWidgets('the Pay bar waits while another invoice\'s order is made', (
    tester,
  ) async {
    final answer = Completer<http.Response>();
    final checkout = _FakeRazorpayCheckout();
    await showInvoiceDue(
      tester,
      () => answer.future,
      checkout,
      invoices: [
        _invoiceJson,
        {..._invoiceJson, 'invoice_id': 'invoice-2', 'amount': 90000},
      ],
    );

    await tester.tap(find.text('See the 2 invoices'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pay ₹1,500'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    answer.complete(_json(orderJson, 201));
    await tester.pumpAndSettle();
    expect(find.text('Pay ₹1,500'), findsOneWidget);
  });
}
