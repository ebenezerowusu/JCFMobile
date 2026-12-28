// Consultations from the JIVA API (`me/consultations…`), read into the app's
// models so the booking flow and screens stay as they are.
//
// JIVA speaks upper case (`REMOTE`, `SCHEDULED`, `PRACTICE`, `CANT_MAKE`),
// counts weekdays 1 Monday … 7 Sunday, and calls a booked consultation
// `SCHEDULED` and a finished one `DONE`. The app keeps its lower-case names
// and 0 Monday … 6 Sunday.

import 'consultation_models.dart';

DateTime? _date(Object? raw) =>
    raw is String ? DateTime.tryParse(raw)?.toLocal() : null;

double? _number(Object? raw) => switch (raw) {
  num n => n.toDouble(),
  String s => double.tryParse(s),
  _ => null,
};

String _lower(Object? raw) => raw is String ? raw.toLowerCase() : '';

/// JIVA's weekday (1 Monday … 7 Sunday) as the app's (0 … 6).
List<int> _weekdays(Object? raw) => [
  for (final d in (raw as List? ?? const []))
    if (d is int && d >= 1 && d <= 7) d - 1,
];

ConsultationStatus consultationStatusFromJiva(Object? raw) => switch (raw) {
  'PROPOSED' => ConsultationStatus.proposed,
  'SCHEDULED' => ConsultationStatus.confirmed,
  'DONE' => ConsultationStatus.completed,
  'CANCELLED' => ConsultationStatus.cancelled,
  _ => ConsultationStatus.requested,
};

ConsultationCentre? consultationCentreFromJiva(Object? json) {
  if (json is! Map) return null;
  return ConsultationCentre(
    id: '${json['id'] ?? ''}',
    name: json['name'] as String? ?? '',
    area: json['city'] as String? ?? '',
    address: json['address'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    latitude: _number(json['latitude']),
    longitude: _number(json['longitude']),
    weekdays: _weekdays(json['weekdays']),
  );
}

Consultation consultationFromJiva(Map<String, dynamic> json) {
  final proposal = json['proposal'] as Map<String, dynamic>?;
  final proposalStart = _date(proposal?['starts_at']);
  final join = json['join'] as Map<String, dynamic>?;
  final startsAt = _date(json['starts_at']);
  final createdAt = _date(json['created_at']);
  final day =
      DateTime.tryParse(json['date'] as String? ?? '') ??
      startsAt ??
      createdAt ??
      DateTime.fromMillisecondsSinceEpoch(0);
  return Consultation(
    id: '${json['id'] ?? ''}',
    mode: ConsultationMode.parse(json['mode']),
    status: consultationStatusFromJiva(json['status']),
    date: DateTime(day.year, day.month, day.day),
    startsAt: startsAt,
    confirmed: json['confirmed'] as bool? ?? false,
    pendingStart: _date(json['pending_start']),
    proposal: proposalStart == null
        ? null
        : ConsultationProposal(
            startsAt: proposalStart,
            note: proposal?['note'] as String? ?? '',
            answerBy: _date(proposal?['answer_by']),
          ),
    durationMinutes: json['duration_minutes'] as int? ?? 30,
    centre: consultationCentreFromJiva(json['centre']),
    locationNote: json['location_note'] as String? ?? '',
    topic: _lower(json['topic']),
    note: json['note'] as String? ?? '',
    firstTime: json['first_time'] as bool?,
    contactPhone: json['contact_phone'] as String? ?? '',
    upcoming: json['upcoming'] as bool? ?? true,
    canChange: json['can_change'] as bool? ?? false,
    changeDeadline: _date(json['change_deadline']),
    cancelledBy: _lower(json['cancelled_by']),
    cancelReason: _lower(json['cancel_reason']),
    officePhone: json['office_phone'] as String? ?? '',
    join: join == null
        ? null
        : ConsultationJoinState(
            opensAt: _date(join['opens_at']),
            closesAt: _date(join['closes_at']),
            allowed: join['allowed'] as bool? ?? false,
            reason: join['reason'] as String? ?? '',
          ),
    followUpOf: json['follow_up_of'] as String?,
    history: [
      for (final row in (json['history'] as List? ?? const []))
        if (row is Map<String, dynamic>)
          ConsultationHistoryEntry(
            kind: _lower(row['kind']),
            actor: _lower(row['actor']),
            at: _date(row['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
            startsAt: _date(row['starts_at']),
          ),
    ],
    createdAt: createdAt,
  );
}

ConsultationOptions consultationOptionsFromJiva(Map<String, dynamic> json) =>
    ConsultationOptions(
      slotMinutes: json['slot_minutes'] as int? ?? 30,
      changeCutoffHours: json['change_cutoff_hours'] as int? ?? 24,
      confirmDays: json['confirm_days'] as int? ?? 2,
      remoteAvailable: json['remote_available'] as bool? ?? false,
      remoteWeekdays: _weekdays(json['remote_weekdays']),
      centres: [
        for (final row in (json['centres'] as List? ?? const []))
          ?consultationCentreFromJiva(row),
      ],
      preferredCentreId: json['preferred_centre_id'] as String?,
      contactPhone: json['contact_phone'] as String? ?? '',
      officePhone: json['office_phone'] as String? ?? '',
    );

List<DayAvailability> monthFromJiva(Map<String, dynamic> json) => [
  for (final row in (json['days'] as List? ?? const []))
    if (row is Map && DateTime.tryParse(row['date'] as String? ?? '') != null)
      DayAvailability(
        DateTime.parse(row['date'] as String),
        switch (row['state']) {
          'FREE' => DayState.free,
          'FULL' => DayState.full,
          _ => DayState.closed,
        },
      ),
];

List<ConsultationSlot> slotsFromJiva(Map<String, dynamic> json) => [
  for (final row in (json['slots'] as List? ?? const []))
    if (row is Map && _date(row['starts_at']) != null)
      ConsultationSlot(
        startsAt: _date(row['starts_at'])!,
        taken: row['taken'] as bool? ?? false,
      ),
];
