/// Giving's data (design section 18), read from the JIVA API's
/// `giving/…` endpoints by give_api.dart. Amounts are shown in major units
/// (cedis); the server decides what is paid, totals and receipt numbers.
library;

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
const giftMinimum = 10.0;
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

  final String id;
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

  final String id;
  final String name;
  final double amount;
  final String currency;
  final String description;
  final bool highlighted;
}

class GivePlans {
  const GivePlans({this.plans = const [], this.days = const [1, 15, 25]});

  final List<GivePlan> plans;
  final List<int> days;
}

enum MonthlyStatus { pending, active, paused, cancelled }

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

  final String id;
  final MonthlyStatus status;
  final double amount;
  final String currency;
  final int dayOfMonth;
  final String? planId;
  final String planName;

  /// Null = where it's needed most.
  final String? causeId;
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

  final String? donationId;
  final String receiptNumber;
  final String causeTitle;
  final bool hasGoal;
  final double raisedAmount;
  final double goalAmount;
  final int progressPercent;
  final String donorName;
  final MonthlyGift? monthly;
  final bool monthlyStarted;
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

  final String id;
  final double amount;
  final String currency;
  final GiftStatus status;
  final bool recordedByOffice;

  /// The office's method for a recorded gift: cash, bank_transfer…
  final String method;
  final String channel;
  final String last4;
  final String centre;
  final String? causeId;
  final String causeTitle;
  final bool monthly;
  final String liveTitle;
  final DateTime donatedAt;
  final String receiptNumber;
  final String paystackReference;
  final String shownAs;
  final bool isAnonymous;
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
