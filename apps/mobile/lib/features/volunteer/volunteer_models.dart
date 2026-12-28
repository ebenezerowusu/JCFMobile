import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/jiva_errors.dart';
import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'volunteer_api.dart';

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
    (c) => raw is String && c.name == raw.toLowerCase(),
    orElse: () => VolCategory.centre,
  );
}

enum SignupStatus {
  pending,
  confirmed,
  declined,
  cancelled;

  static SignupStatus parse(Object? raw) => SignupStatus.values.firstWhere(
    (s) => raw is String && s.name == raw.toLowerCase(),
    orElse: () => SignupStatus.pending,
  );

  /// Holds a place on the shift.
  bool get active => this == pending || this == confirmed;
}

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

  final String id;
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
  final String? mySignupId;
  final SignupStatus? myStatus;

  bool get mine => myStatus?.active ?? false;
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

  final String id;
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

  final String id;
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

  final String id;
  final String title;
  final DateTime date;
  final double hours;
  final HoursSource source;
  final HoursStatus status;
  final String note;

  /// Where the service was, for the summary's breakdown (16.10).
  final String area;

  bool get confirmed => status == HoursStatus.confirmed;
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
    final res = await _dio.get<Map<String, dynamic>>('volunteer');
    return volHomeFromJiva(res.data ?? const {});
  }

  Future<List<VolOpportunity>> opportunities({VolCategory? category}) async {
    final res = await _dio.get<List<dynamic>>(
      'volunteer/opportunities',
      queryParameters: {'category': ?category?.name.toUpperCase()},
    );
    return [
      for (final row in (res.data ?? const []))
        if (row is Map<String, dynamic>) volOpportunityFromJiva(row),
    ];
  }

  Future<VolOpportunity> opportunity(String id) => _call(
    () => _dio.get<Map<String, dynamic>>('volunteer/opportunities/$id'),
    volOpportunityFromJiva,
  );

  Future<List<VolSignup>> signUp(
    String opportunityId,
    List<String> shiftIds, {
    bool needsTransport = false,
  }) => _call(
    () => _dio.post<List<dynamic>>(
      'volunteer/opportunities/$opportunityId/signup',
      data: {'shift_ids': shiftIds, 'needs_transport': needsTransport},
    ),
    volSignupsFromJiva,
  );

  Future<List<VolSignup>> shifts({ShiftsWhen? when}) async {
    final res = await _dio.get<List<dynamic>>(
      'volunteer/shifts',
      queryParameters: {'when': ?when?.name},
    );
    return volSignupsFromJiva(res.data);
  }

  Future<VolSignup> shift(String id) => _call(
    () => _dio.get<Map<String, dynamic>>('volunteer/shifts/$id'),
    volSignupFromJiva,
  );

  Future<VolSignup> cancel(String id) => _call(
    () => _dio.post<Map<String, dynamic>>('volunteer/shifts/$id/cancel'),
    volSignupFromJiva,
  );

  Future<HoursYear> hours({int? year}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'volunteer/hours',
      queryParameters: {'year': ?year},
    );
    return hoursYearFromJiva(res.data ?? const {});
  }

  Future<HoursEntry> logHours({
    required String title,
    required DateTime date,
    required double hours,
    String note = '',
  }) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'volunteer/hours',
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
    hoursEntryFromJiva,
  );

  Future<T> _call<T, R>(
    Future<Response<R>> Function() send,
    T Function(R) parse,
  ) async {
    try {
      final res = await send();
      return parse(res.data as R);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 404) throw const VolunteerNotFound();
      if (code != null && code >= 400 && code < 500) {
        final (reason, message) = jivaRefusal(error.response?.data);
        throw VolunteerRejected(reason, message);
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
    .family<VolOpportunity, String>(
      (ref, id) => ref.watch(volunteerRepositoryProvider).opportunity(id),
    );

final volShiftsProvider = FutureProvider.autoDispose
    .family<List<VolSignup>, ShiftsWhen>((ref, when) {
      if (!ref.watch(isLoggedInProvider)) return const [];
      return ref.watch(volunteerRepositoryProvider).shifts(when: when);
    });

final volShiftProvider = FutureProvider.autoDispose.family<VolSignup, String>(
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
