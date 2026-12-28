import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'session_api.dart';

/// Online Q&A & meetings (design 10). An online session is an online
/// activity (D-14): the app owns its schedule, RSVP, questions and
/// attendance; the meeting itself opens on whatever platform its link
/// points at (D-17), or inside the app when it streams on JCF Live.

/// Joining opens this long before the start (the server's window too).
const sessionJoinLead = Duration(minutes: 15);

/// The longest question the server takes.
const questionMaxLength = 500;

enum SessionType {
  qa,
  meeting,
  studyCircle;

  static SessionType parse(Object? raw) => switch (raw) {
    'qa' => SessionType.qa,
    'study_circle' => SessionType.studyCircle,
    _ => SessionType.meeting,
  };
}

enum RsvpStatus {
  going,
  maybe,
  notGoing;

  String get wire => switch (this) {
    RsvpStatus.going => 'going',
    RsvpStatus.maybe => 'maybe',
    RsvpStatus.notGoing => 'not_going',
  };

  static RsvpStatus? parse(Object? raw) {
    for (final s in RsvpStatus.values) {
      if (s.wire == raw) return s;
    }
    return null;
  }
}

enum QuestionStatus {
  pending,
  approved,
  answered,
  hidden;

  static QuestionStatus parse(Object? raw) => switch (raw) {
    'approved' => QuestionStatus.approved,
    'answered' => QuestionStatus.answered,
    'hidden' => QuestionStatus.hidden,
    _ => QuestionStatus.pending,
  };
}

enum QuestionSort {
  top,
  newest,
  answered;

  String get wire => switch (this) {
    QuestionSort.top => 'top',
    QuestionSort.newest => 'new',
    QuestionSort.answered => 'answered',
  };
}

/// The topics a question can carry (design 10.4).
const questionTopics = ['meditation', 'daily_life', 'path', 'other'];

/// Where a meeting happens, read from its link's host so the app can say
/// "Open Zoom?" with nothing platform-specific baked in (D-17).
@immutable
class MeetingPlatform {
  const MeetingPlatform({required this.key, required this.label});

  /// `jcf_live`, `zoom`, `meet`, `jitsi`, `teams`, `whereby` or `other`.
  final String key;

  /// A proper name ("Zoom") or, for an unknown platform, the link's host.
  /// Empty when there is nothing to name.
  final String label;

  bool get inApp => key == 'jcf_live';

  static const jcfLive = MeetingPlatform(key: 'jcf_live', label: 'JCF Live');

  factory MeetingPlatform.fromUrl(String url, {String fallback = ''}) {
    var host = (Uri.tryParse(url)?.host ?? '').toLowerCase();
    if (host.startsWith('www.')) host = host.substring(4);
    bool on(String domain) =>
        host == domain ||
        host.endsWith('.$domain') ||
        host.split('.').contains(domain);
    if (on('zoom.us') || on('zoom.com') || on('zoomgov.com')) {
      return const MeetingPlatform(key: 'zoom', label: 'Zoom');
    }
    if (host == 'meet.google.com') {
      return const MeetingPlatform(key: 'meet', label: 'Google Meet');
    }
    if (on('meet.jit.si') || on('8x8.vc') || on('jitsi')) {
      return const MeetingPlatform(key: 'jitsi', label: 'Jitsi Meet');
    }
    if (on('teams.microsoft.com') || on('teams.live.com')) {
      return const MeetingPlatform(key: 'teams', label: 'Microsoft Teams');
    }
    if (on('whereby.com')) {
      return const MeetingPlatform(key: 'whereby', label: 'Whereby');
    }
    return MeetingPlatform(
      key: 'other',
      label: fallback.isNotEmpty ? fallback : host,
    );
  }
}

/// Whether, and why not, the reader may join now (10.9, 10.10). The link
/// itself only ever comes from `join/`.
@immutable
class SessionJoinState {
  const SessionJoinState({
    required this.opensAt,
    required this.closesAt,
    required this.allowed,
    this.reason = '',
  });

  final DateTime opensAt;
  final DateTime closesAt;

  /// Allowed right now, as the server last said.
  final bool allowed;

  /// `sign_in`, `not_allowed`, `register`, `not_open_yet`, `ended`,
  /// `cancelled`, `no_link` — or empty.
  final String reason;

  /// Whether the window is open at [now] (provisional; the server decides
  /// when the link is asked for).
  bool openAt(DateTime now) => !now.isBefore(opensAt) && now.isBefore(closesAt);

  /// Whether the reader could join at [now]: everything but time is fine
  /// and the window is open.
  bool canJoinAt(DateTime now) =>
      openAt(now) && (allowed || reason == 'not_open_yet' || reason == 'ended');
}

@immutable
class SessionAttendance {
  const SessionAttendance({
    this.attended,
    this.source = '',
    this.canConfirm = false,
    this.openedAt,
    this.feedback = '',
  });

  /// Null until anyone has said.
  final bool? attended;

  /// `self`, `host` (the host's list wins, D-19), `stream` or empty.
  final String source;
  final bool canConfirm;
  final DateTime? openedAt;
  final String feedback;
}

@immutable
class SessionRecordingState {
  const SessionRecordingState({
    this.available = false,
    this.kind = '',
    this.durationSeconds,
    this.locked = false,
  });

  final bool available;

  /// `replay` (JCF Live's own replay) or `external`.
  final String kind;
  final int? durationSeconds;
  final bool locked;
}

@immutable
class OnlineSession {
  const OnlineSession({
    required this.id,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.endsAt,
    required this.join,
    this.durationMinutes = 60,
    this.audience = 'public',
    this.imageUrl = '',
    this.platform = const MeetingPlatform(key: 'other', label: ''),
    this.cancelled = false,
    this.ended = false,
    this.questionsEnabled = false,
    this.questionsOpen = false,
    this.rsvp,
    this.goingCount = 0,
    this.maybeCount = 0,
    this.accessAllowed = true,
    this.signInRequired = false,
    this.questionCount = 0,
    this.description = '',
    this.language = '',
    this.hostName = '',
    this.hostRole = '',
    this.answeredCount = 0,
    this.topQuestion = '',
    this.attendance = const SessionAttendance(),
    this.recording = const SessionRecordingState(),
    this.rescheduledNote = '',
  });

  final String id;
  final String title;
  final SessionType type;
  final DateTime startsAt;
  final DateTime endsAt;
  final int durationMinutes;
  final String audience;
  final String imageUrl;
  final MeetingPlatform platform;
  final bool cancelled;
  final bool ended;
  final bool questionsEnabled;
  final bool questionsOpen;
  final RsvpStatus? rsvp;
  final int goingCount;
  final int maybeCount;
  final bool accessAllowed;
  final bool signInRequired;
  final SessionJoinState join;

  /// Questions shown to everyone (approved and answered).
  final int questionCount;

  // --- detail only ---
  final String description;
  final String language;
  final String hostName;
  final String hostRole;
  final int answeredCount;

  /// The most upvoted question still waiting, if any.
  final String topQuestion;
  final SessionAttendance attendance;
  final SessionRecordingState recording;
  final String rescheduledNote;

  /// Streams inside the app on JCF Live (10.9) rather than opening an
  /// outside meeting (10.10).
  bool get inApp => platform.inApp;

  bool endedAt(DateTime now) => ended || !now.isBefore(endsAt);

  /// "Did you attend?" is asked once the session is over and nobody has
  /// answered yet (10.12).
  bool asksAttendance(DateTime now) =>
      attendance.canConfirm && attendance.attended == null && endedAt(now);

  OnlineSession copyWith({RsvpStatus? rsvp, bool clearRsvp = false}) =>
      OnlineSession(
        id: id,
        title: title,
        type: type,
        startsAt: startsAt,
        endsAt: endsAt,
        join: join,
        durationMinutes: durationMinutes,
        audience: audience,
        imageUrl: imageUrl,
        platform: platform,
        cancelled: cancelled,
        ended: ended,
        questionsEnabled: questionsEnabled,
        questionsOpen: questionsOpen,
        rsvp: clearRsvp ? null : (rsvp ?? this.rsvp),
        goingCount: goingCount,
        maybeCount: maybeCount,
        accessAllowed: accessAllowed,
        signInRequired: signInRequired,
        questionCount: questionCount,
        description: description,
        language: language,
        hostName: hostName,
        hostRole: hostRole,
        answeredCount: answeredCount,
        topQuestion: topQuestion,
        attendance: attendance,
        recording: recording,
        rescheduledNote: rescheduledNote,
      );
}

/// The session a question belongs to, as the cross-session lists carry it.
@immutable
class QuestionSessionRef {
  const QuestionSessionRef({
    required this.id,
    required this.title,
    required this.startsAt,
  });

  final String id;
  final String title;
  final DateTime startsAt;
}

@immutable
class MergedInto {
  const MergedInto({
    required this.id,
    required this.text,
    this.answerAtSeconds,
    this.answered = false,
  });

  final String id;
  final String text;
  final int? answerAtSeconds;
  final bool answered;
}

@immutable
class SessionQuestion {
  const SessionQuestion({
    required this.id,
    required this.sessionId,
    required this.text,
    required this.createdAt,
    this.topic = '',
    this.isAnonymous = false,
    this.authorName = '',
    this.mine = false,
    this.status = QuestionStatus.pending,
    this.upvotes = 0,
    this.upvoted = false,
    this.answeringNow = false,
    this.approvedAt,
    this.answeredAt,
    this.answerText = '',
    this.answerAtSeconds,
    this.queuePosition,
    this.hiddenReason = '',
    this.hiddenNote = '',
    this.mergedInto,
    this.session,
  });

  final String id;
  final String sessionId;
  final String text;
  final String topic;
  final bool isAnonymous;

  /// Empty when the asker chose to stay anonymous and the reader is not
  /// them or a host (D-20).
  final String authorName;
  final bool mine;
  final QuestionStatus status;
  final int upvotes;
  final bool upvoted;
  final bool answeringNow;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? answeredAt;
  final String answerText;
  final int? answerAtSeconds;
  final int? queuePosition;
  final String hiddenReason;
  final String hiddenNote;
  final MergedInto? mergedInto;
  final QuestionSessionRef? session;

  /// Others may upvote a question in the queue; nobody upvotes their own.
  bool get votable => !mine && status == QuestionStatus.approved;

  SessionQuestion withVote({required bool upvoted, required int upvotes}) =>
      SessionQuestion(
        id: id,
        sessionId: sessionId,
        text: text,
        createdAt: createdAt,
        topic: topic,
        isAnonymous: isAnonymous,
        authorName: authorName,
        mine: mine,
        status: status,
        upvotes: upvotes,
        upvoted: upvoted,
        answeringNow: answeringNow,
        approvedAt: approvedAt,
        answeredAt: answeredAt,
        answerText: answerText,
        answerAtSeconds: answerAtSeconds,
        queuePosition: queuePosition,
        hiddenReason: hiddenReason,
        hiddenNote: hiddenNote,
        mergedInto: mergedInto,
        session: session,
      );
}

@immutable
class QuestionsPage {
  const QuestionsPage({
    required this.questions,
    this.answeringNow,
    this.open = false,
    this.count = 0,
    this.answeredCount = 0,
  });

  final List<SessionQuestion> questions;
  final SessionQuestion? answeringNow;
  final bool open;
  final int count;
  final int answeredCount;
}

/// What `join/` hands over: the link, ID and passcode of an outside
/// meeting, or word that the session plays in the app.
@immutable
class JoinTicket {
  const JoinTicket({
    required this.inApp,
    required this.eventId,
    this.url = '',
    this.platform = const MeetingPlatform(key: 'other', label: ''),
    this.meetingId = '',
    this.passcode = '',
  });

  final bool inApp;
  final String eventId;
  final String url;
  final MeetingPlatform platform;
  final String meetingId;
  final String passcode;
}

/// The server refused to hand over the link; [reason] as in
/// [SessionJoinState.reason].
class JoinRefused implements Exception {
  const JoinRefused(this.reason);

  final String reason;
}

class SessionNotFound implements Exception {
  const SessionNotFound();
}

/// A question the server would not take, with its message.
class QuestionRejected implements Exception {
  const QuestionRejected(this.message, {this.tooMany = false});

  final String message;
  final bool tooMany;
}

@immutable
class RecordingChapter {
  const RecordingChapter({
    required this.questionId,
    required this.at,
    required this.text,
    this.upvoted = false,
    this.mine = false,
  });

  final String questionId;
  final Duration at;
  final String text;
  final bool upvoted;
  final bool mine;
}

@immutable
class SessionRecording {
  const SessionRecording({
    required this.session,
    required this.kind,
    required this.eventId,
    this.url = '',
    this.duration,
    this.answeredCount = 0,
    this.chapters = const [],
  });

  final OnlineSession session;

  /// `replay` plays through the live replay screens; `external` opens
  /// [url].
  final String kind;
  final String eventId;
  final String url;
  final Duration? duration;
  final int answeredCount;
  final List<RecordingChapter> chapters;

  bool get isReplay => kind == 'replay';
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class SessionsRepository {
  SessionsRepository(this._dio);

  final Dio _dio;

  Future<List<OnlineSession>> list({bool past = false}) async {
    final res = await _dio.get<List<dynamic>>(
      'sessions',
      queryParameters: {'when': past ? 'past' : 'upcoming'},
    );
    return [
      for (final row in res.data ?? const [])
        if (row is Map<String, dynamic>) onlineSessionFromJiva(row),
    ];
  }

  Future<OnlineSession> detail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('sessions/$id');
      return onlineSessionFromJiva(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const SessionNotFound();
      rethrow;
    }
  }

  /// Sets (or, with null, clears) the reader's answer.
  Future<OnlineSession> setRsvp(String id, RsvpStatus? status) async {
    final res = status == null
        ? await _dio.delete<Map<String, dynamic>>('sessions/$id/rsvp')
        : await _dio.put<Map<String, dynamic>>(
            'sessions/$id/rsvp',
            data: {'status': status.jiva},
          );
    return onlineSessionFromJiva(res.data!);
  }

  Future<QuestionsPage> questions(String id, QuestionSort sort) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'sessions/$id/questions',
      queryParameters: {'sort': sort.wire.toUpperCase()},
    );
    return questionsPageFromJiva(res.data!);
  }

  Future<SessionQuestion> ask(
    String sessionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'sessions/$sessionId/questions',
        data: {
          'text': text,
          'topic': topic.toUpperCase(),
          'is_anonymous': anonymous,
        },
      );
      return questionFromJiva(res.data!);
    } on DioException catch (error) {
      throw _rejected(error);
    }
  }

  Future<SessionQuestion> edit(
    String questionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        'questions/$questionId',
        data: {
          'text': text,
          'topic': topic.toUpperCase(),
          'is_anonymous': anonymous,
        },
      );
      return questionFromJiva(res.data!);
    } on DioException catch (error) {
      throw _rejected(error);
    }
  }

  static Object _rejected(DioException error) {
    final code = error.response?.statusCode;
    final data = error.response?.data;
    if (code == 400 || code == 409 || code == 429) {
      return QuestionRejected(
        data is Map ? (data['detail'] as String? ?? '') : '',
        tooMany: code == 429,
      );
    }
    return error;
  }

  Future<void> withdraw(String questionId) =>
      _dio.delete<void>('questions/$questionId');

  Future<SessionQuestion> question(String questionId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('questions/$questionId');
      return questionFromJiva(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const SessionNotFound();
      rethrow;
    }
  }

  /// Adds ([up]) or takes back the reader's one upvote; the server's answer.
  Future<({bool upvoted, int upvotes})> vote(
    String questionId, {
    required bool up,
  }) async {
    final path = 'questions/$questionId/vote';
    final res = up
        ? await _dio.put<Map<String, dynamic>>(path)
        : await _dio.delete<Map<String, dynamic>>(path);
    final upvotes = res.data?['upvotes'];
    return (
      upvoted: res.data?['upvoted'] as bool? ?? up,
      upvotes: upvotes is num ? upvotes.toInt() : 0,
    );
  }

  Future<List<SessionQuestion>> mine() => _questions('questions/mine');

  Future<List<SessionQuestion>> upvoted() => _questions('questions/upvoted');

  Future<List<SessionQuestion>> _questions(String path) async {
    final res = await _dio.get<List<dynamic>>(path);
    return [
      for (final row in res.data ?? const [])
        if (row is Map<String, dynamic>) questionFromJiva(row),
    ];
  }

  /// The link, ID and passcode — only inside the window. [opening] says
  /// the reader is being handed over now (noted for attendance).
  Future<JoinTicket> join(String id, {bool opening = false}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'sessions/$id/join',
        data: {'opening': opening},
      );
      return joinTicketFromJiva(res.data!);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (error.response?.statusCode == 403 && data is Map) {
        throw JoinRefused(joinReasonFromJiva(data['code']));
      }
      rethrow;
    }
  }

  Future<SessionAttendance> confirmAttendance(
    String id, {
    bool? attended,
    String? feedback,
    DateTime? openedAt,
    DateTime? returnedAt,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      'sessions/$id/attendance',
      data: {
        'attended': ?attended,
        if (feedback != null) 'feedback': feedback.toUpperCase(),
        if (openedAt != null) 'opened_at': openedAt.toUtc().toIso8601String(),
        if (returnedAt != null)
          'returned_at': returnedAt.toUtc().toIso8601String(),
      },
    );
    return attendanceFromJiva(res.data);
  }

  Future<SessionRecording> recording(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'sessions/$id/recording',
      );
      return recordingFromJiva(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 404 || code == 403) throw const SessionNotFound();
      rethrow;
    }
  }
}

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => SessionsRepository(ref.watch(dioProvider)),
);

final sessionListProvider = FutureProvider.autoDispose
    .family<List<OnlineSession>, bool>(
      (ref, past) => ref.watch(sessionsRepositoryProvider).list(past: past),
    );

final sessionDetailProvider = FutureProvider.autoDispose
    .family<OnlineSession, String>(
      (ref, id) => ref.watch(sessionsRepositoryProvider).detail(id),
    );

final sessionQuestionsProvider = FutureProvider.autoDispose
    .family<QuestionsPage, (String, QuestionSort)>(
      (ref, key) =>
          ref.watch(sessionsRepositoryProvider).questions(key.$1, key.$2),
    );

final questionDetailProvider = FutureProvider.autoDispose
    .family<SessionQuestion, String>(
      (ref, id) => ref.watch(sessionsRepositoryProvider).question(id),
    );

final myQuestionsProvider = FutureProvider.autoDispose<List<SessionQuestion>>(
  (ref) => ref.watch(sessionsRepositoryProvider).mine(),
);

final upvotedQuestionsProvider =
    FutureProvider.autoDispose<List<SessionQuestion>>(
      (ref) => ref.watch(sessionsRepositoryProvider).upvoted(),
    );

final sessionRecordingProvider = FutureProvider.autoDispose
    .family<SessionRecording, String>(
      (ref, id) => ref.watch(sessionsRepositoryProvider).recording(id),
    );
