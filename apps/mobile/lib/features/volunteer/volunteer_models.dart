import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Volunteering (design 16): an opportunity is an ongoing role; signing up
/// means choosing dated shifts. Signed-in members and students only
/// (D-55). Hours from shifts are recorded when the coordinator marks a
/// shift done; hours logged by hand count once confirmed (D-58).

/// Logged hours: half-hour steps, ½ to 12 (D-290).
const volHoursStep = 0.5;
const volHoursMax = 12.0;
const volLogWindowDays = 90;
const volTitleMaxLength = 120;
const volNoteMaxLength = 300;

enum VolCategory {
  retreat,
  farm,
  centre,
  online;

  static VolCategory parse(Object? raw) => VolCategory.values.firstWhere(
    (c) => c.name == raw,
    orElse: () => VolCategory.centre,
  );
}

enum SignupStatus {
  pending,
  confirmed,
  declined,
  cancelled;

  static SignupStatus parse(Object? raw) => SignupStatus.values.firstWhere(
    (s) => s.name == raw,
    orElse: () => SignupStatus.pending,
  );

  /// Holds a place on the shift.
  bool get active => this == pending || this == confirmed;
}

DateTime? _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int? _intOrNull(Object? raw) =>
    raw is int ? raw : (raw is num ? raw.toInt() : null);

int _int(Object? raw) => _intOrNull(raw) ?? 0;

String _str(Object? raw) => raw is String ? raw : '';

double _num(Object? raw) => raw is num
    ? raw.toDouble()
    : (raw is String ? double.tryParse(raw) ?? 0 : 0);

@immutable
class VolShift {
  const VolShift({
    required this.id,
    required this.startsAt,
    required this.endsAt,
    this.capacity,
    this.placesLeft,
    this.isFull = false,
    this.note = '',
    this.meetingPoint = '',
    this.transportNote = '',
    this.mySignupId,
    this.myStatus,
  });

  final int id;
  final DateTime startsAt;
  final DateTime endsAt;
  final int? capacity;
  final int? placesLeft;
  final bool isFull;

  /// "This time": what the shift is about (16.7).
  final String note;
  final String meetingPoint;

  /// e.g. "Bus leaves East Legon at 6:00 AM"; transport is offered when set.
  final String transportNote;
  final int? mySignupId;
  final SignupStatus? myStatus;

  bool get mine => myStatus?.active ?? false;

  factory VolShift.fromJson(Map<String, dynamic> json) {
    final mine = json['my_signup'];
    return VolShift(
      id: _int(json['id']),
      startsAt: _date(json['starts_at']) ?? DateTime.now(),
      endsAt: _date(json['ends_at']) ?? DateTime.now(),
      capacity: _intOrNull(json['capacity']),
      placesLeft: _intOrNull(json['places_left']),
      isFull: json['is_full'] as bool? ?? false,
      note: _str(json['note']),
      meetingPoint: _str(json['meeting_point']),
      transportNote: _str(json['transport_note']),
      mySignupId: mine is Map ? _intOrNull(mine['id']) : null,
      myStatus: mine is Map ? SignupStatus.parse(mine['status']) : null,
    );
  }
}

@immutable
class VolOpportunity {
  const VolOpportunity({
    required this.id,
    required this.title,
    this.description = '',
    this.category = VolCategory.centre,
    this.location = '',
    this.commitment = '',
    this.image = '',
    this.centreName = '',
    this.needsApproval = false,
    this.minAge,
    this.bring = const [],
    this.coordinatorName = '',
    this.coordinatorRole = '',
    this.coordinatorPhone = '',
    this.openShifts = 0,
    this.placesNeeded = 0,
    this.nextShiftAt,
    this.offersTransport = false,
    this.shifts = const [],
  });

  final int id;
  final String title;
  final String description;
  final VolCategory category;
  final String location;

  /// e.g. "Half a day, usually Saturdays".
  final String commitment;
  final String image;
  final String centreName;

  /// A coordinator confirms each sign-up first (D-57).
  final bool needsApproval;

  /// D-60.
  final int? minAge;
  final List<String> bring;
  final String coordinatorName;
  final String coordinatorRole;

  /// Only for a confirmed volunteer's own shift.
  final String coordinatorPhone;
  final int openShifts;
  final int placesNeeded;
  final DateTime? nextShiftAt;
  final bool offersTransport;

  /// Detail only: upcoming shifts.
  final List<VolShift> shifts;

  factory VolOpportunity.fromJson(Map<String, dynamic> json) {
    final centre = json['centre'];
    return VolOpportunity(
      id: _int(json['id']),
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
      openShifts: _int(json['open_shifts']),
      placesNeeded: _int(json['places_needed']),
      nextShiftAt: _date(json['next_shift_at']),
      offersTransport: json['offers_transport'] as bool? ?? false,
      shifts: [
        for (final row in (json['shifts'] as List? ?? const []))
          if (row is Map<String, dynamic>) VolShift.fromJson(row),
      ],
    );
  }
}

@immutable
class VolSignup {
  const VolSignup({
    required this.id,
    required this.status,
    required this.shift,
    required this.opportunity,
    this.needsTransport = false,
    this.upcoming = true,
    this.canCancel = false,
    this.hours,
  });

  final int id;
  final SignupStatus status;
  final VolShift shift;
  final VolOpportunity opportunity;
  final bool needsTransport;
  final bool upcoming;
  final bool canCancel;

  /// Hours recorded from this shift, once marked done.
  final double? hours;

  VolSignup copyWith({SignupStatus? status, bool? canCancel}) => VolSignup(
    id: id,
    status: status ?? this.status,
    shift: shift,
    opportunity: opportunity,
    needsTransport: needsTransport,
    upcoming: upcoming,
    canCancel: canCancel ?? this.canCancel,
    hours: hours,
  );

  factory VolSignup.fromJson(Map<String, dynamic> json) => VolSignup(
    id: _int(json['id']),
    status: SignupStatus.parse(json['status']),
    shift: VolShift.fromJson(json['shift'] as Map<String, dynamic>? ?? {}),
    opportunity: VolOpportunity.fromJson(
      json['opportunity'] as Map<String, dynamic>? ?? {},
    ),
    needsTransport: json['needs_transport'] as bool? ?? false,
    upcoming: json['upcoming'] as bool? ?? true,
    canCancel: json['can_cancel'] as bool? ?? false,
    hours: json['hours'] == null ? null : _num(json['hours']),
  );
}

@immutable
class VolHome {
  const VolHome({
    required this.year,
    this.yearHours = 0,
    this.nextShift,
    this.soon = const [],
  });

  final int year;
  final double yearHours;
  final VolSignup? nextShift;
  final List<VolOpportunity> soon;
}

enum HoursSource { shift, self }

enum HoursStatus { pending, confirmed, declined }

@immutable
class HoursEntry {
  const HoursEntry({
    required this.id,
    required this.title,
    required this.date,
    required this.hours,
    this.source = HoursSource.self,
    this.status = HoursStatus.pending,
    this.note = '',
    this.area = '',
  });

  final int id;
  final String title;
  final DateTime date;
  final double hours;
  final HoursSource source;
  final HoursStatus status;
  final String note;

  /// Where the service was, for the summary's breakdown (16.10).
  final String area;

  bool get confirmed => status == HoursStatus.confirmed;

  factory HoursEntry.fromJson(Map<String, dynamic> json) => HoursEntry(
    id: _int(json['id']),
    title: _str(json['title']),
    date: DateTime.tryParse(_str(json['date'])) ?? DateTime.now(),
    hours: _num(json['hours']),
    source: json['source'] == 'shift' ? HoursSource.shift : HoursSource.self,
    status: switch (json['status']) {
      'confirmed' => HoursStatus.confirmed,
      'declined' => HoursStatus.declined,
      _ => HoursStatus.pending,
    },
    note: _str(json['note']),
    area: _str(json['area']),
  );
}

/// One month of confirmed hours (16.9).
@immutable
class HoursMonth {
  const HoursMonth({
    required this.month,
    required this.total,
    required this.entries,
  });

  /// The first day of the month.
  final DateTime month;
  final double total;
  final List<HoursEntry> entries;
}

/// A year of hours and the totals the history and summary show. Only
/// confirmed hours count; waiting ones are listed apart (16.9).
@immutable
class HoursYear {
  const HoursYear({
    required this.year,
    this.years = const [],
    this.entries = const [],
  });

  final int year;
  final List<int> years;
  final List<HoursEntry> entries;

  List<HoursEntry> get confirmed => entries.where((e) => e.confirmed).toList();

  List<HoursEntry> get waiting =>
      entries.where((e) => e.status == HoursStatus.pending).toList();

  double get total => confirmed.fold(0, (sum, e) => sum + e.hours);

  double get waitingTotal => waiting.fold(0, (sum, e) => sum + e.hours);

  /// Distinct days served.
  int get days => {
    for (final e in confirmed) DateTime(e.date.year, e.date.month, e.date.day),
  }.length;

  /// Distinct places served.
  int get places =>
      {for (final e in confirmed) e.area.isEmpty ? e.title : e.area}.length;

  /// Confirmed hours by month, newest first.
  List<HoursMonth> get months {
    final byMonth = <DateTime, List<HoursEntry>>{};
    for (final e in confirmed) {
      byMonth.putIfAbsent(DateTime(e.date.year, e.date.month), () => []).add(e);
    }
    final keys = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final k in keys)
        HoursMonth(
          month: k,
          total: byMonth[k]!.fold(0, (sum, e) => sum + e.hours),
          entries: byMonth[k]!..sort((a, b) => b.date.compareTo(a.date)),
        ),
    ];
  }

  /// Confirmed hours by place, largest first (16.10).
  List<(String, double)> get areas {
    final byArea = <String, double>{};
    for (final e in confirmed) {
      final key = e.area.isEmpty ? e.title : e.area;
      byArea[key] = (byArea[key] ?? 0) + e.hours;
    }
    return byArea.entries.map((e) => (e.key, e.value)).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  factory HoursYear.fromJson(Map<String, dynamic> json) => HoursYear(
    year: _int(json['year']),
    years: [
      for (final y in (json['years'] as List? ?? const []))
        if (y is int) y,
    ],
    entries: [
      for (final row in (json['results'] as List? ?? const []))
        if (row is Map<String, dynamic>) HoursEntry.fromJson(row),
    ],
  );
}

class VolunteerRejected implements Exception {
  const VolunteerRejected(this.code, [this.message = '']);

  final String code;
  final String message;
}

class VolunteerNotFound implements Exception {
  const VolunteerNotFound();
}

enum ShiftsWhen { upcoming, past }

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class VolunteerRepository {
  VolunteerRepository(this._dio);

  final Dio _dio;

  Future<VolHome> home() async {
    final res = await _dio.get<Map<String, dynamic>>('volunteer/');
    final data = res.data ?? const {};
    final next = data['next_shift'];
    return VolHome(
      year: _int(data['year']),
      yearHours: _num(data['year_hours']),
      nextShift: next is Map<String, dynamic> ? VolSignup.fromJson(next) : null,
      soon: [
        for (final row in (data['soon'] as List? ?? const []))
          if (row is Map<String, dynamic>) VolOpportunity.fromJson(row),
      ],
    );
  }

  Future<List<VolOpportunity>> opportunities({VolCategory? category}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'volunteer/opportunities/',
      queryParameters: {'category': ?category?.name},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        VolOpportunity.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<VolOpportunity> opportunity(int id) => _call(
    () => _dio.get<Map<String, dynamic>>('volunteer/opportunities/$id/'),
    VolOpportunity.fromJson,
  );

  Future<List<VolSignup>> signUp(
    int opportunityId,
    List<int> shiftIds, {
    bool needsTransport = false,
  }) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'volunteer/opportunities/$opportunityId/signup/',
      data: {'shift_ids': shiftIds, 'needs_transport': needsTransport},
    ),
    (json) => [
      for (final row in (json['results'] as List? ?? const []))
        VolSignup.fromJson(row as Map<String, dynamic>),
    ],
  );

  Future<List<VolSignup>> shifts({ShiftsWhen? when}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'volunteer/shifts/',
      queryParameters: {'when': ?when?.name},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        VolSignup.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<VolSignup> shift(int id) => _call(
    () => _dio.get<Map<String, dynamic>>('volunteer/shifts/$id/'),
    VolSignup.fromJson,
  );

  Future<VolSignup> cancel(int id) => _call(
    () => _dio.post<Map<String, dynamic>>('volunteer/shifts/$id/cancel/'),
    VolSignup.fromJson,
  );

  Future<HoursYear> hours({int? year}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'volunteer/hours/',
      queryParameters: {'year': ?year},
    );
    return HoursYear.fromJson(res.data ?? const {});
  }

  Future<HoursEntry> logHours({
    required String title,
    required DateTime date,
    required double hours,
    String note = '',
  }) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'volunteer/hours/',
      data: {
        'title': title.trim(),
        'date':
            '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
        'hours': hours.toString(),
        'note': note.trim(),
      },
    ),
    HoursEntry.fromJson,
  );

  Future<T> _call<T>(
    Future<Response<Map<String, dynamic>>> Function() send,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final res = await send();
      return parse(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final data = error.response?.data;
      if (code == 404) throw const VolunteerNotFound();
      if (code != null && code >= 400 && code < 500 && data is Map) {
        throw VolunteerRejected(
          data['code'] as String? ?? 'rejected',
          data['detail'] as String? ?? '',
        );
      }
      rethrow;
    }
  }
}

final volunteerRepositoryProvider = Provider<VolunteerRepository>(
  (ref) => VolunteerRepository(ref.watch(dioProvider)),
);

final volunteerHomeProvider = FutureProvider.autoDispose<VolHome>((ref) {
  if (!ref.watch(isLoggedInProvider)) return VolHome(year: DateTime.now().year);
  return ref.watch(volunteerRepositoryProvider).home();
});

final volOpportunitiesProvider = FutureProvider.autoDispose
    .family<List<VolOpportunity>, VolCategory?>((ref, category) {
      if (!ref.watch(isLoggedInProvider)) return const [];
      return ref
          .watch(volunteerRepositoryProvider)
          .opportunities(category: category);
    });

final volOpportunityProvider = FutureProvider.autoDispose
    .family<VolOpportunity, int>(
      (ref, id) => ref.watch(volunteerRepositoryProvider).opportunity(id),
    );

final volShiftsProvider = FutureProvider.autoDispose
    .family<List<VolSignup>, ShiftsWhen>((ref, when) {
      if (!ref.watch(isLoggedInProvider)) return const [];
      return ref.watch(volunteerRepositoryProvider).shifts(when: when);
    });

final volShiftProvider = FutureProvider.autoDispose.family<VolSignup, int>(
  (ref, id) => ref.watch(volunteerRepositoryProvider).shift(id),
);

final volHoursProvider = FutureProvider.autoDispose.family<HoursYear, int?>((
  ref,
  year,
) {
  if (!ref.watch(isLoggedInProvider)) {
    return HoursYear(year: year ?? DateTime.now().year);
  }
  return ref.watch(volunteerRepositoryProvider).hours(year: year);
});
