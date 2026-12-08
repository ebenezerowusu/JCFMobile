/// My registrations (designs 7.23–7.28): what `registrations/mine/` and
/// `registrations/<ref>/` return.
library;

import 'package:flutter/widgets.dart' show StringCharacters;

enum RegistrationStatus { pending, confirmed, cancelled, expired }

/// How the member may cancel (D-12): in the app, by contacting the centre
/// (free cancellation has ended; refunds are never made in the app), or
/// not at all (already over, cancelled or expired).
enum CancelRule { allowed, contactCentre, closed }

double _double(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s) ?? 0,
  _ => 0,
};

double? _doubleOrNull(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s),
  _ => null,
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// A calendar date ("2026-12-06") as a local midnight, so it is never
/// shifted by a time zone.
DateTime? _day(Object? value) {
  if (value is! String || value.length < 10) return null;
  final parsed = DateTime.tryParse(value.substring(0, 10));
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}

RegistrationStatus _status(Object? value) => switch (value) {
  'confirmed' => RegistrationStatus.confirmed,
  'cancelled' => RegistrationStatus.cancelled,
  'expired' => RegistrationStatus.expired,
  _ => RegistrationStatus.pending,
};

class RegistrationProgram {
  const RegistrationProgram({
    required this.slug,
    required this.title,
    this.startsOn,
    this.endsOn,
    this.venueName = '',
    this.venueAddress = '',
    this.location = '',
    this.latitude,
    this.longitude,
    this.imageUrl = '',
    this.freeCancellationUntil,
    this.beforeYouGo = '',
  });

  final String slug;
  final String title;
  final DateTime? startsOn;
  final DateTime? endsOn;
  final String venueName;
  final String venueAddress;
  final String location;
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final DateTime? freeCancellationUntil;

  /// What to bring and how to get there (7.22), set by staff.
  final String beforeYouGo;

  /// Where it is, shortest first: the location ("Aburi"), else the venue.
  String get place => location.isNotEmpty ? location : venueName;

  /// There is something for the Directions button to find.
  bool get hasDirections =>
      (latitude != null && longitude != null) ||
      venueAddress.isNotEmpty ||
      venueName.isNotEmpty;

  factory RegistrationProgram.fromJson(Map<String, dynamic> json) =>
      RegistrationProgram(
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        startsOn: _day(json['starts_on']),
        endsOn: _day(json['ends_on']),
        venueName: json['venue_name'] as String? ?? '',
        venueAddress: json['venue_address'] as String? ?? '',
        location: json['location'] as String? ?? '',
        latitude: _doubleOrNull(json['latitude']),
        longitude: _doubleOrNull(json['longitude']),
        imageUrl: json['image_url'] as String? ?? '',
        freeCancellationUntil: _date(json['free_cancellation_until']),
        beforeYouGo: json['before_you_go'] as String? ?? '',
      );
}

/// One row of My registrations.
class RegistrationSummary {
  const RegistrationSummary({
    required this.reference,
    required this.status,
    required this.program,
    required this.quantity,
    required this.amount,
    required this.currency,
    this.tierName = '',
    this.expiresAt,
    this.receiptNumber = '',
    this.attended = false,
  });

  final String reference;
  final RegistrationStatus status;
  final RegistrationProgram program;
  final int quantity;
  final double amount;
  final String currency;
  final String tierName;
  final DateTime? expiresAt;
  final String receiptNumber;
  final bool attended;

  bool get isConfirmed => status == RegistrationStatus.confirmed;

  /// Unpaid, and still holding its places (D-15).
  bool holdActive(DateTime now) =>
      status == RegistrationStatus.pending &&
      (expiresAt == null || expiresAt!.isAfter(now));

  factory RegistrationSummary.fromJson(Map<String, dynamic> json) =>
      RegistrationSummary(
        reference: json['reference'] as String? ?? '',
        status: _status(json['status']),
        program: RegistrationProgram.fromJson(
          json['program'] as Map<String, dynamic>? ?? const {},
        ),
        quantity: json['quantity'] as int? ?? 1,
        amount: _double(json['amount']),
        currency: json['currency'] as String? ?? 'GHS',
        tierName: json['tier_name'] as String? ?? '',
        expiresAt: _date(json['expires_at']),
        receiptNumber: json['receipt_number'] as String? ?? '',
        attended: json['attended'] as bool? ?? false,
      );
}

class MyRegistrationsPage {
  const MyRegistrationsPage({
    required this.results,
    required this.upcomingCount,
    required this.pastCount,
  });

  final List<RegistrationSummary> results;
  final int upcomingCount;
  final int pastCount;

  factory MyRegistrationsPage.fromJson(Map<String, dynamic> json) {
    final counts = json['counts'] as Map<String, dynamic>? ?? const {};
    return MyRegistrationsPage(
      results: (json['results'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RegistrationSummary.fromJson)
          .toList(),
      upcomingCount: counts['upcoming'] as int? ?? 0,
      pastCount: counts['past'] as int? ?? 0,
    );
  }
}

/// One person: their QR code is [code] (7.23).
class RegistrationParticipant {
  const RegistrationParticipant({
    required this.position,
    required this.fullName,
    required this.code,
    this.ageGroup = 'adult',
    this.addons = const [],
    this.checkedIn = false,
  });

  final int position;
  final String fullName;
  final String code;
  final String ageGroup;

  /// Per-person extras such as the shuttle (D-204), as labels.
  final List<String> addons;
  final bool checkedIn;

  /// "AM" for Ama Mensah.
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  factory RegistrationParticipant.fromJson(Map<String, dynamic> json) =>
      RegistrationParticipant(
        position: json['position'] as int? ?? 1,
        fullName: json['full_name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        ageGroup: json['age_group'] as String? ?? 'adult',
        addons: (json['addons'] as List<dynamic>? ?? const [])
            .map((e) => '$e')
            .toList(),
        checkedIn: json['checked_in_at'] != null,
      );
}

class PriceLine {
  const PriceLine({
    required this.label,
    required this.quantity,
    required this.amount,
  });

  final String label;
  final int quantity;
  final double amount;

  factory PriceLine.fromJson(Map<String, dynamic> json) => PriceLine(
    label: json['label'] as String? ?? '',
    quantity: json['quantity'] as int? ?? 1,
    amount: _double(json['amount']),
  );
}

class RegistrationPayment {
  const RegistrationPayment({
    this.paidAt,
    this.amountPaid,
    this.channel = '',
    this.last4 = '',
  });

  final DateTime? paidAt;
  final double? amountPaid;

  /// Paystack's channel: card, mobile_money, bank, …
  final String channel;
  final String last4;

  factory RegistrationPayment.fromJson(Map<String, dynamic> json) =>
      RegistrationPayment(
        paidAt: _date(json['paid_at']),
        amountPaid: _doubleOrNull(json['amount_paid']),
        channel: json['channel'] as String? ?? '',
        last4: json['last4'] as String? ?? '',
      );
}

/// A registration in full (7.28), its cards (7.23) and receipt (7.24).
class RegistrationDetail extends RegistrationSummary {
  const RegistrationDetail({
    required super.reference,
    required super.status,
    required super.program,
    required super.quantity,
    required super.amount,
    required super.currency,
    super.tierName,
    super.expiresAt,
    super.receiptNumber,
    super.attended,
    this.participants = const [],
    this.roomCount = 0,
    this.bedsPerRoom = 1,
    this.priceLines = const [],
    this.payment,
    this.cancelRule = CancelRule.closed,
    this.json = const {},
  });

  final List<RegistrationParticipant> participants;

  /// Rooms reserved (D-200: staff assign the actual rooms at check-in).
  final int roomCount;
  final int bedsPerRoom;
  final List<PriceLine> priceLines;
  final RegistrationPayment? payment;
  final CancelRule cancelRule;

  /// The server's JSON, kept so the cards can be cached as they came.
  final Map<String, dynamic> json;

  bool get isPaid => payment?.paidAt != null;
  bool get hasReceipt => receiptNumber.isNotEmpty;

  factory RegistrationDetail.fromJson(Map<String, dynamic> json) {
    final summary = RegistrationSummary.fromJson(json);
    final rooms = json['rooms'] as Map<String, dynamic>?;
    final payment = json['payment'] as Map<String, dynamic>?;
    return RegistrationDetail(
      reference: summary.reference,
      status: summary.status,
      program: summary.program,
      quantity: summary.quantity,
      amount: summary.amount,
      currency: summary.currency,
      tierName: summary.tierName,
      expiresAt: summary.expiresAt,
      receiptNumber: summary.receiptNumber,
      attended: summary.attended,
      participants: (json['participants'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RegistrationParticipant.fromJson)
          .toList(),
      roomCount: rooms?['count'] as int? ?? 0,
      bedsPerRoom: rooms?['beds_per_room'] as int? ?? 1,
      priceLines: (json['price_lines'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PriceLine.fromJson)
          .toList(),
      payment: payment == null ? null : RegistrationPayment.fromJson(payment),
      cancelRule: switch (json['cancel_rule']) {
        'allowed' => CancelRule.allowed,
        'contact_centre' => CancelRule.contactCentre,
        _ => CancelRule.closed,
      },
      json: json,
    );
  }
}

/// Why the server refused a registration or cancellation; [code] is the
/// server's (`full`, `rooms_sold_out`, `too_many_people`, `expired`,
/// `contact_centre`, …).
class RegistrationRefused implements Exception {
  const RegistrationRefused(this.code, [this.detail = '']);

  final String code;
  final String detail;

  @override
  String toString() => 'RegistrationRefused($code)';
}
