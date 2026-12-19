import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/lessons/course_models.dart';
import 'package:jcf_mobile/features/lessons/course_screens.dart';
import 'package:jcf_mobile/features/lessons/courses_view.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart';
import 'package:jcf_mobile/features/lessons/lesson_detail_screen.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/lessons/teaching_playback.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// fixtures
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '',
  isMember: true,
  isStudent: false,
);

const _course = 'awareness-foundations';

Map<String, dynamic> _card(
  int id,
  String title, {
  String category = 'awareness',
  int lessons = 10,
  int seconds = 9600,
  String audience = 'public',
  Map<String, dynamic>? progress,
}) => _wire({
  'id': id,
  'slug': id == 1 ? _course : 'course-$id',
  'title': title,
  'category': category,
  'lesson_count': lessons,
  'module_count': 3,
  'total_duration_seconds': seconds,
  'audience': audience,
  'is_free': audience == 'public',
  'facilitator': 'Dr. Baffour Jan',
  'progress': progress,
});

List<SeriesSummary> _catalogue({bool member = false}) => [
  SeriesSummary.fromJson(
    _card(
      1,
      'Awareness Foundations',
      progress: member
          ? {
              'percent': 60,
              'status': 'in_progress',
              'lessons_done': 6,
              'lessons_total': 10,
            }
          : null,
    ),
  ),
  SeriesSummary.fromJson(
    _card(
      2,
      'Conscious Communication',
      category: 'communication',
      lessons: 6,
      seconds: 3600,
      audience: 'members',
      progress: member
          ? {
              'percent': 0,
              'status': 'not_started',
              'lessons_done': 0,
              'lessons_total': 6,
            }
          : null,
    ),
  ),
  SeriesSummary.fromJson(
    _card(
      3,
      'InnerSpace Level 2',
      category: 'practice',
      lessons: 12,
      audience: 'students',
    ),
  ),
];

Map<String, dynamic> _lesson(
  int id,
  String title,
  int index, {
  String status = 'not_started',
  String type = 'video',
  int seconds = 960,
  int percent = 0,
  bool next = false,
  String lockedReason = '',
  Map<String, dynamic>? prerequisite,
}) => {
  'lesson_id': id,
  'slug': 'lesson-$id',
  'title': title,
  'type': type,
  'kind': 'video',
  'duration_seconds': seconds,
  'progress_percentage': percent,
  'status': status,
  'index': index,
  'is_next': next,
  'locked_reason': lockedReason,
  'path_name': lockedReason == 'tier' ? 'InnerSpace path' : '',
  'prerequisite': prerequisite ?? {'required': false, 'satisfied': true},
  'access': {'allowed': lockedReason != 'tier'},
  'destination': {'type': type, 'lesson_id': id, 'slug': 'lesson-$id'},
};

Map<String, dynamic> _detailJson({bool member = true}) {
  final lessons = member
      ? [
          _lesson(1, 'Noticing the Noise', 1, status: 'completed'),
          _lesson(
            2,
            'The Space Between Thoughts',
            2,
            status: 'locked',
            lockedReason: 'tier',
          ),
          _lesson(
            3,
            'The Witnessing Mind',
            3,
            status: 'in_progress',
            seconds: 1140,
            percent: 35,
          ),
          _lesson(
            4,
            'Reflection: What I Saw',
            4,
            type: 'reflection',
            seconds: 300,
            next: true,
          ),
          _lesson(5, 'Watching Feelings', 5, seconds: 600),
          _lesson(
            6,
            'Witnessing in Daily Life',
            6,
            status: 'locked',
            lockedReason: 'prerequisite',
            prerequisite: {
              'required': true,
              'satisfied': false,
              'prerequisite_lesson_slug': 'lesson-4',
              'prerequisite_title': 'Reflection: What I Saw',
            },
          ),
        ]
      : [
          _lesson(1, 'Noticing the Noise', 1, next: true),
          _lesson(3, 'The Witnessing Mind', 2, seconds: 1140),
        ];
  return {
    ..._card(
      1,
      'Awareness Foundations',
      lessons: lessons.length,
      progress: member
          ? {
              'percent': 17,
              'status': 'in_progress',
              'lessons_done': 1,
              'lessons_total': 6,
            }
          : null,
    ),
    'description': 'Learn to watch a thought without following it.',
    'modules': [
      {
        'id': 11,
        'index': 1,
        'title': 'Arriving',
        'lessons': lessons.take(2).toList(),
      },
      {
        'id': 12,
        'index': 2,
        'title': 'The Observer',
        'lessons': lessons.skip(2).toList(),
      },
    ],
    'resume_lesson': member ? lessons[2] : lessons[0],
    'primary_action': member ? 'continue' : 'start',
  };
}

Map<String, dynamic> _progressJson({
  bool complete = false,
  Map<String, dynamic>? certificate,
}) => {
  'series': {'slug': _course, 'title': 'Awareness Foundations'},
  'percent': complete ? 100 : 60,
  'status': complete ? 'completed' : 'in_progress',
  'lessons_done': complete ? 10 : 6,
  'lessons_total': 10,
  'time_spent_seconds': complete ? 12000 : 7200,
  'time_left_seconds': complete ? 0 : 4800,
  'streak_days': 7,
  'last_activity_at': null,
  'modules': [
    {
      'index': 1,
      'title': 'Arriving',
      'lessons_done': 3,
      'lessons_total': 3,
      'percent': 100,
      'status': 'completed',
    },
    {
      'index': 2,
      'title': 'The Observer',
      'lessons_done': 2,
      'lessons_total': 5,
      'percent': 40,
      'status': 'in_progress',
    },
    {
      'index': 3,
      'title': 'Living Awake',
      'lessons_done': 0,
      'lessons_total': 2,
      'percent': 0,
      'status': 'locked',
    },
  ],
  'next_lesson': complete
      ? null
      : _lesson(7, 'The Witnessing Mind', 7, status: 'in_progress', next: true),
  'certificate': certificate ?? {'available': false, 'eligible': complete},
};

Map<String, dynamic> _teachingJson({bool withNeighbours = true}) => {
  'id': 3,
  'slug': 'lesson-3',
  'topic': 'The Witnessing Mind',
  'author': 'Dr. Baffour Jan',
  'description': 'This lesson builds on lesson 2.',
  'format': 'lecture',
  'language': 'english',
  'tier': 'general',
  'media_kind': 'video',
  'kind': 'video',
  'duration_seconds': 1140,
  'thumbnail_url': '',
  'topics': const [],
  'is_locked': false,
  'locked': false,
  'youtube_url': '',
  'media_url': 'https://cdn.example/witness.mp4',
  'saved': false,
  'share_url': '',
  'chapters': const [],
  'series_position': {
    'series_slug': _course,
    'series_title': 'Awareness Foundations',
    'index': 7,
    'total': 10,
    'module_index': 2,
    'module_title': 'The Observer',
    'module_lesson_index': 3,
    'module_lesson_count': 5,
    'previous': withNeighbours
        ? {'slug': 'lesson-2', 'title': 'The Space Between', 'index': 6}
        : null,
    'next': {'slug': 'lesson-4', 'title': 'Reflection: What I Saw', 'index': 8},
    'items': const [],
  },
  'resources': [
    {
      'id': 1,
      'title': 'Witnessing worksheet',
      'kind': 'pdf',
      'url': 'https://cdn.example/worksheet.pdf',
    },
    {
      'id': 2,
      'title': 'Further reading',
      'kind': 'link',
      'url': 'https://example.org/reading',
    },
  ],
};

/// As the server sends it: every map a `Map<String, dynamic>`.
Map<String, dynamic> _wire(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

class FakeCourses extends LessonsRepository {
  FakeCourses({
    this.member = false,
    this.complete = false,
    this.startHereRow,
    this.certificate,
  }) : super(Dio());

  final bool member;
  final bool complete;
  final Map<String, dynamic>? certificate;
  final SeriesSummary? startHereRow;

  @override
  Future<List<SeriesSummary>> series() async => _catalogue(member: member);

  @override
  Future<SeriesDetail> seriesDetail(String slug) async =>
      SeriesDetail.fromJson(_wire(_detailJson(member: member)));

  @override
  Future<CourseProgress> courseProgress(String slug) async =>
      CourseProgress.fromJson(
        _wire(_progressJson(complete: complete, certificate: certificate)),
      );

  @override
  Future<TeachingDetail> detail(String slug) async =>
      TeachingDetail.fromJson(_wire(_teachingJson()));

  @override
  Future<TeachingDetail> courseLesson(
    String courseSlug,
    String lessonSlug, {
    required bool signedIn,
  }) => detail(lessonSlug);

  @override
  Future<SeriesSummary?> startHere() async => startHereRow;

  @override
  Future<Paginated<Teaching>> library(
    LibraryQuery query, {
    int page = 1,
  }) async => const Paginated(count: 0, results: []);

  @override
  Future<(ContentLanguagePrefs?, List<FacetValue>)> contentLanguage() async =>
      (null, const <FacetValue>[]);
}

class _NoPlayback implements TeachingPlayback {
  @override
  Future<bool> play(
    BuildContext context,
    TeachingDetail detail, {
    Duration? from,
  }) async => true;
}

Widget harness({
  required Widget screen,
  required FakeCourses lessons,
  Member? member,
  List<String>? opened,
  double textScale = 1,
  Locale locale = const Locale('en'),
  TextDirection? direction,
}) {
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (_, _) => screen),
      for (final path in [
        '/lessons',
        '/lessons/series/:slug',
        '/lessons/series/:slug/progress',
        '/lessons/:slug',
        '/login',
        '/practice/certificates/:code',
      ])
        GoRoute(
          path: path,
          builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
        ),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      lessonsRepositoryProvider.overrideWithValue(lessons),
      teachingPlaybackProvider.overrideWithValue(_NoPlayback()),
      learnProgressProvider.overrideWith((ref) async => null),
      externalUrlOpenerProvider.overrideWithValue((url) async {
        opened?.add(url);
        return true;
      }),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: direction == null
            ? child!
            : Directionality(textDirection: direction, child: child!),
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

Widget _catalogueScreen() => const Scaffold(body: CourseCatalogue());

// ---------------------------------------------------------------------------
// tests
// ---------------------------------------------------------------------------

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('5.9 catalogue', () {
    testWidgets('a guest sees chips and cards with audience badges', (
      tester,
    ) async {
      phone(tester, height: 1200);
      await tester.pumpWidget(
        harness(screen: _catalogueScreen(), lessons: FakeCourses()),
      );
      await tester.pumpAndSettle();

      for (final chip in ['All', 'Awareness', 'Practice', 'Communication']) {
        expect(find.text(chip), findsOneWidget);
      }
      expect(find.text('Awareness Foundations'), findsOneWidget);
      expect(find.text('10 lessons · 2 h 40 min'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      // No progress for a guest.
      expect(find.text('60%'), findsNothing);
      expect(find.text('In progress'), findsNothing);
    });

    testWidgets('a member sees their progress on started courses', (
      tester,
    ) async {
      phone(tester, height: 1200);
      await tester.pumpWidget(
        harness(
          screen: _catalogueScreen(),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      // Not started: the audience badge, no bar.
      expect(find.text('Members'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Awareness Foundations.*60% complete')),
        findsOneWidget,
      );
    });

    testWidgets('a category chip narrows the cards; a card opens the course', (
      tester,
    ) async {
      phone(tester, height: 1200);
      await tester.pumpWidget(
        harness(screen: _catalogueScreen(), lessons: FakeCourses()),
      );
      await tester.pumpAndSettle();

      final chip = find.byKey(const ValueKey('course-chip-communication'));
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('Conscious Communication'), findsOneWidget);
      expect(find.text('Awareness Foundations'), findsNothing);

      final all = find.byKey(const ValueKey('course-chip-all'));
      await tester.ensureVisible(all);
      await tester.pumpAndSettle();
      await tester.tap(all);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Awareness Foundations'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/series/$_course'), findsOneWidget);
    });
  });

  group('routing from Learn home', () {
    testWidgets('Start here opens the course page', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeCourses(startHereRow: _catalogue().first),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('START HERE'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/series/$_course'), findsOneWidget);
    });

    testWidgets('the Courses tab is the catalogue', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(screen: const LearnHomeScreen(), lessons: FakeCourses()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('learn-tab-courses')));
      await tester.pumpAndSettle();
      expect(find.byType(CourseCatalogue), findsOneWidget);
      await tester.tap(find.text('InnerSpace Level 2'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/series/course-3'), findsOneWidget);
    });
  });

  group('5.10 series detail', () {
    testWidgets('modules group the lessons, in all five states', (
      tester,
    ) async {
      phone(tester, height: 1600);
      await tester.pumpWidget(
        harness(
          screen: const SeriesDetailScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('COURSE · AWARENESS'), findsOneWidget);
      expect(find.text('Awareness Foundations'), findsOneWidget);
      expect(
        find.text('3 modules · 6 lessons · 2 h 40 min · with Dr. Baffour Jan'),
        findsOneWidget,
      );
      expect(find.text('1 of 6'), findsOneWidget);
      expect(find.text('Continue · Lesson 3'), findsOneWidget);
      expect(find.text('Your progress'), findsOneWidget);
      expect(find.text('Download all'), findsOneWidget);

      expect(find.text('MODULE 1 · ARRIVING'), findsOneWidget);
      expect(find.text('MODULE 2 · THE OBSERVER'), findsOneWidget);
      final m1 = tester.getTopLeft(find.text('MODULE 1 · ARRIVING')).dy;
      final m2 = tester.getTopLeft(find.text('MODULE 2 · THE OBSERVER')).dy;
      final l2 = tester.getTopLeft(find.text('2 · The Space Between Thoughts'));
      final l3 = tester.getTopLeft(find.text('3 · The Witnessing Mind'));
      expect(l2.dy, inExclusiveRange(m1, m2));
      expect(l3.dy, greaterThan(m2));

      // Done, in progress, next, not started, locked, students only.
      expect(find.text('Video · 16 min · Done'), findsOneWidget);
      expect(find.text('Video · 19 min · 35%'), findsOneWidget);
      expect(find.text('Reflection · 5 min · Up next'), findsOneWidget);
      expect(find.text('Video · 10 min · Not started'), findsOneWidget);
      expect(
        find.text('Finish Reflection: What I Saw to unlock'),
        findsOneWidget,
      );
      expect(find.text('Students · InnerSpace path'), findsOneWidget);

      // Each state is spoken, not only drawn.
      expect(
        find.bySemanticsLabel(
          'Lesson 1, Noticing the Noise. Video, 16 min, Completed',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Lesson 3, The Witnessing Mind. Video, 19 min, '
          'In progress, 35 percent',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Lesson 4, .*Up next$')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Lesson 6, .*Locked\. Finish')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Lesson 2, .*Locked\. Students')),
        findsOneWidget,
      );
    });

    testWidgets('a lesson waiting on another opens the prerequisite sheet', (
      tester,
    ) async {
      phone(tester, height: 1600);
      await tester.pumpWidget(
        harness(
          screen: const SeriesDetailScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('6 · Witnessing in Daily Life'));
      await tester.pumpAndSettle();
      expect(find.text('Finish this first'), findsOneWidget);
      await tester.tap(find.text('Open Reflection: What I Saw'));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/lessons/lesson-4?course=$_course'),
        findsOneWidget,
      );
    });

    testWidgets('a students-only lesson opens its locked preview', (
      tester,
    ) async {
      phone(tester, height: 1600);
      await tester.pumpWidget(
        harness(
          screen: const SeriesDetailScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 · The Space Between Thoughts'));
      await tester.pumpAndSettle();
      // Still inside the course: JIVA lessons are found through it.
      expect(
        find.text('route:/lessons/lesson-2?course=$_course'),
        findsOneWidget,
      );
    });

    testWidgets('the primary action opens the resume lesson in the course', (
      tester,
    ) async {
      phone(tester, height: 1600);
      await tester.pumpWidget(
        harness(
          screen: const SeriesDetailScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('course-primary')));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/lessons/lesson-3?course=$_course'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a guest starts the course; download all asks them to sign in (D-124)',
      (tester) async {
        phone(tester, height: 1200);
        await tester.pumpWidget(
          harness(
            screen: const SeriesDetailScreen(slug: _course),
            lessons: FakeCourses(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Start course'), findsOneWidget);
        expect(find.text('Your progress'), findsNothing);
        expect(find.text('Video · 16 min · Up next'), findsOneWidget);
        expect(find.text('Download all'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('course-download-all')),
        );
        await tester.tap(find.byKey(const ValueKey('course-download-all')));
        await tester.pump();
        expect(find.text('Sign in to download'), findsOneWidget);
      },
    );
  });

  group('5.11 lesson in a course', () {
    testWidgets('the course bar, previous / next and resources', (
      tester,
    ) async {
      final opened = <String>[];
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(
            slug: 'lesson-3',
            courseSlug: _course,
          ),
          lessons: FakeCourses(member: true),
          member: _member,
          opened: opened,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Awareness Foundations'), findsOneWidget);
      expect(find.text('Module 2 · Lesson 7 of 10'), findsOneWidget);
      expect(find.byTooltip('Back to course'), findsOneWidget);
      expect(find.byTooltip('Your progress'), findsOneWidget);

      expect(find.text('RESOURCES'), findsOneWidget);
      expect(find.text('Witnessing worksheet'), findsOneWidget);
      expect(find.text('PDF · Opens outside the app'), findsOneWidget);
      await tester.ensureVisible(find.text('Witnessing worksheet'));
      await tester.tap(find.text('Witnessing worksheet'));
      await tester.pumpAndSettle();
      expect(opened, ['https://cdn.example/worksheet.pdf']);

      expect(find.text('Lesson 6'), findsOneWidget);
      expect(find.text('Lesson 8'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Previous lesson: The Space Between'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('course-next')));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/lessons/lesson-4?course=$_course'),
        findsOneWidget,
      );
    });

    testWidgets('without a course the page has no course bar', (tester) async {
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'lesson-3'),
          lessons: FakeCourses(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Module 2 · Lesson 7 of 10'), findsNothing);
      expect(find.byKey(const ValueKey('course-next')), findsNothing);
      // Resources belong to the teaching, course or not.
      expect(find.text('Witnessing worksheet'), findsOneWidget);
    });
  });

  group('5.12 course progress', () {
    testWidgets('the numbers, modules, next lesson and certificate rule', (
      tester,
    ) async {
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const CourseProgressScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your progress'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^60 percent complete')),
        findsOneWidget,
      );
      expect(find.text('6 of 10 lessons'), findsOneWidget);
      expect(find.text('About 1 h 20 min to go'), findsOneWidget);
      expect(find.text('2 h'), findsOneWidget);
      expect(find.text('Time spent'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Day streak'), findsOneWidget);
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('BY MODULE'), findsOneWidget);
      expect(find.text('1 · Arriving'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('2 of 5'), findsOneWidget);
      expect(find.text('Locked'), findsOneWidget);
      expect(
        find.text('Finish all 10 lessons to receive your course certificate.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Continue · Lesson 7'));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/lessons/lesson-7?course=$_course'),
        findsOneWidget,
      );
    });

    testWidgets('a finished course says so and offers no next lesson', (
      tester,
    ) async {
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const CourseProgressScreen(slug: _course),
          lessons: FakeCourses(member: true, complete: true),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text("You've finished every lesson in this course."),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('course-progress-next')), findsNothing);
    });

    testWidgets('an issued certificate opens from the card (D-168)', (
      tester,
    ) async {
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const CourseProgressScreen(slug: _course),
          lessons: FakeCourses(
            member: true,
            complete: true,
            certificate: {
              'available': true,
              'eligible': true,
              'code': 'JCF-C-2026-0419',
              'status': 'valid',
            },
          ),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your course certificate is ready.'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('course-certificate-view')),
      );
      await tester.tap(find.byKey(const ValueKey('course-certificate-view')));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/practice/certificates/JCF-C-2026-0419'),
        findsOneWidget,
      );
    });

    testWidgets('a revoked course certificate says so', (tester) async {
      phone(tester, height: 1400);
      await tester.pumpWidget(
        harness(
          screen: const CourseProgressScreen(slug: _course),
          lessons: FakeCourses(
            member: true,
            complete: true,
            certificate: {
              'available': true,
              'eligible': true,
              'code': 'JCF-C-2026-0419',
              'status': 'revoked',
            },
          ),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Your certificate for this course has been revoked.'),
        findsOneWidget,
      );
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const CourseProgressScreen(slug: _course),
          lessons: FakeCourses(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see your progress'), findsOneWidget);
    });
  });

  group('layout', () {
    final screens = <String, (Widget, double)>{
      'catalogue': (_catalogueScreen(), 568),
      'series detail': (const SeriesDetailScreen(slug: _course), 568),
      'lesson in a course': (
        const LessonDetailScreen(slug: 'lesson-3', courseSlug: _course),
        568,
      ),
      'course progress': (const CourseProgressScreen(slug: _course), 568),
    };
    for (final entry in screens.entries) {
      testWidgets('${entry.key} fits 320×568 at text scale 1.6', (
        tester,
      ) async {
        phone(tester, width: 320, height: entry.value.$2);
        await tester.pumpWidget(
          harness(
            screen: entry.value.$1,
            lessons: FakeCourses(member: true),
            member: _member,
            textScale: 1.6,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Scroll the whole page through, so every row is laid out.
        final scrollable = find.byType(Scrollable).first;
        await tester.drag(scrollable, const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the course page renders right-to-left and in German', (
      tester,
    ) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        harness(
          screen: const SeriesDetailScreen(slug: _course),
          lessons: FakeCourses(member: true),
          member: _member,
          locale: const Locale('de'),
          direction: TextDirection.rtl,
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Weiter · Lektion 3'), findsOneWidget);
    });
  });
}
