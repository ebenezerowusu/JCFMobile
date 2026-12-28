// Online sessions and their questions from the JIVA API (`GET sessions`,
// `sessions/<id>`, `questions/...`), read into the app's session models so
// the screens stay as they are.
//
// A session is a JIVA online event; its id is the event's. JIVA's kinds,
// states, topics and reasons are upper case; the models keep the app's
// lower-case names. "Maybe" is JIVA's INTERESTED, the same answer the
// event page gives.

import '../live/live_api.dart' show liveAccessFromJiva;
import 'session_models.dart';

String _s(Object? v) => v is String ? v : '';

int _int(Object? v) => v is num ? v.toInt() : 0;

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

DateTime _date(Object? raw, [DateTime? fallback]) =>
    DateTime.tryParse(_s(raw))?.toLocal() ??
    fallback ??
    DateTime.fromMillisecondsSinceEpoch(0);

DateTime? _dateOrNull(Object? raw) => DateTime.tryParse(_s(raw))?.toLocal();

String _lower(Object? v) => _s(v).toLowerCase();

extension RsvpStatusJiva on RsvpStatus {
  String get jiva => switch (this) {
    RsvpStatus.going => 'GOING',
    RsvpStatus.maybe => 'INTERESTED',
    RsvpStatus.notGoing => 'NOT_GOING',
  };
}

RsvpStatus? _rsvp(Object? raw) => switch (raw) {
  'GOING' => RsvpStatus.going,
  'INTERESTED' => RsvpStatus.maybe,
  'NOT_GOING' => RsvpStatus.notGoing,
  _ => null,
};

/// JIVA's reason for not joining, as the app names it.
String joinReasonFromJiva(Object? raw) => switch (raw) {
  'RSVP' => 'register',
  null => '',
  _ => _lower(raw),
};

MeetingPlatform _platform(Object? json) {
  if (json is! Map) return const MeetingPlatform(key: 'other', label: '');
  return MeetingPlatform(key: _s(json['key']), label: _s(json['label']));
}

SessionAttendance attendanceFromJiva(Object? json) {
  if (json is! Map) return const SessionAttendance();
  return SessionAttendance(
    attended: json['attended'] as bool?,
    source: _lower(json['source']),
    canConfirm: json['can_confirm'] as bool? ?? false,
    openedAt: _dateOrNull(json['opened_at']),
    feedback: _lower(json['feedback']),
  );
}

SessionRecordingState _recording(Object? json) {
  if (json is! Map) return const SessionRecordingState();
  return SessionRecordingState(
    available: json['available'] as bool? ?? false,
    kind: _lower(json['kind']),
    durationSeconds: _intOrNull(json['duration_sec']),
    locked: json['locked'] as bool? ?? false,
  );
}

OnlineSession onlineSessionFromJiva(Map<String, dynamic> json) {
  final starts = _date(json['starts_at']);
  final ends = _date(json['ends_at'], starts.add(const Duration(hours: 1)));
  final rsvp = json['rsvp'] as Map<String, dynamic>? ?? const {};
  final access = liveAccessFromJiva(json['access']);
  final host = json['host'] as Map<String, dynamic>?;
  final questions = json['questions'] as Map<String, dynamic>?;
  final top = questions?['top'] as Map<String, dynamic>?;
  final join = json['join'] as Map<String, dynamic>? ?? const {};
  final body = _s(json['body']);
  return OnlineSession(
    id: '${json['id']}',
    title: _s(json['title']),
    type: SessionType.parse(_lower(json['kind'])),
    startsAt: starts,
    endsAt: ends,
    durationMinutes: ends.difference(starts).inMinutes,
    audience: access.requiredTier,
    imageUrl: _s(json['cover_image']),
    platform: json['in_app'] == true
        ? MeetingPlatform.jcfLive
        : _platform(json['platform']),
    cancelled: json['cancelled'] as bool? ?? false,
    ended: json['ended'] as bool? ?? false,
    questionsEnabled: json['questions_enabled'] as bool? ?? false,
    questionsOpen: json['questions_open'] as bool? ?? false,
    rsvp: _rsvp(rsvp['status']),
    goingCount: _int(rsvp['going_count']),
    maybeCount: _int(rsvp['interested_count']),
    accessAllowed: access.allowed,
    signInRequired: access.signInRequired,
    join: SessionJoinState(
      opensAt: _date(join['opens_at'], starts.subtract(sessionJoinLead)),
      closesAt: _date(join['closes_at'], ends),
      allowed: join['allowed'] as bool? ?? false,
      reason: joinReasonFromJiva(join['reason']),
    ),
    questionCount: _int(json['question_count']),
    description: body.isNotEmpty ? body : _s(json['summary']),
    language: _s(json['language']),
    hostName: _s(host?['name']),
    hostRole: _s(host?['role']),
    answeredCount: _int(questions?['answered_count']),
    topQuestion: _s(top?['text']),
    attendance: attendanceFromJiva(json['attendance']),
    recording: _recording(json['recording']),
    rescheduledNote: _s(json['rescheduled_note']),
  );
}

SessionQuestion questionFromJiva(Map<String, dynamic> json) {
  final merged = json['merged_into'] as Map<String, dynamic>?;
  final session = json['session'] as Map<String, dynamic>?;
  return SessionQuestion(
    id: '${json['id']}',
    sessionId: '${json['session_id']}',
    text: _s(json['text']),
    topic: _lower(json['topic']),
    isAnonymous: json['is_anonymous'] as bool? ?? false,
    authorName: _s(json['author_name']),
    mine: json['mine'] as bool? ?? false,
    status: QuestionStatus.parse(_lower(json['status'])),
    upvotes: _int(json['upvotes']),
    upvoted: json['upvoted'] as bool? ?? false,
    answeringNow: json['answering_now'] as bool? ?? false,
    createdAt: _date(json['created_at']),
    approvedAt: _dateOrNull(json['approved_at']),
    answeredAt: _dateOrNull(json['answered_at']),
    answerText: _s(json['answer_text']),
    answerAtSeconds: _intOrNull(json['answer_at_sec']),
    queuePosition: _intOrNull(json['queue_position']),
    hiddenReason: _lower(json['hidden_reason']),
    hiddenNote: _s(json['hidden_note']),
    mergedInto: merged == null
        ? null
        : MergedInto(
            id: '${merged['id']}',
            text: _s(merged['text']),
            answerAtSeconds: _intOrNull(merged['answer_at_sec']),
            answered: merged['answered'] as bool? ?? false,
          ),
    session: session == null
        ? null
        : QuestionSessionRef(
            id: '${session['id']}',
            title: _s(session['title']),
            startsAt: _date(session['starts_at']),
          ),
  );
}

QuestionsPage questionsPageFromJiva(Map<String, dynamic> json) {
  final now = json['answering_now'] as Map<String, dynamic>?;
  return QuestionsPage(
    questions: [
      for (final row in (json['results'] as List? ?? const []))
        if (row is Map<String, dynamic>) questionFromJiva(row),
    ],
    answeringNow: now == null ? null : questionFromJiva(now),
    open: json['open'] as bool? ?? false,
    count: _int(json['count']),
    answeredCount: _int(json['answered_count']),
  );
}

JoinTicket joinTicketFromJiva(Map<String, dynamic> json) {
  final url = _s(json['url']);
  var platform = _platform(json['platform']);
  if (platform.label.isEmpty && url.isNotEmpty) {
    platform = MeetingPlatform.fromUrl(url);
  }
  return JoinTicket(
    inApp: json['in_app'] as bool? ?? false,
    eventId: '${json['event_id']}',
    url: url,
    platform: platform,
    meetingId: _s(json['meeting_id']),
    passcode: _s(json['passcode']),
  );
}

SessionRecording recordingFromJiva(Map<String, dynamic> json) {
  final seconds = _intOrNull(json['duration_sec']);
  final session = json['session'] as Map<String, dynamic>? ?? const {};
  return SessionRecording(
    session: onlineSessionFromJiva(session),
    kind: _lower(json['kind']),
    eventId: '${session['id']}',
    url: _s(json['url']),
    duration: seconds == null ? null : Duration(seconds: seconds),
    answeredCount: _int(json['answered_count']),
    chapters: [
      for (final row in (json['chapters'] as List? ?? const []))
        if (row is Map<String, dynamic>)
          RecordingChapter(
            questionId: '${row['question_id']}',
            at: Duration(seconds: _int(row['at_sec'])),
            text: _s(row['text']),
            upvoted: row['upvoted'] as bool? ?? false,
            mine: row['mine'] as bool? ?? false,
          ),
    ],
  );
}
