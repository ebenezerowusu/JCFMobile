import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/home/student_home_repository.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart'
    show learnProgressProvider;
import 'package:jcf_mobile/features/player/media_engine.dart';
import 'package:jcf_mobile/features/player/media_models.dart';
import 'package:jcf_mobile/features/player/mini_player.dart';
import 'package:jcf_mobile/features/practice/journey_models.dart';
import 'package:jcf_mobile/features/practice/practice_repository.dart';
import 'package:jcf_mobile/features/practice/practice_routes.dart';
import 'package:jcf_mobile/features/practice/practice_screen.dart';
import 'package:jcf_mobile/features/practice/practice_services.dart';
import 'package:jcf_mobile/features/practice/practice_session.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Fakes: no platform channel and no network is ever touched.
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

class FakeEngine extends MediaEngine {
  PlayableItem? loaded;

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    loaded = item;
    value = value.copyWith(
      ready: true,
      duration: Duration(seconds: item.durationSeconds ?? 0),
    );
  }

  @override
  Future<void> play() async =>
      value = value.copyWith(playing: true, completed: false);

  @override
  Future<void> pause() async => value = value.copyWith(playing: false);

  @override
  Future<void> seek(Duration position) async =>
      value = value.copyWith(position: position);

  @override
  Future<void> setSpeed(double speed) async {}

  void at(Duration position) => value = value.copyWith(position: position);

  void finish() => value = value.copyWith(
    position: value.duration,
    playing: false,
    completed: true,
  );
}

class FakeAwake implements ScreenAwake {
  int enables = 0;
  int disables = 0;
  bool get on => enables > disables;

  @override
  Future<void> enable() async => enables++;

  @override
  Future<void> disable() async => disables++;
}

class FakeBells implements PracticeBells {
  int rings = 0;

  @override
  Future<void> ring() async => rings++;

  @override
  Future<void> dispose() async {}
}

class FakeEndAlert implements PracticeEndAlert {
  final scheduled = <DateTime>[];
  final copies = <TimerAlertCopy>[];
  int cancels = 0;

  @override
  Future<void> schedule(DateTime at, TimerAlertCopy copy) async {
    scheduled.add(at);
    copies.add(copy);
  }

  @override
  Future<void> cancel() async => cancels++;
}

class LogCall {
  LogCall(
    this.kind,
    this.practiceId,
    this.minutes,
    this.startedAt,
    this.mood,
    this.note,
  );
  final PracticeLogKind kind;
  final String? practiceId;
  final int? minutes;
  final DateTime? startedAt;
  final PracticeMood? mood;
  final String note;
}

class FakeRepo extends PracticeRepository {
  FakeRepo() : super(Dio());

  List<Practice> practices = [];
  PracticeSummary? summaryValue;
  final logs = <LogCall>[];
  final updates = <(String, PracticeMood?, String?)>[];
  bool failLog = false;

  @override
  Future<List<Practice>> list() async => practices;

  @override
  Future<Practice> detail(String slug) async =>
      practices.firstWhere((p) => p.slug == slug);

  @override
  Future<PracticeSummary> summary() async => summaryValue!;

  @override
  Future<PracticeLogResult> log({
    required PracticeLogKind kind,
    String? practiceId,
    int? minutes,
    DateTime? startedAt,
    PracticeMood? mood,
    String note = '',
  }) async {
    if (failLog) throw DioException(requestOptions: RequestOptions());
    logs.add(LogCall(kind, practiceId, minutes, startedAt, mood, note));
    return PracticeLogResult(id: '${40 + logs.length}', streakDays: 8);
  }

  @override
  Future<void> updateLog(String id, {PracticeMood? mood, String? note}) async =>
      updates.add((id, mood, note));
}

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

const _studentMember = Member(
  id: '1',
  fullName: 'Kwame Asante',
  email: 'kwame@example.com',
  phone: '+233200000000',
  isMember: true,
  isStudent: true,
);

const _plainMember = Member(
  id: '2',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000001',
  isMember: true,
  isStudent: false,
);

const _balanced = Practice(
  id: '9',
  slug: 'balanced-state-practice',
  title: 'Balanced-State Practice',
  description: 'A seated practice that evens the breath.',
  category: 'breath',
  minutes: 20,
  audience: 'students',
  audioUrl: 'https://cdn.example.com/balanced.mp3',
  guide: 'Dr. Baffour Jan',
  languages: ['english', 'twi'],
  level: PracticeLevel(number: 2, title: 'Awareness & Balance'),
  steps: [
    PracticeStep(
      title: 'Settle',
      detail: 'posture and arrival',
      startSeconds: 0,
    ),
    PracticeStep(
      title: 'Even breath',
      detail: 'guided counting',
      startSeconds: 180,
    ),
    PracticeStep(
      title: 'Rest in balance',
      detail: 'silence, then a bell',
      startSeconds: 900,
    ),
  ],
);

const _stillness = Practice(
  id: '1',
  slug: 'morning-stillness',
  title: 'Morning Stillness',
  description: '',
  category: 'meditation',
  minutes: 10,
  audience: 'public',
  isFree: true,
  audioUrl: 'https://cdn.example.com/stillness.mp3',
);

const _bodyScan = Practice(
  id: '2',
  slug: 'body-awareness-scan',
  title: 'Body Awareness Scan',
  description: '',
  category: 'body',
  minutes: 15,
  audience: 'members',
);

const _sleep = Practice(
  id: '3',
  slug: 'rest-before-sleep',
  title: 'Rest Before Sleep',
  description: '',
  category: 'sleep',
  minutes: 12,
  audience: 'public',
  isFree: true,
);

const _locked = Practice(
  id: '4',
  slug: 'inner-stillness-sitting',
  title: 'Inner Stillness Sitting',
  description: '',
  category: 'meditation',
  minutes: 30,
  audience: 'students',
  level: PracticeLevel(number: 3, title: 'Inner Stillness'),
  locked: true,
);

const _all = [_stillness, _bodyScan, _balanced, _sleep, _locked];

PracticeSummary _summary() {
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  return PracticeSummary(
    streakDays: 7,
    week: [
      for (var i = 0; i < 7; i++)
        WeekDay(
          date: DateTime(monday.year, monday.month, monday.day + i),
          count: i < 3 ? 1 : 0,
          done: i < 3,
        ),
    ],
    weekTotal: 3,
    weekDaysDone: 3,
    weeklyGoal: 7,
    goalPercent: 43,
    doneToday: false,
    todaysPractice: _balanced,
    practices: _all,
  );
}

final _studentHome = StudentHomePayload.fromJson({
  'continue_course': {
    'course_id': 'innerspace-journey',
    'course_title': 'InnerSpace Journey',
    'progress_percentage': 68,
    'level_number': 2,
    'level_title': 'Awareness & Balance',
    'destination_id': 'lesson',
  },
});

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeRepo()
    ..practices = _all
    ..summaryValue = _summary();
  final awake = FakeAwake();
  final bells = FakeBells();
  final alert = FakeEndAlert();
  final engines = <FakeEngine>[];
  DateTime now = DateTime(2026, 12, 4, 6, 10);

  FakeEngine get engine => engines.last;

  Widget app({
    Member? member = _studentMember,
    String start = '/practice',
    double textScale = 1,
    bool reduceMotion = true,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/practice',
          builder: (_, _) => const PracticeScreen(),
          routes: practiceTabRoutes(),
        ),
        ...practiceSessionRoutes(),
        GoRoute(
          path: '/lessons/series/:slug',
          builder: (_, state) =>
              Text('route:/lessons/series/${state.pathParameters['slug']}'),
        ),
        GoRoute(path: '/login', builder: (_, _) => const Text('route:/login')),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        practiceRepositoryProvider.overrideWithValue(repo),
        studentHomeProvider.overrideWith((ref) async => _studentHome),
        learnProgressProvider.overrideWith((ref) async => null),
        journeyProvider.overrideWith(
          (ref) async => const Journey(reason: 'no_enrolment'),
        ),
        mediaEngineFactoryProvider.overrideWithValue((kind) {
          final engine = FakeEngine();
          engines.add(engine);
          return engine;
        }),
        screenAwakeProvider.overrideWithValue(awake),
        practiceBellsProvider.overrideWithValue(bells),
        practiceEndAlertProvider.overrideWithValue(alert),
        practiceClockProvider.overrideWithValue(() => now),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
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
}

void _phone(WidgetTester tester, {double width = 390, double height = 1600}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final lists = find.byType(Scrollable);
  if (lists.evaluate().isEmpty) return;
  final list = lists.first;
  for (var i = 0; i < 8; i++) {
    await tester.drag(list, const Offset(0, -300), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }
}

/// Moves the fake clock on and lets the timer's one-second tick run.
Future<void> _advance(WidgetTester tester, _World w, Duration by) async {
  w.now = w.now.add(by);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  group('Practice home (6.1)', () {
    testWidgets('quick tiles, today\'s meta with level, and reminders open', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(member: _plainMember));
      await tester.pumpAndSettle();

      expect(find.byType(PracticeQuickTiles), findsOneWidget);
      expect(find.text('Timer'), findsOneWidget);
      expect(find.text('Log practice'), findsOneWidget);
      expect(find.text('Reminders'), findsOneWidget);
      expect(find.text('20 min · Breath · Level 2'), findsOneWidget);
      expect(find.text('Begin'), findsOneWidget);
      // A member who is not a student has no journey card.
      expect(find.text('INNERSPACE JOURNEY'), findsNothing);

      // D-172 is retired: the tile opens the reminder setup (6.16).
      SharedPreferences.setMockInitialValues({});
      await tester.tap(find.text('Reminders'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Practice reminders'), findsOneWidget);
    });

    testWidgets('a student sees the InnerSpace journey card', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('INNERSPACE JOURNEY'), findsOneWidget);
      expect(find.text('Level 2 · Awareness & Balance'), findsOneWidget);
      // The card opens the journey map (6.11).
      await tester.tap(find.text('Level 2 · Awareness & Balance'));
      await tester.pumpAndSettle();
      expect(find.text('Your journey'), findsOneWidget);
    });

    testWidgets('for you leaves out today\'s and locked practices', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      final row = find.byType(PracticeForYouRow);
      expect(row, findsOneWidget);
      Finder inRow(String text) =>
          find.descendant(of: row, matching: find.text(text));
      expect(inRow('Morning Stillness'), findsOneWidget);
      expect(inRow('Body Awareness Scan'), findsOneWidget);
      expect(inRow('Balanced-State Practice'), findsNothing);
      expect(inRow('Inner Stillness Sitting'), findsNothing);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Library (6.2)', () {
    testWidgets('category and length chips filter; level badges and lock', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/library'));
      await tester.pumpAndSettle();

      expect(find.text('Guided practices'), findsOneWidget);
      expect(find.byType(PracticeRow), findsNWidgets(5));
      expect(find.text('Level 2'), findsOneWidget);
      expect(find.text('Opens at Level 3'), findsOneWidget);
      expect(find.text('Free'), findsNWidgets(2));
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('Meditation · 10 min'), findsOneWidget);
      // The locked row is dimmed.
      final locked = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.text('Inner Stillness Sitting'),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(locked.opacity, 0.6);

      await tester.tap(find.text('Breath'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeRow), findsOneWidget);
      expect(find.text('Balanced-State Practice'), findsOneWidget);

      await tester.tap(find.text('All'));
      await tester.tap(find.text('20+ min'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeRow), findsOneWidget);
      expect(find.text('Inner Stillness Sitting'), findsOneWidget);

      await tester.tap(find.text('10–20 min'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeRow), findsNWidgets(3));

      await tester.ensureVisible(find.text('Sleep'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sleep'));
      await tester.tap(find.text('≤ 10 min'));
      await tester.pumpAndSettle();
      expect(find.text('No practices match these filters.'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeRow), findsNWidgets(5));
    });

    testWidgets('a row opens the practice page', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/library'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Balanced-State Practice'));
      await tester.pumpAndSettle();
      expect(find.text('HOW IT UNFOLDS'), findsOneWidget);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/library', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Practice detail (6.3)', () {
    testWidgets('steps, guide, languages and Begin', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/balanced-state-practice'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Breath'), findsOneWidget);
      expect(find.text('Level 2'), findsOneWidget);
      expect(
        find.text('20 min · Guided by Dr. Baffour Jan · English, Twi'),
        findsOneWidget,
      );
      expect(find.text('HOW IT UNFOLDS'), findsOneWidget);
      expect(find.text('Settle'), findsOneWidget);
      expect(find.text('3 min · posture and arrival'), findsOneWidget);
      expect(find.text('12 min · guided counting'), findsOneWidget);
      expect(find.text('5 min · silence, then a bell'), findsOneWidget);
      expect(find.text('Begin practice'), findsOneWidget);
    });

    testWidgets('a practice for a later level is locked (D-167)', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/inner-stillness-sitting'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'This practice belongs to Level 3 of your journey. It opens when '
          'you reach that level.',
        ),
        findsOneWidget,
      );
      expect(find.text('Begin practice'), findsNothing);
      // The foot's button says when it opens and does nothing.
      expect(find.text('Opens at Level 3'), findsNWidgets(2));
      await tester.tap(find.text('Opens at Level 3').last);
      await tester.pumpAndSettle();
      expect(w.engines, isEmpty);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/balanced-state-practice', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Guided session (6.4)', () {
    testWidgets(
      'plays in the app, follows the steps, keeps the screen on, logs',
      (tester) async {
        final semantics = tester.ensureSemantics();
        _phone(tester);
        final w = _World();
        await tester.pumpWidget(
          w.app(start: '/practice/balanced-state-practice'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Begin practice'));
        await tester.pumpAndSettle();

        expect(
          w.engine.loaded?.mediaUrl,
          'https://cdn.example.com/balanced.mp3',
        );
        expect(w.engine.loaded?.id, 'practice:balanced-state-practice');
        expect(w.awake.on, isTrue);
        expect(find.text('Settle'), findsOneWidget);
        expect(find.text('Step 1 of 3 · posture and arrival'), findsOneWidget);
        expect(
          find.textContaining('Tip: turn on Do Not Disturb'),
          findsOneWidget,
        );

        w.engine.at(const Duration(seconds: 200));
        await tester.pump();
        expect(find.text('Even breath'), findsOneWidget);
        expect(find.text('Step 2 of 3 · guided counting'), findsOneWidget);
        // The caption is a live region, so the change is announced.
        expect(
          tester.getSemantics(
            find.byKey(const ValueKey('practice-step-caption')),
          ),
          isSemantics(
            isLiveRegion: true,
            label: 'Even breath. Step 2 of 3 · guided counting',
          ),
        );

        w.engine.finish();
        await tester.pumpAndSettle();
        expect(w.repo.logs, hasLength(1));
        expect(w.repo.logs.single.kind, PracticeLogKind.guided);
        expect(w.repo.logs.single.practiceId, '9');
        expect(w.repo.logs.single.minutes, 20);
        expect(find.text('Practice complete'), findsOneWidget);
        expect(
          find.text('Balanced-State Practice · 20 minutes'),
          findsOneWidget,
        );
        expect(find.text('8-day streak'), findsOneWidget);
        expect(w.awake.on, isFalse);
        semantics.dispose();
      },
    );

    testWidgets('ending early asks, then logs the minutes so far', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice-session/balanced-state-practice'),
      );
      await tester.pumpAndSettle();
      w.engine.at(const Duration(minutes: 4, seconds: 30));
      await tester.pump();
      await tester.tap(find.byTooltip('End session'));
      await tester.pumpAndSettle();
      expect(find.text('End this session?'), findsOneWidget);
      await tester.tap(find.text('End session').last);
      await tester.pumpAndSettle();
      expect(w.repo.logs.single.minutes, 4);
      expect(find.text('Practice complete'), findsOneWidget);
    });

    testWidgets('the mini player reopens a practice session', (tester) async {
      const item = PlayableItem(
        id: 'practice:balanced-state-practice',
        title: 'Balanced-State Practice',
        mediaUrl: 'x',
        kind: MediaKind.audio,
      );
      expect(
        playerRouteForItem(item),
        '/practice-session/balanced-state-practice',
      );
      expect(
        playerRouteForItem(
          const PlayableItem(
            id: 'practice-sound:rain',
            title: 'Gentle rain',
            mediaUrl: 'x',
            kind: MediaKind.audio,
          ),
          inMusicList: true,
        ),
        '/practice-timer',
      );
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(
          start: '/practice-session/balanced-state-practice',
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Timer (6.5)', () {
    testWidgets(
      'start, bells, pause and resume, background end bell, then log',
      (tester) async {
        _phone(tester);
        final w = _World();
        await tester.pumpWidget(w.app(start: '/practice-timer'));
        await tester.pumpAndSettle();

        expect(find.text('Silent sitting'), findsOneWidget);
        expect(find.text('15:00'), findsOneWidget);
        expect(find.text('Every 5 minutes'), findsOneWidget);
        await tester.tap(find.text('10 min'));
        await tester.pump();
        expect(find.text('10:00'), findsOneWidget);

        await tester.tap(find.text('Start'));
        await tester.pump();
        final started = w.now;
        expect(w.awake.on, isTrue);
        expect(w.alert.scheduled, [started.add(const Duration(minutes: 10))]);
        expect(w.alert.copies.single.title, 'Practice complete');
        expect(w.alert.copies.single.body, 'Your 10-minute sitting has ended.');
        // The timer's notification has its own id range, clear of the
        // wake-up alarm's 7100–7108.
        expect(practiceTimerNotificationId, inInclusiveRange(7200, 7209));
        expect(w.bells.rings, 1);

        await _advance(tester, w, const Duration(minutes: 5));
        expect(w.bells.rings, 2);
        expect(find.text('5:00'), findsOneWidget);

        await tester.tap(find.text('Pause'));
        await tester.pump();
        expect(find.text('Paused'), findsOneWidget);
        expect(w.alert.cancels, 1);
        w.now = w.now.add(const Duration(minutes: 30));
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('5:00'), findsOneWidget);

        await tester.tap(find.text('Resume'));
        await tester.pump();
        expect(w.alert.scheduled.last, w.now.add(const Duration(minutes: 5)));

        await _advance(tester, w, const Duration(minutes: 5));
        await tester.pumpAndSettle();
        expect(w.bells.rings, 3);
        expect(w.repo.logs.single.kind, PracticeLogKind.timer);
        expect(w.repo.logs.single.minutes, 10);
        expect(w.repo.logs.single.practiceId, isNull);
        expect(w.awake.on, isFalse);
        expect(find.text('Practice complete'), findsOneWidget);
        expect(find.text('Silent sitting · 10 minutes'), findsOneWidget);
      },
    );

    testWidgets('a sitting that ended in the background does not ring again', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-timer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 min'));
      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(w.bells.rings, 1);
      // Back an hour later: the notification rang, the app does not.
      await _advance(tester, w, const Duration(hours: 1));
      await tester.pumpAndSettle();
      expect(w.bells.rings, 1);
      expect(w.repo.logs.single.minutes, 5);
      expect(find.text('Practice complete'), findsOneWidget);
    });

    testWidgets('ending early logs the minutes sat', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-timer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pump();
      await _advance(tester, w, const Duration(minutes: 3, seconds: 20));
      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End session').last);
      await tester.pumpAndSettle();
      expect(w.repo.logs.single.minutes, 3);
      expect(w.alert.cancels, greaterThanOrEqualTo(1));
      expect(find.text('Practice complete'), findsOneWidget);
    });

    testWidgets('interval bell off rings only at start and end', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-timer'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Interval bell').last);
      await tester.pump();
      expect(find.text('Off'), findsOneWidget);
      await tester.tap(find.text('10 min'));
      await tester.tap(find.text('Start'));
      await tester.pump();
      await _advance(tester, w, const Duration(minutes: 5));
      expect(w.bells.rings, 1);
      await _advance(tester, w, const Duration(minutes: 5));
      await tester.pumpAndSettle();
      expect(w.bells.rings, 2);
    });

    testWidgets('background sound plays through the media controller', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-timer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Background sound'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gentle rain'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(w.engine.loaded?.id, 'practice-sound:rain');
      expect(w.engine.loaded?.mediaUrl, startsWith('asset:///'));
      expect(w.engine.value.playing, isTrue);
      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End session').last);
      await tester.pumpAndSettle();
      // Under a minute: nothing logged, the sound stops.
      expect(w.repo.logs, isEmpty);
    });

    testWidgets('setup and running fit 320×568 at text scale 1.6', (
      tester,
    ) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-timer', textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pump();
      await _advance(tester, w, const Duration(seconds: 1));
      await _scrollThrough(tester);
    });
  });

  group('Complete & log (6.6)', () {
    testWidgets('mood and note are saved to the log', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice-session/balanced-state-practice'),
      );
      await tester.pumpAndSettle();
      w.engine.finish();
      await tester.pumpAndSettle();

      expect(find.text('How do you feel? (optional)'), findsOneWidget);
      expect(find.text('Only you can see your notes.'), findsOneWidget);
      for (final mood in ['Restless', 'Tired', 'Steady', 'Calm', 'Clear']) {
        expect(find.text(mood), findsOneWidget);
      }
      await tester.tap(find.text('Calm'));
      await tester.enterText(
        find.byType(TextField),
        'Mind wandered less after the counting.',
      );
      await tester.tap(find.text('Save to my tracker'));
      await tester.pumpAndSettle();
      expect(w.repo.updates, [
        ('41', PracticeMood.calm, 'Mind wandered less after the counting.'),
      ]);
      expect(find.text('Saved to your tracker'), findsOneWidget);
      expect(find.byType(PracticeScreen), findsOneWidget);
    });

    testWidgets('a log that failed is sent again on Save', (tester) async {
      _phone(tester);
      final w = _World()..repo.failLog = true;
      await tester.pumpWidget(
        w.app(start: '/practice-session/balanced-state-practice'),
      );
      await tester.pumpAndSettle();
      w.engine.finish();
      await tester.pumpAndSettle();
      expect(find.text('Practice complete'), findsOneWidget);
      expect(find.textContaining('streak'), findsNothing);
      w.repo.failLog = false;
      await tester.tap(find.text('Clear'));
      await tester.tap(find.text('Save to my tracker'));
      await tester.pumpAndSettle();
      expect(w.repo.logs.single.kind, PracticeLogKind.guided);
      expect(w.repo.logs.single.mood, PracticeMood.clear);
      expect(w.repo.updates, isEmpty);
    });

    testWidgets('log a practice by hand from the home tile', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log practice'));
      await tester.pumpAndSettle();

      expect(find.text('Log a practice'), findsOneWidget);
      expect(find.text('My own practice'), findsOneWidget);
      await tester.tap(find.text('20 min'));
      await tester.tap(find.text('Yesterday'));
      await tester.tap(find.text('Steady'));
      await tester.enterText(find.byType(TextField), 'Walked by the sea.');
      await tester.tap(find.text('Save to my tracker'));
      await tester.pumpAndSettle();

      final log = w.repo.logs.single;
      expect(log.kind, PracticeLogKind.logged);
      expect(log.minutes, 20);
      expect(log.practiceId, isNull);
      expect(log.mood, PracticeMood.steady);
      expect(log.note, 'Walked by the sea.');
      expect(
        DateTime.now().difference(log.startedAt!).inHours,
        inInclusiveRange(23, 25),
      );
      expect(find.text('Practice logged · 8-day streak'), findsOneWidget);
      expect(find.byType(PracticeScreen), findsOneWidget);
    });

    testWidgets('a hand log can name a library practice', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My own practice'));
      await tester.pumpAndSettle();
      // Locked practices are not offered.
      expect(find.text('Inner Stillness Sitting'), findsNothing);
      await tester.tap(find.text('Body Awareness Scan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to my tracker'));
      await tester.pumpAndSettle();
      expect(w.repo.logs.single.practiceId, '2');
      expect(w.repo.logs.single.minutes, 15);
    });

    testWidgets('a guest finishing a free practice is asked to sign in', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(member: null, start: '/practice-session/morning-stillness'),
      );
      await tester.pumpAndSettle();
      w.engine.finish();
      await tester.pumpAndSettle();
      expect(w.repo.logs, isEmpty);
      expect(
        find.text('Sign in to keep a record of your practice.'),
        findsOneWidget,
      );
      expect(find.text('Save to my tracker'), findsNothing);
    });

    testWidgets('complete and log fit 320×568 at text scale 1.6', (
      tester,
    ) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice-log', textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);

      await tester.pumpWidget(
        w.app(
          start: '/practice-session/balanced-state-practice',
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      w.engine.finish();
      await tester.pumpAndSettle();
      expect(find.text('Practice complete'), findsOneWidget);
      await _scrollThrough(tester);
    });
  });

  group('Practice model', () {
    test('reads steps, level, lock and maps old categories', () {
      final p = Practice.fromJson({
        'id': 9,
        'slug': 'balanced',
        'title': 'Balanced',
        'category': 'breathing',
        'minutes': 20,
        'audience': 'students',
        'audio_url': 'https://x/a.mp3',
        'guide': 'Dr. Baffour Jan',
        'languages': ['english', 'twi'],
        'steps': [
          {'title': 'Settle', 'start_seconds': 0},
          {'title': 'Breathe', 'detail': 'count', 'start_seconds': 180},
        ],
        'level': {'number': 2, 'title': 'Awareness', 'series_slug': 's'},
        'locked': false,
      });
      expect(p.kind, PracticeCategory.breath);
      expect(p.level?.number, 2);
      expect(p.stepMinutes, [3, 17]);
      expect(p.stepAt(const Duration(seconds: 179)), 0);
      expect(p.stepAt(const Duration(seconds: 180)), 1);
      expect(p.route, '/practice/balanced');
      expect(PracticeCategory.parse('general'), PracticeCategory.meditation);
      expect(PracticeLength.short.matches(10), isTrue);
      expect(PracticeLength.medium.matches(10), isFalse);
      expect(PracticeLength.long.matches(21), isTrue);
      // A locked practice never plays, whatever it carries.
      expect(
        Practice.fromJson({
          'id': 1,
          'title': 'L',
          'audio_url': 'x',
          'locked': true,
        }).hasAudio,
        isFalse,
      );
    });

    test('practised minutes ignore less than a minute', () {
      expect(practisedMinutes(const Duration(seconds: 59)), isNull);
      expect(practisedMinutes(const Duration(minutes: 3, seconds: 40)), 3);
    });
  });
}
