import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jcf_api_client/jcf_api_client.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_models.dart';
import 'profile_api.dart';

/// Profile & membership (design 20), from the JIVA API's `me/…`
/// endpoints (mapped in profile_api.dart).
///
/// The app never changes the record: every edit is a change request the
/// office approves (D-80). Sign-in is by email only (S-09), so the email
/// is not part of a request: a code sent to the new address changes it at
/// once (D-370). The phone is a contact detail. Parents' names, religion and referral are office-only
/// and never reach the app (D-79).

/// Fields a member may change, in the order the review screen lists them.
const personalFields = [
  'full_name',
  'gender',
  'date_of_birth',
  'profession',
  'residence',
  'hometown',
  'country',
];
const contactFields = ['email', 'phone', 'telephone'];
const centreField = 'centre';
const photoField = 'photo';
const changeFieldOrder = [
  ...personalFields,
  ...contactFields,
  centreField,
  photoField,
];

/// Office-only (D-79): shown nowhere, accepted nowhere.
const officeOnlyFields = ['father_name', 'mother_name', 'religion', 'referral'];

const profileNoteMax = 500;

DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;

String _str(Object? raw) => raw is String ? raw : (raw == null ? '' : '$raw');

int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);

@immutable
class StudentSummary {
  const StudentSummary({
    this.levelNumber,
    this.levelTitle = '',
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
  });

  final int? levelNumber;
  final String levelTitle;
  final int lessonsDone;
  final int lessonsTotal;

  double get progress => lessonsTotal == 0 ? 0 : lessonsDone / lessonsTotal;

  factory StudentSummary.fromJson(Map<String, dynamic> json) => StudentSummary(
    levelNumber: json['level_number'] as int?,
    levelTitle: _str(json['level_title']),
    lessonsDone: _int(json['lessons_done']),
    lessonsTotal: _int(json['lessons_total']),
  );

  Map<String, dynamic> toJson() => {
    'level_number': levelNumber,
    'level_title': levelTitle,
    'lessons_done': lessonsDone,
    'lessons_total': lessonsTotal,
  };
}

@immutable
class ProfileData {
  const ProfileData({
    required this.id,
    required this.fullName,
    this.gender = '',
    this.dateOfBirth = '',
    this.phone = '',
    this.telephone = '',
    this.email = '',
    this.profession = '',
    this.residence = '',
    this.hometown = '',
    this.country = '',
    this.centreId,
    this.centreName = '',
    this.isMember = false,
    this.isStudent = false,
    this.isActive = true,
    this.student,
    this.membershipNumber,
    this.onRecordSince,
    this.photoUrl,
    this.photosEnabled = false,
    this.leaderMayContact = true,
    this.showNameInGroups = true,
    this.showNameOnTestimonies = false,
    this.pendingFields = const {},
    this.pendingCount = 0,
  });

  final String id;
  final String fullName;
  final String gender;

  /// YYYY-MM-DD, or empty.
  final String dateOfBirth;
  final String phone;
  final String telephone;
  final String email;
  final String profession;
  final String residence;
  final String hometown;
  final String country;
  final String? centreId;
  final String centreName;
  final bool isMember;
  final bool isStudent;
  final bool isActive;
  final StudentSummary? student;
  final String? membershipNumber;

  /// When the record was made (D-84), until a joined date exists.
  final DateTime? onRecordSince;

  /// A signed link that lasts minutes; null without an approved photo.
  final String? photoUrl;

  /// False until the private photo store is set up (D-316).
  final bool photosEnabled;
  final bool leaderMayContact;

  /// What others see (21.9, D-329): the first name in group member lists,
  /// and the name on new testimonies (otherwise "A member").
  final bool showNameInGroups;
  final bool showNameOnTestimonies;
  final Set<String> pendingFields;
  final int pendingCount;

  /// The record's value of [field] as the draft compares it.
  String valueOf(String field) => switch (field) {
    'full_name' => fullName,
    'gender' => gender,
    'date_of_birth' => dateOfBirth,
    'phone' => phone,
    'telephone' => telephone,
    'email' => email,
    'profession' => profession,
    'residence' => residence,
    'hometown' => hometown,
    'country' => country,
    'centre' => centreId ?? '',
    _ => '',
  };

  ProfileData copyWith({
    bool? leaderMayContact,
    String? photoUrl,
    bool? showNameInGroups,
    bool? showNameOnTestimonies,
  }) => ProfileData(
    id: id,
    fullName: fullName,
    gender: gender,
    dateOfBirth: dateOfBirth,
    phone: phone,
    telephone: telephone,
    email: email,
    profession: profession,
    residence: residence,
    hometown: hometown,
    country: country,
    centreId: centreId,
    centreName: centreName,
    isMember: isMember,
    isStudent: isStudent,
    isActive: isActive,
    student: student,
    membershipNumber: membershipNumber,
    onRecordSince: onRecordSince,
    photoUrl: photoUrl ?? this.photoUrl,
    photosEnabled: photosEnabled,
    leaderMayContact: leaderMayContact ?? this.leaderMayContact,
    showNameInGroups: showNameInGroups ?? this.showNameInGroups,
    showNameOnTestimonies: showNameOnTestimonies ?? this.showNameOnTestimonies,
    pendingFields: pendingFields,
    pendingCount: pendingCount,
  );

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final centre = json['centre'];
    final student = json['student'];
    return ProfileData(
      id: _str(json['id']),
      fullName: _str(json['full_name']),
      gender: _str(json['gender']),
      dateOfBirth: _str(json['date_of_birth']),
      phone: _str(json['phone']),
      telephone: _str(json['telephone']),
      email: _str(json['email']),
      profession: _str(json['profession']),
      residence: _str(json['residence']),
      hometown: _str(json['hometown']),
      country: _str(json['country']),
      centreId: centre is Map && centre['id'] != null
          ? '${centre['id']}'
          : null,
      centreName: centre is Map ? _str(centre['name']) : '',
      isMember: json['is_member'] == true,
      isStudent: json['is_student'] == true,
      isActive: json['is_active'] != false,
      student: student is Map<String, dynamic>
          ? StudentSummary.fromJson(student)
          : null,
      membershipNumber: json['membership_number'] as String?,
      onRecordSince: _date(json['on_record_since']),
      photoUrl: json['photo_url'] as String?,
      photosEnabled: json['photos_enabled'] == true,
      leaderMayContact: json['leader_may_contact'] != false,
      showNameInGroups: json['show_name_in_groups'] != false,
      showNameOnTestimonies: json['show_name_on_testimonies'] == true,
      pendingFields: {
        for (final f in (json['pending_fields'] as List? ?? const []))
          if (f is String) f,
      },
      pendingCount: _int(json['pending_count']),
    );
  }
}

/// Initials for an avatar: first and last name's first letters.
String profileInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

// ---------------------------------------------------------------------------
// Change requests (20.6, 20.7)
// ---------------------------------------------------------------------------

enum ChangeStatus {
  pending,
  approved,
  declined,
  withdrawn;

  static ChangeStatus parse(Object? raw) => ChangeStatus.values.firstWhere(
    (s) => s.name == raw,
    orElse: () => ChangeStatus.pending,
  );
}

enum RequestStatus {
  pending,
  approved,
  partlyApproved,
  declined,
  withdrawn;

  static RequestStatus parse(Object? raw) => switch (raw) {
    'approved' => approved,
    'partly_approved' => partlyApproved,
    'declined' => declined,
    'withdrawn' => withdrawn,
    _ => pending,
  };
}

@immutable
class ChangeItem {
  const ChangeItem({
    required this.field,
    this.before = '',
    this.after = '',
    this.beforeLabel,
    this.afterLabel,
    this.status = ChangeStatus.pending,
    this.reason = '',
  });

  final String field;
  final String before;
  final String after;

  /// Centre names for a centre change.
  final String? beforeLabel;
  final String? afterLabel;
  final ChangeStatus status;
  final String reason;

  factory ChangeItem.fromJson(Map<String, dynamic> json) => ChangeItem(
    field: _str(json['field']),
    before: _str(json['before']),
    after: _str(json['after']),
    beforeLabel: json['before_label'] as String?,
    afterLabel: json['after_label'] as String?,
    status: ChangeStatus.parse(json['status']),
    reason: _str(json['reason']),
  );
}

@immutable
class ChangeRequest {
  const ChangeRequest({
    required this.id,
    required this.status,
    required this.createdAt,
    this.note = '',
    this.reviewedAt,
    this.changes = const [],
  });

  final String id;
  final RequestStatus status;
  final DateTime createdAt;
  final String note;
  final DateTime? reviewedAt;
  final List<ChangeItem> changes;

  bool get isPending => status == RequestStatus.pending;

  factory ChangeRequest.fromJson(Map<String, dynamic> json) => ChangeRequest(
    id: _str(json['id']),
    status: RequestStatus.parse(json['status']),
    createdAt: _date(json['created_at']) ?? DateTime.now(),
    note: _str(json['note']),
    reviewedAt: _date(json['reviewed_at']),
    changes: [
      for (final c in (json['changes'] as List? ?? const []))
        if (c is Map<String, dynamic>) ChangeItem.fromJson(c),
    ],
  );
}

/// What the member is about to send (20.2–20.6): only fields whose value
/// differs from the record. Held across the edit screens until sent.
@immutable
class ProfileDraft {
  const ProfileDraft({
    this.changes = const {},
    this.labels = const {},
    this.photo,
    this.note = '',
  });

  /// field → new value (centre: its id, or empty for "no centre yet").
  final Map<String, String> changes;

  /// field → a display label (a centre's name).
  final Map<String, String> labels;
  final Uint8List? photo;
  final String note;

  int get count => changes.length + (photo == null ? 0 : 1);
  bool get isEmpty => count == 0;

  List<String> get fields => [
    for (final f in changeFieldOrder)
      if (changes.containsKey(f) || (f == photoField && photo != null)) f,
  ];

  ProfileDraft _copy({
    Map<String, String>? changes,
    Map<String, String>? labels,
    Uint8List? photo,
    bool clearPhoto = false,
    String? note,
  }) => ProfileDraft(
    changes: changes ?? this.changes,
    labels: labels ?? this.labels,
    photo: clearPhoto ? null : (photo ?? this.photo),
    note: note ?? this.note,
  );
}

class ProfileDraftController extends Notifier<ProfileDraft> {
  @override
  ProfileDraft build() => const ProfileDraft();

  /// Records [value] for [field]; a value equal to the record's [current]
  /// removes the field from the draft.
  void set(String field, String value, String current, {String? label}) {
    final changes = Map<String, String>.from(state.changes);
    final labels = Map<String, String>.from(state.labels);
    final normalized = field == 'email'
        ? value.trim().toLowerCase()
        : value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalized == current.trim()) {
      changes.remove(field);
      labels.remove(field);
    } else {
      changes[field] = normalized;
      if (label != null) labels[field] = label;
    }
    state = state._copy(changes: changes, labels: labels);
  }

  void setPhoto(Uint8List bytes) => state = state._copy(photo: bytes);

  void undo(String field) {
    if (field == photoField) {
      state = state._copy(clearPhoto: true);
      return;
    }
    final changes = Map<String, String>.from(state.changes)..remove(field);
    final labels = Map<String, String>.from(state.labels)..remove(field);
    state = state._copy(changes: changes, labels: labels);
  }

  void setNote(String note) => state = state._copy(note: note);

  void clear() => state = const ProfileDraft();
}

final profileDraftProvider =
    NotifierProvider<ProfileDraftController, ProfileDraft>(
      ProfileDraftController.new,
    );

// ---------------------------------------------------------------------------
// The card (20.9–20.11)
// ---------------------------------------------------------------------------

@immutable
class MembershipCard {
  const MembershipCard({
    required this.fullName,
    this.membershipNumber,
    this.centre = '',
    this.isMember = false,
    this.isStudent = false,
    this.student,
    this.active = false,
    this.qr = '',
    this.revoked = false,
    this.updatedAt,
    this.photoUrl,
    this.photo,
  });

  final String fullName;
  final String? membershipNumber;
  final String centre;
  final bool isMember;
  final bool isStudent;
  final StudentSummary? student;
  final bool active;

  /// The signed code (D-83): never a phone number or email.
  final String qr;
  final bool revoked;
  final DateTime? updatedAt;
  final String? photoUrl;

  /// The approved photo's bytes, kept with the card for offline use.
  final Uint8List? photo;

  factory MembershipCard.fromJson(Map<String, dynamic> json) {
    final student = json['student'];
    final photo = json['photo_b64'];
    return MembershipCard(
      fullName: _str(json['full_name']),
      membershipNumber: json['membership_number'] as String?,
      centre: _str(json['centre']),
      isMember: json['is_member'] == true,
      isStudent: json['is_student'] == true,
      student: student is Map<String, dynamic>
          ? StudentSummary.fromJson(student)
          : null,
      active: json['status'] == 'active',
      qr: _str(json['qr']),
      revoked: json['revoked'] == true,
      updatedAt: _date(json['updated_at']),
      photoUrl: json['photo_url'] as String?,
      photo: photo is String && photo.isNotEmpty ? base64Decode(photo) : null,
    );
  }

  Map<String, dynamic> toCacheJson() => {
    'full_name': fullName,
    'membership_number': membershipNumber,
    'centre': centre,
    'is_member': isMember,
    'is_student': isStudent,
    'student': student?.toJson(),
    'status': active ? 'active' : 'inactive',
    'qr': qr,
    'revoked': revoked,
    'updated_at': updatedAt?.toUtc().toIso8601String(),
    // The link has expired by the time the cache is read; the bytes stay.
    'photo_b64': photo == null ? null : base64Encode(photo!),
  };

  MembershipCard withPhoto(Uint8List? bytes) => MembershipCard(
    fullName: fullName,
    membershipNumber: membershipNumber,
    centre: centre,
    isMember: isMember,
    isStudent: isStudent,
    student: student,
    active: active,
    qr: qr,
    revoked: revoked,
    updatedAt: updatedAt,
    photoUrl: photoUrl,
    photo: bytes,
  );
}

/// The card and whether it came from the phone (no network).
@immutable
class CardView {
  const CardView(this.card, {this.offline = false});
  final MembershipCard card;
  final bool offline;
}

// ---------------------------------------------------------------------------
// My activity (20.12, 20.13)
// ---------------------------------------------------------------------------

/// The filter chips. `download` comes from the phone, not the server.
enum ActivityKind {
  registration,
  event,
  order,
  giving,
  learning,
  practice,
  volunteering,
  download;

  static ActivityKind parse(Object? raw) => ActivityKind.values.firstWhere(
    (k) => k.name == raw,
    orElse: () => ActivityKind.event,
  );
}

@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.source,
    required this.kind,
    required this.occurredAt,
    this.title = '',
    this.route = '',
    this.hideable = false,
    this.reference = '',
    this.status = '',
    this.amount,
    this.currency = '',
    this.minutes,
    this.hours,
    this.learningKind = '',
    this.practiceKind = '',
    this.startsAt,
    this.note = '',
    this.weekSessions,
    this.streakDays,
    this.levelTitle = '',
    this.mediaKind = '',
    this.sizeBytes,
  });

  /// `<source>:<pk>`.
  final String id;

  /// The record kind on the server: also `level` for a completed level.
  final String source;
  final ActivityKind kind;
  final DateTime occurredAt;
  final String title;
  final String route;
  final bool hideable;
  final String reference;
  final String status;
  final String? amount;
  final String currency;
  final int? minutes;
  final String? hours;
  final String learningKind;
  final String practiceKind;
  final DateTime? startsAt;

  // Detail only.
  final String note;
  final int? weekSessions;
  final int? streakDays;
  final String levelTitle;

  // Downloads (device).
  final String mediaKind;
  final int? sizeBytes;

  /// The record's id on the server (a UUID).
  String get pk => id.split(':').last;

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
    id: _str(json['id']),
    source: _str(json['source']),
    kind: ActivityKind.parse(json['kind']),
    occurredAt: _date(json['occurred_at']) ?? DateTime.now(),
    title: _str(json['title']),
    route: _str(json['route']),
    hideable: json['hideable'] == true,
    reference: _str(json['reference']),
    status: _str(json['status']),
    amount: json['amount'] as String?,
    currency: _str(json['currency']),
    minutes: json['minutes'] as int?,
    hours: json['hours'] as String?,
    learningKind: _str(json['learning_kind']),
    practiceKind: _str(json['practice_kind']),
    startsAt: _date(json['starts_at']),
    note: _str(json['note']),
    weekSessions: json['week_sessions'] as int?,
    streakDays: json['streak_days'] as int?,
    levelTitle: _str(json['level_title']),
  );

  factory ActivityItem.fromDownload(DownloadRecord record) => ActivityItem(
    id: 'download:${record.key}',
    source: 'download',
    kind: ActivityKind.download,
    occurredAt: record.downloadedAt ?? DateTime.now(),
    title: record.title,
    route: '/lessons/downloads',
    mediaKind: record.mediaKind,
    sizeBytes: record.totalBytes,
  );
}

/// The only places an activity entry may open (the server's route is
/// data, never an instruction — like notification routes, D-271).
final _activityRoute = RegExp(
  r'^/(programs/registrations/[A-Za-z0-9-]{3,40}'
  r'|activities/[A-Za-z0-9-]{1,40}'
  r'|programs'
  r'|give/mine'
  r'|lessons/series/[a-z0-9]+(?:-[a-z0-9]+)*'
  r'|shop/orders/JCF-SHOP-\d{4}-\d{4,6}'
  r'|give/mine/gifts/\d{1,10}'
  r'|practice/history'
  r'|practice/journey/levels/\d{1,10}'
  r'|practice/[a-z0-9]+(?:-[a-z0-9]+)*'
  r'|lessons/downloads'
  r'|lessons/[a-z0-9]+(?:-[a-z0-9]+)*'
  r'|volunteer/hours)$',
);

String? safeActivityRoute(String route) =>
    route.length <= 120 && _activityRoute.hasMatch(route) ? route : null;

@immutable
class ActivityPage {
  const ActivityPage(this.items, {this.nextBefore});
  final List<ActivityItem> items;
  final String? nextBefore;
}

// ---------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------

class ProfileRejected implements Exception {
  const ProfileRejected(this.code, {this.field = ''});
  final String code;
  final String field;

  @override
  String toString() => 'ProfileRejected($code, $field)';
}

class ProfileNotFound implements Exception {
  const ProfileNotFound();
}

@immutable
class EmailCodeSent {
  const EmailCodeSent({required this.maskedDestination, this.retryAfter = 30});
  final String maskedDestination;
  final int retryAfter;
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class ProfileRepository {
  ProfileRepository(this._dio);

  final Dio _dio;

  bool get canChangeEmail => true;
  bool get hasSecondPhone => true;

  Future<ProfileData> profile() =>
      _call(() => _dio.get('me/profile'), profileFromJiva);

  Future<List<ChangeRequest>> changes() async {
    try {
      final res = await _dio.get<List<dynamic>>('me/changes');
      return [
        for (final r in res.data ?? const [])
          if (r is Map<String, dynamic>) changeRequestFromJiva(r),
      ];
    } on DioException catch (error) {
      throw _refusal(error);
    }
  }

  /// Sends the draft. A new photo goes straight to private storage first
  /// and travels as its key.
  Future<ChangeRequest> submit(ProfileDraft draft) async {
    final photo = draft.photo;
    final photoKey = photo == null ? null : await _uploadPhoto(photo);
    return _call(
      () => _dio.post(
        'me/changes',
        data: {
          'changes': {
            for (final MapEntry(:key, :value) in draft.changes.entries)
              ?jivaProfileFields[key]: jivaProfileValue(key, value),
            'PHOTO': ?photoKey,
          },
          'note': draft.note.trim(),
        },
      ),
      changeRequestFromJiva,
    );
  }

  Future<String> _uploadPhoto(Uint8List bytes) async {
    final link = await _call(
      () => _dio.post(
        'me/photo/upload',
        data: {'content_type': 'image/jpeg', 'size_bytes': bytes.length},
      ),
      (json) => json,
    );
    try {
      // A signed link: no Authorization header (AuthInterceptor skips it).
      await _dio.put<void>(
        _str(link['upload_url']),
        data: bytes,
        options: Options(
          contentType: 'image/jpeg',
          headers: {Headers.contentLengthHeader: bytes.length},
          extra: {AuthInterceptor.signInStep: true},
        ),
      );
    } on DioException {
      throw const ProfileRejected('invalid_photo', field: photoField);
    }
    return _str(link['key']);
  }

  Future<ChangeRequest> withdraw(String id) =>
      _call(() => _dio.post('me/changes/$id/withdraw'), changeRequestFromJiva);

  Future<EmailCodeSent> requestEmailCode(String email) => _call(
    () => _dio.post('me/email/code', data: {'email': email}),
    (json) => EmailCodeSent(
      maskedDestination: _str(json['masked_destination']),
      retryAfter: _int(json['retry_after']),
    ),
  );

  /// The sign-in email changes at once; other devices are signed out.
  Future<ProfileData> confirmEmailCode(String email, String code) => _call(
    () => _dio.post('me/email/confirm', data: {'email': email, 'code': code}),
    profileFromJiva,
  );

  Future<ProfileData> removePhoto() =>
      _call(() => _dio.delete('me/photo'), profileFromJiva);

  /// "What others see" switches (21.9, D-329); each changes at once.
  Future<ProfileData> setPreferences({
    bool? showNameInGroups,
    bool? showNameOnTestimonies,
  }) => _call(
    () => _dio.patch(
      'me/preferences',
      data: {
        'show_name_in_groups': ?showNameInGroups,
        'show_name_on_testimonies': ?showNameOnTestimonies,
      },
    ),
    profileFromJiva,
  );

  Future<ProfileData> setLeaderMayContact(bool value) => _call(
    () => _dio.patch('me/preferences', data: {'leader_may_contact': value}),
    profileFromJiva,
  );

  Future<MembershipCard> card() =>
      _call(() => _dio.get('me/card'), cardFromJiva);

  Future<MembershipCard> reissueCard() =>
      _call(() => _dio.post('me/card/new-code'), cardFromJiva);

  /// The bytes behind a signed photo link, or null.
  Future<Uint8List?> photoBytes(String url) async {
    try {
      final res = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          // A signed storage link takes no Authorization header.
          extra: {AuthInterceptor.signInStep: true},
        ),
      );
      final data = res.data;
      return data == null ? null : Uint8List.fromList(data);
    } catch (_) {
      return null;
    }
  }

  Future<ActivityPage> activity({ActivityKind? kind, String? before}) => _call(
    () => _dio.get(
      'me/activity',
      queryParameters: {'kind': ?kind?.name, 'before': ?before},
    ),
    (json) => ActivityPage([
      for (final r in (json['results'] as List? ?? const []))
        if (r is Map<String, dynamic>) activityFromJiva(r),
    ], nextBefore: json['next_before'] as String?),
  );

  Future<ActivityItem> activityDetail(String source, String id) =>
      _call(() => _dio.get('me/activity/$source/$id'), activityFromJiva);

  Future<void> hideActivity(String source, String id) =>
      _call(() => _dio.post('me/activity/$source/$id/hide'), (_) {});

  Future<void> unhideActivity(String source, String id) =>
      _call(() => _dio.delete('me/activity/$source/$id/hide'), (_) {});

  Future<T> _call<T>(
    Future<Response<dynamic>> Function() send,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final res = await send();
      final data = res.data;
      return parse(data is Map<String, dynamic> ? data : const {});
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      final data = error.response?.data;
      if (code == 404) throw const ProfileNotFound();
      if (code != null && code >= 400 && code < 500 && data is Map) {
        throw _refusal(error);
      }
      rethrow;
    }
  }

  /// A refusal in the app's words: JIVA's 422 list (or a 429 on email
  /// codes).
  static Object _refusal(DioException error) {
    final code = error.response?.statusCode;
    final data = error.response?.data;
    if (code == 404) return const ProfileNotFound();
    if (code == null || code < 400 || code >= 500 || data is! Map) {
      return error;
    }
    if (code == 429) return const ProfileRejected('too_many_attempts');
    if (code == 409 && data['detail'] is String) {
      return const ProfileRejected('not_pending');
    }
    if (data['detail'] is List) return profileRejectedFromJiva(data);
    return ProfileRejected(
      data['code'] as String? ?? 'rejected',
      field: data['field'] as String? ?? '',
    );
  }
}

// ---------------------------------------------------------------------------
// Device services
// ---------------------------------------------------------------------------

enum PhotoSource { camera, gallery }

/// Takes or chooses one picture (20.3), already resized on the phone.
abstract interface class ProfilePhotoPicker {
  Future<Uint8List?> pick(PhotoSource source);
}

class DeviceProfilePhotoPicker implements ProfilePhotoPicker {
  const DeviceProfilePhotoPicker();

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      return file == null ? null : await file.readAsBytes();
    } catch (_) {
      // Permission refused or no camera: nothing picked.
      return null;
    }
  }
}

final profilePhotoPickerProvider = Provider<ProfilePhotoPicker>(
  (ref) => const DeviceProfilePhotoPicker(),
);

/// The card saved on the phone so it opens with no network (20.9).
/// Cleared when the session ends: it carries the member's name and photo.
abstract interface class MembershipCardCache {
  Future<MembershipCard?> read();
  Future<void> write(MembershipCard card);
  Future<void> clear();
}

class HiveMembershipCardCache implements MembershipCardCache {
  static const _boxName = 'membership_card_v1';
  static const _key = 'card';
  static Future<void>? _ready;

  Future<Box<String>> _box() async {
    _ready ??= Hive.initFlutter();
    await _ready;
    return Hive.isBoxOpen(_boxName)
        ? Hive.box<String>(_boxName)
        : Hive.openBox<String>(_boxName);
  }

  @override
  Future<MembershipCard?> read() async {
    final raw = (await _box()).get(_key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic>
        ? MembershipCard.fromJson(decoded)
        : null;
  }

  @override
  Future<void> write(MembershipCard card) async =>
      (await _box()).put(_key, jsonEncode(card.toCacheJson()));

  @override
  Future<void> clear() async => (await _box()).clear();
}

final membershipCardCacheProvider = Provider<MembershipCardCache>(
  (ref) => HiveMembershipCardCache(),
);

/// The clock the activity's day groups use; tests fix it.
final profileClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);

final myProfileProvider = FutureProvider.autoDispose<ProfileData?>((ref) {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(profileRepositoryProvider).profile();
});

final profileChangesProvider = FutureProvider.autoDispose<List<ChangeRequest>>((
  ref,
) {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(profileRepositoryProvider).changes();
});

/// The card: from the server when online (saved to the phone with its
/// photo), else the copy saved on the phone.
final membershipCardProvider = FutureProvider.autoDispose<CardView?>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  final repo = ref.watch(profileRepositoryProvider);
  final cache = ref.watch(membershipCardCacheProvider);
  try {
    var card = await repo.card();
    final url = card.photoUrl;
    if (url != null && url.isNotEmpty) {
      card = card.withPhoto(await repo.photoBytes(url));
    }
    try {
      await cache.write(card);
    } catch (_) {}
    return CardView(card);
  } catch (error) {
    final saved = await cache.read().catchError((_) => null);
    if (saved != null) return CardView(saved, offline: true);
    rethrow;
  }
});

/// Downloads on this phone (merged into My activity on the device).
final activityDownloadsProvider = Provider<List<DownloadRecord>>(
  (ref) => ref.watch(downloadControllerProvider).done,
);

final activityPageProvider = FutureProvider.autoDispose
    .family<ActivityPage, ActivityKind?>((ref, kind) {
      if (!ref.watch(isLoggedInProvider)) return const ActivityPage([]);
      if (kind == ActivityKind.download) return const ActivityPage([]);
      return ref.watch(profileRepositoryProvider).activity(kind: kind);
    });

final activityDetailProvider = FutureProvider.autoDispose
    .family<ActivityItem, (String, String)>(
      (ref, key) =>
          ref.watch(profileRepositoryProvider).activityDetail(key.$1, key.$2),
    );
