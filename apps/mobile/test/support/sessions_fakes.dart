import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:jcf_mobile/features/sessions/leaving_sheet.dart';
import 'package:jcf_mobile/features/sessions/session_models.dart';

/// Fakes for the online Q&A & meetings screens (design 10): no network,
/// no plugin.

const zoomUrl = 'https://us02web.zoom.us/j/81244710932?pwd=abc';

OnlineSession session({
  Object id = 7,
  String title = 'Members’ monthly meeting',
  SessionType type = SessionType.meeting,
  required DateTime startsAt,
  int minutes = 60,
  MeetingPlatform? platform,
  String audience = 'members',
  bool questionsEnabled = false,
  RsvpStatus? rsvp,
  bool allowed = true,
  String reason = '',
  int questionCount = 0,
  String topQuestion = '',
  SessionAttendance attendance = const SessionAttendance(),
  SessionRecordingState recording = const SessionRecordingState(),
  String hostName = 'Dr. Baffour Jan',
}) {
  final ends = startsAt.add(Duration(minutes: minutes));
  return OnlineSession(
    id: '$id',
    title: title,
    type: type,
    startsAt: startsAt,
    endsAt: ends,
    durationMinutes: minutes,
    audience: audience,
    platform: platform ?? MeetingPlatform.fromUrl(zoomUrl),
    questionsEnabled: questionsEnabled,
    questionsOpen: questionsEnabled,
    rsvp: rsvp,
    questionCount: questionCount,
    topQuestion: topQuestion,
    description: 'A monthly gathering for members.',
    hostName: hostName,
    attendance: attendance,
    recording: recording,
    join: SessionJoinState(
      opensAt: startsAt.subtract(sessionJoinLead),
      closesAt: ends,
      allowed: allowed,
      reason: reason,
    ),
  );
}

SessionQuestion aQuestion({
  Object id = 1,
  Object sessionId = 7,
  String text = 'How do I keep my practice steady when work gets heavy?',
  String author = 'Kwame O.',
  bool anonymous = false,
  bool mine = false,
  QuestionStatus status = QuestionStatus.approved,
  int upvotes = 3,
  bool upvoted = false,
  bool answeringNow = false,
  int? answerAt,
  String hiddenReason = '',
  MergedInto? mergedInto,
  int? queuePosition,
  DateTime? createdAt,
}) => SessionQuestion(
  id: '$id',
  sessionId: '$sessionId',
  text: text,
  createdAt: createdAt ?? DateTime(2026, 12, 3, 20, 14),
  approvedAt: status == QuestionStatus.pending ? null : DateTime(2026, 12, 4),
  answeredAt: status == QuestionStatus.answered
      ? DateTime(2026, 12, 10, 19, 42)
      : null,
  authorName: anonymous && !mine ? '' : author,
  isAnonymous: anonymous,
  mine: mine,
  status: status,
  upvotes: upvotes,
  upvoted: upvoted,
  answeringNow: answeringNow,
  answerAtSeconds: answerAt,
  hiddenReason: hiddenReason,
  mergedInto: mergedInto,
  queuePosition: queuePosition,
  session: QuestionSessionRef(
    id: '$sessionId',
    title: 'Open Q&A with Dr. Jan',
    startsAt: DateTime(2026, 12, 10, 19),
  ),
);

class FakeSessionsRepository extends SessionsRepository {
  FakeSessionsRepository() : super(Dio());

  List<OnlineSession> upcoming = [];
  List<OnlineSession> past = [];

  /// Keyed by the numbers the tests use; the app asks by its string id.
  final details = <int, OnlineSession>{};
  QuestionsPage page = const QuestionsPage(questions: [], open: true);
  List<SessionQuestion> myQuestions = [];
  List<SessionQuestion> upvotedQuestions = [];
  final questionsById = <int, SessionQuestion>{};
  JoinTicket? ticket;
  String? refuse;
  SessionRecording? recordingValue;
  SessionAttendance attendanceResult = const SessionAttendance(
    attended: true,
    source: 'self',
  );
  bool voteFails = false;

  final rsvps = <(String, RsvpStatus?)>[];
  final asked =
      <({String session, String text, String topic, bool anonymous})>[];
  final edited = <String>[];
  final withdrawn = <String>[];
  final votes = <String>[];
  final joins = <({String id, bool opening})>[];
  final attendance = <({bool? attended, String? feedback})>[];

  @override
  Future<List<OnlineSession>> list({bool past = false}) async =>
      past ? this.past : upcoming;

  @override
  Future<OnlineSession> detail(String id) async {
    final s = details[int.tryParse(id)];
    if (s == null) throw const SessionNotFound();
    return s;
  }

  @override
  Future<OnlineSession> setRsvp(String id, RsvpStatus? status) async {
    rsvps.add((id, status));
    final key = int.parse(id);
    final s = details[key]!.copyWith(rsvp: status, clearRsvp: status == null);
    details[key] = s;
    return s;
  }

  @override
  Future<QuestionsPage> questions(String id, QuestionSort sort) async => page;

  @override
  Future<SessionQuestion> ask(
    String sessionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    asked.add((
      session: sessionId,
      text: text,
      topic: topic,
      anonymous: anonymous,
    ));
    return aQuestion(
      id: 99,
      text: text,
      mine: true,
      anonymous: anonymous,
      status: QuestionStatus.pending,
    );
  }

  @override
  Future<SessionQuestion> edit(
    String questionId, {
    required String text,
    String topic = '',
    bool anonymous = false,
  }) async {
    edited.add(questionId);
    return aQuestion(id: questionId, text: text, mine: true);
  }

  @override
  Future<void> withdraw(String questionId) async {
    withdrawn.add(questionId);
    myQuestions = [
      for (final q in myQuestions)
        if (q.id != questionId) q,
    ];
  }

  @override
  Future<SessionQuestion> question(String questionId) async {
    final q = questionsById[int.tryParse(questionId)];
    if (q == null) throw const SessionNotFound();
    return q;
  }

  @override
  Future<({bool upvoted, int upvotes})> vote(
    String questionId, {
    required bool up,
  }) async {
    votes.add(questionId);
    if (voteFails) throw Exception('offline');
    final q = [
      ...page.questions,
      ...questionsById.values,
    ].firstWhere((q) => q.id == questionId);
    return (upvoted: !q.upvoted, upvotes: q.upvotes + (q.upvoted ? -1 : 1));
  }

  @override
  Future<List<SessionQuestion>> mine() async => myQuestions;

  @override
  Future<List<SessionQuestion>> upvoted() async => upvotedQuestions;

  @override
  Future<JoinTicket> join(String id, {bool opening = false}) async {
    joins.add((id: id, opening: opening));
    if (refuse != null) throw JoinRefused(refuse!);
    return ticket!;
  }

  @override
  Future<SessionAttendance> confirmAttendance(
    String id, {
    bool? attended,
    String? feedback,
    DateTime? openedAt,
    DateTime? returnedAt,
  }) async {
    attendance.add((attended: attended, feedback: feedback));
    if (attended == false && attendanceResult.source != 'host') {
      return const SessionAttendance(attended: false, source: 'self');
    }
    return attendanceResult;
  }

  @override
  Future<SessionRecording> recording(String id) async {
    final r = recordingValue;
    if (r == null) throw const SessionNotFound();
    return r;
  }
}

class MemoryLeavingPromptStore implements LeavingPromptStore {
  final skipped = <String>{};

  @override
  Future<bool> skips(String platformKey) async => skipped.contains(platformKey);

  @override
  Future<void> setSkips(String platformKey, bool skip) async =>
      skip ? skipped.add(platformKey) : skipped.remove(platformKey);
}

List<Override> sessionOverrides(
  FakeSessionsRepository repo,
  MemoryLeavingPromptStore prompts,
) => [
  sessionsRepositoryProvider.overrideWithValue(repo),
  leavingPromptStoreProvider.overrideWithValue(prompts),
];
