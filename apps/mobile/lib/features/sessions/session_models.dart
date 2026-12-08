import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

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

  factory MeetingPlatform.fromJson(Object? json) {
    if (json is! Map) return const MeetingPlatform(key: 'other', label: '');
    return MeetingPlatform(
      key: json['key'] as String? ?? 'other',
      label: json['label'] as String? ?? '',
    );
  }
}

DateTime _date(Object? raw, [DateTime? fallback]) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal() ??
    fallback ??
    DateTime.fromMillisecondsSinceEpoch(0);

DateTime? _dateOrNull(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal();

int _int(Object? raw) => raw is int ? raw : (raw is num ? raw.toInt() : 0);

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

  factory SessionJoinState.fromJson(
    Object? json,
    DateTime startsAt,
    DateTime endsAt,
  ) {
    final map = json is Map ? json : const {};
    return SessionJoinState(
      opensAt: _date(
        map['window_opens_at'],
        startsAt.subtract(sessionJoinLead),
      ),
      closesAt: _date(map['window_closes_at'], endsAt),
      allowed: map['allowed'] as bool? ?? false,
      reason: map['reason'] as String? ?? '',
    );
  }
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

  factory SessionAttendance.fromJson(Object? json) {
    if (json is! Map) return const SessionAttendance();
    return SessionAttendance(
      attended: json['attended'] as bool?,
      source: json['source'] as String? ?? '',
      canConfirm: json['can_confirm'] as bool? ?? false,
      openedAt: _dateOrNull(json['opened_at']),
      feedback: json['feedback'] as String? ?? '',
    );
  }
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

  factory SessionRecordingState.fromJson(Object? json) {
    if (json is! Map) return const SessionRecordingState();
    return SessionRecordingState(
      available: json['available'] as bool? ?? false,
      kind: json['kind'] as String? ?? '',
      durationSeconds: json['duration_seconds'] as int?,
      locked: json['locked'] as bool? ?? false,
    );
  }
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

  final int id;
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

  factory OnlineSession.fromJson(Map<String, dynamic> json) {
    final starts = _date(json['starts_at']);
    final ends = _date(json['ends_at'], starts.add(const Duration(hours: 1)));
    final rsvp = json['rsvp'] as Map<String, dynamic>? ?? const {};
    final access = json['access'] as Map<String, dynamic>? ?? const {};
    final host = json['host'] as Map<String, dynamic>?;
    final questions = json['questions'] as Map<String, dynamic>?;
    final top = questions?['top'] as Map<String, dynamic>?;
    final inApp = json['venue'] == 'in_app';
    return OnlineSession(
      id: _int(json['id']),
      title: json['title'] as String? ?? '',
      type: SessionType.parse(json['session_type']),
      startsAt: starts,
      endsAt: ends,
      durationMinutes: _int(json['duration_minutes'] ?? 60),
      audience: json['audience'] as String? ?? 'public',
      imageUrl: json['image_url'] as String? ?? '',
      platform: inApp
          ? MeetingPlatform.jcfLive
          : MeetingPlatform.fromJson(json['platform']),
      cancelled: json['cancelled'] as bool? ?? false,
      ended: json['ended'] as bool? ?? false,
      questionsEnabled: json['questions_enabled'] as bool? ?? false,
      questionsOpen: json['questions_open'] as bool? ?? false,
      rsvp: RsvpStatus.parse(rsvp['status']),
      goingCount: _int(rsvp['going_count']),
      maybeCount: _int(rsvp['maybe_count']),
      accessAllowed: access['allowed'] as bool? ?? true,
      signInRequired: access['sign_in_required'] as bool? ?? false,
      join: SessionJoinState.fromJson(json['join'], starts, ends),
      questionCount: _int(json['question_count'] ?? questions?['count']),
      description: json['description'] as String? ?? '',
      language: json['language'] as String? ?? '',
      hostName: host?['name'] as String? ?? '',
      hostRole: host?['role'] as String? ?? '',
      answeredCount: _int(questions?['answered_count']),
      topQuestion: top?['text'] as String? ?? '',
      attendance: SessionAttendance.fromJson(json['attendance']),
      recording: SessionRecordingState.fromJson(json['recording']),
      rescheduledNote: json['rescheduled_note'] as String? ?? '',
    );
  }
}

/// The session a question belongs to, as the cross-session lists carry it.
@immutable
class QuestionSessionRef {
  const QuestionSessionRef({
    required this.id,
    required this.title,
    required this.startsAt,
  });

  final int id;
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

  final int id;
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

  final int id;
  final int sessionId;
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

  factory SessionQuestion.fromJson(Map<String, dynamic> json) {
    final merged = json['merged_into'] as Map<String, dynamic>?;
    final session = json['session'] as Map<String, dynamic>?;
    return SessionQuestion(
      id: _int(json['id']),
      sessionId: _int(json['session_id']),
      text: json['text'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      isAnonymous: json['is_anonymous'] as bool? ?? false,
      authorName: json['author_name'] as String? ?? '',
      mine: json['mine'] as bool? ?? false,
      status: QuestionStatus.parse(json['status']),
      upvotes: _int(json['upvotes']),
      upvoted: json['upvoted'] as bool? ?? false,
      answeringNow: json['answering_now'] as bool? ?? false,
      createdAt: _date(json['created_at']),
      approvedAt: _dateOrNull(json['approved_at']),
      answeredAt: _dateOrNull(json['answered_at']),
      answerText: json['answer_text'] as String? ?? '',
      answerAtSeconds: json['answer_at_seconds'] as int?,
      queuePosition: json['queue_position'] as int?,
      hiddenReason: json['hidden_reason'] as String? ?? '',
      hiddenNote: json['hidden_note'] as String? ?? '',
      mergedInto: merged == null
          ? null
          : MergedInto(
              id: _int(merged['id']),
              text: merged['text'] as String? ?? '',
              answerAtSeconds: merged['answer_at_seconds'] as int?,
              answered: merged['answered'] as bool? ?? false,
            ),
      session: session == null
          ? null
          : QuestionSessionRef(
              id: _int(session['id']),
              title: session['title'] as String? ?? '',
              startsAt: _date(session['starts_at']),
            ),
    );
  }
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

  factory QuestionsPage.fromJson(Map<String, dynamic> json) {
    final now = json['answering_now'] as Map<String, dynamic>?;
    return QuestionsPage(
      questions: [
        for (final row in (json['results'] as List? ?? const []))
          SessionQuestion.fromJson(row as Map<String, dynamic>),
      ],
      answeringNow: now == null ? null : SessionQuestion.fromJson(now),
      open: json['open'] as bool? ?? false,
      count: _int(json['count']),
      answeredCount: _int(json['answered_count']),
    );
  }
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
  final int eventId;
  final String url;
  final MeetingPlatform platform;
  final String meetingId;
  final String passcode;

  factory JoinTicket.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String? ?? '';
    var platform = MeetingPlatform.fromJson(json['platform']);
    if (platform.label.isEmpty && url.isNotEmpty) {
      platform = MeetingPlatform.fromUrl(url);
    }
    return JoinTicket(
      inApp: json['in_app'] as bool? ?? false,
      eventId: _int(json['event_id']),
      url: url,
      platform: platform,
      meetingId: json['meeting_id'] as String? ?? '',
      passcode: json['passcode'] as String? ?? '',
    );
  }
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

  final int questionId;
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
  final int eventId;
  final String url;
  final Duration? duration;
  final int answeredCount;
  final List<RecordingChapter> chapters;

  bool get isReplay => kind == 'replay';

  factory SessionRecording.fromJson(Map<String, dynamic> json) {
    final seconds = json['duration_seconds'] as int?;
    return SessionRecording(
      session: OnlineSession.fromJson(
        json['session'] as Map<String, dynamic>? ?? const {},
      ),
      kind: json['kind'] as String? ?? '',
      eventId: _int(json['event_id']),
      url: json['url'] as String? ?? '',
      duration: seconds == null ? null : Duration(seconds: seconds),
      answeredCount: _int(json['answered_count']),
      chapters: [
        for (final row in (json['chapters'] as List? ?? const []))
          if (row is Map<String, dynamic>)
            RecordingChapter(
              questionId: _int(row['question_id']),
              at: Duration(seconds: _int(row['at_seconds'])),
              text: row['text'] as String? ?? '',
              upvoted: row['upvoted'] as bool? ?? false,
              mine: row['mine'] as bool? ?? false,
            ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

class SessionsRepository {
  SessionsRepository(this._dio);

  final Dio _dio;

  Future<List<OnlineSession>> list({bool past = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'sessions/',
      queryParameters: {'when': past ? 'past' : 'upcoming'},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        OnlineSession.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<OnlineSession> detail(int id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('sessions/$id/');
      return OnlineSession.fromJson(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const SessionNotFound();
      rethrow;
    }
  }

  /// Sets (or, with null, clears) the reader's answer.
  Future<OnlineSession> setRsvp(int id, RsvpStatus? status) async {
    final res = status == null
        ? await _dio.delete<Map<String, dynamic>>('sessions/$id/rsvp/')
        : await _dio.put<Map<String, dynamic>>(
            'sessions/$id/rsvp/',
            data: {'status': status.wire},
          );
    return OnlineSession.fromJson(res.data!);
  }

  Future<QuestionsPage> questions(int id, QuestionSort sort) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'sessions/$id/questions/',
      queryParameters: {'sort': sort.wire},
    );
    return QuestionsPage.fromJson(res.data!);
  }

  Future<SessionQuestion> ask(
    int sessionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'sessions/$sessionId/questions/',
        data: {'text': text, 'topic': topic, 'is_anonymous': anonymous},
      );
      return SessionQuestion.fromJson(res.data!);
    } on DioException catch (error) {
      throw _rejected(error);
    }
  }

  Future<SessionQuestion> edit(
    int questionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        'questions/$questionId/',
        data: {'text': text, 'topic': topic, 'is_anonymous': anonymous},
      );
      return SessionQuestion.fromJson(res.data!);
    } on DioException catch (error) {
      throw _rejected(error);
    }
  }

  static Object _rejected(DioException error) {
    final code = error.response?.statusCode;
    final data = error.response?.data;
    if (code == 400 || code == 429) {
      return QuestionRejected(
        data is Map ? (data['detail'] as String? ?? '') : '',
        tooMany: code == 429,
      );
    }
    return error;
  }

  Future<void> withdraw(int questionId) =>
      _dio.delete<void>('questions/$questionId/');

  Future<SessionQuestion> question(int questionId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'questions/$questionId/',
      );
      return SessionQuestion.fromJson(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const SessionNotFound();
      rethrow;
    }
  }

  /// Toggles the reader's one upvote; the server's answer.
  Future<({bool upvoted, int upvotes})> vote(int questionId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'questions/$questionId/vote/',
    );
    return (
      upvoted: res.data?['upvoted'] as bool? ?? false,
      upvotes: _int(res.data?['upvotes']),
    );
  }

  Future<List<SessionQuestion>> mine() => _questions('questions/mine/');

  Future<List<SessionQuestion>> upvoted() => _questions('questions/upvoted/');

  Future<List<SessionQuestion>> _questions(String path) async {
    final res = await _dio.get<Map<String, dynamic>>(path);
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        SessionQuestion.fromJson(row as Map<String, dynamic>),
    ];
  }

  /// The link, ID and passcode — only inside the window. [opening] says
  /// the reader is being handed over now (noted for attendance).
  Future<JoinTicket> join(int id, {bool opening = false}) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'sessions/$id/join/',
        data: {'opening': opening},
      );
      return JoinTicket.fromJson(res.data!);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (error.response?.statusCode == 403 && data is Map) {
        throw JoinRefused(data['reason'] as String? ?? '');
      }
      rethrow;
    }
  }

  Future<SessionAttendance> confirmAttendance(
    int id, {
    bool? attended,
    String? feedback,
    DateTime? openedAt,
    DateTime? returnedAt,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'sessions/$id/attendance/',
      data: {
        'attended': ?attended,
        'feedback': ?feedback,
        if (openedAt != null) 'opened_at': openedAt.toUtc().toIso8601String(),
        if (returnedAt != null)
          'returned_at': returnedAt.toUtc().toIso8601String(),
      },
    );
    return SessionAttendance.fromJson(res.data);
  }

  Future<SessionRecording> recording(int id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'sessions/$id/recording/',
      );
      return SessionRecording.fromJson(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const SessionNotFound();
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
    .family<OnlineSession, int>(
      (ref, id) => ref.watch(sessionsRepositoryProvider).detail(id),
    );

final sessionQuestionsProvider = FutureProvider.autoDispose
    .family<QuestionsPage, (int, QuestionSort)>(
      (ref, key) =>
          ref.watch(sessionsRepositoryProvider).questions(key.$1, key.$2),
    );

final questionDetailProvider = FutureProvider.autoDispose
    .family<SessionQuestion, int>(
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
    .family<SessionRecording, int>(
      (ref, id) => ref.watch(sessionsRepositoryProvider).recording(id),
    );
