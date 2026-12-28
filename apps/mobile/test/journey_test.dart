import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/practice/journey_models.dart';
import 'package:jcf_mobile/features/practice/journey_screens.dart';
import 'package:jcf_mobile/features/practice/practice_routes.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  @override
  Future<Member?> build() async => const Member(
    id: '3',
    fullName: 'Kwame Boateng',
    email: 'kwame@example.com',
    phone: '+233200000003',
    isMember: true,
    isStudent: true,
  );
}

class FakeJourneyRepo extends JourneyRepository {
  FakeJourneyRepo() : super(Dio());

  Map<String, dynamic> journeyJson = _journeyJson;
  Map<String, dynamic> progressJson = _progressJson;
  Map<String, dynamic> completedJson = _completedJson;
  bool failNotify = false;
  final notifyCalls = <(String, bool)>[];

  @override
  Future<Journey> journey() async => Journey.fromJson(journeyJson);

  @override
  bool get canNotify => true;

  @override
  Future<LevelDetail> level(String id) async =>
      LevelDetail.fromJson(_levels[int.parse(id.split('-').last)]!);

  @override
  Future<CompletedLevels> completed() async =>
      CompletedLevels.fromJson(completedJson);

  @override
  Future<StudentProgress> progress() async =>
      StudentProgress.fromJson(progressJson);

  @override
  Future<bool> setNotify(String id, {required bool enabled}) async {
    notifyCalls.add((id, enabled));
    if (failNotify) throw DioException(requestOptions: RequestOptions());
    return enabled;
  }
}

/// A JIVA level id (a UUID) for level [n].
String lid(int n) => '00000000-0000-7000-8000-${n.toString().padLeft(12, '0')}';

// ---------------------------------------------------------------------------
// Data — Level 1 done, Level 2 current at 68%, Level 3 locked after 2,
// Level 4 locked.
// ---------------------------------------------------------------------------

Map<String, dynamic> _level(
  int id,
  int number,
  String title,
  String state, {
  int percent = 0,
  String? completedAt,
  bool notify = false,
  int done = 0,
  int total = 12,
}) => {
  'id': lid(id),
  'number': number,
  'title': title,
  'summary': '',
  'icon': '',
  'state': state,
  'percent': percent,
  'lessons_done': done,
  'lessons_total': total,
  'started_at': '2026-06-02T09:00:00Z',
  'completed_at': completedAt,
  'notify': notify,
};

final _journeyJson = <String, dynamic>{
  'has_journey': true,
  'reason': '',
  'series_slug': 'innerspace-journey',
  'series_title': 'InnerSpace Journey',
  'program_title': 'InnerSpace Programme',
  'level_number': 2,
  'level_count': 4,
  'current_level_id': lid(2),
  'percent': 40,
  'levels': [
    _level(
      1,
      1,
      'Grounding',
      'done',
      percent: 100,
      completedAt: '2026-09-12T10:00:00Z',
      done: 12,
    ),
    _level(2, 2, 'Awareness & Balance', 'current', percent: 68, done: 8),
    _level(3, 3, 'Emotional Resilience', 'locked', total: 10),
    _level(4, 4, 'Inner Stillness', 'locked'),
  ],
};

Map<String, dynamic> _lesson(
  int id,
  int index,
  String title,
  String status, {
  bool isNext = false,
  String lockedReason = '',
  Map<String, dynamic>? prerequisite,
}) => {
  'lesson_id': id,
  'slug': 'lesson-$id',
  'title': title,
  'type': 'video',
  'kind': 'video',
  'status': status,
  'duration_seconds': 840,
  'progress_percentage': status == 'completed' ? 100 : 0,
  'index': index,
  'module_id': 2,
  'module_lesson_index': index - 6,
  'is_next': isNext,
  'locked_reason': lockedReason,
  'access': {'allowed': true},
  'prerequisite':
      prerequisite ??
      {
        'required': false,
        'satisfied': true,
        'prerequisite_title': '',
        'reason': '',
      },
};

final _lockedLesson = _lesson(
  11,
  11,
  'Balance in relationships',
  'locked',
  lockedReason: 'prerequisite',
  prerequisite: {
    'required': true,
    'satisfied': false,
    'prerequisite_lesson_id': 10,
    'prerequisite_lesson_slug': 'lesson-10',
    'prerequisite_title': 'Reflection: my patterns',
    'reason': '',
  },
);

final _levels = <int, Map<String, dynamic>>{
  1: {
    ..._level(
      1,
      1,
      'Grounding',
      'done',
      percent: 100,
      completedAt: '2026-09-12T10:00:00Z',
      done: 12,
    ),
    'description': 'Arrive in the body.',
    'series_slug': 'innerspace-journey',
    'level_count': 4,
    'requirements': [
      {'kind': 'lessons', 'done': 12, 'required': 12, 'met': true},
    ],
    'lessons': [_lesson(1, 1, 'What is grounding?', 'completed')],
    'practices': <Object>[],
    'unlock': null,
    'next_lesson': _lesson(1, 1, 'What is grounding?', 'completed'),
    'primary_action': 'review',
    'completion_id': 41,
  },
  2: {
    ..._level(2, 2, 'Awareness & Balance', 'current', percent: 68, done: 8),
    'summary':
        'Learn to notice your inner states without being carried by them.',
    'description': '',
    'series_slug': 'innerspace-journey',
    'level_count': 4,
    'requirements': [
      {'kind': 'lessons', 'done': 8, 'required': 12, 'met': false},
      {'kind': 'practice_days', 'done': 14, 'required': 20, 'met': false},
      {
        'kind': 'reflection',
        'done': 1,
        'required': 1,
        'met': true,
        'title': 'Reflection: my patterns',
        'lesson_slug': 'lesson-10',
      },
    ],
    'lessons': [
      _lesson(7, 7, 'What is awareness?', 'completed'),
      _lesson(9, 9, 'The balanced breath', 'not_started', isNext: true),
      _lesson(10, 10, 'Reflection: my patterns', 'completed'),
      _lockedLesson,
    ],
    'practices': [
      {
        'id': 5,
        'slug': 'balanced-state',
        'title': 'Balanced-State Practice',
        'category': 'breath',
        'minutes': 20,
        'audience': 'students',
      },
    ],
    'unlock': null,
    'next_lesson': _lesson(
      9,
      9,
      'The balanced breath',
      'not_started',
      isNext: true,
    ),
    'primary_action': 'continue',
    'completion_id': null,
  },
  3: {
    ..._level(3, 3, 'Emotional Resilience', 'locked', total: 10),
    'summary': 'Tools to meet strong feelings with steadiness.',
    'series_slug': 'innerspace-journey',
    'level_count': 4,
    'requirements': [
      {'kind': 'lessons', 'done': 0, 'required': 10, 'met': false},
    ],
    'lessons': <Object>[],
    'practices': [
      {'id': 6, 'title': 'Steady heart', 'minutes': 10},
      {'id': 7, 'title': 'Wave breathing', 'minutes': 12},
    ],
    'unlock': {
      'after_level': 2,
      'after_title': 'Awareness & Balance',
      'after_level_id': lid(2),
      'prerequisite_title': 'Balance in relationships',
      'prerequisite_slug': 'lesson-11',
      'lessons_left': 4,
      'practice_days_left': 6,
      'reflection': {'title': 'Reflection: my patterns', 'done': true},
    },
    'next_lesson': null,
    'primary_action': null,
  },
};

final _progressJson = <String, dynamic>{
  'has_enrolment': true,
  'has_journey': true,
  'reason': '',
  'enrolment': {
    'program_title': 'InnerSpace Programme',
    'series_title': 'InnerSpace Journey',
    'series_slug': 'innerspace-journey',
    'cohort': 'Accra Centre',
    'status': 'active',
    'enrolled_at': '2026-06-02T09:00:00Z',
  },
  'level_number': 2,
  'level_title': 'Awareness & Balance',
  'level_id': lid(2),
  'level_percent': 68,
  'level_count': 5,
  'percent': 40,
  'lessons_done': 38,
  'lessons_total': 60,
  'practice_days': 64,
  'streak_days': 8,
  'assignments_done': 6,
  'assignments_required': 7,
  'completed_levels': [
    {
      'id': lid(1),
      'number': 1,
      'title': 'Grounding',
      'completion_id': 41,
      'started_at': '2026-06-02T09:00:00Z',
      'completed_at': '2026-09-12T10:00:00Z',
      'days_taken': 103,
      'lessons_done': 12,
      'practice_days': 31,
      'reflections_done': 4,
    },
  ],
  'mentor': {
    'id': 1,
    'display_name': 'Efua Asante',
    'role': 'Programme guide',
    'availability': '',
    'messaging_enabled': true,
    'booking_enabled': false,
    'destination_id': 'mentor',
  },
};

final _emptyProgressJson = <String, dynamic>{
  'has_enrolment': false,
  'has_journey': false,
  'reason': 'no_enrolment',
  'enrolment': null,
  'level_number': null,
  'practice_days': 0,
  'streak_days': 0,
  'completed_levels': <Object>[],
  'mentor': null,
};

final _completedJson = <String, dynamic>{
  'has_journey': true,
  'results': _progressJson['completed_levels'],
  'next': {
    'id': lid(2),
    'number': 2,
    'title': 'Awareness & Balance',
    'percent': 68,
  },
};

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeJourneyRepo();

  Widget app({
    String start = journeyRoute,
    double textScale = 1,
    TextDirection? direction,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/practice',
          builder: (_, _) => const Text('route:/practice'),
          routes: practiceTabRoutes(),
        ),
        GoRoute(
          path: '/lessons/:slug',
          builder: (_, state) =>
              Text('route:/lessons/${state.pathParameters['slug']}'),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        journeyRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) {
          Widget page = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          );
          if (direction != null) {
            page = Directionality(textDirection: direction, child: page);
          }
          return page;
        },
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

void _phone(WidgetTester tester, {double width = 390, double height = 1800}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 12; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('Journey map (6.11)', () {
    testWidgets('levels in their states with "Level n of N"', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(find.text('Your journey'), findsOneWidget);
      expect(find.text('Level 2 of 4'), findsOneWidget);
      expect(find.text('40% of the course done'), findsOneWidget);
      expect(find.text('Grounding'), findsOneWidget);
      expect(find.text('Completed · Sep 12, 2026'), findsOneWidget);
      expect(find.text('In progress · 68%'), findsOneWidget);
      expect(find.text('Opens after Level 2'), findsOneWidget);
      expect(find.text('Opens after Level 3'), findsOneWidget);
      // Done ticks, locked padlocks: an icon and words, not colour.
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
    });

    testWidgets('each level announces its state', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Level 1, Grounding, completed'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Level 2, Awareness & Balance, current, 68 percent',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Level 3, Emotional Resilience, locked, opens after Level 2',
        ),
        findsOneWidget,
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(
          'Level 2, Awareness & Balance, current, 68 percent',
        ),
      );
      expect(node.flagsCollection.isButton, isTrue);
      expect(
        tester.getSize(find.byKey(ValueKey('journey-level-${lid(2)}'))).height,
        greaterThanOrEqualTo(48),
      );
      semantics.dispose();
    });

    testWidgets('the path mirrors right-to-left', (tester) async {
      _phone(tester);
      final ltr = _World();
      await tester.pumpWidget(ltr.app());
      await tester.pumpAndSettle();
      final width = tester.view.physicalSize.width / 3;
      final ltrTick = tester.getCenter(find.byIcon(Icons.check_rounded));
      expect(ltrTick.dx, lessThan(width / 2));

      final rtl = _World();
      await tester.pumpWidget(rtl.app(direction: TextDirection.rtl));
      await tester.pumpAndSettle();
      final rtlTick = tester.getCenter(find.byIcon(Icons.check_rounded));
      expect(rtlTick.dx, greaterThan(width / 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a level opens its page; buttons open progress and history', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Awareness & Balance'));
      await tester.pumpAndSettle();
      expect(find.text('LEVEL 2 · CURRENT'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('journey-progress')));
      await tester.pumpAndSettle();
      expect(find.text('InnerSpace Programme'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('journey-completed')));
      await tester.pumpAndSettle();
      expect(find.text('Level 2 is next'), findsOneWidget);
    });

    testWidgets('no enrolment shows a clear empty state', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.journeyJson = {'has_journey': false, 'reason': 'no_enrolment'};
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('Your journey starts with a programme'), findsOneWidget);
    });

    testWidgets('a course without levels says so', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.journeyJson = {'has_journey': false, 'reason': 'no_levels'};
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('No levels yet'), findsOneWidget);
    });
  });

  group('Level detail (6.12)', () {
    testWidgets('summary, requirements checklist and the way on', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: levelRoute(lid(2))));
      await tester.pumpAndSettle();

      expect(find.text('Awareness & Balance'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);
      expect(
        find.textContaining('Learn to notice your inner states'),
        findsOneWidget,
      );
      expect(find.text('TO COMPLETE THIS LEVEL'), findsOneWidget);
      expect(find.text('Lessons completed'), findsOneWidget);
      expect(find.text('8 / 12'), findsOneWidget);
      expect(find.text('Days of practice'), findsOneWidget);
      expect(find.text('14 / 20'), findsOneWidget);
      expect(find.text('Level reflection'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Days of practice: 14 / 20'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Level reflection, Reflection: my patterns: Done',
        ),
        findsOneWidget,
      );
      expect(find.text('Continue · Lesson 9'), findsOneWidget);
      expect(find.text('Balanced-State Practice'), findsOneWidget);
      semantics.dispose();

      await tester.tap(find.byKey(const ValueKey('level-primary')));
      await tester.pumpAndSettle();
      expect(find.textContaining('route:/lessons/lesson-9'), findsOneWidget);
    });

    testWidgets('a completed level opens in its done state', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: levelRoute(lid(1))));
      await tester.pumpAndSettle();
      expect(find.text('LEVEL 1 · COMPLETED'), findsOneWidget);
      expect(find.text('Completed Sep 12, 2026'), findsOneWidget);
      expect(find.text('Review level'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });
  });

  group('Lessons in a level (6.13)', () {
    testWidgets('the course rows for the module; a waiting lesson opens '
        '"Finish this first"', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: levelRoute(lid(2))));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('level-all-lessons')));
      await tester.pumpAndSettle();

      expect(find.text('LEVEL 2'), findsOneWidget);
      expect(find.text('8 / 12'), findsOneWidget);
      expect(find.text('7 · What is awareness?'), findsOneWidget);
      expect(find.text('9 · The balanced breath'), findsOneWidget);
      expect(find.text('11 · Balance in relationships'), findsOneWidget);
      expect(
        find.text('Finish Reflection: my patterns to unlock'),
        findsOneWidget,
      );

      await tester.tap(find.text('11 · Balance in relationships'));
      await tester.pumpAndSettle();
      expect(find.text('Finish this first'), findsOneWidget);
    });
  });

  group('Locked level (6.14)', () {
    testWidgets('what is left to open it', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: levelRoute(lid(3))));
      await tester.pumpAndSettle();

      expect(find.text('Level 3 · opens after Level 2'), findsOneWidget);
      expect(find.text('Emotional Resilience'), findsOneWidget);
      expect(find.text('10 lessons · 2 guided practices'), findsOneWidget);
      expect(find.text('Left to open it'), findsOneWidget);
      expect(find.text('4 more lessons in Level 2'), findsOneWidget);
      expect(find.text('6 more days of practice'), findsOneWidget);
      final reflection = tester.widget<Text>(find.text('Level 2 reflection'));
      expect(reflection.style?.decoration, TextDecoration.lineThrough);

      await tester.tap(find.byKey(const ValueKey('locked-continue')));
      await tester.pumpAndSettle();
      expect(find.text('LEVEL 2 · CURRENT'), findsOneWidget);
    });

    testWidgets('"Notify me when it opens" saves on the server', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: levelRoute(lid(3))));
      await tester.pumpAndSettle();

      expect(find.text('Notify me when it opens'), findsOneWidget);
      final toggle = find.bySemanticsLabel('Notify me when it opens');
      expect(
        tester.getSemantics(toggle),
        isSemantics(hasToggledState: true, isToggled: false),
      );

      await tester.tap(find.text('Notify me when it opens'));
      await tester.pumpAndSettle();
      expect(w.repo.notifyCalls, [(lid(3), true)]);
      expect(
        tester.getSemantics(toggle),
        isSemantics(hasToggledState: true, isToggled: true),
      );

      await tester.tap(find.text('Notify me when it opens'));
      await tester.pumpAndSettle();
      expect(w.repo.notifyCalls, [(lid(3), true), (lid(3), false)]);
      semantics.dispose();
    });

    testWidgets('a failed save turns the toggle back and says so', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..repo.failNotify = true;
      await tester.pumpWidget(w.app(start: levelRoute(lid(3))));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notify me when it opens'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't save that. Try again."), findsOneWidget);
      expect(tester.widget<JcfSwitch>(find.byType(JcfSwitch)).value, isFalse);
      expect(w.repo.notifyCalls, [(lid(3), true)]);
    });
  });

  group('Student progress (6.15)', () {
    testWidgets('enrolment, stats, mentor and completed levels', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: studentProgressRoute));
      await tester.pumpAndSettle();

      expect(find.text('My progress'), findsOneWidget);
      expect(find.text('InnerSpace Programme'), findsOneWidget);
      expect(
        find.text('Enrolled Jun 2, 2026 · Accra Centre · Active'),
        findsOneWidget,
      );
      expect(find.text('Level 2'), findsOneWidget);
      expect(find.text('of 5 · 68%'), findsOneWidget);
      expect(find.text('38'), findsOneWidget);
      expect(find.text('64'), findsOneWidget);
      expect(find.text('Day streak'), findsOneWidget);
      expect(find.text('6 / 7'), findsOneWidget);
      expect(find.text('Efua Asante'), findsOneWidget);
      expect(find.text('EA'), findsOneWidget);
      expect(find.text('Messaging is coming soon'), findsOneWidget);
      expect(find.text('Level 1 · Grounding'), findsOneWidget);
      expect(find.text('Completed Sep 12, 2026'), findsOneWidget);

      // Message is shown but cannot be used yet (D-189).
      await tester.tap(find.text('Message'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('My progress'), findsOneWidget);

      await tester.tap(find.text('Level 1 · Grounding'));
      await tester.pumpAndSettle();
      expect(find.text('LEVEL 1 · COMPLETED'), findsOneWidget);
    });

    testWidgets('without messaging there is no Message button', (tester) async {
      _phone(tester);
      final w = _World();
      final mentor = Map<String, dynamic>.of(
        _progressJson['mentor'] as Map<String, dynamic>,
      )..['messaging_enabled'] = false;
      w.repo.progressJson = {..._progressJson, 'mentor': mentor};
      await tester.pumpWidget(w.app(start: studentProgressRoute));
      await tester.pumpAndSettle();
      expect(find.text('Efua Asante'), findsOneWidget);
      expect(find.text('Message'), findsNothing);
    });

    testWidgets('no enrolment shows the empty state', (tester) async {
      _phone(tester);
      final w = _World()..repo.progressJson = _emptyProgressJson;
      await tester.pumpWidget(w.app(start: studentProgressRoute));
      await tester.pumpAndSettle();
      expect(find.text('No programme yet'), findsOneWidget);
      expect(
        find.text(
          'When you join a programme, your levels, lessons and mentor '
          'appear here.',
        ),
        findsOneWidget,
      );
      expect(find.text('Your mentor'), findsNothing);
    });
  });

  group('Completed levels (6.18)', () {
    testWidgets('dates, counts and what is next', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: completedLevelsRoute));
      await tester.pumpAndSettle();

      expect(find.text('Completed levels'), findsOneWidget);
      expect(find.text('Grounding'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(
        find.text('Started Jun 2, 2026 · Completed Sep 12, 2026 · 103 days'),
        findsOneWidget,
      );
      expect(find.text('12'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('practice days'), findsOneWidget);
      expect(find.text('Level 2 is next'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Level 1, Grounding, Completed Sep 12, 2026. 12 lessons'),
        ),
        findsOneWidget,
      );
      semantics.dispose();

      await tester.tap(find.byType(CompletedLevelCard));
      await tester.pumpAndSettle();
      expect(find.text('LEVEL 1 · COMPLETED'), findsOneWidget);
    });

    testWidgets('none yet still shows the next level', (tester) async {
      _phone(tester);
      final w = _World()
        ..repo.completedJson = {
          'has_journey': true,
          'results': <Object>[],
          'next': _completedJson['next'],
        };
      await tester.pumpWidget(w.app(start: completedLevelsRoute));
      await tester.pumpAndSettle();
      expect(find.text('No completed levels yet'), findsOneWidget);
      expect(find.text('Level 2 is next'), findsOneWidget);
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    for (final (name, route) in [
      ('journey map', journeyRoute),
      ('level detail', levelRoute(lid(2))),
      ('done level', levelRoute(lid(1))),
      ('locked level', levelRoute(lid(3))),
      ('lessons in a level', levelLessonsRoute(lid(2))),
      ('student progress', studentProgressRoute),
      ('completed levels', completedLevelsRoute),
    ]) {
      testWidgets('$name does not overflow', (tester) async {
        _phone(tester, width: 320, height: 568);
        final w = _World();
        await tester.pumpWidget(w.app(start: route, textScale: 1.6));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });
    }

    testWidgets('the journey does not overflow right-to-left', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(textScale: 1.6, direction: TextDirection.rtl),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });
}
