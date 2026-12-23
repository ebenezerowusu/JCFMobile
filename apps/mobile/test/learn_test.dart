import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/learning/learning_models.dart';
import 'package:jcf_mobile/features/lessons/content_language_screen.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart';
import 'package:jcf_mobile/features/lessons/learn_search_screen.dart';
import 'package:jcf_mobile/features/lessons/learn_widgets.dart';
import 'package:jcf_mobile/features/lessons/lesson_detail_screen.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/lessons/library_view.dart';
import 'package:jcf_mobile/features/lessons/prerequisite_sheet.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/lessons/teaching_playback.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/music/music_repository.dart';
import 'package:jcf_mobile/features/search/search_repository.dart';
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

Teaching teaching(
  int id,
  String title, {
  String kind = 'video',
  int? seconds = 1476,
  String language = 'english',
  bool locked = false,
  String author = 'Dr. Baffour Jan',
}) => Teaching(
  id: id,
  slug: 'teaching-$id',
  topic: title,
  author: author,
  format: 'lecture',
  language: language,
  tier: locked ? 'premium' : 'general',
  mediaKind: kind == 'audio' ? 'audio' : 'video',
  isLocked: locked,
  durationSeconds: seconds,
  kind: kind,
  pathName: locked ? 'InnerSpace path' : '',
  topics: const [TopicRef(slug: 'awareness', name: 'Awareness')],
);

final _library = [
  teaching(1, 'A More Conscious Tomorrow'),
  teaching(2, 'Listening Without Judgement', kind: 'audio', seconds: 1082),
  teaching(3, 'The Observer Within', seconds: 1870, locked: true),
  teaching(
    4,
    'Why We Gather on Sundays',
    kind: 'written',
    seconds: 360,
    language: 'twi',
  ),
];

class FakeLessons extends LessonsRepository {
  FakeLessons({
    this.items,
    this.detailJson,
    this.startHereSeries,
    this.storedLanguages,
  }) : super(Dio());

  final List<Teaching>? items;
  final Map<String, dynamic>? detailJson;
  final SeriesSummary? startHereSeries;
  final ContentLanguagePrefs? storedLanguages;

  final List<LibraryQuery> queries = [];
  final List<LibraryQuery> counted = [];
  final List<(String, bool)> saves = [];
  final List<ContentLanguagePrefs> savedLanguages = [];

  List<Teaching> _filter(LibraryQuery q) {
    var rows = items ?? _library;
    if (q.kinds.isNotEmpty) {
      rows = rows.where((t) => q.kinds.contains(t.kind)).toList();
    }
    if (q.languages.isNotEmpty) {
      rows = rows.where((t) => q.languages.contains(t.language)).toList();
    }
    if (q.lengths.contains('long')) {
      rows = rows.where((t) => (t.durationSeconds ?? 0) > 1800).toList();
    }
    if (q.search.isNotEmpty) {
      rows = rows
          .where((t) => t.topic.toLowerCase().contains(q.search.toLowerCase()))
          .toList();
    }
    if (q.sort == LibrarySort.shortest) {
      rows = [...rows]
        ..sort((a, b) => (a.durationSeconds ?? 0) - (b.durationSeconds ?? 0));
    }
    return rows;
  }

  @override
  Future<Paginated<Teaching>> library(
    LibraryQuery query, {
    int page = 1,
  }) async {
    queries.add(query);
    final rows = _filter(query);
    return Paginated(count: rows.length, results: rows);
  }

  @override
  Future<int> count(LibraryQuery query) async {
    counted.add(query);
    return _filter(query).length;
  }

  @override
  Future<TeachingFacets> facets() async => const TeachingFacets(
    total: 4,
    topics: [FacetValue(value: 'awareness', label: 'Awareness', count: 3)],
    languages: [
      FacetValue(value: 'english', label: 'English', count: 3),
      FacetValue(value: 'twi', label: 'Twi', count: 1),
    ],
  );

  @override
  Future<TeachingDetail> detail(String slug) async => TeachingDetail.fromJson(
    detailJson ?? _detailJson(),
  ).copyWith(itemId: 'item-1');

  @override
  Future<bool> setSaved(String itemId, {required bool saved}) async {
    saves.add((itemId, saved));
    return saved;
  }

  @override
  Future<List<SeriesSummary>> series() async => [
    const SeriesSummary(
      id: '5',
      slug: 'foundations',
      title: 'Foundations of Conscious Living',
      teachingCount: 8,
      totalDurationSeconds: 7200,
      progress: CourseProgressSummary(
        percent: 38,
        status: 'in_progress',
        lessonsDone: 3,
        lessonsTotal: 8,
      ),
    ),
  ];

  @override
  Future<SeriesSummary?> startHere() async => startHereSeries;

  @override
  Future<(ContentLanguagePrefs?, List<FacetValue>)> contentLanguage() async {
    const available = [
      FacetValue(value: 'english', label: 'English', count: 142),
      FacetValue(value: 'twi', label: 'Twi', count: 38),
    ];
    return (storedLanguages?.copyWith(available: available), available);
  }

  @override
  Future<void> saveContentLanguage(ContentLanguagePrefs prefs) async {
    savedLanguages.add(prefs);
  }
}

Map<String, dynamic> _detailJson({
  bool locked = false,
  bool youtubeOnly = false,
  String reason = 'tier',
  Map<String, dynamic>? prerequisite,
  bool saved = false,
}) => {
  'id': 1,
  'slug': 'teaching-1',
  'topic': locked ? 'The Observer Within' : 'A More Conscious Tomorrow',
  'author': 'Dr. Baffour Jan',
  'description': 'How greater awareness in ordinary moments can help.',
  'format': 'lecture',
  'language': 'english',
  'tier': locked ? 'premium' : 'general',
  'media_kind': 'video',
  'kind': 'video',
  'duration_seconds': 1440,
  'thumbnail_url': '',
  'topics': [
    {'slug': 'awareness', 'name': 'Awareness'},
  ],
  'is_locked': locked,
  'locked': locked,
  if (!locked) ...{
    'youtube_url': youtubeOnly ? 'https://youtu.be/abc' : '',
    'media_url': youtubeOnly ? '' : 'https://cdn.example/tomorrow.mp4',
    'saved': saved,
    'share_url': 'https://jcf.example/teachings/teaching-1',
    'chapters': [
      {'at_seconds': 0, 'title': 'Where awareness begins'},
      {'at_seconds': 400, 'title': 'Habits we stop noticing'},
    ],
    'prerequisite': prerequisite,
  },
  if (locked)
    'access': {
      'allowed': false,
      'reason': reason,
      'path_name': 'InnerSpace path',
      'level_name': 'InnerSpace Level 2',
      'about_url': 'https://jcf.example/innerspace',
    },
};

class FakePlayback implements TeachingPlayback {
  final List<Duration?> plays = [];

  @override
  Future<bool> play(
    BuildContext context,
    TeachingDetail detail, {
    Duration? from,
  }) async {
    plays.add(from);
    return true;
  }
}

LessonSummary _resume() => LessonSummary.fromJson({
  'lesson_id': 9,
  'title': 'The Witnessing Mind',
  'type': 'video',
  'status': 'in_progress',
  'progress_percentage': 61,
  'remaining_seconds': 720,
  'destination': {'type': 'video', 'lesson_id': 9, 'slug': 'witnessing-mind'},
});

Widget harness({
  required Widget screen,
  required FakeLessons lessons,
  Member? member,
  FakePlayback? playback,
  ContinueLearningPayload? progress,
  double textScale = 1,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (_, _) => screen),
      GoRoute(
        path: '/lessons/library',
        builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
      ),
      for (final path in [
        '/lessons',
        '/lessons/search',
        '/lessons/languages',
        '/lessons/series/:slug',
        '/lessons/:slug',
        '/login',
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
      teachingPlaybackProvider.overrideWithValue(playback ?? FakePlayback()),
      learnProgressProvider.overrideWith((ref) async => progress),
      popularSearchesProvider.overrideWith(
        (ref) async => const ['breathing practice for sleep', 'healing'],
      ),
      musicHomeProvider.overrideWith((ref) async => const MusicHome()),
      tracksProvider.overrideWith((ref, query) async => const <Track>[]),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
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

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

ContinueLearningPayload _progress() => ContinueLearningPayload(
  summary: const LearningSummary(),
  activeCourses: LearningPage(
    results: [
      ActiveCourse.fromJson({
        'course_id': 5,
        'title': 'Foundations of Conscious Living',
        'status': 'in_progress',
        'total_lessons': 8,
        'completed_lessons': 3,
        'progress_percentage': 38,
      }),
    ],
  ),
  upNextLessons: const LearningPage(),
  fetchedAt: DateTime(2026, 12, 4),
  resumeItem: _resume(),
);

const _startHere = SeriesSummary(
  id: '5',
  slug: 'foundations',
  title: 'Foundations of Conscious Living',
  teachingCount: 8,
  totalDurationSeconds: 7200,
);

// ---------------------------------------------------------------------------
// tests
// ---------------------------------------------------------------------------

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('5.1 Learn home', () {
    testWidgets('a guest gets Start here and new teachings, no continue card', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeLessons(startHereSeries: _startHere),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Learn'), findsOneWidget);
      for (final tab in ['For you', 'Teachings', 'Courses', 'Music & chants']) {
        expect(find.text(tab), findsOneWidget);
      }
      expect(find.text('CONTINUE WATCHING'), findsNothing);
      expect(find.text('Keep your place'), findsOneWidget);
      expect(find.text('START HERE'), findsOneWidget);
      expect(find.text('Foundations of Conscious Living'), findsOneWidget);
      expect(find.text('8 lessons · About 2 hours · Free'), findsOneWidget);
      expect(find.text('New teachings'), findsOneWidget);
      expect(find.text('A More Conscious Tomorrow'), findsOneWidget);
      expect(find.text('Video · English'), findsWidgets);
    });

    testWidgets('a member sees continue watching and course progress', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeLessons(startHereSeries: _startHere),
          member: _member,
          progress: _progress(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CONTINUE WATCHING'), findsOneWidget);
      expect(find.text('The Witnessing Mind'), findsOneWidget);
      expect(find.text('12 min left'), findsOneWidget);
      expect(find.text('Keep your place'), findsNothing);

      await tester.tap(find.text('The Witnessing Mind'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/witnessing-mind'), findsOneWidget);
    });

    testWidgets('Courses lists courses with progress; Music is coming soon', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeLessons(),
          member: _member,
          progress: _progress(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('learn-tab-courses')),
      );
      await tester.tap(find.byKey(const ValueKey('learn-tab-courses')));
      await tester.pumpAndSettle();
      expect(find.text('Foundations of Conscious Living'), findsOneWidget);
      // The card carries the member's progress.
      expect(find.text('38%'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      await tester.tap(find.text('Foundations of Conscious Living'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/series/foundations'), findsOneWidget);
    });

    testWidgets('Music & chants opens the music library (5.15)', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(screen: const LearnHomeScreen(), lessons: FakeLessons()),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('learn-tab-music')));
      await tester.tap(find.byKey(const ValueKey('learn-tab-music')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('music-library')), findsOneWidget);
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('the language chip shows the chosen language and opens 5.27', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeLessons(
            storedLanguages: const ContentLanguagePrefs(languages: ['twi']),
          ),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TW'), findsOneWidget);
      expect(find.bySemanticsLabel('Teaching languages: Twi'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('learn-language-chip')));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/languages'), findsOneWidget);
    });
  });

  group('5.2 Library', () {
    testWidgets('format chips narrow the list and the count follows', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: lessons,
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4 teachings'), findsOneWidget);
      expect(find.text('Students · InnerSpace path'), findsOneWidget);
      expect(find.text('Video · English · Dr. Baffour Jan'), findsWidgets);
      // A written piece shows minutes, not a clock.
      expect(find.text('6 min'), findsOneWidget);

      await tester.tap(find.text('Audio'));
      await tester.pumpAndSettle();
      expect(lessons.queries.last.kinds, {'audio'});
      expect(find.text('1 teaching'), findsOneWidget);
      expect(find.text('Listening Without Judgement'), findsOneWidget);
      expect(find.text('A More Conscious Tomorrow'), findsNothing);
    });

    testWidgets('sort sends the chosen ordering', (tester) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: lessons,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Sort: Newest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shortest'));
      await tester.pumpAndSettle();
      expect(lessons.queries.last.sort, LibrarySort.shortest);
      expect(lessons.queries.last.toParams()['sort'], 'SHORTEST');
      expect(find.text('Shortest'), findsOneWidget);
    });

    testWidgets('the teaching languages are the starting language filter', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons(
        storedLanguages: const ContentLanguagePrefs(
          languages: ['twi'],
          fallbackEnglish: false,
        ),
      );
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: lessons,
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(lessons.queries.last.languages, {'twi'});
      expect(find.text('1 teaching'), findsOneWidget);
      // The filter button counts it.
      expect(find.text('Filters (1)'), findsOneWidget);
    });
  });

  group('5.4 Filters sheet', () {
    testWidgets('Show n teachings counts the draft; applying reloads', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: lessons,
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('library-filters')));
      await tester.tap(find.byKey(const ValueKey('library-filters')));
      await tester.pumpAndSettle();
      expect(find.text('Filter teachings'), findsOneWidget);
      expect(find.text('Show 4 teachings'), findsOneWidget);
      // Downloaded only answers from the device (design 5.20).
      expect(find.text('Downloaded only'), findsOneWidget);
      expect(
        find.text('Only what is on this device; works without internet'),
        findsOneWidget,
      );

      await tester.tap(find.text('Over 30 min'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(lessons.counted.last.lengths, {'long'});
      expect(find.text('Show 1 teaching'), findsOneWidget);

      await tester.tap(find.text('Show 1 teaching'));
      await tester.pumpAndSettle();
      expect(lessons.queries.last.lengths, {'long'});
      expect(find.text('Filters (1)'), findsOneWidget);
      expect(find.text('The Observer Within'), findsOneWidget);
    });

    testWidgets('no match disables the button; Clear all resets the draft', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons(
        items: [teaching(1, 'Short one', seconds: 60)],
      );
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: lessons,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('library-filters')));
      await tester.tap(find.byKey(const ValueKey('library-filters')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Over 30 min'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('No teachings match'), findsOneWidget);
      await tester.tap(find.text('Clear all'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Show 1 teaching'), findsOneWidget);
    });
  });

  group('5.3 Learn search', () {
    testWidgets('highlights the match and suggests completions', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons(
        items: [
          teaching(1, 'Returning to the Breath', kind: 'audio', seconds: 840),
          teaching(2, 'Breath as an Anchor'),
        ],
      );
      await tester.pumpWidget(
        harness(
          screen: const LearnSearchScreen(),
          lessons: lessons,
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'breath');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(lessons.queries.last.search, 'breath');
      expect(find.text('TEACHINGS · 2'), findsOneWidget);
      expect(find.text('Audio · 14 min · Dr. Baffour Jan'), findsOneWidget);
      // Suggestion from popular searches, typed part in bold.
      expect(
        find.textContaining('breathing practice for sleep', findRichText: true),
        findsOneWidget,
      );

      final highlighted = tester.widgetList<HighlightedText>(
        find.byType(HighlightedText),
      );
      expect(highlighted.length, 2);
      final parts = HighlightedText.split('Returning to the Breath', 'breath');
      expect(parts, [('Returning to the ', false), ('Breath', true)]);
    });

    testWidgets(
      'locked items show with their path only to a signed-in reader',
      (tester) async {
        phone(tester);
        final items = [
          teaching(1, 'The Observer Within', locked: true),
          teaching(2, 'Observing the Breath'),
        ];
        await tester.pumpWidget(
          harness(
            screen: const LearnSearchScreen(),
            lessons: FakeLessons(items: items),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'observ');
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(find.text('TEACHINGS · 1'), findsOneWidget);
        expect(find.text('Students · InnerSpace path'), findsNothing);

        await tester.pumpWidget(Container());
        await tester.pumpWidget(
          harness(
            screen: const LearnSearchScreen(),
            lessons: FakeLessons(items: items),
            member: _member,
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'observ');
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(find.text('TEACHINGS · 2'), findsOneWidget);
        expect(find.text('Students · InnerSpace path'), findsOneWidget);
      },
    );
  });

  group('5.5 Teaching detail', () {
    testWidgets('action row, chapters and play go through the seam', (
      tester,
    ) async {
      phone(tester);
      final playback = FakePlayback();
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: lessons,
          member: _member,
          playback: playback,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Awareness'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('A More Conscious Tomorrow'), findsOneWidget);
      expect(
        find.text('Dr. Baffour Jan · Video · 24 min · English'),
        findsOneWidget,
      );
      for (final label in ['Download', 'Save', 'Share', 'English']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('CHAPTERS'), findsOneWidget);
      expect(find.text('06:40'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Play A More Conscious Tomorrow'));
      await tester.pumpAndSettle();
      expect(playback.plays, [null]);

      await tester.tap(find.text('Habits we stop noticing'));
      await tester.pumpAndSettle();
      expect(playback.plays.last, const Duration(seconds: 400));

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(lessons.saves, [('item-1', true)]);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Saved to your library'), findsOneWidget);

      // This teaching has no download offer: the reader is told so.
      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(find.text("This can't be downloaded"), findsOneWidget);
    });

    testWidgets('a teaching finished earlier reads Completed', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(
            detailJson: {
              ..._detailJson(),
              'progress': {'percent': 100, 'completed': true},
            },
          ),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Completed'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Mark as complete'), findsNothing);
    });

    testWidgets('a guest is asked to sign in to save', (tester) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: lessons,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to save teachings'), findsOneWidget);
      expect(lessons.saves, isEmpty);
    });

    testWidgets('an unmet prerequisite opens the 5.14 sheet instead of playing', (
      tester,
    ) async {
      phone(tester);
      final playback = FakePlayback();
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(
            detailJson: _detailJson(
              prerequisite: {
                'required': true,
                'satisfied': false,
                'prerequisite_lesson_slug': 'reflection-what-i-saw',
                'prerequisite_title': 'Reflection: What I Saw',
                'prerequisite_lesson_type': 'reflection',
                'prerequisite_duration_seconds': 300,
                'prerequisite_status': 'not_started',
              },
            ),
          ),
          member: _member,
          playback: playback,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Play A More Conscious Tomorrow'));
      await tester.pumpAndSettle();

      expect(playback.plays, isEmpty);
      expect(find.text('Finish this first'), findsOneWidget);
      expect(
        find.text(
          'Complete Reflection: What I Saw to unlock A More Conscious Tomorrow.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Reflection · 5 min · Not started'), findsOneWidget);
      await tester.tap(find.text('Open Reflection: What I Saw'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/reflection-what-i-saw'), findsOneWidget);
    });
  });

  group('5.13 Locked preview', () {
    testWidgets('a member is told about the path, not asked to sign in', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(detailJson: _detailJson(locked: true)),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Students · InnerSpace Level 2'), findsOneWidget);
      expect(find.text('The Observer Within'), findsOneWidget);
      expect(find.text('Video · 24 min · Dr. Baffour Jan'), findsOneWidget);
      expect(find.text('Part of the student path'), findsOneWidget);
      expect(find.text('About the InnerSpace path'), findsOneWidget);
      expect(find.text('Sign In'), findsNothing);
      await tester.tap(find.text('See similar free teachings'));
      await tester.pumpAndSettle();
      expect(
        find.text('route:/lessons/library?free=1&topic=awareness'),
        findsOneWidget,
      );
    });

    testWidgets('a guest is offered sign-in', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(
            detailJson: _detailJson(locked: true, reason: 'sign_in'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('About the InnerSpace path'), findsNothing);
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('route:/login'), findsOneWidget);
    });
  });

  group('5.14 Prerequisite sheet', () {
    testWidgets('names both lessons and can be dismissed', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showPrerequisiteSheet(
                    context,
                    lessonTitle: 'Witnessing in Daily Life',
                    prerequisite: const PrerequisiteInfo(
                      title: 'Reflection: What I Saw',
                      slug: 'what-i-saw',
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          lessons: FakeLessons(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Complete Reflection: What I Saw to unlock Witnessing in Daily Life.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Finish this first'), findsNothing);
    });
  });

  group('5.27 Content language', () {
    testWidgets('lists languages with counts and saves for a member', (
      tester,
    ) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(
          screen: const ContentLanguageScreen(),
          lessons: lessons,
          member: _member,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teaching languages'), findsOneWidget);
      expect(find.text('English'), findsWidgets);
      expect(find.text('142 teachings'), findsOneWidget);
      expect(find.text('Twi'), findsOneWidget);
      expect(find.text('38 teachings'), findsOneWidget);
      expect(find.text('Fall back to English'), findsOneWidget);

      await tester.tap(find.text('English').last);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(lessons.savedLanguages.single.languages, ['twi']);
      expect(lessons.savedLanguages.single.fallbackEnglish, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('learn.content_languages'), ['twi']);
    });

    testWidgets('a guest keeps the choice on the device only', (tester) async {
      phone(tester);
      final lessons = FakeLessons();
      await tester.pumpWidget(
        harness(screen: const ContentLanguageScreen(), lessons: lessons),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Twi'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(lessons.savedLanguages, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('learn.content_languages'), ['english']);
    });

    testWidgets('Save is off with nothing chosen', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(screen: const ContentLanguageScreen(), lessons: FakeLessons()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Twi'));
      await tester.tap(find.text('English').last);
      await tester.pump();
      expect(find.text('Choose at least one language.'), findsOneWidget);
    });
  });

  group('D-121 YouTube-only', () {
    testWidgets('says "Opens YouTube" instead of offering the player', (
      tester,
    ) async {
      phone(tester);
      final playback = FakePlayback();
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(detailJson: _detailJson(youtubeOnly: true)),
          member: _member,
          playback: playback,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Opens YouTube'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Play A More Conscious Tomorrow on YouTube'),
        findsOneWidget,
      );
      await tester.tap(find.text('Opens YouTube'));
      await tester.pumpAndSettle();
      expect(playback.plays, [null]);
    });

    testWidgets('a hosted teaching has no YouTube label', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LessonDetailScreen(slug: 'teaching-1'),
          lessons: FakeLessons(),
          member: _member,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Opens YouTube'), findsNothing);
      expect(
        find.bySemanticsLabel('Play A More Conscious Tomorrow'),
        findsOneWidget,
      );
    });
  });

  group('playback seam', () {
    test('a YouTube link opens at the chapter time', () {
      expect(
        youtubeAt(
          'https://www.youtube.com/watch?v=abc',
          const Duration(seconds: 400),
        ),
        'https://www.youtube.com/watch?v=abc&t=400s',
      );
      expect(youtubeAt('https://youtu.be/abc', null), 'https://youtu.be/abc');
    });
  });

  group('layout', () {
    final screens = <String, Widget Function()>{
      'learn home': () => const LearnHomeScreen(),
      'library': () => const LibraryScreen(),
      'search': () => const LearnSearchScreen(),
      'detail': () => const LessonDetailScreen(slug: 'teaching-1'),
      'locked': () => const LessonDetailScreen(slug: 'locked'),
      'languages': () => const ContentLanguageScreen(),
    };
    for (final entry in screens.entries) {
      testWidgets('${entry.key} fits 320×568 at text scale 1.6', (
        tester,
      ) async {
        phone(tester, width: 320, height: 568);
        await tester.pumpWidget(
          harness(
            screen: entry.value(),
            lessons: FakeLessons(
              startHereSeries: _startHere,
              detailJson: entry.key == 'locked'
                  ? _detailJson(locked: true)
                  : null,
            ),
            member: _member,
            progress: _progress(),
            textScale: 1.6,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the library fits right-to-left', (tester) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        harness(
          screen: const Directionality(
            textDirection: TextDirection.rtl,
            child: LibraryScreen(),
          ),
          lessons: FakeLessons(),
          member: _member,
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the filters sheet fits at large text', (tester) async {
      phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        harness(
          screen: const Scaffold(body: LibraryView()),
          lessons: FakeLessons(),
          member: _member,
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('library-filters')));
      await tester.tap(find.byKey(const ValueKey('library-filters')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Filter teachings'), findsOneWidget);
    });

    testWidgets('Learn home speaks French', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        harness(
          screen: const LearnHomeScreen(),
          lessons: FakeLessons(startHereSeries: _startHere),
          locale: const Locale('fr'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pour vous'), findsOneWidget);
      expect(find.text('Nouveaux enseignements'), findsOneWidget);
    });
  });
}
