import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

class CheckoutFailed implements Exception {}

/// Opens Razorpay's checkout and waits for it to close. Returns what the server
/// needs to verify the payment, or null when the user backs out.
Future<Map<String, String>?> openRazorpayCheckout(Map<String, dynamic> order) async {
  final razorpay = Razorpay();
  final done = Completer<Map<String, String>?>();
  razorpay
    ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      if (done.isCompleted) return;
      done.complete({
        'razorpay_order_id': r.orderId ?? '',
        'razorpay_payment_id': r.paymentId ?? '',
        'razorpay_signature': r.signature ?? '',
      });
    })
    ..on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      if (done.isCompleted) return;
      r.code == Razorpay.PAYMENT_CANCELLED
          ? done.complete(null)
          : done.completeError(CheckoutFailed());
    })
    ..open({
      'key': order['keyId'],
      'order_id': order['orderId'],
      'amount': order['amountPaise'],
      'currency': order['currency'],
      'name': 'Kiraya Central',
      'description': order['name'],
      'prefill': order['prefill'],
    });
  try {
    return await done.future;
  } finally {
    razorpay.clear();
  }
}
