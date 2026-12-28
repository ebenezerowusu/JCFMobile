import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/engagement/engagement_repository.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/notifications/push_registration_service.dart';
import 'package:jcf_mobile/features/saved/saved_repository.dart';
import 'package:jcf_mobile/features/search/search_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Announcements, the inbox, push devices, saved things and search read the
/// JIVA API: these check the paths called and how JIVA's JSON becomes the
/// app's models.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" (without /v1/) → JSON body.
  final Map<String, Object> routes;
  final calls = <String>[];
  final queries = <String, Map<String, dynamic>>{};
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
    queries[key] = options.queryParameters;
    bodies[key] = options.data;
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('{}', 404);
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

const _a = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e30';
const _n = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';

Map<String, dynamic> _announcement() => {
  'id': _a,
  'channel': 'FOUNDATION',
  'slug': 'retreat-dates',
  'title': 'Retreat dates',
  'summary': 'The retreat moves to March.',
  'body': 'The retreat moves to **March**.',
  'audience': 'members',
  'visibility': 'SIGNED_IN',
  'program': null,
  'centre': {'id': 'c', 'slug': 'accra', 'name': 'Accra Centre'},
  'image': 'https://img.test/a.jpg',
  'link_url': null,
  'link_label': null,
  'pinned': true,
  'pinned_until': '2027-02-01T00:00:00Z',
  'is_read': false,
  'published_at': '2027-01-04T09:00:00Z',
};

void main() {
  group('announcements', () {
    test('a page by offset, mapped into the app model', () async {
      final (dio, http) = _dio({
        'GET announcements': {
          'items': [_announcement()],
          'count': 25,
          'next_offset': 40,
        },
      });
      final page = await EngagementRepository(
        dio,
      ).announcements(audience: 'members', page: 2);
      expect(http.queries['GET announcements'], {
        'audience': 'members',
        'limit': '20',
        'offset': '20',
      });
      expect((page.count, page.next), (25, '40'));
      final a = page.results.single;
      expect(
        (a.id, a.title, a.centreName, a.imageUrl),
        (_a, 'Retreat dates', 'Accra Centre', 'https://img.test/a.jpg'),
      );
      expect((a.pinned, a.isRead, a.audience), (true, false, 'members'));
      expect(a.createdAt, '2027-01-04T09:00:00Z');
    });

    test('pinned, one, read and read-all', () async {
      final (dio, http) = _dio({
        'GET announcements': {
          'items': [_announcement()],
          'count': 1,
          'next_offset': null,
        },
        'GET announcements/$_a': _announcement(),
        'POST announcements/$_a/read': <String, dynamic>{},
        'POST announcements/read-all': {'marked': 1},
      });
      final repo = EngagementRepository(dio);
      expect((await repo.pinnedAnnouncements()).single.id, _a);
      expect(http.queries['GET announcements']?['pinned'], 'true');
      expect((await repo.announcement(_a)).body, contains('March'));
      await repo.markAnnouncementRead(_a);
      await repo.markAllAnnouncementsRead();
      expect(http.calls, contains('POST announcements/read-all'));
    });
  });

  group('the inbox', () {
    test('lists, marks, undoes, deletes and counts', () async {
      final row = {
        'id': _n,
        'title': 'Soon',
        'body': 'Starts at 10:00.',
        'data': {'type': 'event_reminder', 'event_id': _a},
        'is_read': false,
        'created_at': '2027-01-04T09:00:00Z',
      };
      final (dio, http) = _dio({
        'GET notifications': {
          'items': [row],
          'count': 1,
          'next_offset': null,
        },
        'GET notifications/$_n': row,
        'GET notifications/unread-count': {'unread_count': 1},
        'POST notifications/read-all': {
          'marked': 1,
          'ids': [_n],
        },
        'POST notifications/mark-unread': {'updated': 1},
        'POST notifications/$_n/read': {'updated': 1},
        'DELETE notifications/$_n': <String, dynamic>{},
        'PATCH notifications/preferences': {'reminders': false},
      });
      final repo = EngagementRepository(dio);
      final page = await repo.notifications();
      expect(
        (page.results.single.id, page.results.single.type, page.next),
        (_n, 'event_reminder', null),
      );
      expect((await repo.notification(_n)).title, 'Soon');
      expect(await repo.unreadCount(), 1);
      expect(await repo.markAllNotificationsRead(), [_n]);
      await repo.markNotificationsUnread([_n]);
      expect(http.bodies['POST notifications/mark-unread'], {
        'ids': [_n],
      });
      await repo.markRead(_n);
      await repo.deleteNotification(_n);
      final prefs = await repo.updateNotificationPreferences({
        'reminders': false,
      });
      expect(prefs.reminders, isFalse);
    });
  });

  group('push devices', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('register in the body, unregister by the install key', () async {
      final (dio, http) = _dio({
        'POST devices': {'registered': true},
        'POST devices/unregister': <String, dynamic>{},
      });
      final service = ApiPushRegistrationService(
        dio,
        const _Tokens(),
        platformOverride: 'android',
        localeTag: () => 'en-GH',
        timezoneName: () => 'Africa/Accra',
      );
      final result = await service.registerDevice(
        permissionStatus: NotificationPermissionStatus.authorized,
      );
      expect(result.outcome, PushRegistrationOutcome.registered);
      final body = http.bodies['POST devices']! as Map;
      expect((body['token'], body['platform']), ('fcm-token', 'android'));
      final key = body['registration_key'];
      await service.unregisterDevice();
      expect(http.bodies['POST devices/unregister'], {'registration_key': key});
      expect(http.calls.where((c) => c.contains('/register/')), isEmpty);
    });
  });

  group('saved', () {
    test('lists every kind JIVA saves, events as activities', () async {
      final (dio, _) = _dio({
        'GET saved': {
          'counts': {
            'teaching': 1,
            'inspiration': 0,
            'event': 1,
            'course': 1,
            'practice': 0,
          },
          'total': 3,
          'items': [
            {
              'kind': 'event',
              'id': _a,
              'saved_at': '2027-01-04T09:00:00Z',
              'title': 'Retreat',
              'image': null,
              'duration_sec': 7200,
              'event': {'slug': 'retreat'},
            },
            {
              'kind': 'course',
              'id': _n,
              'saved_at': '2027-01-03T09:00:00Z',
              'title': 'Foundations',
              'image': 'https://img.test/c.jpg',
              'duration_sec': null,
              'course': {'slug': 'foundations', 'locked': true},
            },
            {
              'kind': 'teaching',
              'id': 'item-1',
              'saved_at': '2027-01-02T09:00:00Z',
              'title': 'On stillness',
              'image': null,
              'duration_sec': 900,
              'item': {
                'id': 'item-1',
                'slug': 'on-stillness',
                'title': 'On stillness',
                'media_kind': 'VIDEO',
                'locked': false,
                'tags': <String>[],
              },
            },
          ],
        },
      });
      final page = await SavedRepository(dio).list();
      expect(page.counts['activity'], 1);
      expect(
        [for (final e in page.entries) e.kind],
        ['activity', 'course', 'teaching'],
      );
      expect((page.entries[0].objectId, page.entries[0].slug), (_a, 'retreat'));
      expect(page.entries[1].slug, 'foundations');
      expect(page.entries[2].teaching?.slug, 'on-stillness');
    });

    test('PUT saves, DELETE unsaves; music saves, replays cannot', () async {
      final (dio, http) = _dio({
        'PUT saved/event/$_a': {'kind': 'event', 'id': _a, 'saved': true},
        'DELETE saved/course/$_n': {'kind': 'course', 'id': _n, 'saved': false},
      });
      final repo = SavedRepository(dio);
      expect(await repo.setSaved('activity', _a, saved: true), isTrue);
      expect(await repo.setSaved('course', _n, saved: false), isFalse);
      expect(http.calls, ['PUT saved/event/$_a', 'DELETE saved/course/$_n']);
      expect(SavedRepository.canSave('track'), isTrue);
      expect(SavedRepository.canSave('playlist'), isTrue);
      expect(SavedRepository.canSave('replay'), isFalse);
      await expectLater(
        repo.setSaved('replay', '1', saved: true),
        throwsUnsupportedError,
      );
    });
  });

  group('search', () {
    test('results and popular searches from JIVA', () async {
      final (dio, http) = _dio({
        'GET search': {
          'query': 'still',
          'total': 2,
          'results': [
            {
              'kind': 'course',
              'id': _n,
              'slug': 'foundations',
              'channel': null,
              'title': 'Foundations',
              'subtitle': '',
              'description': 'Begin here.',
              'thumbnail': null,
              'duration_sec': null,
              'date': null,
              'audience': 'students',
              'locked': true,
            },
            {
              'kind': 'practice',
              'id': _a,
              'slug': 'breath',
              'channel': null,
              'title': 'Breath',
              'subtitle': '',
              'description': 'Sit still.',
              'thumbnail': 'https://img.test/p.jpg',
              'duration_sec': 290,
              'date': null,
              'audience': 'public',
              'locked': false,
            },
          ],
        },
        'GET search/popular': {
          'results': ['peace'],
        },
      });
      final repo = SearchRepository(dio);
      final rows = await repo.search('still', kind: 'teachings');
      expect(http.queries['GET search'], {'q': 'still', 'kind': 'teachings'});
      expect(
        (rows[0].kind, rows[0].category, rows[0].id, rows[0].locked),
        ('course', 'teachings', _n, true),
      );
      expect(
        (rows[1].minutes, rows[1].thumbnailUrl),
        (5, 'https://img.test/p.jpg'),
      );
      expect(await repo.popular(), ['peace']);
      expect(await repo.search('', kind: 'programmes'), isEmpty);
    });
  });
}

class _Tokens implements PushTokenProvider {
  const _Tokens();

  @override
  Future<String?> getToken() async => 'fcm-token';

  @override
  Future<void> deleteToken() async {}
}
