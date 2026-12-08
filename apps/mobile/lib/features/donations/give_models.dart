/// Giving's data (design section 18), read from JCFAdmin's `giving/…`
/// endpoints (mobile_api/giving_api.py). Amounts arrive as decimal strings;
/// the server decides what is paid, totals and receipt numbers.
library;

double _num(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s) ?? 0,
  _ => 0,
};

int _int(Object? value) => switch (value) {
  int n => n,
  num n => n.toInt(),
  String s => int.tryParse(s) ?? 0,
  _ => 0,
};

String _str(Object? value) => value is String ? value : '';

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// A date-only value ("2027-01-03") as a local calendar day.
DateTime? _day(Object? value) {
  if (value is! String) return null;
  final parsed = DateTime.tryParse(value);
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

// ---------------------------------------------------------------------------
// Causes (18.1–18.4)
// ---------------------------------------------------------------------------

class CauseNews {
  const CauseNews({required this.body, this.postedAt});

  final String body;
  final DateTime? postedAt;
}

class AmountImpact {
  const AmountImpact(this.amount, this.text);

  final double amount;
  final String text;
}

/// The amounts offered when a cause sets none (as the server's).
const standardGiftAmounts = <double>[50, 100, 200, 500, 1000];
const giftMinimum = 1.0;
const giftMaximum = 100000.0;

class GiveCause {
  const GiveCause({
    required this.id,
    required this.slug,
    required this.title,
    this.description = '',
    this.imageUrl = '',
    this.category = '',
    this.currency = 'GHS',
    this.hasGoal = false,
    this.goalAmount = 0,
    this.raisedAmount = 0,
    this.progressPercent = 0,
    this.goalReached = false,
    this.giversCount = 0,
    this.impactStatement = '',
    this.content = '',
    this.latestUpdate,
    this.suggestedAmounts = const [],
    this.amountImpacts = const [],
  });

  final int id;
  final String slug;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final String currency;
  final bool hasGoal;
  final double goalAmount;
  final double raisedAmount;
  final int progressPercent;
  final bool goalReached;
  final int giversCount;
  final String impactStatement;

  /// Detail only.
  final String content;
  final CauseNews? latestUpdate;
  final List<double> suggestedAmounts;
  final List<AmountImpact> amountImpacts;

  List<double> get amounts =>
      suggestedAmounts.isEmpty ? standardGiftAmounts : suggestedAmounts;

  /// What [amount] does, when the cause says (18.4).
  String? impactFor(double amount) {
    for (final i in amountImpacts) {
      if (i.amount == amount) return i.text;
    }
    return null;
  }

  factory GiveCause.fromJson(Map<String, dynamic> json) {
    final update = json['latest_update'];
    return GiveCause(
      id: _int(json['id']),
      slug: _str(json['slug']),
      title: _str(json['title']),
      description: _str(json['description']),
      imageUrl: _str(json['image_url']),
      category: _str(json['category']),
      currency: json['currency'] as String? ?? 'GHS',
      hasGoal: json['has_goal'] == true,
      goalAmount: _num(json['goal_amount']),
      raisedAmount: _num(json['raised_amount']),
      progressPercent: _int(json['progress_percent']),
      goalReached: json['goal_reached'] == true,
      giversCount: _int(json['givers_count']),
      impactStatement: _str(json['impact_statement']),
      content: _str(json['content']),
      latestUpdate: update is Map<String, dynamic>
          ? CauseNews(
              body: _str(update['body']),
              postedAt: _date(update['posted_at']),
            )
          : null,
      suggestedAmounts: [
        for (final a in (json['suggested_amounts'] as List? ?? const []))
          if (_num(a) > 0) _num(a),
      ],
      amountImpacts: [
        for (final i in _maps(json['amount_impacts']))
          AmountImpact(_num(i['amount']), _str(i['text'])),
      ],
    );
  }
}

class CauseCategoryChip {
  const CauseCategoryChip(this.slug, this.name);

  final String slug;
  final String name;
}

class GiveCauses {
  const GiveCauses({this.results = const [], this.categories = const []});

  final List<GiveCause> results;
  final List<CauseCategoryChip> categories;

  factory GiveCauses.fromJson(Map<String, dynamic> json) => GiveCauses(
    results: [for (final c in _maps(json['results'])) GiveCause.fromJson(c)],
    categories: [
      for (final c in _maps(json['categories']))
        CauseCategoryChip(_str(c['slug']), _str(c['name'])),
    ],
  );
}

class GiveHome {
  const GiveHome({
    this.featured,
    this.causes = const [],
    this.causesCount = 0,
    this.me,
  });

  final GiveCause? featured;
  final List<GiveCause> causes;
  final int causesCount;

  /// A signed-in member's year and partnership; null for a guest.
  final GiveMe? me;

  factory GiveHome.fromJson(Map<String, dynamic> json) {
    final featured = json['featured'];
    final me = json['me'];
    return GiveHome(
      featured: featured is Map<String, dynamic>
          ? GiveCause.fromJson(featured)
          : null,
      causes: [for (final c in _maps(json['causes'])) GiveCause.fromJson(c)],
      causesCount: _int(json['causes_count']),
      me: me is Map<String, dynamic> ? GiveMe.fromJson(me) : null,
    );
  }
}

class GiveMe {
  const GiveMe({
    required this.year,
    required this.yearTotal,
    this.currency = 'GHS',
    this.monthly,
  });

  final int year;
  final double yearTotal;
  final String currency;
  final MonthlyGift? monthly;

  factory GiveMe.fromJson(Map<String, dynamic> json) {
    final monthly = json['monthly'];
    return GiveMe(
      year: _int(json['year']),
      yearTotal: _num(json['year_total']),
      currency: json['currency'] as String? ?? 'GHS',
      monthly: monthly is Map<String, dynamic>
          ? MonthlyGift.fromJson(monthly)
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Monthly partnership (18.12–18.16)
// ---------------------------------------------------------------------------

class GivePlan {
  const GivePlan({
    required this.id,
    required this.name,
    required this.amount,
    this.currency = 'GHS',
    this.description = '',
    this.highlighted = false,
  });

  final int id;
  final String name;
  final double amount;
  final String currency;
  final String description;
  final bool highlighted;

  factory GivePlan.fromJson(Map<String, dynamic> json) => GivePlan(
    id: _int(json['id']),
    name: _str(json['name']),
    amount: _num(json['amount']),
    currency: json['currency'] as String? ?? 'GHS',
    description: _str(json['description']),
    highlighted: json['highlighted'] == true,
  );
}

class GivePlans {
  const GivePlans({this.plans = const [], this.days = const [1, 15, 25]});

  final List<GivePlan> plans;
  final List<int> days;

  factory GivePlans.fromJson(Map<String, dynamic> json) => GivePlans(
    plans: [for (final p in _maps(json['plans'])) GivePlan.fromJson(p)],
    days: [
      for (final d in (json['days'] as List? ?? const [1, 15, 25]))
        if (_int(d) >= 1 && _int(d) <= 28) _int(d),
    ],
  );
}

enum MonthlyStatus { pending, active, paused, cancelled }

MonthlyStatus _monthlyStatus(Object? value) => switch (value) {
  'active' => MonthlyStatus.active,
  'paused' => MonthlyStatus.paused,
  'cancelled' => MonthlyStatus.cancelled,
  _ => MonthlyStatus.pending,
};

class MonthlyGift {
  const MonthlyGift({
    required this.id,
    required this.status,
    required this.amount,
    required this.dayOfMonth,
    this.currency = 'GHS',
    this.planId,
    this.planName = '',
    this.causeId,
    this.causeTitle = '',
    this.nextChargeDate,
    this.pausedUntil,
    this.cardBrand = '',
    this.cardLast4 = '',
    this.since,
    this.giftsCount = 0,
    this.giftsTotal = 0,
    this.lastFailedAt,
  });

  final int id;
  final MonthlyStatus status;
  final double amount;
  final String currency;
  final int dayOfMonth;
  final int? planId;
  final String planName;

  /// Null = where it's needed most.
  final int? causeId;
  final String causeTitle;
  final DateTime? nextChargeDate;
  final DateTime? pausedUntil;
  final String cardBrand;
  final String cardLast4;
  final DateTime? since;
  final int giftsCount;
  final double giftsTotal;
  final DateTime? lastFailedAt;

  bool get running =>
      status == MonthlyStatus.active || status == MonthlyStatus.paused;

  factory MonthlyGift.fromJson(Map<String, dynamic> json) {
    final plan = json['plan'];
    final cause = json['cause'];
    final card = json['card'];
    return MonthlyGift(
      id: _int(json['id']),
      status: _monthlyStatus(json['status']),
      amount: _num(json['amount']),
      currency: json['currency'] as String? ?? 'GHS',
      dayOfMonth: _int(json['day_of_month']).clamp(1, 28),
      planId: plan is Map ? _int(plan['id']) : null,
      planName: plan is Map ? _str(plan['name']) : '',
      causeId: cause is Map ? _int(cause['id']) : null,
      causeTitle: cause is Map ? _str(cause['title']) : '',
      nextChargeDate: _day(json['next_charge_date']),
      pausedUntil: _day(json['paused_until']),
      cardBrand: card is Map ? _str(card['brand']) : '',
      cardLast4: card is Map ? _str(card['last4']) : '',
      since: _date(json['since']),
      giftsCount: _int(json['gifts_count']),
      giftsTotal: _num(json['gifts_total']),
      lastFailedAt: _date(json['last_failed_at']),
    );
  }
}

/// The calendar maths the server uses (causes/monthly.py), so 18.13 can
/// say the dates before anything is saved. The server's dates win after.
class MonthlyDates {
  const MonthlyDates._();

  /// The [day] (1–28) of the month [months] after [base]'s.
  static DateTime addMonths(int day, DateTime base, int months) {
    final index = base.year * 12 + base.month - 1 + months;
    return DateTime(index ~/ 12, index % 12 + 1, day);
  }

  /// After a first gift today, the next is the chosen day next month
  /// (D-296).
  static DateTime firstNext(int day, DateTime today) =>
      addMonths(day, today, 1);

  /// The days offered (18.13): the server's, plus today's when it fits.
  static List<int> offeredDays(List<int> server, DateTime today) {
    final days = {...server, if (today.day <= 28) today.day}.toList()..sort();
    return days;
  }
}

// ---------------------------------------------------------------------------
// After giving (18.9, 18.14)
// ---------------------------------------------------------------------------

/// What the server says about a confirmed gift, beyond the shared
/// checkout's status: its receipt and the cause's progress now.
class GiveOutcome {
  const GiveOutcome({
    this.donationId,
    this.receiptNumber = '',
    this.causeTitle = '',
    this.hasGoal = false,
    this.raisedAmount = 0,
    this.goalAmount = 0,
    this.progressPercent = 0,
    this.donorName = '',
    this.monthly,
    this.monthlyStarted = false,
  });

  final int? donationId;
  final String receiptNumber;
  final String causeTitle;
  final bool hasGoal;
  final double raisedAmount;
  final double goalAmount;
  final int progressPercent;
  final String donorName;
  final MonthlyGift? monthly;
  final bool monthlyStarted;

  factory GiveOutcome.fromJson(Map<String, dynamic> json) {
    final cause = json['cause'];
    final monthly = json['monthly'];
    return GiveOutcome(
      donationId: json['donation_id'] == null
          ? null
          : _int(json['donation_id']),
      receiptNumber: _str(json['receipt_number']),
      causeTitle: cause is Map ? _str(cause['title']) : '',
      hasGoal: cause is Map && cause['has_goal'] == true,
      raisedAmount: cause is Map ? _num(cause['raised_amount']) : 0,
      goalAmount: cause is Map ? _num(cause['goal_amount']) : 0,
      progressPercent: cause is Map ? _int(cause['progress_percent']) : 0,
      donorName: _str(json['donor_name']),
      monthly: monthly is Map<String, dynamic>
          ? MonthlyGift.fromJson(monthly)
          : null,
      monthlyStarted: json['monthly_started'] == true,
    );
  }
}

// ---------------------------------------------------------------------------
// My giving (18.17–18.20)
// ---------------------------------------------------------------------------

enum GiftStatus { completed, refunded, other }

class Gift {
  const Gift({
    required this.id,
    required this.amount,
    required this.donatedAt,
    this.currency = 'GHS',
    this.status = GiftStatus.completed,
    this.recordedByOffice = false,
    this.method = 'online',
    this.channel = '',
    this.last4 = '',
    this.centre = '',
    this.causeId,
    this.causeTitle = '',
    this.monthly = false,
    this.liveTitle = '',
    this.receiptNumber = '',
    this.paystackReference = '',
    this.shownAs = '',
    this.isAnonymous = false,
  });

  final int id;
  final double amount;
  final String currency;
  final GiftStatus status;
  final bool recordedByOffice;

  /// The office's method for a recorded gift: cash, bank_transfer…
  final String method;
  final String channel;
  final String last4;
  final String centre;
  final int? causeId;
  final String causeTitle;
  final bool monthly;
  final String liveTitle;
  final DateTime donatedAt;
  final String receiptNumber;
  final String paystackReference;
  final String shownAs;
  final bool isAnonymous;

  factory Gift.fromJson(Map<String, dynamic> json) {
    final cause = json['cause'];
    return Gift(
      id: _int(json['id']),
      amount: _num(json['amount']),
      currency: json['currency'] as String? ?? 'GHS',
      status: switch (json['status']) {
        'completed' => GiftStatus.completed,
        'refunded' => GiftStatus.refunded,
        _ => GiftStatus.other,
      },
      recordedByOffice: json['recorded_by_office'] == true,
      method: _str(json['method']),
      channel: _str(json['channel']),
      last4: _str(json['last4']),
      centre: _str(json['centre']),
      causeId: cause is Map ? _int(cause['id']) : null,
      causeTitle: cause is Map ? _str(cause['title']) : '',
      monthly: json['monthly'] == true,
      liveTitle: _str(json['live_title']),
      donatedAt: _date(json['donated_at']) ?? DateTime(2000),
      receiptNumber: _str(json['receipt_number']),
      paystackReference: _str(json['paystack_reference']),
      shownAs: _str(json['shown_as']),
      isAnonymous: json['is_anonymous'] == true,
    );
  }
}

/// A line in the totals by cause (18.17, 18.20) or a history filter.
class GivingGroup {
  const GivingGroup({
    required this.key,
    required this.kind,
    required this.label,
    this.amount = 0,
    this.count = 0,
  });

  /// `cause-<id>`, `general`, `monthly` or `live`.
  final String key;

  /// `cause`, `general`, `monthly` or `live`.
  final String kind;
  final String label;
  final double amount;
  final int count;

  /// The history filter value the server takes.
  String get filter => kind == 'cause' ? key.substring('cause-'.length) : key;

  factory GivingGroup.fromJson(Map<String, dynamic> json) => GivingGroup(
    key: _str(json['key']),
    kind: _str(json['kind']),
    label: _str(json['label']),
    amount: _num(json['amount']),
    count: _int(json['count']),
  );
}

class GivingSummary {
  const GivingSummary({
    required this.year,
    this.currency = 'GHS',
    this.total = 0,
    this.count = 0,
    this.causesCount = 0,
    this.byCause = const [],
    this.isFinal = false,
    this.years = const [],
    this.recent = const [],
    this.monthly,
    this.name = '',
  });

  final int year;
  final String currency;
  final double total;
  final int count;
  final int causesCount;
  final List<GivingGroup> byCause;

  /// The year is over: the summary no longer changes.
  final bool isFinal;
  final List<int> years;
  final List<Gift> recent;
  final MonthlyGift? monthly;
  final String name;

  factory GivingSummary.fromJson(Map<String, dynamic> json) {
    final monthly = json['monthly'];
    return GivingSummary(
      year: _int(json['year']),
      currency: json['currency'] as String? ?? 'GHS',
      total: _num(json['total']),
      count: _int(json['count']),
      causesCount: _int(json['causes_count']),
      byCause: [
        for (final g in _maps(json['by_cause'])) GivingGroup.fromJson(g),
      ],
      isFinal: json['is_final'] == true,
      years: [for (final y in (json['years'] as List? ?? const [])) _int(y)],
      recent: [for (final g in _maps(json['recent'])) Gift.fromJson(g)],
      monthly: monthly is Map<String, dynamic>
          ? MonthlyGift.fromJson(monthly)
          : null,
      name: _str(json['name']),
    );
  }
}

class GivingHistory {
  const GivingHistory({
    required this.year,
    this.years = const [],
    this.causes = const [],
    this.results = const [],
  });

  final int year;
  final List<int> years;
  final List<GivingGroup> causes;
  final List<Gift> results;

  factory GivingHistory.fromJson(Map<String, dynamic> json) => GivingHistory(
    year: _int(json['year']),
    years: [for (final y in (json['years'] as List? ?? const [])) _int(y)],
    causes: [for (final g in _maps(json['causes'])) GivingGroup.fromJson(g)],
    results: [for (final g in _maps(json['results'])) Gift.fromJson(g)],
  );
}

/// One month of the history (18.18), newest first, with its total of
/// completed gifts (refunds are listed but not counted).
class GiftMonth {
  const GiftMonth(this.month, this.gifts);

  final DateTime month;
  final List<Gift> gifts;

  double get total => gifts
      .where((g) => g.status == GiftStatus.completed)
      .fold(0, (sum, g) => sum + g.amount);

  static List<GiftMonth> group(List<Gift> gifts) {
    final months = <DateTime, List<Gift>>{};
    for (final g in gifts) {
      months
          .putIfAbsent(DateTime(g.donatedAt.year, g.donatedAt.month), () => [])
          .add(g);
    }
    final keys = months.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in keys) GiftMonth(k, months[k]!)];
  }
}

// ---------------------------------------------------------------------------
// The gift being made (18.4–18.6, 18.13)
// ---------------------------------------------------------------------------

class GiveDraft {
  const GiveDraft({
    this.cause,
    this.amount,
    this.monthly = false,
    this.plan,
    this.day,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.anonymous = false,
  });

  /// Null = where it's needed most.
  final GiveCause? cause;
  final double? amount;
  final bool monthly;
  final GivePlan? plan;

  /// Monthly: the day of the month (1–28).
  final int? day;
  final String name;
  final String email;
  final String phone;
  final bool anonymous;

  GiveDraft copyWith({
    GiveCause? Function()? cause,
    double? Function()? amount,
    bool? monthly,
    GivePlan? Function()? plan,
    int? day,
    String? name,
    String? email,
    String? phone,
    bool? anonymous,
  }) => GiveDraft(
    cause: cause == null ? this.cause : cause(),
    amount: amount == null ? this.amount : amount(),
    monthly: monthly ?? this.monthly,
    plan: plan == null ? this.plan : plan(),
    day: day ?? this.day,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    anonymous: anonymous ?? this.anonymous,
  );
}

/// A guest's details (18.5): a name, an email for the receipt, and an
/// optional phone that looks like one.
class GuestDetailsCheck {
  const GuestDetailsCheck._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?[0-9 ]{9,16}$');

  static bool nameOk(String v) => v.trim().length >= 2;
  static bool emailOk(String v) => _email.hasMatch(v.trim());
  static bool phoneOk(String v) =>
      v.trim().isEmpty || _phone.hasMatch(v.trim());
}
