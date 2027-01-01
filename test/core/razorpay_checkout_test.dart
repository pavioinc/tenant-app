import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pavio_tenant_app/core/razorpay_checkout.dart';

const _channel = MethodChannel('razorpay_flutter');

const _order = CheckoutOrder(
  keyId: 'rzp_test_key',
  razorpayOrderId: 'order_1',
  amountMinorUnits: 100000,
  currency: 'INR',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// What the checkout sheet answers with next.
  late Map<String, Object> answer;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (call) async => call.method == 'open' ? answer : null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  /// Opens a checkout and returns once its answer has been handled.
  Future<void> open(
    RazorpayCheckout checkout,
    List<String> calls,
    String name,
  ) async {
    checkout.open(
      order: _order,
      name: 'Pavio',
      description: name,
      onSuccess: () => calls.add('$name paid'),
      onError: (message) => calls.add('$name failed: $message'),
    );
    await pumpEventQueue();
  }

  test('a later checkout runs only its own callbacks', () async {
    final checkout = RealRazorpayCheckout();
    final calls = <String>[];

    answer = {
      'type': 1,
      'data': {'code': 2, 'message': 'cancelled'},
    };
    await open(checkout, calls, 'first');
    await open(checkout, calls, 'second');
    answer = {
      'type': 0,
      'data': {'razorpay_payment_id': 'pay_1'},
    };
    await open(checkout, calls, 'third');

    expect(calls, [
      'first failed: cancelled',
      'second failed: cancelled',
      'third paid',
    ]);
  });
}
