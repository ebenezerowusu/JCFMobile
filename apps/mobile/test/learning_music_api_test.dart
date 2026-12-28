import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/learning/learning_models.dart';
import 'package:jcf_mobile/features/learning/learning_repository.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/music/music_models.dart';
import 'package:jcf_mobile/features/music/music_repository.dart';
import 'package:jcf_mobile/features/wallpapers/wallpapers_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// My learning (`me/learning…`), Music & chants (`music/…`), wallpapers and
/// the media kit read the JIVA API. These check the paths called and how
/// JIVA's answers read in the app's models.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, Object> routes;
  final calls = <String>[];
  final queries = <String, Map<String, dynamic>>{};
  final bodies = <String, Object?>{};
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
    queries[key] = options.queryParameters;
    bodies[key] = options.data;
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('', 204);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
      ..httpClientAdapter = adapter;

const _lessonId = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';
const _itemId = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e32';

Map<String, dynamic> _entry({
  String kind = 'ITEM',
  String id = _itemId,
  String slug = 'a-talk',
  String? course,
  String? mediaKind = 'VIDEO',
  int position = 300,
  bool completed = false,
  bool locked = false,
}) => {
  'kind': kind,
  'id': id,
  'slug': slug,
  'title': slug.toUpperCase(),
  'summary': '',
  'channel': course == null ? 'MASTER' : null,
  'course': course == null ? null : {'slug': course, 'title': 'Path'},
  'media_kind': mediaKind,
  'thumbnail': 'https://img.example/$slug.jpg',
  'duration_sec': 900,
  'position_sec': position,
  'completed': completed,
  'locked': locked,
  'last_viewed_at': '2026-12-28T09:00:00Z',
};

Map<String, dynamic> _hub() => {
  'summary': {
    'completed_lessons': 2,
    'completed_items': 1,
    'completed_courses': 0,
    'active_courses': 1,
    'streak_days': 4,
    'total_seconds': 3600,
  },
  'resume': _entry(),
  'in_progress': [
    _entry(),
    _entry(
      kind: 'LESSON',
      id: _lessonId,
      slug: 'the-breath',
      course: 'path',
      mediaKind: 'AUDIO',
    ),
  ],
  'courses': [
    {
      'id': 'c1',
      'slug': 'path',
      'title': 'Path',
      'subtitle': 'Begin here',
      'cover_image': null,
      'lesson_count': 4,
      'completed_count': 1,
      'status': 'IN_PROGRESS',
      'locked': false,
      'current_lesson': _entry(
        kind: 'LESSON',
        id: _lessonId,
        slug: 'the-breath',
        course: 'path',
      ),
      'last_viewed_at': '2026-12-28T09:00:00Z',
    },
  ],
  'up_next': [
    _entry(kind: 'LESSON', id: _lessonId, slug: 'the-breath', course: 'path'),
  ],
  'recommended': [
    {
      'id': 'c2',
      'slug': 'inner-light',
      'title': 'Inner Light',
      'subtitle': '',
      'cover_image': null,
      'lesson_count': 6,
      'locked': true,
    },
  ],
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('my learning', () {
    test('the hub reads teachings and lessons together', () async {
      final adapter = _FakeAdapter({'GET me/learning': _hub()});
      final repo = LearningRepository(_dio(adapter));
      final hub = await repo.hub(
        filter: const LearningFilter(
          status: 'in_progress',
          contentType: 'audio',
        ),
      );
      expect(adapter.queries['GET me/learning'], {
        'status': 'IN_PROGRESS',
        'kind': 'AUDIO',
      });
      expect(hub.summary.completedLessons, 3);
      expect(hub.summary.currentStreakDays, 4);
      expect(hub.summary.totalLearningSeconds, 3600);
      expect(hub.resumeItem?.destination.route, '/lessons/a-talk');
      final lesson = hub.inProgress[1];
      expect(lesson.lessonId, _lessonId);
      expect(lesson.mediaKind, 'audio');
      expect(lesson.courseTitle, 'Path');
      expect(lesson.destination.route, '/lessons/the-breath?course=path');
      expect(lesson.progressPercentage, 33);
      expect(lesson.remainingSeconds, 600);
      final course = hub.activeCourses.results.single;
      expect(course.status, CourseProgressStatus.inProgress);
      expect(course.progressPercentage, 25);
      expect(course.currentLessonId, _lessonId);
      expect(course.destination.slug, 'path');
      expect(hub.activeCourses.hasMore, isFalse);
      expect(hub.upNextLessons.results.single.destination.slug, 'the-breath');
      expect(hub.recommendations.single.accessLevel, 'premium');
    });

    test('a type JIVA has no lessons of finds none; paging ends', () async {
      final adapter = _FakeAdapter({'GET me/learning': _hub()});
      final repo = LearningRepository(_dio(adapter));
      final hub = await repo.hub(
        filter: const LearningFilter(contentType: 'practice'),
      );
      expect(adapter.queries['GET me/learning'], isEmpty);
      expect(hub.upNextLessons.results, isEmpty);
      final next = await repo.hub(lessonCursor: 'x');
      expect(next.upNextLessons.results, isEmpty);
      expect(adapter.calls, ['GET me/learning']);
    });

    test('the unfiltered hub is cached and read back', () async {
      final adapter = _FakeAdapter({'GET me/learning': _hub()});
      final repo = LearningRepository(_dio(adapter));
      await repo.hub();
      final cached = await repo.cached();
      expect(cached?.payload.inProgress, hasLength(2));
      await repo.clearCache();
      expect(await repo.cached(), isNull);
    });

    test('history, taking one out and clearing', () async {
      final adapter = _FakeAdapter({
        'GET me/learning/history': {
          'items': [
            _entry(position: 900, completed: true),
            _entry(
              kind: 'LESSON',
              id: _lessonId,
              slug: 'the-breath',
              course: 'path',
            ),
          ],
          'next_offset': 2,
        },
        'POST me/learning/history/clear': {'hidden': 2},
      });
      final repo = LearningRepository(_dio(adapter));
      final page = await repo.history(limit: 2);
      expect(adapter.queries['GET me/learning/history'], {
        'offset': '0',
        'limit': '2',
      });
      expect(page.nextOffset, 2);
      expect(page.results.first.completed, isTrue);
      expect(page.results.first.progressPercentage, 100);
      expect(page.results.first.isCourseLesson, isFalse);
      expect(page.results.last.courseSlug, 'path');
      expect(page.results.last.kind, 'video');

      await repo.hideFromHistory(_itemId);
      await repo.hideFromHistory(_lessonId, courseLesson: true);
      await repo.clearHistory();
      expect(adapter.calls.skip(1), [
        'DELETE me/learning/history/items/$_itemId',
        'DELETE me/learning/history/lessons/$_lessonId',
        'POST me/learning/history/clear',
      ]);
    });

    test('the Continue Learning summary reads from the hub', () async {
      final adapter = _FakeAdapter({'GET me/learning': _hub()});
      final summary = await LessonsRepository(_dio(adapter)).continueLearning();
      expect(summary.activeSeries, 1);
      expect(summary.lessonsCompleted, 3);
      final series = summary.series.single;
      expect(
        (series.slug, series.percent, series.currentLesson),
        ('path', 25, 2),
      );
      expect(series.resumeSlug, 'the-breath');
      expect(summary.recentlyViewed.map((v) => v.slug), [
        'a-talk',
        'the-breath',
      ]);
    });
  });

  group('music', () {
    Map<String, dynamic> track(String id, {bool locked = false}) => {
      'id': id,
      'slug': 'track-$id',
      'title': 'Track $id',
      'kind': 'CHANT',
      'credit': 'JCF Choir',
      'duration_sec': 180,
      'size_bytes': 3000000,
      'cover_image': null,
      'audio_url': locked ? null : 'https://cdn.example/$id.mp3',
      'language': '',
      'locked': locked,
      'saved': false,
    };

    Map<String, dynamic> playlist() => {
      'id': 'p1',
      'slug': 'morning',
      'title': 'Morning',
      'description': '',
      'cover_image': null,
      'is_curated': false,
      'is_mine': true,
      'is_featured': false,
      'saved': false,
      'item_count': 3,
      'track_count': 2,
      'teaching_count': 1,
      'chant_count': 2,
      'total_duration_sec': 960,
      'total_size_bytes': 3000000,
      'size_complete': false,
      'updated_at': '2026-12-28T09:00:00Z',
      'items': [
        {
          'id': 'e1',
          'kind': 'TRACK',
          'position': 0,
          'track': track('t1'),
          'teaching': null,
        },
        {
          'id': 'e2',
          'kind': 'TRACK',
          'position': 1,
          'track': track('t2', locked: true),
          'teaching': null,
        },
        {
          'id': 'e3',
          'kind': 'TEACHING',
          'position': 2,
          'track': null,
          'teaching': {
            'id': _itemId,
            'channel': 'MASTER',
            'slug': 'a-talk',
            'title': 'A Talk',
            'summary': '',
            'thumbnail': null,
            'media_kind': 'AUDIO',
            'duration_sec': 600,
            'locked': false,
            'audio_url': 'https://cdn.example/talk.mp3',
          },
        },
      ],
      'added': true,
    };

    test('tracks: kinds and words, locked ones left out', () async {
      final adapter = _FakeAdapter({
        'GET music/tracks': [track('t1'), track('t2', locked: true)],
        'GET music/home': {
          'featured': null,
          'kinds': [
            {'value': 'CHANT', 'count': 2},
          ],
          'recent': [track('t1')],
        },
      });
      final repo = MusicRepository(_dio(adapter));
      final rows = await repo.tracks(
        const TrackQuery(kind: 'chant', search: 'peace'),
      );
      expect(adapter.queries['GET music/tracks'], {
        'kind': 'CHANT',
        'q': 'peace',
      });
      expect(rows.map((t) => t.id), ['t1']);
      expect(rows.single.kind, 'chant');
      expect(rows.single.fileSizeBytes, 3000000);
      expect(rows.single.toPlayable().trackId, 't1');
      final home = await repo.home();
      expect(home.kindCounts, {'chant': 2});
      expect(home.recent.single.id, 't1');
    });

    test('playlists: entries, teachings that play, and the calls', () async {
      final adapter = _FakeAdapter({
        'GET music/playlists/p1': playlist(),
        'POST music/playlists/p1/items': playlist(),
        'PUT music/playlists/p1/items/order': playlist(),
        'DELETE music/playlists/p1/items/e1': playlist(),
        'POST music/playlists/mine': playlist(),
        'PATCH music/playlists/p1': playlist(),
        'GET music/playlists/mine': [playlist()],
      });
      final repo = MusicRepository(_dio(adapter));
      final p = await repo.playlist('p1');
      expect(p.entries.map((e) => e.id), ['e1', 'e3']);
      expect(p.itemCount, 2);
      final talk = p.entries.last.playable(p.teachingMedia['e3'] ?? '');
      expect(talk?.contentItemId, _itemId);
      expect(talk?.tracksProgress, isTrue);
      expect(p.playables.map((i) => i.id), ['track:t1', 'teaching:$_itemId']);

      expect(await repo.addItem('p1', kind: 'track', objectId: 't9'), isTrue);
      expect(adapter.bodies['POST music/playlists/p1/items'], {
        'kind': 'TRACK',
        'id': 't9',
      });
      await repo.reorder('p1', ['e3', 'e1']);
      expect(adapter.bodies['PUT music/playlists/p1/items/order'], {
        'item_ids': ['e3', 'e1'],
      });
      await repo.removeItem('p1', 'e1');
      await repo.create('Evening');
      await repo.rename('p1', 'Night');
      expect((await repo.mine()).single.isMine, isTrue);
      await repo.delete('p1');
      await repo.markPlayed('t1');
      await repo.setTrackSaved('t1', saved: true);
      await repo.setPlaylistSaved('p1', saved: false);
      expect(adapter.calls.skip(7), [
        'DELETE music/playlists/p1',
        'POST music/tracks/t1/played',
        'PUT music/tracks/t1/saved',
        'DELETE music/playlists/p1/saved',
      ]);
    });
  });

  group('wallpapers and the media kit', () {
    test('wallpapers read with their sizes', () async {
      final adapter = _FakeAdapter({
        'GET wallpapers': {
          'categories': [
            {'value': 'COSMIC', 'label': 'Cosmic', 'count': 1},
          ],
          'items': [
            {
              'id': 'w1',
              'title': 'Stars',
              'category': 'COSMIC',
              'visibility': 'SIGNED_IN',
              'thumbnail': 'https://img.example/p.jpg',
              'sizes': {
                'PHONE': {
                  'url': 'https://img.example/p.jpg',
                  'width': 1080,
                  'height': 2340,
                },
                'DESKTOP': {
                  'url': 'https://img.example/d.jpg',
                  'width': 3840,
                  'height': 2160,
                },
              },
            },
          ],
          'media_kit_allowed': true,
        },
        'GET media-kit': [
          {
            'id': 'k1',
            'title': 'Logo',
            'description': '',
            'kind': 'LOGO',
            'file_url': 'https://img.example/logo.png',
            'thumbnail': null,
            'size_bytes': 2000,
          },
        ],
      });
      final repo = WallpapersRepository(_dio(adapter));
      final page = await repo.wallpapers();
      expect(page.categories.single.value, 'cosmic');
      final w = page.wallpapers.single;
      expect((w.id, w.category, w.audience), ('w1', 'cosmic', 'members'));
      expect(w.availableSizes, ['phone', 'desktop']);
      expect(w.sizes['desktop']?.width, 3840);
      expect(page.mediaKitAllowed, isTrue);
      final kit = await repo.mediaKit();
      expect(
        (kit.single.id, kit.single.kind, kit.single.sizeBytes),
        ('k1', 'logo', 2000),
      );
    });

    test('a non-member is refused the media kit', () async {
      final adapter = _FakeAdapter({
        'GET media-kit': {'detail': 'For members', 'code': 'members_only'},
      })..status = 403;
      final repo = WallpapersRepository(_dio(adapter));
      expect(repo.mediaKit(), throwsA(isA<MediaKitDenied>()));
    });
  });
}
