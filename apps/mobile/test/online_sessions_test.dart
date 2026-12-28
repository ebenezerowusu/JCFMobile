import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/events/event_reminders.dart';
import 'package:jcf_mobile/features/sessions/session_api.dart';
import 'package:jcf_mobile/features/sessions/session_models.dart';
import 'package:jcf_mobile/features/sessions/session_routes.dart';
import 'package:jcf_mobile/features/sessions/session_widgets.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'support/events_fakes.dart';
import 'support/sessions_fakes.dart';

/// Thursday 13 December 2026, 15:54 — six minutes before the meeting.
final now = DateTime(2026, 12, 13, 15, 54);
final start = DateTime(2026, 12, 13, 16);

late FakeSessionsRepository repo;
late MemoryLeavingPromptStore prompts;
late EventDevice device;

Widget app(
  String location, {
  bool loggedIn = true,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...sessionRoutes,
      GoRoute(
        path: '/live/replays/:id/play',
        builder: (_, s) => Text(
          'replay ${s.pathParameters['id']} t=${s.uri.queryParameters['t']}',
        ),
      ),
      GoRoute(
        path: '/live/:id',
        builder: (_, s) => Text(
          'live ${s.pathParameters['id']} tab=${s.uri.queryParameters['tab']}',
        ),
      ),
      for (final path in ['/home', '/login', '/activities/:id'])
        GoRoute(path: path, builder: (_, _) => Text('stub $path')),
    ],
  );
  return ProviderScope(
    overrides: [
      ...device.overrides,
      ...sessionOverrides(repo, prompts),
      isLoggedInProvider.overrideWith((ref) => loggedIn),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> open(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  await tester.pumpWidget(app(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    repo = FakeSessionsRepository();
    prompts = MemoryLeavingPromptStore();
    device = EventDevice(now: now);
    final meeting = session(startsAt: start);
    repo.upcoming = [meeting];
    repo.details[7] = meeting;
    repo.ticket = const JoinTicket(
      inApp: false,
      eventId: '7',
      url: zoomUrl,
      platform: MeetingPlatform(key: 'zoom', label: 'Zoom'),
      meetingId: '812 4471 0932',
      passcode: 'jcf1213',
    );
  });

  group('rules', () {
    test('platform label comes from the link host (D-17)', () {
      expect(MeetingPlatform.fromUrl(zoomUrl).label, 'Zoom');
      expect(
        MeetingPlatform.fromUrl('https://meet.google.com/abc-defg').label,
        'Google Meet',
      );
      expect(
        MeetingPlatform.fromUrl('https://meet.jit.si/jcf').label,
        'Jitsi Meet',
      );
      expect(
        MeetingPlatform.fromUrl('https://teams.microsoft.com/l/x').label,
        'Microsoft Teams',
      );
      expect(
        MeetingPlatform.fromUrl('https://www.calls.example.org/r').label,
        'calls.example.org',
      );
      expect(
        MeetingPlatform.fromUrl(
          'https://calls.example.org/r',
          fallback: 'Our room',
        ).label,
        'Our room',
      );
    });

    test('join window opens 15 minutes before and closes at the end', () {
      final s = session(
        startsAt: start,
        reason: 'not_open_yet',
        allowed: false,
      );
      expect(
        s.join.canJoinAt(start.subtract(const Duration(minutes: 16))),
        isFalse,
      );
      expect(
        s.join.canJoinAt(start.subtract(const Duration(minutes: 15))),
        isTrue,
      );
      expect(s.join.canJoinAt(start.add(const Duration(minutes: 60))), isFalse);
      // Not allowed for another reason: never, whatever the time.
      expect(
        session(
          startsAt: start,
          allowed: false,
          reason: 'register',
        ).join.canJoinAt(now),
        isFalse,
      );
    });

    test('parses a JIVA session and an anonymous question', () {
      final s = onlineSessionFromJiva({
        'id': '019b6b20-0000-7000-8000-000000000003',
        'title': 'Open Q&A',
        'kind': 'QA',
        'starts_at': '2026-12-10T19:00:00Z',
        'ends_at': '2026-12-10T20:30:00Z',
        'in_app': true,
        'platform': {'key': 'jcf_live', 'label': 'JCF Live'},
        'questions_open': true,
        'rsvp': {
          'status': 'INTERESTED',
          'going_count': 4,
          'interested_count': 1,
        },
        'access': {
          'allowed': true,
          'visibility': 'PROGRAM_MEMBERS',
          'program': 'FOUNDATION',
          'sign_in_required': false,
        },
        'join': {'allowed': false, 'reason': 'RSVP'},
        'attendance': {'attended': null, 'source': 'HOST', 'can_confirm': true},
        'recording': {'available': true, 'kind': 'REPLAY', 'duration_sec': 60},
      });
      expect(s.id, '019b6b20-0000-7000-8000-000000000003');
      expect(s.type, SessionType.qa);
      expect(s.inApp, isTrue);
      expect(s.rsvp, RsvpStatus.maybe);
      expect(s.maybeCount, 1);
      expect(s.audience, 'members');
      expect(s.join.reason, 'register');
      expect(s.join.opensAt, DateTime.utc(2026, 12, 10, 18, 45).toLocal());
      expect(s.attendance.source, 'host');
      expect(s.recording.kind, 'replay');
      expect(RsvpStatus.maybe.jiva, 'INTERESTED');
      final q = questionFromJiva({
        'id': 'q1',
        'session_id': 's1',
        'text': 'Why?',
        'topic': 'DAILY_LIFE',
        'is_anonymous': true,
        'author_name': '',
        'status': 'APPROVED',
        'hidden_reason': '',
        'answer_at_sec': 300,
        'created_at': '2026-12-03T20:00:00Z',
      });
      expect(q.authorName, isEmpty);
      expect(q.topic, 'daily_life');
      expect(q.answerAtSeconds, 300);
      expect(q.votable, isTrue);
    });
  });

  group('10.1 sessions list', () {
    testWidgets('rows say type, platform, audience and RSVP; chips filter', (
      tester,
    ) async {
      phone(tester);
      repo.upcoming = [
        session(startsAt: start, rsvp: RsvpStatus.going),
        session(
          id: 8,
          title: 'Awareness Study Circle',
          type: SessionType.studyCircle,
          audience: 'public',
          startsAt: start.add(const Duration(days: 3)),
          platform: MeetingPlatform.jcfLive,
        ),
      ];
      await open(tester, '/sessions');
      expect(find.text('Members’ monthly meeting'), findsOneWidget);
      expect(find.text('Zoom'), findsOneWidget);
      expect(find.text('JCF Live'), findsOneWidget);
      expect(find.text('Going'), findsOneWidget);
      expect(find.text('Everyone'), findsOneWidget);
      await tester.tap(find.widgetWithText(InkWell, 'Study circles').first);
      await tester.pumpAndSettle();
      expect(find.text('Members’ monthly meeting'), findsNothing);
      expect(find.text('Awareness Study Circle'), findsOneWidget);
    });

    testWidgets('a Q&A taking questions leads as the hero', (tester) async {
      phone(tester);
      repo.upcoming = [
        session(
          title: 'Open Q&A with Dr. Jan',
          type: SessionType.qa,
          startsAt: start,
          questionsEnabled: true,
          questionCount: 46,
        ),
      ];
      await open(tester, '/sessions');
      expect(find.text('QUESTIONS OPEN NOW'), findsOneWidget);
      expect(find.textContaining('46 questions so far'), findsOneWidget);
    });
  });

  group('10.2 detail and 10.3 RSVP', () {
    testWidgets('detail shows when, where and host; Join in the window', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/sessions/7');
      expect(find.text('On Zoom, outside the app'), findsOneWidget);
      expect(find.text('Hosted by Dr. Baffour Jan'), findsOneWidget);
      expect(find.byKey(const ValueKey('session-join')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('session-join')));
      await tester.pumpAndSettle();
      expect(find.text('If Zoom asks for them'.toUpperCase()), findsOneWidget);
    });

    testWidgets('a JCF Live Q&A joins in the player on Questions (10.9)', (
      tester,
    ) async {
      phone(tester);
      repo.details[7] = session(
        startsAt: start,
        platform: MeetingPlatform.jcfLive,
        type: SessionType.qa,
        questionsEnabled: true,
      );
      await open(tester, '/sessions/7');
      expect(
        find.text('JCF Live, inside the app · no extra app needed'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('session-join')));
      await tester.pumpAndSettle();
      expect(find.text('live 7 tab=questions'), findsOneWidget);
    });

    testWidgets('RSVP sheet saves the answer and a 15-minute reminder', (
      tester,
    ) async {
      phone(tester);
      device.now = DateTime(2026, 12, 12, 10);
      await open(tester, '/sessions/7');
      await tester.tap(find.byKey(const ValueKey('session-rsvp')));
      await tester.pumpAndSettle();
      expect(find.text('Will you attend?'), findsOneWidget);
      await tester.tap(find.text('Maybe'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rsvp-save')));
      await tester.pumpAndSettle();
      expect(repo.rsvps.single, ('7', RsvpStatus.maybe));
      expect(device.notifications.scheduled, hasLength(1));
      final id = device.notifications.scheduled.keys.single;
      expect(id, inInclusiveRange(7400, 7799));
      expect(
        device.notifications.scheduled[id],
        start.subtract(const Duration(minutes: 15)),
      );
      expect(device.notifications.payloads[id], 'event:/sessions/7');
      expect(find.text('Maybe'), findsOneWidget); // footer label now
    });

    testWidgets('guests are asked to sign in before RSVP', (tester) async {
      phone(tester);
      device.now = DateTime(2026, 12, 12, 10);
      await open(tester, '/sessions/7', loggedIn: false);
      await tester.tap(find.byKey(const ValueKey('session-rsvp')));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to RSVP and ask questions'), findsOneWidget);
      expect(repo.rsvps, isEmpty);
    });
  });

  group('10.4 ask', () {
    testWidgets('anonymous switch explains D-20 and is sent', (tester) async {
      phone(tester);
      await open(tester, '/sessions/7/ask');
      expect(
        find.text('Other people won’t see your name. The hosts can.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('ask-send')));
      await tester.pumpAndSettle();
      expect(find.text('Write your question first'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Should I keep sitting through it?',
      );
      await tester.pumpAndSettle();
      expect(find.text('33 / 500'), findsOneWidget);
      await tester.tap(find.text('Meditation'));
      await tester.tap(find.byKey(const ValueKey('ask-anonymous')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ask-send')));
      await tester.pumpAndSettle();
      expect(repo.asked.single.anonymous, isTrue);
      expect(repo.asked.single.topic, 'meditation');
      expect(repo.asked.single.text, 'Should I keep sitting through it?');
    });

    testWidgets('guests see sign in instead of the form', (tester) async {
      phone(tester);
      await open(tester, '/sessions/7/ask', loggedIn: false);
      expect(find.text('Sign in to ask a question'), findsOneWidget);
      expect(find.byKey(const ValueKey('ask-send')), findsNothing);
    });
  });

  group('10.5 queue', () {
    setUp(() {
      repo.details[7] = session(
        startsAt: start,
        type: SessionType.qa,
        questionsEnabled: true,
      );
      repo.page = QuestionsPage(
        open: true,
        count: 3,
        answeredCount: 1,
        answeringNow: aQuestion(
          id: 5,
          text: 'Is it all right to meditate lying down?',
          answeringNow: true,
          upvotes: 52,
        ),
        questions: [
          aQuestion(id: 1, upvotes: 38, upvoted: true),
          aQuestion(
            id: 2,
            text: 'What is awareness?',
            anonymous: true,
            upvotes: 24,
          ),
          aQuestion(
            id: 3,
            text: 'Evening sitting?',
            mine: true,
            status: QuestionStatus.pending,
            upvotes: 0,
          ),
        ],
      );
    });

    testWidgets('anonymous is hidden, own is marked, answering is pinned', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/sessions/7/questions');
      expect(find.text('Answering now'), findsOneWidget);
      expect(find.text('Kwame O.'), findsOneWidget);
      expect(find.text('Anonymous'), findsOneWidget);
      expect(find.text('Yours'), findsOneWidget);
      expect(find.text('In review'), findsOneWidget);
      expect(find.text('Answered (1)'), findsOneWidget);
    });

    testWidgets('upvote toggles and announces the count', (tester) async {
      phone(tester);
      final handle = tester.ensureSemantics();
      await open(tester, '/sessions/7/questions');
      expect(find.bySemanticsLabel('Upvote, 24 upvotes'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Remove upvote, 38 upvotes'),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('Upvote, 24 upvotes'));
      await tester.pumpAndSettle();
      expect(repo.votes, ['2']);
      expect(
        find.bySemanticsLabel('Remove upvote, 25 upvotes'),
        findsOneWidget,
      );
      // Own question: nothing to vote on.
      expect(find.bySemanticsLabel('0 upvotes'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a refused upvote is put back', (tester) async {
      phone(tester);
      repo.voteFails = true;
      final handle = tester.ensureSemantics();
      await open(tester, '/sessions/7/questions');
      await tester.tap(find.bySemanticsLabel('Upvote, 24 upvotes'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Upvote, 24 upvotes'), findsOneWidget);
      expect(
        find.text('Your upvote couldn’t be saved. Please try again.'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('guests are asked to sign in to vote', (tester) async {
      phone(tester);
      final handle = tester.ensureSemantics();
      await open(tester, '/sessions/7/questions', loggedIn: false);
      await tester.tap(find.bySemanticsLabel('Upvote, 24 upvotes'));
      await tester.pumpAndSettle();
      expect(repo.votes, isEmpty);
      expect(find.text('Sign in to upvote questions'), findsOneWidget);
      handle.dispose();
    });
  });

  group('10.6–10.8 questions', () {
    testWidgets('an answered question links to the moment in the recording', (
      tester,
    ) async {
      phone(tester);
      repo.questionsById[1] = aQuestion(
        status: QuestionStatus.answered,
        answerAt: 2530,
        upvotes: 38,
      );
      await open(tester, '/sessions/questions/1');
      expect(find.text('Answered'), findsOneWidget);
      expect(find.text('Answered at 42:10'), findsOneWidget);
      expect(find.textContaining('Approved by the team'), findsOneWidget);
      expect(find.textContaining('Answered live'), findsOneWidget);
    });

    testWidgets('my questions: tabs, withdraw, and a merged reason', (
      tester,
    ) async {
      phone(tester);
      repo.myQuestions = [
        aQuestion(id: 3, mine: true, status: QuestionStatus.pending),
        aQuestion(id: 4, mine: true, queuePosition: 4, upvotes: 21),
        aQuestion(
          id: 6,
          mine: true,
          text: 'How long should a beginner sit for?',
          status: QuestionStatus.hidden,
          hiddenReason: 'merged',
          mergedInto: const MergedInto(
            id: '9',
            text: 'Beginners',
            answerAtSeconds: 1110,
            answered: true,
          ),
        ),
      ];
      await open(tester, '/sessions/questions/mine');
      expect(find.text('Waiting (2)'), findsOneWidget);
      expect(find.text('In the queue · #4'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('my-question-withdraw-3')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('withdraw-confirm')));
      await tester.pumpAndSettle();
      expect(repo.withdrawn, ['3']);
      await tester.tap(find.text('Not shown'));
      await tester.pumpAndSettle();
      expect(find.text('Merged'), findsOneWidget);
      expect(
        find.text(
          'A very similar question was asked, so yours was merged with it.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Watch that answer'));
      await tester.pumpAndSettle();
      // The recording page for that moment (no recording in the fake).
      expect(find.text('The recording isn’t available yet'), findsOneWidget);
    });

    testWidgets('upvoted questions are grouped by session', (tester) async {
      phone(tester);
      repo.upvotedQuestions = [
        aQuestion(status: QuestionStatus.answered, answerAt: 2530),
        aQuestion(id: 2, text: 'What is awareness?', queuePosition: 3),
      ];
      await open(tester, '/sessions/questions/upvoted');
      expect(find.textContaining('Open Q&A with Dr. Jan'), findsOneWidget);
      expect(find.text('Watch · 42:10'), findsOneWidget);
      expect(find.text('In the queue · #3'), findsOneWidget);
    });
  });

  group('10.10–10.12 joining', () {
    testWidgets('before the window the link is withheld', (tester) async {
      phone(tester);
      device.now = DateTime(2026, 12, 13, 15, 30);
      repo.details[7] = session(
        startsAt: start,
        allowed: false,
        reason: 'not_open_yet',
      );
      await open(tester, '/sessions/7/join');
      final button = tester.widget<Widget>(
        find.byKey(const ValueKey('join-closed')),
      );
      expect(button, isNotNull);
      expect(find.textContaining('Joining opens at 3:45'), findsOneWidget);
      expect(repo.joins, isEmpty);
      expect(find.text('812 4471 0932'), findsNothing);
    });

    testWidgets('leaving names the platform; Stay in the app cancels', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/sessions/7/join');
      expect(find.text('812 4471 0932'), findsOneWidget);
      expect(find.text('jcf1213'), findsOneWidget);
      expect(repo.joins.single.opening, isFalse);
      await tester.tap(find.byKey(const ValueKey('join-open')));
      await tester.pumpAndSettle();
      expect(find.text('Open Zoom?'), findsOneWidget);
      expect(find.text('Passcode copied, ready to paste'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('leaving-cancel')));
      await tester.pumpAndSettle();
      expect(device.links.opened, isEmpty);
      expect(repo.joins.where((j) => j.opening), isEmpty);
    });

    testWidgets('continue opens the meeting; coming back confirms attendance', (
      tester,
    ) async {
      phone(tester);
      await open(tester, '/sessions/7/join');
      await tester.tap(find.byKey(const ValueKey('join-open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('leaving-continue')));
      await tester.pumpAndSettle();
      expect(device.links.opened, [zoomUrl]);
      expect(repo.joins.where((j) => j.opening), hasLength(1));
      device.now = DateTime(2026, 12, 13, 17, 6);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text('Thanks for joining'), findsOneWidget);
      expect(find.textContaining('5:06'), findsOneWidget);
      expect(repo.attendance.first.attended, isTrue);
      await tester.tap(find.text('Very helpful'));
      await tester.pumpAndSettle();
      expect(repo.attendance.last.feedback, 'very_helpful');
      await tester.tap(find.byKey(const ValueKey('attendance-undo')));
      await tester.pumpAndSettle();
      expect(repo.attendance.last.attended, isFalse);
      expect(find.text('Noted'), findsOneWidget);
    });

    testWidgets('a Meet link is named from its host; "don\'t ask" sticks', (
      tester,
    ) async {
      phone(tester);
      repo.ticket = const JoinTicket(
        inApp: false,
        eventId: '7',
        url: 'https://meet.google.com/abc-defg-hij',
        platform: MeetingPlatform(key: 'meet', label: 'Google Meet'),
      );
      repo.details[7] = session(
        startsAt: start,
        platform: MeetingPlatform.fromUrl('https://meet.google.com/abc'),
      );
      await open(tester, '/sessions/7/join');
      await tester.tap(find.byKey(const ValueKey('join-open')));
      await tester.pumpAndSettle();
      expect(find.text('Open Google Meet?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('leaving-dont-ask')));
      await tester.tap(find.byKey(const ValueKey('leaving-continue')));
      await tester.pumpAndSettle();
      expect(prompts.skipped, {'meet'});
      await tester.tap(find.byKey(const ValueKey('join-open')));
      await tester.pumpAndSettle();
      expect(find.text('Open Google Meet?'), findsNothing);
      expect(device.links.opened, hasLength(2));
    });

    testWidgets('unregistered members are told why', (tester) async {
      phone(tester);
      repo.details[7] = session(
        startsAt: start,
        allowed: false,
        reason: 'register',
      );
      await open(tester, '/sessions/7/join');
      expect(find.byKey(const ValueKey('join-refused')), findsOneWidget);
      expect(find.text('See the event'), findsOneWidget);
      expect(repo.joins, isEmpty);
    });

    testWidgets('after the session the detail asks "Did you attend?"', (
      tester,
    ) async {
      phone(tester);
      device.now = DateTime(2026, 12, 13, 18);
      repo.details[7] = session(
        startsAt: start,
        attendance: const SessionAttendance(canConfirm: true),
      );
      await open(tester, '/sessions/7');
      expect(
        find.byKey(const ValueKey('session-attendance-prompt')),
        findsOneWidget,
      );
      await tester.tap(find.text('Answer'));
      await tester.pumpAndSettle();
      expect(find.text('Did you attend?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('attendance-yes')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('attendance-confirmed')),
        findsOneWidget,
      );
    });

    testWidgets('the host’s list wins (D-19)', (tester) async {
      phone(tester);
      device.now = DateTime(2026, 12, 13, 18);
      repo.attendanceResult = const SessionAttendance(
        attended: false,
        source: 'host',
      );
      await open(tester, '/sessions/7/attendance');
      await tester.tap(find.byKey(const ValueKey('attendance-yes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('attendance-not')), findsOneWidget);
      expect(
        find.text(
          'The host has already recorded attendance for this '
          'session, and their list is used.',
        ),
        findsOneWidget,
      );
    });
  });

  group('10.13 recording and 10.14 reminders', () {
    testWidgets('chapters jump into the replay at the answer', (tester) async {
      phone(tester);
      repo.recordingValue = SessionRecording(
        session: session(startsAt: start, type: SessionType.qa),
        kind: 'replay',
        eventId: '7',
        duration: const Duration(seconds: 5380),
        answeredCount: 12,
        chapters: const [
          RecordingChapter(
            questionId: '1',
            at: Duration(seconds: 260),
            text: 'Welcome',
          ),
          RecordingChapter(
            questionId: '2',
            at: Duration(seconds: 2530),
            text: 'Steady practice',
            upvoted: true,
          ),
        ],
      );
      await open(tester, '/sessions/7/recording?t=2530');
      expect(
        find.text('12 questions answered', findRichText: true),
        findsNothing,
      );
      expect(find.textContaining('12 questions answered'), findsOneWidget);
      expect(find.text('You upvoted this'), findsOneWidget);
      expect(find.text('1:29:40'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('chapter-2')));
      await tester.pumpAndSettle();
      expect(find.text('replay 7 t=2530'), findsOneWidget);
    });

    testWidgets('an outside recording opens where it is hosted', (
      tester,
    ) async {
      phone(tester);
      repo.recordingValue = SessionRecording(
        session: session(startsAt: start),
        kind: 'external',
        eventId: '7',
        url: 'https://video.example.com/rec.mp4',
      );
      await open(tester, '/sessions/7/recording');
      await tester.tap(find.byKey(const ValueKey('recording-play')));
      await tester.pumpAndSettle();
      expect(device.links.opened, ['https://video.example.com/rec.mp4']);
    });

    testWidgets('lead times schedule device reminders in 7400–7799', (
      tester,
    ) async {
      phone(tester);
      device.now = DateTime(2026, 12, 13, 15, 30);
      await open(tester, '/sessions/7/reminders');
      // A day before has already passed.
      expect(find.text('This time has passed'), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('lead-15m')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lead-start')));
      await tester.pumpAndSettle();
      final scheduled = device.notifications.scheduled;
      expect(scheduled, hasLength(2));
      for (final id in scheduled.keys) {
        expect(id, inInclusiveRange(eventReminderIdBase, eventReminderIdLast));
      }
      expect(scheduled.values.toSet(), {
        start.subtract(const Duration(minutes: 15)),
        start,
      });
      await tester.tap(find.byKey(const ValueKey('lead-start')));
      await tester.pumpAndSettle();
      expect(device.notifications.scheduled, hasLength(1));
    });
  });

  group('layout', () {
    test('clock stamps', () {
      expect(clockStamp(const Duration(seconds: 2530)), '42:10');
      expect(clockStamp(const Duration(seconds: 5380)), '1:29:40');
    });

    for (final location in [
      '/sessions',
      '/sessions/7',
      '/sessions/7/ask',
      '/sessions/7/questions',
      '/sessions/7/join',
      '/sessions/7/attendance',
      '/sessions/7/reminders',
      '/sessions/questions/mine',
      '/sessions/questions/1',
    ]) {
      for (final rtl in [false, true]) {
        testWidgets(
          'no overflow at 320×568, text ×1.6${rtl ? ', RTL' : ''}: $location',
          (tester) async {
            phone(tester, width: 320, height: 568);
            device.now = DateTime(2026, 12, 13, 15, 30);
            repo.details[7] = session(
              startsAt: start,
              type: SessionType.qa,
              questionsEnabled: true,
              questionCount: 46,
              topQuestion: 'How do I keep my practice steady?',
              rsvp: RsvpStatus.going,
            );
            repo.upcoming = [repo.details[7]!];
            repo.page = QuestionsPage(
              open: true,
              questions: [
                aQuestion(upvotes: 138, upvoted: true),
                aQuestion(id: 2, mine: true, status: QuestionStatus.pending),
              ],
            );
            repo.myQuestions = [
              aQuestion(id: 3, mine: true, status: QuestionStatus.pending),
            ];
            repo.questionsById[1] = aQuestion(
              status: QuestionStatus.answered,
              answerAt: 2530,
            );
            await tester.pumpWidget(
              app(
                location,
                textScale: 1.6,
                direction: rtl ? TextDirection.rtl : TextDirection.ltr,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('the leaving sheet fits at 320×568, text ×1.6', (tester) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(app('/sessions/7/join', textScale: 1.6));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('join-open')));
      await tester.tap(find.byKey(const ValueKey('join-open')));
      await tester.pumpAndSettle();
      expect(find.text('Open Zoom?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
