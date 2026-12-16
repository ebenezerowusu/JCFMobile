import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/home/home_api.dart';
import 'package:jcf_mobile/features/home/student_home_repository.dart';
import 'package:jcf_mobile/features/inspiration/inspiration_repository.dart';
import 'package:jcf_models/jcf_models.dart';

/// The home reads the JIVA API: these check the paths it calls and how the
/// JIVA rows become the home's cards.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// Path (without /v1/) → JSON body, or an int status for an error.
  final Map<String, Object> routes;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/v1/', '');
    calls.add(options.uri.query.isEmpty ? path : '$path?${options.uri.query}');
    final body = routes[path];
    if (body == null || body is int) {
      return ResponseBody.fromString('{}', body is int ? body : 404);
    }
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

(Dio, _FakeAdapter) _dio(Map<String, Object> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (dio, adapter);
}

Map<String, dynamic> _item(
  String slug, {
  bool locked = false,
  int position = 0,
  String type = 'TEACHING',
}) => {
  'id': '0190-$slug',
  'channel': 'MASTER',
  'type': type,
  'slug': slug,
  'title': 'Title of $slug',
  'summary': 'About $slug',
  'language': 'en',
  'cover_image': null,
  'thumbnail': 'https://img.test/$slug.jpg',
  'duration_sec': 600,
  'published_at': '2026-12-10T09:00:00Z',
  'tags': <String>[],
  'link_url': null,
  'link_label': null,
  'locked': locked,
  'saved': false,
  'position_sec': position,
  'completed': false,
};

Map<String, dynamic> _event(String slug, {String status = 'PUBLISHED'}) => {
  'slug': slug,
  'title': 'Event $slug',
  'summary': 'Come along',
  'cover_image': null,
  'starts_at': '2026-12-20T17:00:00Z',
  'ends_at': '2026-12-20T19:00:00Z',
  'location': '',
  'address': '',
  'centre': {'slug': 'accra', 'name': 'Accra Centre'},
  'capacity': null,
  'going_count': 0,
  'spots_left': null,
  'registration_url': null,
  'status': status,
  'my_rsvp': null,
};

Map<String, dynamic> _course(
  String slug, {
  int lessons = 10,
  int done = 0,
  bool locked = false,
  String program = 'INNER_SPACE',
}) => {
  'id': '0190-$slug',
  'slug': slug,
  'title': 'Course $slug',
  'subtitle': '',
  'description': '',
  'type': 'COURSE',
  'program': program,
  'min_level': null,
  'is_sequential': true,
  'cover_image': 'https://img.test/$slug.jpg',
  'lesson_count': lessons,
  'completed_count': done,
  'locked': locked,
};

Member _student() => Member.fromJson({
  'account_id': 'a-1',
  'person': {'id': 'p-1', 'name': 'Kofi Mensah', 'given_name': 'Kofi'},
  'contact_points': [
    {'kind': 'EMAIL', 'value': 'kofi@example.com', 'is_primary': true},
  ],
  'memberships': [
    {
      'program': 'INNER_SPACE',
      'status': 'ACTIVE',
      'level': 'BEGINNER',
      'expires_at': '2027-06-01T00:00:00Z',
      'is_current': true,
    },
  ],
  'roles': [],
});

void main() {
  group('HomeApi', () {
    test(
      'teachings come from the Teachings channel as teaching cards',
      () async {
        final (dio, adapter) = _dio({
          'content/items': {
            'items': [_item('open'), _item('locked', locked: true)],
            'next_cursor': null,
          },
        });
        final teachings = await HomeApi(dio).teachings();
        expect(adapter.calls.single, contains('channel=MASTER'));
        expect(adapter.calls.single, contains('type=TEACHING'));
        expect(teachings.map((t) => t.slug), ['open', 'locked']);
        expect(teachings.first.topic, 'Title of open');
        expect(teachings.first.thumbnailUrl, 'https://img.test/open.jpg');
        expect(teachings.first.durationSeconds, 600);
        expect(teachings.last.isLocked, isTrue);
      },
    );

    test('events leave out cancelled ones and name the centre', () async {
      final (dio, adapter) = _dio({
        'events': [_event('soon'), _event('off', status: 'CANCELLED')],
      });
      final events = await HomeApi(dio).upcomingEvents();
      expect(adapter.calls.single, 'events?when=upcoming&limit=10');
      expect(events.single.title, 'Event soon');
      expect(events.single.venue, 'Accra Centre');
      expect(events.single.durationMinutes, 120);
    });

    test('announcements become announcement cards', () async {
      final (dio, _) = _dio({
        'content/announcements': [_item('retreat', type: 'ANNOUNCEMENT')],
      });
      final announcements = await HomeApi(dio).announcements();
      expect(announcements.single.title, 'Title of retreat');
      expect(announcements.single.listSummary, 'About retreat');
    });

    test('continue watching shows how far each teaching got', () async {
      final (dio, _) = _dio({
        'content/me/continue': [_item('half', position: 300)],
      });
      final learning = await HomeApi(dio).continueWatching();
      expect(learning.series.single.percent, 50);
      expect(learning.series.single.resumeSlug, 'half');
    });
  });

  group('inspirations', () {
    test('today reads the JIVA API and keeps its UUID id', () async {
      final inspiration = Inspiration.fromJson({
        'id': '0190-abc',
        'date': '2026-12-16',
        'title': 'Stillness',
        'quote': 'Be still.',
        'author': 'Dr. Baffour Jan',
        'reflection': 'Sit a minute.',
        'cover_image': null,
        'related_item': {
          'channel': 'MASTER',
          'slug': 'on-stillness',
          'title': 'On Stillness',
        },
      });
      expect(inspiration.id, '0190-abc');
      expect(inspiration.relatedTeachingSlug, 'on-stillness');
      expect(inspiration.relatedTeachingTopic, 'On Stillness');
    });
  });

  group('StudentHomeRepository', () {
    Map<String, Object> routes({
      List<Object> continueRows = const [],
      List<Object>? courses,
    }) => {
      'learning/me/continue': continueRows,
      'learning/courses': courses ?? [_course('foundations', done: 3)],
      'content/announcements': [_item('retreat', type: 'ANNOUNCEMENT')],
      'inspirations': [
        {
          'id': '0190-i',
          'date': '2026-12-16',
          'title': 'Be still.',
          'quote': 'Be still.',
          'author': 'Dr. Baffour Jan',
          'reflection': '',
          'cover_image': null,
          'related_item': null,
        },
      ],
    };

    StudentHomeRepository repository(Dio dio) =>
        StudentHomeRepository(HomeApi(dio), dio);

    test(
      'builds the hero from the InnerSpace membership and the lesson in progress',
      () async {
        final (dio, _) = _dio(
          routes(
            continueRows: [
              {
                'course': {
                  'slug': 'foundations',
                  'title': 'Course foundations',
                },
                'lesson': {
                  'id': '0190-l',
                  'slug': 'breath',
                  'title': 'The breath',
                  'summary': '',
                  'position': 4,
                  'is_preview': false,
                  'locked': false,
                  'thumbnail': null,
                  'duration_sec': 1200,
                  'position_sec': 300,
                  'completed': false,
                },
              },
            ],
          ),
        );
        final home = await repository(dio).load(_student());

        expect(home.summary.displayName, 'Kofi');
        expect(home.summary.studentStatus, 'active');
        expect(home.primaryEnrolment!.programTitle, 'InnerSpace');
        expect(home.activeEnrolments, hasLength(1));
        expect(home.restriction, isNull);

        final course = home.continueCourse!;
        expect(course.courseTitle, 'Course foundations');
        expect(course.lessonTitle, 'The breath');
        expect(course.lessonId, 'breath');
        expect(course.lessonNumber, 4);
        expect(course.totalLessons, 10);
        expect(course.progressPercentage, 25);
        expect(course.remainingSeconds, 900);

        expect(home.progress.completedLessons, 3);
        expect(home.progress.totalLessons, 10);
        expect(home.progress.programPercentage, 30);
        expect(home.progress.tracksPractice, isFalse);

        expect(home.updates.single.title, 'Title of retreat');
        expect(home.inspirations.single.quote, 'Be still.');
      },
    );

    test(
      'with nothing in progress it points at the first open InnerSpace course',
      () async {
        final (dio, _) = _dio(
          routes(
            courses: [
              _course('foundation-only', program: 'FOUNDATION'),
              _course('locked', locked: true),
              _course('finished', lessons: 2, done: 2),
              _course('next', done: 0),
            ],
          ),
        );
        final home = await repository(dio).load(_student());
        expect(home.continueCourse!.courseId, 'next');
        expect(home.continueCourse!.started, isFalse);
      },
    );

    test('sections the JIVA API has no data for stay empty', () async {
      final (dio, _) = _dio(routes());
      final home = await repository(dio).load(_student());
      expect(home.assignedPractices, isEmpty);
      expect(home.nextLiveClass, isNull);
      expect(home.nextMilestone, isNull);
      expect(home.mentor, isNull);
      expect(home.tracksMentor, isFalse);
      expect(home.quickActions, isEmpty);
      expect(home.unreadNotificationCount, 0);
    });

    test('one failed call still leaves a home', () async {
      final (dio, _) = _dio({...routes(), 'content/announcements': 500});
      final home = await repository(dio).load(_student());
      expect(home.updates, isEmpty);
      expect(home.continueCourse, isNotNull);
    });

    test('every call failing is an error', () async {
      final (dio, _) = _dio({});
      expect(repository(dio).load(_student()), throwsA(isA<DioException>()));
    });
  });
}
