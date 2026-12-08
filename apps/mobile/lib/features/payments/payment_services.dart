import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'checkout_screen.dart';
import 'payment_models.dart';

/// The device side of the checkout — the in-app web view and the clock
/// the status polling waits on — behind the app's own contracts, so tests
/// never reach a plugin or a real timer.

// ---------------------------------------------------------------------------
// The hosted checkout (7.18)
// ---------------------------------------------------------------------------

/// How the hosted checkout ended. Never "paid": only the server says that.
enum CheckoutResult {
  /// The page reached the callback URL: Paystack is done with it.
  returned,

  /// The member closed it (or went back) first.
  closed,
}

abstract class CheckoutBrowser {
  Future<CheckoutResult> open(BuildContext context, PaymentCheckout checkout);
}

/// Paystack's page in an in-app web view, full screen above everything.
class WebViewCheckoutBrowser implements CheckoutBrowser {
  const WebViewCheckoutBrowser();

  @override
  Future<CheckoutResult> open(
    BuildContext context,
    PaymentCheckout checkout,
  ) async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<CheckoutResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => CheckoutScreen(checkout: checkout),
          ),
        );
    return result ?? CheckoutResult.closed;
  }
}

final checkoutBrowserProvider = Provider<CheckoutBrowser>(
  (_) => const WebViewCheckoutBrowser(),
);

// ---------------------------------------------------------------------------
// Polling (7.19)
// ---------------------------------------------------------------------------

/// What the processing screen waits on between status checks.
abstract class PaymentClock {
  Future<void> wait(Duration duration);
}

class RealPaymentClock implements PaymentClock {
  const RealPaymentClock();

  @override
  Future<void> wait(Duration duration) => Future<void>.delayed(duration);
}

final paymentClockProvider = Provider<PaymentClock>(
  (_) => const RealPaymentClock(),
);

/// How often to ask the server, backing off, and when to stop and say
/// "we'll notify you" (the webhook confirms without the app, D-231).
class PaymentPollPolicy {
  const PaymentPollPolicy({
    this.delays = const [
      Duration(seconds: 2),
      Duration(seconds: 2),
      Duration(seconds: 3),
      Duration(seconds: 3),
      Duration(seconds: 5),
      Duration(seconds: 5),
      Duration(seconds: 8),
    ],
    this.timeout = const Duration(seconds: 90),
  });

  /// The waits before each check; the last repeats.
  final List<Duration> delays;
  final Duration timeout;

  Duration delayAfter(int checks) =>
      delays[checks < delays.length ? checks : delays.length - 1];
}

final paymentPollPolicyProvider = Provider<PaymentPollPolicy>(
  (_) => const PaymentPollPolicy(),
);
