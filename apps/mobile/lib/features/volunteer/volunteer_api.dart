// Volunteering from the JIVA API (`volunteer…`), read into the app's
// models so the screens stay as they are. JIVA's categories, statuses and
// sources are upper-case; ids are strings; hours are decimal strings.

import 'volunteer_models.dart';

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int? _intOrNull(Object? raw) =>
    raw is int ? raw : (raw is num ? raw.toInt() : null);

String _str(Object? raw) => raw is String ? raw : '';

double _num(Object? raw) => raw is num
    ? raw.toDouble()
    : (raw is String ? double.tryParse(raw) ?? 0 : 0);

VolShift volShiftFromJiva(Map<String, dynamic> json) {
  final mine = json['my_signup'];
  return VolShift(
    id: '${json['id']}',
    startsAt: _date(json['starts_at']) ?? DateTime.now(),
    endsAt: _date(json['ends_at']) ?? DateTime.now(),
    capacity: _intOrNull(json['capacity']),
    placesLeft: _intOrNull(json['places_left']),
    isFull: json['is_full'] as bool? ?? false,
    note: _str(json['note']),
    meetingPoint: _str(json['meeting_point']),
    transportNote: _str(json['transport_note']),
    mySignupId: mine is Map && mine['id'] != null ? '${mine['id']}' : null,
    myStatus: mine is Map ? SignupStatus.parse(mine['status']) : null,
  );
}

/// A listed role (with its open shifts on the detail), or the short form
/// inside a sign-up.
VolOpportunity volOpportunityFromJiva(Map<String, dynamic> json) {
  final centre = json['centre'];
  return VolOpportunity(
    id: '${json['id']}',
    title: _str(json['title']),
    description: _str(json['description']),
    category: VolCategory.parse(json['category']),
    location: _str(json['location']),
    commitment: _str(json['commitment']),
    image: _str(json['image']),
    centreName: centre is Map ? _str(centre['name']) : '',
    needsApproval: json['needs_approval'] as bool? ?? false,
    minAge: _intOrNull(json['min_age']),
    bring: [
      for (final item in (json['bring'] as List? ?? const []))
        if (item is String && item.isNotEmpty) item,
    ],
    coordinatorName: _str(json['coordinator_name']),
    coordinatorRole: _str(json['coordinator_role']),
    coordinatorPhone: _str(json['coordinator_phone']),
    openShifts: _intOrNull(json['open_shifts']) ?? 0,
    placesNeeded: _intOrNull(json['places_needed']) ?? 0,
    nextShiftAt: _date(json['next_shift_at']),
    offersTransport: json['offers_transport'] as bool? ?? false,
    shifts: [
      for (final row in (json['shifts'] as List? ?? const []))
        if (row is Map<String, dynamic>) volShiftFromJiva(row),
    ],
  );
}

VolSignup volSignupFromJiva(Map<String, dynamic> json) => VolSignup(
  id: '${json['id']}',
  status: SignupStatus.parse(json['status']),
  shift: volShiftFromJiva(json['shift'] as Map<String, dynamic>? ?? {}),
  opportunity: volOpportunityFromJiva(
    json['opportunity'] as Map<String, dynamic>? ?? {},
  ),
  needsTransport: json['needs_transport'] as bool? ?? false,
  upcoming: json['upcoming'] as bool? ?? true,
  canCancel: json['can_cancel'] as bool? ?? false,
  hours: json['hours'] == null ? null : _num(json['hours']),
);

List<VolSignup> volSignupsFromJiva(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map<String, dynamic>) volSignupFromJiva(row),
];

VolHome volHomeFromJiva(Map<String, dynamic> json) {
  final next = json['next_shift'];
  return VolHome(
    year: _intOrNull(json['year']) ?? DateTime.now().year,
    yearHours: _num(json['year_hours']),
    nextShift: next is Map<String, dynamic> ? volSignupFromJiva(next) : null,
    soon: [
      for (final row in (json['soon'] as List? ?? const []))
        if (row is Map<String, dynamic>) volOpportunityFromJiva(row),
    ],
  );
}

HoursEntry hoursEntryFromJiva(Map<String, dynamic> json) => HoursEntry(
  id: '${json['id']}',
  title: _str(json['title']),
  date: DateTime.tryParse(_str(json['date'])) ?? DateTime.now(),
  hours: _num(json['hours']),
  source: _str(json['source']).toUpperCase() == 'SHIFT'
      ? HoursSource.shift
      : HoursSource.self,
  status: switch (_str(json['status']).toUpperCase()) {
    'CONFIRMED' => HoursStatus.confirmed,
    'DECLINED' => HoursStatus.declined,
    _ => HoursStatus.pending,
  },
  note: _str(json['note']),
  area: _str(json['area']),
);

HoursYear hoursYearFromJiva(Map<String, dynamic> json) => HoursYear(
  year: _intOrNull(json['year']) ?? DateTime.now().year,
  years: [
    for (final y in (json['years'] as List? ?? const []))
      if (y is int) y,
  ],
  entries: [
    for (final row in (json['results'] as List? ?? const []))
      if (row is Map<String, dynamic>) hoursEntryFromJiva(row),
  ],
);
