// Giving from the JIVA API (`/v1/giving/…`), read into the app's giving
// models so the screens stay as they are.
//
// JIVA sends money in minor units (`amount_minor: 20000` is GHS 200.00) and
// statuses in upper case; ids are UUIDs. A gift's receipt number is its
// payment reference. Receipt PDFs and monthly card changes are not in JIVA
// yet (D-401, D-400): [GiveRepository] says so with its getters.

import '../payments/payment_models.dart';
import 'give_models.dart';

double _money(Object? minor) => switch (minor) {
  num n => n / 100,
  _ => 0,
};

/// Major units (what the app shows) to JIVA's minor units.
int toMinor(double amount) => (amount * 100).round();

int _int(Object? value) => switch (value) {
  int n => n,
  num n => n.toInt(),
  _ => 0,
};

String _str(Object? value) => value is String ? value : '';

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

DateTime? _day(Object? value) {
  final parsed = value is String ? DateTime.tryParse(value) : null;
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}

List<Map<String, dynamic>> _maps(Object? value) => value is List
    ? [
        for (final v in value)
          if (v is Map<String, dynamic>) v,
      ]
    : const [];

Map<String, dynamic>? _map(Object? value) =>
    value is Map<String, dynamic> ? value : null;

// ---------------------------------------------------------------------------
// Causes and plans
// ---------------------------------------------------------------------------

GiveCause causeFromJiva(Map<String, dynamic> json) {
  final update = _map(json['latest_update']);
  return GiveCause(
    id: _str(json['id']),
    slug: _str(json['slug']),
    title: _str(json['title']),
    description: _str(json['description']),
    imageUrl: _str(json['image_url']),
    category: _str(json['category']),
    currency: json['currency'] as String? ?? 'GHS',
    hasGoal: json['has_goal'] == true,
    goalAmount: _money(json['goal_minor']),
    raisedAmount: _money(json['raised_minor']),
    progressPercent: _int(json['progress_percent']),
    goalReached: json['goal_reached'] == true,
    giversCount: _int(json['givers_count']),
    impactStatement: _str(json['impact_statement']),
    content: _str(json['content']),
    latestUpdate: update == null
        ? null
        : CauseNews(
            body: _str(update['body']),
            postedAt: _date(update['posted_at']),
          ),
    suggestedAmounts: [
      for (final a in (json['suggested_amounts_minor'] as List? ?? const []))
        if (_money(a) > 0) _money(a),
    ],
    amountImpacts: [
      for (final i in _maps(json['amount_impacts']))
        AmountImpact(_money(i['amount_minor']), _str(i['text'])),
    ],
  );
}

GiveCauses causesFromJiva(Map<String, dynamic> json) => GiveCauses(
  results: [for (final c in _maps(json['results'])) causeFromJiva(c)],
  categories: [
    for (final c in _maps(json['categories']))
      CauseCategoryChip(_str(c['slug']), _str(c['name'])),
  ],
);

GiveHome giveHomeFromJiva(Map<String, dynamic> json) {
  final featured = _map(json['featured']);
  final me = _map(json['me']);
  final monthly = _map(me?['monthly']);
  return GiveHome(
    featured: featured == null ? null : causeFromJiva(featured),
    causes: [for (final c in _maps(json['causes'])) causeFromJiva(c)],
    causesCount: _int(json['causes_count']),
    me: me == null
        ? null
        : GiveMe(
            year: _int(me['year']),
            yearTotal: _money(me['year_total_minor']),
            currency: me['currency'] as String? ?? 'GHS',
            monthly: monthly == null ? null : monthlyFromJiva(monthly),
          ),
  );
}

GivePlans plansFromJiva(Map<String, dynamic> json) => GivePlans(
  plans: [
    for (final p in _maps(json['plans']))
      GivePlan(
        id: _str(p['id']),
        name: _str(p['name']),
        amount: _money(p['amount_minor']),
        currency: p['currency'] as String? ?? 'GHS',
        description: _str(p['description']),
        highlighted: p['highlighted'] == true,
      ),
  ],
  days: [
    for (final d in (json['days'] as List? ?? const [1, 15, 25]))
      if (_int(d) >= 1 && _int(d) <= 28) _int(d),
  ],
);

// ---------------------------------------------------------------------------
// Monthly partnership
// ---------------------------------------------------------------------------

MonthlyStatus _monthlyStatus(Object? value) => switch (value) {
  'ACTIVE' => MonthlyStatus.active,
  'PAUSED' => MonthlyStatus.paused,
  'CANCELLED' => MonthlyStatus.cancelled,
  _ => MonthlyStatus.pending,
};

MonthlyGift monthlyFromJiva(Map<String, dynamic> json) {
  final plan = _map(json['plan']);
  final cause = _map(json['cause']);
  final card = _map(json['card']);
  return MonthlyGift(
    id: _str(json['id']),
    status: _monthlyStatus(json['status']),
    amount: _money(json['amount_minor']),
    currency: json['currency'] as String? ?? 'GHS',
    dayOfMonth: _int(json['day_of_month']).clamp(1, 28),
    planId: plan == null ? null : _str(plan['id']),
    planName: plan == null ? '' : _str(plan['name']),
    causeId: cause == null ? null : _str(cause['id']),
    causeTitle: cause == null ? '' : _str(cause['title']),
    nextChargeDate: _day(json['next_charge_date']),
    pausedUntil: _day(json['paused_until']),
    cardBrand: _str(card?['brand']),
    cardLast4: _str(card?['last4']),
    since: _date(json['since']),
    giftsCount: _int(json['gifts_count']),
    giftsTotal: _money(json['gifts_total_minor']),
  );
}

// ---------------------------------------------------------------------------
// Checkout and status
// ---------------------------------------------------------------------------

PaymentCheckout checkoutFromJiva(Map<String, dynamic> json) => PaymentCheckout(
  authorizationUrl: _str(json['checkout_url']),
  reference: _str(json['reference']),
  callbackUrl: _str(json['callback_url']),
);

/// A JIVA order status as the shared checkout's state. Only the server
/// says paid; a refunded gift was paid.
PaymentState paymentStateFromJiva(Object? status) => switch (status) {
  'PAID' || 'REFUNDED' => PaymentState.confirmed,
  'FAILED' => PaymentState.failed,
  'CANCELLED' => PaymentState.cancelled,
  _ => PaymentState.pending,
};

/// `POST giving/gifts/<ref>/verify` (and the monthly one): the checkout's
/// status and what the gift did.
(PaymentStatus, GiveOutcome) giftStatusFromJiva(Map<String, dynamic> json) {
  final state = paymentStateFromJiva(json['status']);
  final cause = _map(json['cause']);
  final monthly = _map(json['monthly']);
  final status = PaymentStatus(
    state: state,
    reason: state == PaymentState.failed ? 'failed' : '',
    channel: _str(json['channel']),
    amount: _money(json['amount_minor']),
    currency: json['currency'] as String? ?? 'GHS',
    receiptNumber: _str(json['receipt_number']),
    paidChannel: state == PaymentState.confirmed ? _str(json['channel']) : '',
    last4: _str(json['last4']),
  );
  final outcome = GiveOutcome(
    donationId: json['gift_id'] as String?,
    receiptNumber: _str(json['receipt_number']),
    causeTitle: _str(cause?['title']),
    hasGoal: cause?['has_goal'] == true,
    raisedAmount: _money(cause?['raised_minor']),
    goalAmount: _money(cause?['goal_minor']),
    progressPercent: _int(cause?['progress_percent']),
    donorName: _str(json['donor_name']),
    monthly: monthly == null ? null : monthlyFromJiva(monthly),
    monthlyStarted: json['monthly_started'] == true,
  );
  return (status, outcome);
}

// ---------------------------------------------------------------------------
// My giving
// ---------------------------------------------------------------------------

/// JIVA's payment method as the app's: office gifts by how they came.
String _method(Object? provider) => switch (provider) {
  'CASH' => 'cash',
  'BANK' => 'bank_transfer',
  'MOMO' => 'mobile_money',
  _ => 'online',
};

Gift giftFromJiva(Map<String, dynamic> json) {
  final cause = _map(json['cause']);
  return Gift(
    id: _str(json['id']),
    amount: _money(json['amount_minor']),
    currency: json['currency'] as String? ?? 'GHS',
    status: switch (json['status']) {
      'PAID' => GiftStatus.completed,
      'REFUNDED' => GiftStatus.refunded,
      _ => GiftStatus.other,
    },
    recordedByOffice: json['recorded_by_office'] == true,
    method: _method(json['method']),
    channel: _str(json['channel']),
    last4: _str(json['last4']),
    causeId: cause == null ? null : _str(cause['id']),
    causeTitle: _str(cause?['title']),
    monthly: json['monthly'] == true,
    donatedAt: _date(json['donated_at']) ?? DateTime(2000),
    receiptNumber: _str(json['receipt_number']),
    paystackReference: _str(json['provider_reference']),
    shownAs: _str(json['shown_as']),
    isAnonymous: json['is_anonymous'] == true,
  );
}

GivingGroup _group(Map<String, dynamic> json) => GivingGroup(
  key: _str(json['key']),
  kind: _str(json['kind']),
  label: _str(json['label']),
  amount: _money(json['amount_minor']),
  count: _int(json['count']),
);

GivingSummary summaryFromJiva(Map<String, dynamic> json) {
  final monthly = _map(json['monthly']);
  return GivingSummary(
    year: _int(json['year']),
    currency: json['currency'] as String? ?? 'GHS',
    total: _money(json['total_minor']),
    count: _int(json['count']),
    causesCount: _int(json['causes_count']),
    byCause: [for (final g in _maps(json['by_cause'])) _group(g)],
    isFinal: json['is_final'] == true,
    years: [for (final y in (json['years'] as List? ?? const [])) _int(y)],
    recent: [for (final g in _maps(json['recent'])) giftFromJiva(g)],
    monthly: monthly == null ? null : monthlyFromJiva(monthly),
    name: _str(json['name']),
  );
}

GivingHistory historyFromJiva(Map<String, dynamic> json) => GivingHistory(
  year: _int(json['year']),
  years: [for (final y in (json['years'] as List? ?? const [])) _int(y)],
  causes: [for (final g in _maps(json['causes'])) _group(g)],
  results: [for (final g in _maps(json['results'])) giftFromJiva(g)],
);

/// The `code` of JIVA's 422 (`{"detail": [{"code": …}]}`) or of a plain
/// `{"code": …}` body; null when there is none.
String? refusalCode(Object? data) {
  if (data is! Map) return null;
  if (data['code'] is String) return data['code'] as String;
  final detail = data['detail'];
  if (detail is List) {
    for (final entry in detail) {
      if (entry is Map && entry['code'] is String) {
        return entry['code'] as String;
      }
    }
  }
  return null;
}
