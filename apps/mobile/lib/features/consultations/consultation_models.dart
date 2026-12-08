import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';

/// Consultations (design 11): a private one-to-one conversation, in person
/// at a centre or by video. The member asks for a free slot (D-25,
/// D-257); the office confirms it or suggests another time the member must
/// accept. Moving or cancelling is possible up to 24 hours before (D-23).

/// Move or cancel in the app up to this long before (D-23). The server
/// decides; the app uses it to explain and to hide what would be refused.
const consultationChangeCutoff = Duration(hours: 24);

/// Joining a video consultation opens this long before the start (11.15).
const consultationJoinLead = Duration(minutes: 15);

/// The longest note the server takes.
const consultationNoteMaxLength = 1000;

/// The topics a member can pick (11.6).
const consultationTopics = ['practice', 'personal', 'health', 'path', 'other'];

/// Why a member cancels (11.14).
const consultationCancelReasons = ['cant_make', 'not_needed', 'other'];

enum ConsultationMode {
  remote,
  onsite;

  String get wire => name;

  static ConsultationMode parse(Object? raw) =>
      raw == 'onsite' ? ConsultationMode.onsite : ConsultationMode.remote;
}

enum ConsultationStatus {
  requested,
  proposed,
  confirmed,
  completed,
  cancelled;

  static ConsultationStatus parse(Object? raw) {
    for (final s in ConsultationStatus.values) {
      if (s.name == raw) return s;
    }
    return ConsultationStatus.requested;
  }

  bool get active => this == requested || this == proposed || this == confirmed;
}

/// The one plain status a member sees (11.9, 11.12).
enum ConsultationState {
  /// Asked for; the office has not confirmed yet.
  waiting,

  /// The office suggested another time.
  answerNeeded,
  confirmed,

  /// Confirmed, with a move waiting for the office (the current time
  /// stands until then, 11.13).
  changeRequested,
  completed,
  cancelled,
}

DateTime? _dateOrNull(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);

double? _double(Object? raw) => raw is num ? raw.toDouble() : null;

@immutable
class ConsultationCentre {
  const ConsultationCentre({
    required this.id,
    required this.name,
    this.area = '',
    this.address = '',
    this.phone = '',
    this.latitude,
    this.longitude,
    this.weekdays = const [],
  });

  final int id;
  final String name;
  final String area;
  final String address;
  final String phone;
  final double? latitude;
  final double? longitude;

  /// 0 = Monday … 6 = Sunday, as the server counts them.
  final List<int> weekdays;

  static ConsultationCentre? fromJson(Object? json) {
    if (json is! Map) return null;
    return ConsultationCentre(
      id: _int(json['id']),
      name: json['name'] as String? ?? '',
      area: json['area'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      latitude: _double(json['latitude']),
      longitude: _double(json['longitude']),
      weekdays: [
        for (final d in (json['weekdays'] as List? ?? const [])) _int(d),
      ],
    );
  }
}

@immutable
class ConsultationProposal {
  const ConsultationProposal({
    required this.startsAt,
    this.note = '',
    this.answerBy,
  });

  final DateTime startsAt;
  final String note;
  final DateTime? answerBy;
}

@immutable
class ConsultationHistoryEntry {
  const ConsultationHistoryEntry({
    required this.kind,
    required this.at,
    this.actor = '',
    this.startsAt,
  });

  /// requested · confirmed · proposed · accepted · change_requested ·
  /// rescheduled · change_declined · cancelled · released · completed.
  final String kind;
  final String actor;
  final DateTime at;
  final DateTime? startsAt;
}

@immutable
class ConsultationJoinState {
  const ConsultationJoinState({
    this.opensAt,
    this.closesAt,
    this.allowed = false,
    this.reason = '',
  });

  final DateTime? opensAt;
  final DateTime? closesAt;
  final bool allowed;

  /// not_confirmed · not_open_yet · ended · no_link — or empty.
  final String reason;

  bool openAt(DateTime now) =>
      opensAt != null &&
      closesAt != null &&
      !now.isBefore(opensAt!) &&
      now.isBefore(closesAt!);
}

@immutable
class Consultation {
  const Consultation({
    required this.id,
    required this.mode,
    required this.status,
    required this.date,
    this.startsAt,
    this.confirmed = false,
    this.pendingStart,
    this.proposal,
    this.durationMinutes = 30,
    this.centre,
    this.locationNote = '',
    this.topic = '',
    this.note = '',
    this.firstTime,
    this.contactPhone = '',
    this.upcoming = true,
    this.canChange = false,
    this.changeDeadline,
    this.cancelledBy = '',
    this.cancelReason = '',
    this.officePhone = '',
    this.join,
    this.followUpOf,
    this.history = const [],
    this.createdAt,
  });

  final int id;
  final ConsultationMode mode;
  final ConsultationStatus status;

  /// The day; for a booking made without a time it is all there is.
  final DateTime date;

  /// The time the member holds now: confirmed, else asked for.
  final DateTime? startsAt;
  final bool confirmed;
  final DateTime? pendingStart;
  final ConsultationProposal? proposal;
  final int durationMinutes;
  final ConsultationCentre? centre;
  final String locationNote;
  final String topic;
  final String note;
  final bool? firstTime;
  final String contactPhone;
  final bool upcoming;
  final bool canChange;
  final DateTime? changeDeadline;
  final String cancelledBy;
  final String cancelReason;
  final String officePhone;
  final ConsultationJoinState? join;
  final int? followUpOf;
  final List<ConsultationHistoryEntry> history;
  final DateTime? createdAt;

  bool get remote => mode == ConsultationMode.remote;

  DateTime? get endsAt => startsAt?.add(Duration(minutes: durationMinutes));

  ConsultationState get state => switch (status) {
    ConsultationStatus.requested => ConsultationState.waiting,
    ConsultationStatus.proposed => ConsultationState.answerNeeded,
    ConsultationStatus.confirmed =>
      pendingStart != null
          ? ConsultationState.changeRequested
          : ConsultationState.confirmed,
    ConsultationStatus.completed => ConsultationState.completed,
    ConsultationStatus.cancelled => ConsultationState.cancelled,
  };

  /// Whether moving or cancelling is allowed at [now] (D-23): the server
  /// said so, and the 24 hours have not started. A suggestion from the
  /// office can always be answered with another time.
  bool canChangeAt(DateTime now) {
    if (!canChange || !status.active) return false;
    if (status == ConsultationStatus.proposed) return true;
    final start = startsAt;
    if (start == null) return true;
    return !now.isAfter(start.subtract(consultationChangeCutoff));
  }

  /// Add to calendar and reminders make sense only for a confirmed time
  /// still ahead.
  bool hasConfirmedTimeAfter(DateTime now) =>
      confirmed &&
      status == ConsultationStatus.confirmed &&
      startsAt != null &&
      startsAt!.isAfter(now);

  factory Consultation.fromJson(Map<String, dynamic> json) {
    final proposal = json['proposal'] as Map<String, dynamic>?;
    final proposalStart = _dateOrNull(proposal?['starts_at']);
    final join = json['join'] as Map<String, dynamic>?;
    final date =
        DateTime.tryParse(json['date'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    return Consultation(
      id: _int(json['id']),
      mode: ConsultationMode.parse(json['mode']),
      status: ConsultationStatus.parse(json['status']),
      date: date,
      startsAt: _dateOrNull(json['starts_at']),
      confirmed: json['confirmed'] as bool? ?? false,
      pendingStart: _dateOrNull(json['pending_start']),
      proposal: proposalStart == null
          ? null
          : ConsultationProposal(
              startsAt: proposalStart,
              note: proposal?['note'] as String? ?? '',
              answerBy: _dateOrNull(proposal?['answer_by']),
            ),
      durationMinutes: _int(json['duration_minutes'] ?? 30),
      centre: ConsultationCentre.fromJson(json['centre']),
      locationNote: json['location_note'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      note: json['note'] as String? ?? '',
      firstTime: json['first_time'] as bool?,
      contactPhone: json['contact_phone'] as String? ?? '',
      upcoming: json['upcoming'] as bool? ?? true,
      canChange: json['can_change'] as bool? ?? false,
      changeDeadline: _dateOrNull(json['change_deadline']),
      cancelledBy: json['cancelled_by'] as String? ?? '',
      cancelReason: json['cancel_reason'] as String? ?? '',
      officePhone: json['office_phone'] as String? ?? '',
      join: join == null
          ? null
          : ConsultationJoinState(
              opensAt: _dateOrNull(join['opens_at']),
              closesAt: _dateOrNull(join['closes_at']),
              allowed: join['allowed'] as bool? ?? false,
              reason: join['reason'] as String? ?? '',
            ),
      followUpOf: json['follow_up_of'] as int?,
      history: [
        for (final row in (json['history'] as List? ?? const []))
          if (row is Map<String, dynamic>)
            ConsultationHistoryEntry(
              kind: row['kind'] as String? ?? '',
              actor: row['actor'] as String? ?? '',
              at:
                  _dateOrNull(row['at']) ??
                  DateTime.fromMillisecondsSinceEpoch(0),
              startsAt: _dateOrNull(row['starts_at']),
            ),
      ],
      createdAt: _dateOrNull(json['created_at']),
    );
  }
}

@immutable
class ConsultationOptions {
  const ConsultationOptions({
    this.slotMinutes = 30,
    this.changeCutoffHours = 24,
    this.confirmDays = 2,
    this.remoteAvailable = false,
    this.remoteWeekdays = const [],
    this.centres = const [],
    this.preferredCentreId,
    this.contactPhone = '',
    this.officePhone = '',
  });

  final int slotMinutes;
  final int changeCutoffHours;
  final int confirmDays;
  final bool remoteAvailable;
  final List<int> remoteWeekdays;
  final List<ConsultationCentre> centres;
  final int? preferredCentreId;

  /// The profile phone, masked ("+233 24 ••• 5678").
  final String contactPhone;
  final String officePhone;

  factory ConsultationOptions.fromJson(Map<String, dynamic> json) {
    final remote = json['remote'] as Map<String, dynamic>? ?? const {};
    return ConsultationOptions(
      slotMinutes: _int(json['slot_minutes'] ?? 30),
      changeCutoffHours: _int(json['change_cutoff_hours'] ?? 24),
      confirmDays: _int(json['confirm_days'] ?? 2),
      remoteAvailable: remote['available'] as bool? ?? false,
      remoteWeekdays: [
        for (final d in (remote['weekdays'] as List? ?? const [])) _int(d),
      ],
      centres: [
        for (final row in (json['centres'] as List? ?? const []))
          ?ConsultationCentre.fromJson(row),
      ],
      preferredCentreId: json['preferred_centre_id'] as int?,
      contactPhone: json['contact_phone'] as String? ?? '',
      officePhone: json['office_phone'] as String? ?? '',
    );
  }
}

enum DayState { free, full, closed }

@immutable
class DayAvailability {
  const DayAvailability(this.date, this.state);

  final DateTime date;
  final DayState state;
}

@immutable
class ConsultationSlot {
  const ConsultationSlot({required this.startsAt, this.taken = false});

  final DateTime startsAt;
  final bool taken;
}

/// The server said no; [code] as the API names it (slot_taken, too_late,
/// too_many, …).
class ConsultationRejected implements Exception {
  const ConsultationRejected(this.code, [this.message = '']);

  final String code;
  final String message;
}

class ConsultationNotFound implements Exception {
  const ConsultationNotFound();
}

@immutable
class ConsultationJoinTicket {
  const ConsultationJoinTicket({required this.url, this.officePhone = ''});

  final String url;
  final String officePhone;
}

/// A consultation request in the making (11.3–11.7).
@immutable
class ConsultationDraft {
  const ConsultationDraft({
    this.mode,
    this.centre,
    this.day,
    this.slot,
    this.topic = '',
    this.note = '',
    this.firstTime,
    this.contactPhone = '',
    this.followUpOf,
  });

  final ConsultationMode? mode;
  final ConsultationCentre? centre;
  final DateTime? day;
  final DateTime? slot;
  final String topic;
  final String note;
  final bool? firstTime;

  /// Typed only when the member changes it; empty = the profile phone.
  final String contactPhone;
  final int? followUpOf;
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class ConsultationsRepository {
  ConsultationsRepository(this._dio);

  final Dio _dio;

  Future<ConsultationOptions> options() async {
    final res = await _dio.get<Map<String, dynamic>>('consultations/options/');
    return ConsultationOptions.fromJson(res.data!);
  }

  Map<String, dynamic> _pool(ConsultationMode mode, int? centreId) => {
    'mode': mode.wire,
    if (mode == ConsultationMode.onsite && centreId != null) 'centre': centreId,
  };

  Future<List<DayAvailability>> month(
    ConsultationMode mode,
    int? centreId,
    DateTime month, {
    int? excluding,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'consultations/availability/',
      queryParameters: {
        ..._pool(mode, centreId),
        'month':
            '${month.year.toString().padLeft(4, '0')}-'
            '${month.month.toString().padLeft(2, '0')}',
        'consultation': ?excluding,
      },
    );
    return [
      for (final row in (res.data?['days'] as List? ?? const []))
        if (row is Map &&
            DateTime.tryParse(row['date'] as String? ?? '') != null)
          DayAvailability(
            DateTime.parse(row['date'] as String),
            switch (row['state']) {
              'free' => DayState.free,
              'full' => DayState.full,
              _ => DayState.closed,
            },
          ),
    ];
  }

  Future<List<ConsultationSlot>> slots(
    ConsultationMode mode,
    int? centreId,
    DateTime day, {
    int? excluding,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'consultations/slots/',
      queryParameters: {
        ..._pool(mode, centreId),
        'date': _ymd(day),
        'consultation': ?excluding,
      },
    );
    return [
      for (final row in (res.data?['slots'] as List? ?? const []))
        if (row is Map && _dateOrNull(row['starts_at']) != null)
          ConsultationSlot(
            startsAt: _dateOrNull(row['starts_at'])!,
            taken: row['taken'] as bool? ?? false,
          ),
    ];
  }

  Future<List<Consultation>> list({bool past = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'consultations/',
      queryParameters: {'when': past ? 'past' : 'upcoming'},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        Consultation.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<Consultation> detail(int id) =>
      _call(() => _dio.get<Map<String, dynamic>>('consultations/$id/'));

  Future<Consultation> book(ConsultationDraft draft) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'consultations/',
      data: {
        'mode': draft.mode!.wire,
        if (draft.mode == ConsultationMode.onsite)
          'centre_id': draft.centre?.id,
        'starts_at': draft.slot!.toUtc().toIso8601String(),
        'topic': draft.topic,
        'note': draft.note,
        'first_time': ?draft.firstTime,
        if (draft.contactPhone.isNotEmpty) 'contact_phone': draft.contactPhone,
        'follow_up_of': ?draft.followUpOf,
      },
    ),
  );

  Future<Consultation> reschedule(int id, DateTime startsAt) => _call(
    () => _dio.post<Map<String, dynamic>>(
      'consultations/$id/reschedule/',
      data: {'starts_at': startsAt.toUtc().toIso8601String()},
    ),
  );

  Future<Consultation> cancel(int id, {String reason = '', String note = ''}) =>
      _call(
        () => _dio.post<Map<String, dynamic>>(
          'consultations/$id/cancel/',
          data: {'reason': reason, 'note': note},
        ),
      );

  Future<Consultation> accept(int id) =>
      _call(() => _dio.post<Map<String, dynamic>>('consultations/$id/accept/'));

  /// The video link, only inside its window; otherwise
  /// [ConsultationRejected] with the reason.
  Future<ConsultationJoinTicket> join(int id) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'consultations/$id/join/',
      );
      return ConsultationJoinTicket(
        url: res.data?['url'] as String? ?? '',
        officePhone: res.data?['office_phone'] as String? ?? '',
      );
    } on DioException catch (error) {
      final data = error.response?.data;
      if (error.response?.statusCode == 403 && data is Map) {
        throw ConsultationRejected(data['reason'] as String? ?? '');
      }
      if (error.response?.statusCode == 404) throw const ConsultationNotFound();
      rethrow;
    }
  }

  Future<Consultation> _call(
    Future<Response<Map<String, dynamic>>> Function() send,
  ) async {
    try {
      final res = await send();
      return Consultation.fromJson(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final data = error.response?.data;
      if (code == 404) throw const ConsultationNotFound();
      if (code != null && code >= 400 && code < 500 && data is Map) {
        throw ConsultationRejected(
          data['code'] as String? ?? 'rejected',
          data['detail'] as String? ?? '',
        );
      }
      rethrow;
    }
  }
}

final consultationsRepositoryProvider = Provider<ConsultationsRepository>(
  (ref) => ConsultationsRepository(ref.watch(dioProvider)),
);

final consultationOptionsProvider =
    FutureProvider.autoDispose<ConsultationOptions>(
      (ref) => ref.watch(consultationsRepositoryProvider).options(),
    );

/// Upcoming (false) or past (true). Empty for a guest.
final consultationListProvider = FutureProvider.autoDispose
    .family<List<Consultation>, bool>((ref, past) async {
      if (!ref.watch(isLoggedInProvider)) return const [];
      return ref.watch(consultationsRepositoryProvider).list(past: past);
    });

final consultationDetailProvider = FutureProvider.autoDispose
    .family<Consultation, int>(
      (ref, id) => ref.watch(consultationsRepositoryProvider).detail(id),
    );

typedef MonthKey = ({
  ConsultationMode mode,
  int? centre,
  DateTime month,
  int? excluding,
});

final consultationMonthProvider = FutureProvider.autoDispose
    .family<List<DayAvailability>, MonthKey>(
      (ref, key) => ref
          .watch(consultationsRepositoryProvider)
          .month(key.mode, key.centre, key.month, excluding: key.excluding),
    );

typedef DayKey = ({
  ConsultationMode mode,
  int? centre,
  DateTime day,
  int? excluding,
});

final consultationSlotsProvider = FutureProvider.autoDispose
    .family<List<ConsultationSlot>, DayKey>(
      (ref, key) => ref
          .watch(consultationsRepositoryProvider)
          .slots(key.mode, key.centre, key.day, excluding: key.excluding),
    );
