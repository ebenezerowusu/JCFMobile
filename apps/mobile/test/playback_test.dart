import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/app/shell.dart';
import 'package:jcf_mobile/core/relative_time.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/learning/learning_models.dart';
import 'package:jcf_mobile/features/learning/learning_repository.dart';
import 'package:jcf_mobile/features/lessons/learn_home_screen.dart';
import 'package:jcf_mobile/features/lessons/learn_progress_screens.dart';
import 'package:jcf_mobile/features/lessons/lesson_detail_screen.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/lessons/markdown_body.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/lessons/written_reader_screen.dart';
import 'package:jcf_mobile/features/player/audio_player_screen.dart';
import 'package:jcf_mobile/features/player/media_controller.dart';
import 'package:jcf_mobile/features/player/media_engine.dart';
import 'package:jcf_mobile/features/player/media_models.dart';
import 'package:jcf_mobile/features/player/video_player_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// fakes: no platform channel is ever touched
// ---------------------------------------------------------------------------

class FakeEngine extends MediaEngine {
  FakeEngine(this.kind);

  final MediaKind kind;
  PlayableItem? loaded;
  Duration? start;
  double speed = 1;
  bool disposed = false;

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    loaded = item;
    this.start = start;
    value = value.copyWith(
      ready: true,
      duration: Duration(seconds: item.durationSeconds ?? 0),
      position: start ?? Duration.zero,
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
  Future<void> setSpeed(double speed) async => this.speed = speed;

  void advance(Duration to) => value = value.copyWith(position: to);

  void finish() => value = value.copyWith(
    position: value.duration,
    playing: false,
    completed: true,
  );

  void caption(String text) => value = value.copyWith(captionText: text);

  @override
  Widget buildSurface() =>
      const ColoredBox(key: ValueKey('fake-surface'), color: Colors.black);

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class FakeLearning extends LearningRepository {
  FakeLearning({this.historyRows = const []}) : super(Dio());

  final List<Map<String, dynamic>> historyRows;
  final List<String> hidden = [];
  int clears = 0;

  @override
  Future<HistoryPage> history({int offset = 0, int limit = 50}) async =>
      HistoryPage.fromJson({'results': historyRows});

  @override
  Future<void> hideFromHistory(String id, {bool courseLesson = false}) async =>
      hidden.add(id);

  @override
  Future<void> clearHistory() async => clears++;
}

class FakeLessons extends LessonsRepository {
  FakeLessons(this.details) : super(Dio());

  final Map<String, Map<String, dynamic>> details;

  @override
  Future<TeachingDetail> detail(String slug) async =>
      jivaDetail(details[slug]!);

  /// Teaching progress reported: (item id, position, completed).
  final itemReports = <(String, int, bool)>[];

  @override
  Future<void> reportItemProgress(
    String itemId, {
    required int positionSeconds,
    bool completed = false,
  }) async => itemReports.add((itemId, positionSeconds, completed));

  /// (course, lesson) asked for, and lesson progress reported.
  final courseLessons = <(String, String)>[];
  final lessonReports = <(String, int, bool)>[];

  @override
  Future<TeachingDetail> courseLesson(
    String courseSlug,
    String lessonSlug, {
    required bool signedIn,
  }) async {
    courseLessons.add((courseSlug, lessonSlug));
    final detail = TeachingDetail.fromJson(details[lessonSlug]!);
    return TeachingDetail(
      teaching: detail.teaching,
      lessonId: 'lesson-uuid',
      body: detail.body,
      readMinutes: detail.readMinutes,
    );
  }

  @override
  Future<void> reportLessonProgress(
    String lessonId, {
    required int positionSeconds,
    bool completed = false,
  }) async => lessonReports.add((lessonId, positionSeconds, completed));

  @override
  Future<Paginated<Teaching>> library(
    LibraryQuery query, {
    int page = 1,
  }) async => const Paginated(count: 0, results: []);

  @override
  Future<SeriesSummary?> startHere() async => null;

  @override
  Future<List<SeriesSummary>> series() async => const [];

  @override
  Future<(ContentLanguagePrefs?, List<FacetValue>)> contentLanguage() async =>
      (null, const <FacetValue>[]);
}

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
  isStudent: true,
);

Map<String, dynamic> _series({int current = 3}) => {
  'series_slug': 'conscious-communication',
  'series_title': 'Conscious Communication',
  'index': current,
  'total': 6,
  'items': [
    for (var i = 1; i <= 6; i++)
      {
        'id': 100 + i,
        'slug': 'lesson-$i',
        'topic': 'Lesson $i',
        'kind': 'audio',
        'duration_seconds': 600,
        'thumbnail_url': '',
        'is_locked': i == 6,
      },
  ],
};

/// A teaching page as the JIVA API gives it: with its item id, where
/// progress goes.
TeachingDetail jivaDetail(Map<String, dynamic> json) =>
    TeachingDetail.fromJson(json).copyWith(itemId: 'item-${json['id']}');

Map<String, dynamic> detailJson({
  int id = 1,
  String slug = 'teaching-1',
  String title = 'A More Conscious Tomorrow',
  String kind = 'video',
  String mediaUrl = 'https://cdn.example/tomorrow.mp4',
  String captions = 'https://cdn.example/tomorrow.vtt',
  int duration = 1440,
  Map<String, dynamic>? progress,
  Map<String, dynamic>? series,
  String body = '',
  List<Map<String, dynamic>> translations = const [],
}) => {
  'id': id,
  'slug': slug,
  'topic': title,
  'author': 'Dr. Baffour Jan',
  'description': 'How greater awareness can help.',
  'format': 'lecture',
  'language': 'english',
  'tier': 'general',
  'media_kind': kind == 'audio' ? 'audio' : 'video',
  'lesson_type': kind,
  'kind': kind,
  'duration_seconds': duration,
  'thumbnail_url': '',
  'topics': const [],
  'is_locked': false,
  'locked': false,
  'youtube_url': '',
  'media_url': mediaUrl,
  'captions_url': captions,
  'saved': false,
  'share_url': '',
  'chapters': [
    {'at_seconds': 0, 'title': 'Where awareness begins'},
    {'at_seconds': 400, 'title': 'Habits we stop noticing'},
  ],
  'prerequisite': null,
  'progress': progress,
  'series_position': series,
  'body': body,
  'read_minutes': body.isEmpty ? null : 6,
  'translations': translations,
};

PlayableItem _audioItem({String slug = 'lesson-3'}) => PlayableItem(
  id: 'teaching:103',
  teachingId: 103,
  slug: slug,
  title: 'Listening Without Judgement',
  author: 'Dr. Baffour Jan',
  mediaUrl: 'https://cdn.example/listening.mp3',
  kind: MediaKind.audio,
  durationSeconds: 1080,
  seriesTitle: 'Conscious Communication',
  seriesIndex: 3,
  seriesTotal: 6,
);

class Harness {
  final engines = <FakeEngine>[];
  late final FakeLearning learning;
  late final FakeLessons lessons;
  late ProviderContainer container;

  FakeEngine get engine => engines.last;

  MediaController get controller =>
      container.read(mediaControllerProvider.notifier);

  MediaSessionState get state => container.read(mediaControllerProvider);

  Widget build({
    required GoRouter router,
    Member? member = _member,
    Map<String, Map<String, dynamic>> details = const {},
    List<Map<String, dynamic>> historyRows = const [],
    ContinueLearningPayload? progress,
    double textScale = 1,
  }) {
    learning = FakeLearning(historyRows: historyRows);
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        mediaEngineFactoryProvider.overrideWithValue((kind) {
          final engine = FakeEngine(kind);
          engines.add(engine);
          return engine;
        }),
        learningRepositoryProvider.overrideWithValue(learning),
        lessonsRepositoryProvider.overrideWithValue(
          lessons = FakeLessons(details),
        ),
        learnProgressProvider.overrideWith((ref) async => progress),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return MaterialApp.router(
            routerConfig: router,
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
          );
        },
      ),
    );
  }
}

GoRouter _router(Widget screen) => GoRouter(
  initialLocation: '/start',
  routes: [
    GoRoute(path: '/start', builder: (_, _) => screen),
    GoRoute(
      path: '/player/video',
      builder: (_, _) => const VideoPlayerScreen(),
    ),
    GoRoute(
      path: '/player/audio',
      builder: (_, _) => const AudioPlayerScreen(),
    ),
    GoRoute(
      path: '/read/:slug',
      builder: (_, state) =>
          WrittenReaderScreen(slug: state.pathParameters['slug']!),
    ),
    for (final path in ['/lessons', '/lessons/:slug', '/login'])
      GoRoute(
        path: path,
        builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
      ),
  ],
);

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Unmounts the app so the media controller's timers are cancelled.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('5.6 Video player', () {
    testWidgets('Play on a hosted video opens the player at the saved place', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const LessonDetailScreen(slug: 'teaching-1')),
          details: {
            'teaching-1': detailJson(
              progress: {
                'percent': 10,
                'position_seconds': 120,
                'completed': false,
              },
            ),
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Play A More Conscious Tomorrow'));
      await tester.pumpAndSettle();

      expect(find.byType(VideoPlayerScreen), findsOneWidget);
      expect(h.engine.kind, MediaKind.video);
      expect(h.engine.start, const Duration(seconds: 120));
      expect(h.state.playing, isTrue);
      expect(find.byKey(const ValueKey('fake-surface')), findsOneWidget);
      expect(find.text('Saves your place · Completes at 90%'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('controls: skip, speed, captions and chapters', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const VideoPlayerScreen()),
          details: {'teaching-1': detailJson()},
        ),
      );
      await h.controller.openDetail(
        TeachingDetail.fromJson(
          detailJson(id: 103, slug: 'lesson-3', series: _series()),
        ),
        from: const Duration(seconds: 60),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
      expect(find.bySemanticsLabel('Back 10 seconds'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('player-forward')));
      await tester.pump();
      expect(h.state.position, const Duration(seconds: 70));
      await tester.tap(find.byKey(const ValueKey('player-back')));
      await tester.pump();
      expect(h.state.position, const Duration(seconds: 60));

      // Speed.
      await tester.tap(find.byKey(const ValueKey('player-speed')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('speed-1.5')));
      await tester.pumpAndSettle();
      expect(h.engine.speed, 1.5);
      expect(h.state.speed, 1.5);
      expect(find.text('1.5×'), findsOneWidget);

      // Captions (D-111).
      h.engine.caption('Every breath is an invitation');
      await tester.pump();
      expect(find.text('Every breath is an invitation'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('captions-button')));
      await tester.pump();
      expect(h.state.captionsOn, isTrue);
      expect(find.text('Every breath is an invitation'), findsOneWidget);

      // A chapter tap seeks; the chapter playing is marked Now.
      await tester.tap(find.text('Habits we stop noticing'));
      await tester.pump();
      expect(h.state.position, const Duration(seconds: 400));
      expect(find.text('Now'), findsOneWidget);
      expect(
        find.bySemanticsLabel('06:40, Habits we stop noticing, playing now'),
        findsOneWidget,
      );

      expect(find.text('Next teaching'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('no captions file means no CC button', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(router: _router(const VideoPlayerScreen())),
      );
      await h.controller.openDetail(jivaDetail(detailJson(captions: '')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('captions-button')), findsNothing);
      await unmount(tester);
    });

    testWidgets('progress is posted on pause, periodically and at the end', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(router: _router(const VideoPlayerScreen())),
      );
      await h.controller.openDetail(jivaDetail(detailJson()));
      await tester.pumpAndSettle();

      h.engine.advance(const Duration(seconds: 600));
      await tester.pump(progressInterval);
      expect(h.lessons.itemReports.last, ('item-1', 600, false));

      h.engine.advance(const Duration(seconds: 720));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump();
      expect(h.state.playing, isFalse);
      expect(h.lessons.itemReports.last, ('item-1', 720, false));

      h.engine.finish();
      await tester.pump();
      expect(h.lessons.itemReports.last, ('item-1', 1440, true));
      await unmount(tester);
    });

    testWidgets('a guest plays but nothing is posted', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(router: _router(const VideoPlayerScreen()), member: null),
      );
      await h.controller.openDetail(jivaDetail(detailJson()));
      await tester.pumpAndSettle();
      h.engine.advance(const Duration(seconds: 600));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump();
      expect(h.lessons.itemReports, isEmpty);
      expect(find.text('Saves your place · Completes at 90%'), findsNothing);
      await unmount(tester);
    });
  });

  group('5.7 Audio player', () {
    testWidgets('course position, sleep timer and queue', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const AudioPlayerScreen()),
          details: {
            'lesson-4': detailJson(
              id: 104,
              slug: 'lesson-4',
              title: 'Lesson 4',
              kind: 'audio',
              mediaUrl: 'https://cdn.example/4.mp3',
              series: _series(current: 4),
            ),
          },
        ),
      );
      await h.controller.open(
        _audioItem(),
        queue: SeriesPosition.fromJson(_series())!.items,
      );
      await tester.pumpAndSettle();

      expect(find.text('NOW PLAYING'), findsOneWidget);
      expect(
        find.text('Dr. Baffour Jan · Conscious Communication · 3 of 6'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Back 15 seconds'), findsOneWidget);
      expect(find.bySemanticsLabel('Forward 15 seconds'), findsOneWidget);

      // Sleep timer: 15 minutes pauses playback.
      await tester.tap(find.byKey(const ValueKey('player-sleep')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sleep-minutes15')));
      await tester.pumpAndSettle();
      expect(h.state.sleep, SleepTimerChoice.minutes15);
      expect(find.text('Playback stops in 15 min'), findsOneWidget);
      expect(h.state.playing, isTrue);
      await tester.pump(const Duration(minutes: 15));
      expect(h.state.playing, isFalse);
      expect(h.state.sleep, SleepTimerChoice.off);

      // Queue: the current lesson is marked, a locked one cannot play,
      // another one plays.
      await tester.tap(find.byKey(const ValueKey('player-queue')));
      await tester.pumpAndSettle();
      expect(find.text('Queue'), findsWidgets);
      expect(find.text('Lesson 6'), findsOneWidget);
      await tester.tap(find.text('Lesson 4'));
      await tester.pumpAndSettle();
      expect(h.state.item?.slug, 'lesson-4');
      expect(h.engines, hasLength(2));
      expect(h.engines.first.disposed, isTrue);
      await unmount(tester);
    });

    testWidgets('"End of track" stops instead of playing the next lesson', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(router: _router(const AudioPlayerScreen())),
      );
      await h.controller.open(
        _audioItem(),
        queue: SeriesPosition.fromJson(_series())!.items,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('player-sleep')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sleep-endOfTrack')));
      await tester.pumpAndSettle();
      expect(
        find.text('Playback stops at the end of this track'),
        findsOneWidget,
      );

      h.engine.finish();
      await tester.pumpAndSettle();
      expect(h.engines, hasLength(1));
      expect(h.state.item?.slug, 'lesson-3');
      expect(h.state.sleep, SleepTimerChoice.off);
      await unmount(tester);
    });

    testWidgets('a course plays on to its next audio lesson', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const AudioPlayerScreen()),
          details: {
            'lesson-4': detailJson(
              id: 104,
              slug: 'lesson-4',
              title: 'Lesson 4',
              kind: 'audio',
              series: _series(current: 4),
            ),
          },
        ),
      );
      await h.controller.open(
        _audioItem(),
        queue: SeriesPosition.fromJson(_series())!.items,
      );
      await tester.pumpAndSettle();
      h.engine.finish();
      await tester.pumpAndSettle();
      expect(h.state.item?.title, 'Lesson 4');
      expect(h.state.item?.seriesIndex, 4);
      await unmount(tester);
    });
  });

  group('5.8 Written reader', () {
    const body =
        'Every breath is an invitation to return.\n\n'
        '> You do not have to go anywhere to begin.\n\n'
        '- **Slow** the next three breaths\n- Notice what *changes*';

    testWidgets('text size, Also in Twi, Listen and Mark as read', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const WrittenReaderScreen(slug: 'breath')),
          details: {
            'breath': detailJson(
              id: 7,
              slug: 'breath',
              title: 'The Wisdom of the Breath',
              kind: 'written',
              mediaUrl: 'https://cdn.example/breath.mp3',
              body: body,
              translations: const [
                {'slug': 'breath-twi', 'language': 'twi', 'topic': 'Ahome'},
              ],
            ),
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WRITTEN · 6 MIN READ'), findsOneWidget);
      expect(find.text('Also in Twi'), findsOneWidget);
      expect(find.byType(MarkdownBody), findsOneWidget);

      double bodySize() {
        final text = tester.widget<Text>(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                w.textSpan?.toPlainText() ==
                    'Every breath is an invitation to return.',
          ),
        );
        return text.textSpan!.style!.fontSize!;
      }

      expect(bodySize(), 17);
      await tester.tap(find.byKey(const ValueKey('reader-text-size')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reader-size-largest')));
      await tester.pumpAndSettle();
      expect(bodySize(), closeTo(17 * 1.36, 0.01));

      // Listen plays the audio under the text, with the mini player.
      await tester.tap(find.byKey(const ValueKey('reader-listen')));
      await tester.pumpAndSettle();
      expect(h.engine.kind, MediaKind.audio);
      expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('reader-mark-read')));
      await tester.pumpAndSettle();
      expect(h.lessons.itemReports.last, ('item-7', 0, true));
      expect(find.text('Marked as read'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('a course lesson is read from its course and marked there', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(
            const WrittenReaderScreen(
              slug: 'breath',
              courseSlug: 'foundations',
            ),
          ),
          details: {
            'breath': detailJson(
              slug: 'breath',
              kind: 'written',
              mediaUrl: '',
              body: body,
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(h.lessons.courseLessons.toSet(), {('foundations', 'breath')});
      expect(find.byType(MarkdownBody), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('reader-mark-read')));
      await tester.pumpAndSettle();
      expect(h.lessons.lessonReports, [('lesson-uuid', 0, true)]);
      expect(h.lessons.itemReports, isEmpty);
      expect(find.text('Marked as read'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('no translation and no audio: no link and no Listen', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const WrittenReaderScreen(slug: 'plain')),
          details: {
            'plain': detailJson(
              slug: 'plain',
              kind: 'written',
              mediaUrl: '',
              body: body,
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Also in'), findsNothing);
      expect(find.byKey(const ValueKey('reader-listen')), findsNothing);
      expect(find.byKey(const ValueKey('reader-mark-read')), findsOneWidget);
      await unmount(tester);
    });

    test('the Markdown subset parses into blocks', () {
      final blocks = parseMarkdown(
        '# Title\n\nLine one\nline two\n\n> Quote\n> more\n\n'
        '1. first\n2. second\n\n<script>x</script>',
      );
      expect(blocks[0], isA<MdHeading>());
      expect((blocks[1] as MdParagraph).text, 'Line one line two');
      expect((blocks[2] as MdQuote).text, 'Quote more');
      expect((blocks[3] as MdList).items, ['first', 'second']);
      expect((blocks[3] as MdList).ordered, isTrue);
      // HTML is only ever text.
      expect((blocks[4] as MdParagraph).text, '<script>x</script>');
    });
  });

  group('Mini player', () {
    GoRouter shellRouter() => GoRouter(
      initialLocation: '/t0',
      routes: [
        GoRoute(
          path: '/player/audio',
          builder: (_, _) => const AudioPlayerScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => HomeShell(navigationShell: shell),
          branches: [
            for (var i = 0; i < 5; i++)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/t$i',
                    builder: (_, _) => Scaffold(body: Text('tab $i')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );

    testWidgets('appears while something plays, opens the player, closes', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(h.build(router: shellRouter()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-player')), findsNothing);

      await h.controller.open(_audioItem());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);
      expect(find.text('Listening Without Judgement'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Now playing: Listening Without Judgement. Open player.',
        ),
        findsOneWidget,
      );

      // Play / pause from the mini player.
      await tester.tap(find.byKey(const ValueKey('mini-player-toggle')));
      await tester.pump();
      expect(h.state.playing, isFalse);

      // A tap opens the full player.
      await tester.tap(find.byKey(const ValueKey('mini-player-open')));
      await tester.pumpAndSettle();
      expect(find.byType(AudioPlayerScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Minimise player'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);

      // Close stops and forgets it.
      await tester.tap(find.byKey(const ValueKey('mini-player-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-player')), findsNothing);
      expect(h.engine.disposed, isTrue);
      await unmount(tester);
    });
  });

  group('5.24 Continue watching / listening', () {
    ContinueLearningPayload payload() => ContinueLearningPayload.fromJson({
      'in_progress': [
        {
          'lesson_id': 9,
          'title': 'The Witnessing Mind',
          'type': 'video',
          'kind': 'video',
          'progress_percentage': 61,
          'remaining_seconds': 720,
          'destination': {'type': 'video', 'lesson_id': 9, 'slug': 'mind'},
        },
        {
          'lesson_id': 10,
          'title': 'Listening Without Judgement',
          'type': 'video',
          'kind': 'audio',
          'progress_percentage': 40,
          'remaining_seconds': 650,
          'destination': {'type': 'video', 'lesson_id': 10, 'slug': 'listen'},
        },
      ],
    });

    testWidgets('chips filter by watching and listening; remove hides', (
      tester,
    ) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(const ContinueListScreen()),
          progress: payload(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Video · 12 min left'), findsOneWidget);
      expect(find.text('Audio · 11 min left'), findsOneWidget);

      await tester.tap(find.text('Listening'));
      await tester.pumpAndSettle();
      expect(find.text('The Witnessing Mind'), findsNothing);
      expect(find.text('Listening Without Judgement'), findsOneWidget);

      await tester.tap(find.text('Watching'));
      await tester.pumpAndSettle();
      expect(find.text('The Witnessing Mind'), findsOneWidget);
      expect(find.text('Listening Without Judgement'), findsNothing);

      await tester.tap(find.byTooltip('Remove from Continue'));
      await tester.pumpAndSettle();
      expect(h.learning.hidden, ['9']);
      expect(find.text('Nothing in progress'), findsOneWidget);
    });

    testWidgets('Learn home: See all opens Continue', (tester) async {
      phone(tester);
      final h = Harness();
      final router = GoRouter(
        initialLocation: '/lessons',
        routes: [
          GoRoute(path: '/lessons', builder: (_, _) => const LearnHomeScreen()),
          GoRoute(
            path: '/lessons/continue',
            builder: (_, _) => const ContinueListScreen(),
          ),
        ],
      );
      final p = payload();
      await tester.pumpWidget(
        h.build(
          router: router,
          progress: ContinueLearningPayload(
            summary: p.summary,
            activeCourses: p.activeCourses,
            upNextLessons: p.upNextLessons,
            fetchedAt: p.fetchedAt,
            resumeItem: p.inProgress.first,
            inProgress: p.inProgress,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Viewing and listening history'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('See All').first);
      await tester.pumpAndSettle();
      expect(find.byType(ContinueListScreen), findsOneWidget);
      expect(find.text('Video · 12 min left'), findsOneWidget);
    });
  });

  group('5.23 History', () {
    final now = DateTime.now();
    Map<String, dynamic> row(
      int id,
      String title,
      DateTime when, {
      String kind = 'video',
      int percent = 61,
      bool done = false,
    }) => {
      'lesson_id': id,
      'slug': 'h-$id',
      'title': title,
      'kind': kind,
      'progress_percentage': percent,
      'completed': done,
      'last_viewed_at': when.toIso8601String(),
    };

    List<Map<String, dynamic>> rows() => [
      row(1, 'The Witnessing Mind', now),
      row(2, 'Evening Peace', now, kind: 'audio', percent: 100, done: true),
      row(
        3,
        'Listening Without Judgement',
        now.subtract(const Duration(days: 1)),
        kind: 'audio',
        percent: 40,
      ),
      row(
        4,
        'Why We Gather on Sundays',
        now.subtract(const Duration(days: 1)),
        kind: 'written',
        percent: 100,
        done: true,
      ),
    ];

    testWidgets('grouped by day, remove one, clear all', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(HistoryScreen(now: now)),
          historyRows: rows(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('YESTERDAY'), findsOneWidget);
      expect(find.text('Video · watched 61%'), findsOneWidget);
      expect(find.text('Audio · finished'), findsOneWidget);
      expect(find.text('Audio · listened 40%'), findsOneWidget);
      expect(find.text('Written · read'), findsOneWidget);

      await tester.tap(
        find.byTooltip('Remove The Witnessing Mind from history'),
      );
      await tester.pumpAndSettle();
      expect(h.learning.hidden, ['1']);
      expect(find.text('The Witnessing Mind'), findsNothing);
      expect(find.text('Removed from history'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('history-clear-all')));
      await tester.pumpAndSettle();
      expect(
        find.text('Your course progress and finished lessons are kept.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('history-clear-confirm')));
      await tester.pumpAndSettle();
      expect(h.learning.clears, 1);
      expect(find.text('No history yet'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in (D-124)', (tester) async {
      phone(tester);
      final h = Harness();
      await tester.pumpWidget(
        h.build(router: _router(const HistoryScreen()), member: null),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign in to keep your history'), findsOneWidget);
      expect(find.byKey(const ValueKey('history-clear-all')), findsNothing);
    });

    testWidgets('relative day headings', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SizedBox(),
        ),
      );
      final t = AppLocalizations.of(tester.element(find.byType(SizedBox)))!;
      final today = DateTime(2026, 12, 4, 18);
      expect(
        relativeDay(t, 'en', DateTime(2026, 12, 4, 1), now: today),
        'Today',
      );
      expect(
        relativeDay(t, 'en', DateTime(2026, 12, 3, 23), now: today),
        'Yesterday',
      );
      expect(
        relativeDay(t, 'en', DateTime(2026, 12, 1), now: today),
        'Tuesday',
      );
      expect(
        relativeDay(t, 'en', DateTime(2026, 11, 2), now: today),
        'November 2',
      );
    });
  });

  group('layout at 320×568, text scale 1.6', () {
    final screens = <String, (Widget, Future<void> Function(Harness))>{
      'video player': (
        const VideoPlayerScreen(),
        (h) =>
            h.controller.openDetail(jivaDetail(detailJson(series: _series()))),
      ),
      'audio player': (
        const AudioPlayerScreen(),
        (h) => h.controller.open(
          _audioItem(),
          queue: SeriesPosition.fromJson(_series())!.items,
        ),
      ),
      'reader': (
        const WrittenReaderScreen(slug: 'breath'),
        (h) => h.controller.open(_audioItem()),
      ),
      'continue': (const ContinueListScreen(), (h) async {}),
      'history': (const HistoryScreen(), (h) async {}),
    };
    for (final entry in screens.entries) {
      testWidgets('${entry.key} fits', (tester) async {
        phone(tester, width: 320, height: 568);
        final h = Harness();
        await tester.pumpWidget(
          h.build(
            router: _router(entry.value.$1),
            textScale: 1.6,
            details: {
              'breath': detailJson(
                slug: 'breath',
                kind: 'written',
                title: 'The Wisdom of the Breath',
                mediaUrl: 'https://cdn.example/b.mp3',
                body: 'Every breath is an invitation.\n\n> Begin here.',
                translations: const [
                  {'slug': 'b-twi', 'language': 'twi', 'topic': 'Ahome'},
                ],
              ),
            },
            historyRows: [
              {
                'lesson_id': 1,
                'slug': 'a',
                'title': 'A very long teaching title that needs to wrap',
                'kind': 'audio',
                'progress_percentage': 40,
                'last_viewed_at': DateTime.now().toIso8601String(),
              },
            ],
            progress: ContinueLearningPayload.fromJson({
              'in_progress': [
                {
                  'lesson_id': 9,
                  'title': 'A very long teaching title that needs to wrap',
                  'type': 'video',
                  'kind': 'video',
                  'progress_percentage': 61,
                  'remaining_seconds': 720,
                  'destination': {'type': 'video', 'lesson_id': 9},
                },
              ],
            }),
          ),
        );
        await entry.value.$2(h);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('the shell with the mini player fits', (tester) async {
      phone(tester, width: 320, height: 568);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: GoRouter(
            initialLocation: '/t0',
            routes: [
              StatefulShellRoute.indexedStack(
                builder: (context, state, shell) =>
                    HomeShell(navigationShell: shell),
                branches: [
                  for (var i = 0; i < 5; i++)
                    StatefulShellBranch(
                      routes: [
                        GoRoute(
                          path: '/t$i',
                          builder: (_, _) => Scaffold(body: Text('tab $i')),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
          textScale: 1.6,
        ),
      );
      await h.controller.open(_audioItem());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('the video player is right-to-left safe', (tester) async {
      phone(tester, width: 320, height: 568);
      final h = Harness();
      await tester.pumpWidget(
        h.build(
          router: _router(
            const Directionality(
              textDirection: TextDirection.rtl,
              child: VideoPlayerScreen(),
            ),
          ),
          textScale: 1.6,
        ),
      );
      await h.controller.openDetail(jivaDetail(detailJson()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}
