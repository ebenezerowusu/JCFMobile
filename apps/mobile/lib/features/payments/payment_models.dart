/// The in-app checkout's data (designs 7.17–7.21), shared by everything
/// the app takes payment for: programme registrations now, giving and the
/// shop later. The server decides what is paid; the app only reads it.
library;

/// The methods the checkout offers (D-66, D-230). [wire] is Paystack's
/// channel name, sent to the server's initialize call.
enum PaymentChannel {
  mobileMoney('mobile_money'),
  card('card');

  const PaymentChannel(this.wire);

  final String wire;

  static PaymentChannel? fromWire(String? value) => switch (value) {
    'mobile_money' => PaymentChannel.mobileMoney,
    'card' => PaymentChannel.card,
    _ => null,
  };
}

/// A started Paystack transaction: open [authorizationUrl]; the checkout
/// is over when the page reaches [callbackUrl].
class PaymentCheckout {
  const PaymentCheckout({
    required this.authorizationUrl,
    required this.reference,
    this.callbackUrl = '',
  });

  final String authorizationUrl;

  /// Paystack's reference for this attempt.
  final String reference;
  final String callbackUrl;
}

/// What the server says about a payment (`…/status/`).
enum PaymentState {
  pending,
  confirmed,
  failed,
  expired,
  cancelled,

  /// The money arrived but what it paid for was gone (D-207): recorded,
  /// flagged, refunded by the centre.
  paidNotConfirmed,
}

PaymentState _state(Object? value) => switch (value) {
  'confirmed' => PaymentState.confirmed,
  'failed' => PaymentState.failed,
  'expired' => PaymentState.expired,
  'cancelled' => PaymentState.cancelled,
  'paid_not_confirmed' => PaymentState.paidNotConfirmed,
  _ => PaymentState.pending,
};

double _double(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s) ?? 0,
  _ => 0,
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

class PaymentStatus {
  const PaymentStatus({
    required this.state,
    this.reason = '',
    this.failureMessage = '',
    this.noMoneyTaken = false,
    this.channel = '',
    this.amount = 0,
    this.currency = 'GHS',
    this.expiresAt,
    this.holdActive = false,
    this.receiptNumber = '',
    this.paystackReference = '',
    this.paidChannel = '',
    this.last4 = '',
  });

  final PaymentState state;

  /// The server's code: `failed`, `reversed`, `expired`, `paid_but_full`…
  final String reason;

  /// Paystack's own words for a failed attempt ("Declined"), untranslated.
  final String failureMessage;

  /// True only when the server knows nothing was charged (a declined
  /// card). Never assumed by the app (D-231).
  final bool noMoneyTaken;

  /// Paystack's channel of the attempt (`mobile_money`, `card`, …).
  final String channel;
  final double amount;
  final String currency;

  /// When the held places are released (D-15).
  final DateTime? expiresAt;
  final bool holdActive;
  final String receiptNumber;

  /// Masked by the server ("T581•••204").
  final String paystackReference;

  /// How it was paid, once paid.
  final String paidChannel;
  final String last4;

  bool get isFinal => state != PaymentState.pending;

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    final payment = json['payment'] as Map<String, dynamic>?;
    return PaymentStatus(
      state: _state(json['state']),
      reason: json['reason'] as String? ?? '',
      failureMessage: json['failure_message'] as String? ?? '',
      noMoneyTaken: json['no_money_taken'] as bool? ?? false,
      channel: json['channel'] as String? ?? '',
      amount: _double(json['amount']),
      currency: json['currency'] as String? ?? 'GHS',
      expiresAt: _date(json['expires_at']),
      holdActive: json['hold_active'] as bool? ?? false,
      receiptNumber: json['receipt_number'] as String? ?? '',
      paystackReference: json['paystack_reference'] as String? ?? '',
      paidChannel: payment?['channel'] as String? ?? '',
      last4: payment?['last4'] as String? ?? '',
    );
  }
}

/// The thing being paid for, as the checkout sees it. Programmes implement
/// it for a registration; giving and the shop will for theirs.
abstract class PaymentSubject {
  /// Start a Paystack attempt on [channel]. Throws when the server refuses
  /// (e.g. the hold has expired) or cannot reach Paystack.
  Future<PaymentCheckout> start(PaymentChannel channel);

  /// The server's view of the payment. It may ask Paystack itself.
  Future<PaymentStatus> status();
}

/// The server refused to start a payment because what it was for has
/// gone: `expired`, `cancelled`, or already `confirmed`.
class PaymentUnavailable implements Exception {
  const PaymentUnavailable(this.code);

  final String code;

  @override
  String toString() => 'PaymentUnavailable($code)';
}
