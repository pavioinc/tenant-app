import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/razorpay_checkout.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/url_opener.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/payments/billing_repository.dart';
import 'package:pavio_tenant_app/features/payments/invoice_screens.dart';
import 'package:pavio_tenant_app/features/payments/payments_repository.dart';
import 'package:pavio_tenant_app/features/payments/payments_screen.dart';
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

class _FakeCheckout implements RazorpayCheckout {
  @override
  void open({
    required CheckoutOrder order,
    required String name,
    required String description,
    required void Function() onSuccess,
    required void Function(String message) onError,
  }) => onSuccess();

  @override
  void dispose() {}
}

class _FakeUrlOpener implements UrlOpener {
  _FakeUrlOpener({this.throws = false});

  final bool throws;

  @override
  Future<bool> open(String url) async {
    if (throws) throw StateError('no browser');
    return false;
  }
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

const _due = {
  'invoice_id': 'invoice-1',
  'amount': 150000,
  'currency': 'INR',
  'due_date': '2026-08-15',
  'status': 'pending',
};

Map<String, dynamic> _paid(String id, String title, String? method) => {
  'transaction_id': id,
  'type': 'payment',
  'title': title,
  'subtitle': method,
  'amount': 330000,
  'currency': 'INR',
  'date': '2026-08-05',
};

/// The titles and methods payment-service words.
final _transactions = [
  _paid('1', 'Rent · August', 'UPI'),
  _paid('2', 'Rent · May', 'Online'),
  _paid('3', 'Payment', 'Cash'),
  _paid('4', 'Payment', 'Bank transfer'),
  _paid('5', 'Deposit', null),
];

/// Names the manager or the server wrote.
const _data = <Pattern>['Washing machine', 'Ironing'];

const _ironing = {
  'description': 'Ironing',
  'quantity': 5,
  'amount': 5000,
  'service_date': '2026-08-02',
};

/// [failing] names the path endings that find no network.
http.Client _client({
  List<Map<String, dynamic>> invoices = const [_due, _due],
  int unbilled = 5000,
  String? keyId = 'rzp_test_key',
  Set<String> failing = const {},
  String invoiceStatus = 'paid',
  bool anyInvoices = true,
}) => MockClient((request) async {
  final path = request.url.path;
  if (failing.any(path.endsWith)) throw const SocketException('offline');
  if (request.method == 'POST') {
    return _json({
      'payment_id': 'payment-1',
      'invoice_id': 'invoice-1',
      'razorpay_order_id': 'order_123',
      'key_id': keyId,
    }, 201);
  }
  final summary = {
    'invoice_id': 'invoice-1',
    'amount': 804000,
    'due_date': '2026-08-15',
    'status': invoiceStatus,
  };
  if (path.startsWith('/api/billing')) {
    if (path.endsWith('/charges')) {
      return _json({
        'charges': unbilled == 0 ? [] : [_ironing],
        'unbilled_total': unbilled,
      }, 200);
    }
    if (path.endsWith('/invoices')) {
      return _json({
        'invoices': anyInvoices ? [summary] : [],
      }, 200);
    }
    if (path.endsWith('/pdf')) {
      return _json({'download_url': 'https://example.test/i.pdf'}, 200);
    }
    return _json({
      ...summary,
      'lines': [
        {
          'description': 'Washing machine',
          'quantity': 2,
          'amount': 4000,
          'charges': [
            {..._ironing, 'description': 'Washing machine'},
            {..._ironing, 'description': 'Washing machine'},
          ],
        },
      ],
    }, 200);
  }
  if (path.endsWith('/transactions')) {
    return _json({'transactions': _transactions}, 200);
  }
  return _json({
    'invoices': invoices,
    'total_due': invoices.length * 150000,
  }, 200);
});

void _narrowPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _show(
  WidgetTester tester,
  String code,
  http.Client client, {
  CacheStore? cache,
}) async {
  _narrowPhone(tester);
  await pumpInLanguage(
    tester,
    Theme(
      data: PavioTheme.light(),
      child: PaymentsScreen(
        authRepository: await _connectedAuth(),
        paymentsRepository: PaymentsRepository(
          apiClient: ApiClient(httpClient: client),
        ),
        billingRepository: BillingRepository(
          apiClient: ApiClient(httpClient: client),
        ),
        cacheStore: cache ?? _InMemoryCacheStore(),
        checkout: _FakeCheckout(),
        urlOpener: _FakeUrlOpener(),
      ),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

/// Reads the screen from top to bottom, a screenful at a time.
Future<void> _expectTranslated(
  WidgetTester tester, {
  List<Pattern> data = _data,
}) async {
  expect(latinLeftovers(tester, data: data), isEmpty);
  final scrollable = find.byType(Scrollable);
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable.first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(latinLeftovers(tester, data: data), isEmpty);
  }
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
      testWidgets('money due, unbilled charges and past payments', (
        tester,
      ) async {
        await _show(tester, code, _client());
        await _expectTranslated(tester);
      });

      testWidgets('nothing due, and in credit', (tester) async {
        await _show(tester, code, _client(invoices: [], unbilled: -5000));
        await _expectTranslated(tester);
      });

      testWidgets('the invoices sheet', (tester) async {
        await _show(tester, code, _client());
        await tester.tap(find.byIcon(Icons.receipt_long_outlined));
        await tester.pumpAndSettle();
        expect(find.byType(OutlinedButton), findsNWidgets(2));
        expect(latinLeftovers(tester, data: _data), isEmpty);
      });

      for (final (name, keyId, failing) in [
        ('a payment submitted', 'rzp_test_key', <String>{}),
        ('payments not set up', null, <String>{}),
        ('a payment that could not start', 'rzp_test_key', {'/orders'}),
      ]) {
        testWidgets(name, (tester) async {
          await _show(tester, code, _client(keyId: keyId, failing: failing));
          await tester.tap(find.byType(ElevatedButton));
          await tester.pumpAndSettle();
          expect(find.byType(SnackBar), findsOneWidget);
          expect(latinLeftovers(tester, data: _data), isEmpty);
        });
      }

      testWidgets('history and charges that could not load', (tester) async {
        await _show(
          tester,
          code,
          _client(failing: {'/transactions', '/charges'}),
        );
        await _expectTranslated(tester);
      });

      testWidgets('could not load', (tester) async {
        await _show(
          tester,
          code,
          _client(failing: {'/api/payments/v1/tenant/me/invoices'}),
        );
        expect(latinLeftovers(tester), isEmpty);
      });

      testWidgets('saved data while offline, and its sheet', (tester) async {
        final cache = _InMemoryCacheStore();
        await cache.write(
          'u.account-1.payments_invoices',
          jsonEncode({
            'data': {
              'invoices': [_due],
              'total_due': 150000,
            },
            'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
          }),
        );
        await _show(
          tester,
          code,
          MockClient((_) async => throw const SocketException('offline')),
          cache: cache,
        );
        await _expectTranslated(tester, data: [..._data, _amPm]);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.receipt_long_outlined));
        await tester.pumpAndSettle();
        expect(latinLeftovers(tester, data: [_amPm]), isEmpty);
      });

      for (final status in ['pending', 'paid', 'failed', 'cancelled']) {
        testWidgets('a $status invoice, in the list and opened', (
          tester,
        ) async {
          _narrowPhone(tester);
          final client = _client(invoiceStatus: status);
          await pumpInLanguage(
            tester,
            InvoiceListScreen(
              billing: BillingRepository(
                apiClient: ApiClient(httpClient: client),
              ),
              token: 'access-token',
              urlOpener: _FakeUrlOpener(),
            ),
            code,
          );
          await tester.pumpAndSettle();
          expect(latinLeftovers(tester), isEmpty);
          await tester.tap(find.byType(ListTile));
          await tester.pumpAndSettle();
          await _expectTranslated(tester);
        });
      }

      testWidgets('no invoices yet', (tester) async {
        _narrowPhone(tester);
        await pumpInLanguage(
          tester,
          InvoiceListScreen(
            billing: BillingRepository(
              apiClient: ApiClient(httpClient: _client(anyInvoices: false)),
            ),
            token: 'access-token',
            urlOpener: _FakeUrlOpener(),
          ),
          code,
        );
        await tester.pumpAndSettle();
        expect(latinLeftovers(tester), isEmpty);
      });

      for (final throws in [false, true]) {
        testWidgets('a PDF that would not ${throws ? 'come' : 'open'}', (
          tester,
        ) async {
          _narrowPhone(tester);
          await pumpInLanguage(
            tester,
            Theme(
              data: PavioTheme.light(),
              child: InvoiceDetailScreen(
                billing: BillingRepository(
                  apiClient: ApiClient(httpClient: _client()),
                ),
                token: 'access-token',
                invoiceId: 'invoice-1',
                urlOpener: _FakeUrlOpener(throws: throws),
              ),
            ),
            code,
          );
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byType(OutlinedButton));
          await tester.tap(find.byType(OutlinedButton));
          await tester.pumpAndSettle();
          expect(find.byType(SnackBar), findsOneWidget);
          expect(latinLeftovers(tester, data: _data), isEmpty);
        });
      }

      testWidgets('an invoice that could not load', (tester) async {
        _narrowPhone(tester);
        await pumpInLanguage(
          tester,
          InvoiceDetailScreen(
            billing: BillingRepository(
              apiClient: ApiClient(
                httpClient: _client(failing: {'/invoice-1'}),
              ),
            ),
            token: 'access-token',
            invoiceId: 'invoice-1',
            urlOpener: _FakeUrlOpener(),
          ),
          code,
        );
        await tester.pumpAndSettle();
        expect(latinLeftovers(tester), isEmpty);
      });
    });
  }

  testWidgets('server titles and methods are worded in the language', (
    tester,
  ) async {
    await _show(tester, 'hi', _client(invoices: [], unbilled: 0));
    expect(find.text('किराया · अगस्त'), findsOneWidget);
    expect(find.textContaining('ऑनलाइन'), findsOneWidget);
  });
}
