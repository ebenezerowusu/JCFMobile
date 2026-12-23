import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/learning/learning_models.dart';
import 'package:jcf_mobile/features/lessons/course_api.dart';
import 'package:jcf_mobile/features/lessons/course_models.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/player/media_models.dart';

/// Courses read the JIVA API (`learning/courses…`): these check the paths
/// called and how JIVA's courses and lessons become the screens' models.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" (without /v1/) → JSON body, or an int status.
  final Map<String, Object> routes;
  final calls = <String>[];
  final bodies = <String, Object?>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
    bodies[key] = options.data;
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('{}', 404);
    if (body is int) return ResponseBody.fromString('{}', body);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(LessonsRepository, _FakeAdapter) _repo(Map<String, Object> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (LessonsRepository(dio), adapter);
}

const _courseId = '0190a0b0-0000-7000-8000-000000000001';
const _lessonId = '0190a0b0-0000-7000-8000-0000000000a2';

Map<String, dynamic> _course({
  int completed = 0,
  List<Map<String, dynamic>>? lessons,
}) => {
  'id': _courseId,
  'slug': 'path-to-truth',
  'title': 'The Path to Truth',
  'subtitle': 'Six evenings',
  'description': '',
  'type': 'MAIN',
  'program': 'INNER_SPACE',
  'min_level': 'BEGINNER',
  'is_sequential': true,
  'cover_image': 'https://img.example/path.jpg',
  'lesson_count': lessons?.length ?? 4,
  'completed_count': completed,
  'locked': false,
  'lessons': ?lessons,
};

Map<String, dynamic> _row(
  String slug, {
  bool locked = false,
  bool completed = false,
  int position = 0,
  String? kind = 'VIDEO',
  int? duration = 600,
}) => {
  'id': 'id-$slug',
  'slug': slug,
  'title': 'Lesson $slug',
  'summary': '',
  'position': 1,
  'is_preview': false,
  'locked': locked,
  'thumbnail': 'https://img.example/$slug.jpg',
  'duration_sec': duration,
  'kind': kind,
  'position_sec': position,
  'completed': completed,
};

Map<String, dynamic> _lesson({
  List<Map<String, dynamic>>? media,
  Map<String, dynamic>? progress,
  String notes = '',
}) => {
  'id': _lessonId,
  'slug': 'the-breath',
  'title': 'The Breath',
  'summary': 'Where attention rests.',
  'notes': notes,
  'is_preview': false,
  'course': {'slug': 'path-to-truth', 'title': 'The Path to Truth'},
  'media':
      media ??
      [
        {
          'language': 'en',
          'kind': 'AUDIO',
          'provider': 'R2',
          'provider_id': '',
          'url': 'https://files.example/breath.m4a',
          'duration_sec': 900,
          'thumbnail': null,
        },
      ],
  'practices': <Object>[],
  'progress': progress,
  'previous_lesson': 'opening',
  'next_lesson': 'stillness',
};

final _outline = _course(
  completed: 1,
  lessons: [
    _row('opening', completed: true),
    _row('the-breath', position: 120),
    _row('stillness'),
    _row('deeper', locked: true),
  ],
);

void main() {
  group('course list', () {
    test('reads learning/courses with progress on each card', () async {
      final (repo, adapter) = _repo({
        'GET learning/courses': [_course(completed: 1)],
      });
      final [course] = await repo.series();
      expect(adapter.calls, ['GET learning/courses']);
      expect(course.id, _courseId);
      expect(course.slug, 'path-to-truth');
      expect(course.description, 'Six evenings');
      expect(course.coverUrl, 'https://img.example/path.jpg');
      expect(course.teachingCount, 4);
      expect(course.audience, 'students');
      expect(course.category, 'other');
      expect(course.progress!.percent, 25);
      expect(course.progress!.status, 'in_progress');
      expect(course.isStarted, isTrue);
    });

    test('a finished course and an untouched one', () {
      expect(courseProgressSummary(4, 4).status, 'completed');
      expect(courseProgressSummary(0, 4).status, 'not_started');
      expect(courseProgressSummary(0, 0).percent, 0);
    });

    test('there is no "Start here" course yet', () async {
      final (repo, adapter) = _repo({});
      expect(await repo.startHere(), isNull);
      expect(adapter.calls, isEmpty);
    });
  });

  group('course page', () {
    test('one group of lessons; states, the next lesson and Continue', () {
      final detail = seriesDetailFromCourse(_outline);
      expect(detail.modules, hasLength(1));
      expect(detail.modules.single.index, isNull);
      final states = [for (final l in detail.lessons) l.state];
      expect(states, [
        CourseLessonState.completed,
        CourseLessonState.inProgress,
        CourseLessonState.notStarted,
        CourseLessonState.premiumLocked,
      ]);
      expect(detail.lessons[1].lesson.progressPercentage, 20);
      expect(detail.resumeLesson!.slug, 'the-breath');
      expect(detail.primaryAction, CoursePrimaryAction.resume);
      expect(detail.summary.totalDurationSeconds, 2400);
      expect(detail.summary.firstLessonSlug, 'opening');
      expect(detail.summary.progress!.lessonsDone, 1);
    });

    test('Start before anything, Review once every open lesson is done', () {
      final fresh = seriesDetailFromCourse(
        _course(lessons: [_row('a'), _row('b')]),
      );
      expect(fresh.primaryAction, CoursePrimaryAction.start);
      expect(fresh.lessons.first.state, CourseLessonState.next);

      final done = seriesDetailFromCourse(
        _course(lessons: [_row('a', completed: true), _row('b', locked: true)]),
      );
      expect(done.primaryAction, CoursePrimaryAction.review);
      expect(done.resumeLesson!.slug, 'a');

      final shut = seriesDetailFromCourse(
        _course(lessons: [_row('a', locked: true)]),
      );
      expect(shut.primaryAction, isNull);
    });

    test('a lesson with no media reads', () {
      final detail = seriesDetailFromCourse(
        _course(lessons: [_row('notes', kind: null, duration: null)]),
      );
      expect(detail.lessons.single.lesson.mediaKind, 'written');
      expect(detail.lessons.single.lesson.type, LessonType.written);
    });

    test('progress is worked out from the course page', () async {
      final (repo, adapter) = _repo({
        'GET learning/courses/path-to-truth': _outline,
      });
      final progress = await repo.courseProgress('path-to-truth');
      expect(adapter.calls, ['GET learning/courses/path-to-truth']);
      expect(progress.lessonsDone, 1);
      expect(progress.lessonsTotal, 4);
      expect(progress.percent, 25);
      expect(progress.timeSpentSeconds, 720);
      expect(progress.timeLeftSeconds, 1680);
      expect(progress.nextLesson!.slug, 'the-breath');
      expect(progress.certificateEligible, isFalse);
    });
  });

  group('lesson in its course', () {
    test('plays its own file, knows its place and its progress', () async {
      final (repo, adapter) = _repo({
        'GET learning/courses/path-to-truth': _outline,
        'GET learning/courses/path-to-truth/lessons/the-breath': _lesson(
          progress: {
            'lesson_id': _lessonId,
            'position_sec': 450,
            'completed_at': null,
          },
        ),
      });
      final detail = await repo.courseLesson(
        'path-to-truth',
        'the-breath',
        signedIn: true,
      );
      expect(adapter.calls, hasLength(2));
      expect(detail.lessonId, _lessonId);
      expect(detail.itemId, isEmpty);
      expect(detail.canSave, isFalse);
      expect(detail.locked, isFalse);
      expect(detail.teaching.topic, 'The Breath');
      expect(detail.teaching.mediaKind, 'audio');
      expect(detail.teaching.mediaUrl, 'https://files.example/breath.m4a');
      expect(detail.progress!.percent, 50);

      final position = detail.seriesPosition!;
      expect(position.seriesTitle, 'The Path to Truth');
      expect((position.index, position.total), (2, 4));
      expect(position.previousLesson!.slug, 'opening');
      expect(position.nextLesson!.slug, 'stillness');
      expect(position.items.last.locked, isTrue);
      expect(position.items.first.courseSlug, 'path-to-truth');

      final item = PlayableItem.fromDetail(detail)!;
      expect(item.courseLessonId, _lessonId);
      expect(item.contentItemId, isNull);
      expect(item.teachingId, isNull);
      expect(item.tracksProgress, isTrue);
      expect(item.id, 'lesson:$_lessonId');
    });

    test('a YouTube lesson opens YouTube; notes alone read', () {
      final course = seriesDetailFromCourse(_outline);
      final video = teachingDetailFromLesson(
        _lesson(
          media: [
            {
              'language': 'en',
              'kind': 'VIDEO',
              'provider': 'YOUTUBE',
              'provider_id': 'abc123def45',
              'url': null,
              'duration_sec': 600,
              'thumbnail': null,
            },
          ],
        ),
        course,
      );
      expect(video.isYouTubeOnly, isTrue);
      expect(video.teaching.youtubeUrl, contains('abc123def45'));

      final reading = teachingDetailFromLesson(
        _lesson(media: const [], notes: 'Sit **still**.'),
        course,
      );
      expect(reading.isWritten, isTrue);
      expect(reading.body, 'Sit **still**.');
      expect(reading.readMinutes, 1);
    });

    test('a lesson with no media and no notes is still a reading', () {
      final course = seriesDetailFromCourse(_outline);
      final empty = teachingDetailFromLesson(_lesson(media: const []), course);
      expect(empty.isWritten, isTrue);
      expect(empty.readMinutes, isNull);
    });

    test('only preview lessons are marked free', () {
      final course = seriesDetailFromCourse(_outline);
      final paid = teachingDetailFromLesson(_lesson(), course);
      expect(paid.teaching.isFree, isFalse);
      final preview = teachingDetailFromLesson({
        ..._lesson(),
        'is_preview': true,
      }, course);
      expect(preview.teaching.isFree, isTrue);
    });

    test('picks the reader\'s language when the lesson has it', () {
      final course = seriesDetailFromCourse(_outline);
      Map<String, dynamic> media(String language) => {
        'language': language,
        'kind': 'VIDEO',
        'provider': 'R2',
        'provider_id': '',
        'url': 'https://files.example/$language.mp4',
        'duration_sec': 600,
        'thumbnail': null,
      };
      final lesson = _lesson(media: [media('en'), media('tw')]);
      expect(
        teachingDetailFromLesson(
          lesson,
          course,
          language: 'tw',
        ).teaching.mediaUrl,
        'https://files.example/tw.mp4',
      );
      expect(
        teachingDetailFromLesson(
          lesson,
          course,
          language: 'fr',
        ).teaching.mediaUrl,
        'https://files.example/en.mp4',
      );
    });

    test('a locked lesson (403) comes back as its locked preview', () async {
      final (repo, _) = _repo({
        'GET learning/courses/path-to-truth': _outline,
        'GET learning/courses/path-to-truth/lessons/deeper': 403,
      });
      final guest = await repo.courseLesson(
        'path-to-truth',
        'deeper',
        signedIn: false,
      );
      expect(guest.locked, isTrue);
      expect(guest.access!.needsSignIn, isTrue);
      expect(guest.teaching.topic, 'Lesson deeper');
      expect(guest.teaching.mediaUrl, isEmpty);
      expect(PlayableItem.fromDetail(guest), isNull);

      final member = await repo.courseLesson(
        'path-to-truth',
        'deeper',
        signedIn: true,
      );
      expect(member.access!.reason, 'tier');
    });

    test('progress goes to learning/lessons/<id>/progress', () async {
      final (repo, adapter) = _repo({
        'PUT learning/lessons/$_lessonId/progress': {
          'lesson_id': _lessonId,
          'position_sec': 300,
          'completed_at': null,
        },
      });
      await repo.reportLessonProgress(
        _lessonId,
        positionSeconds: 300,
        completed: true,
      );
      expect(adapter.bodies['PUT learning/lessons/$_lessonId/progress'], {
        'position_sec': 300,
        'completed': true,
      });
    });
  });
}
