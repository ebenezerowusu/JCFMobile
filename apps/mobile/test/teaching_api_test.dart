import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/home/home_api.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/lessons/teaching_api.dart';
import 'package:jcf_mobile/features/lessons/teaching_models.dart';
import 'package:jcf_mobile/features/player/media_models.dart';

/// The teaching page reads the JIVA API: these check the paths it calls and
/// how a JIVA item becomes the page's model.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" (without /v1/) → JSON body, or an int status.
  final Map<String, Object> routes;
  final calls = <String>[];
  final bodies = <String, Object?>{};
  final queries = <Map<String, String>>[];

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
    queries.add(options.uri.queryParameters);
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('{}', 404);
    if (body is int) return ResponseBody.fromString('', body);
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

Map<String, dynamic> _media({
  String role = 'PRIMARY',
  String kind = 'VIDEO',
  String provider = 'YOUTUBE',
  String providerId = 'yt-quiet',
  String? url,
  String title = '',
  int? duration = 600,
}) => {
  'role': role,
  'kind': kind,
  'language': 'en',
  'title': title,
  'provider': provider,
  'provider_id': providerId,
  'url': url,
  'duration_sec': duration,
  'thumbnail': null,
};

Map<String, dynamic> _item({
  List<Map<String, dynamic>>? media,
  String body = 'The **full** text.',
  int position = 0,
  bool completed = false,
  bool saved = false,
}) => {
  'id': '0190-quiet',
  'channel': 'MASTER',
  'type': 'TEACHING',
  'slug': 'the-quiet-mind',
  'title': 'The Quiet Mind',
  'summary': 'How to find calm.',
  'language': 'en',
  'cover_image': 'https://images.test/cover.jpg',
  'thumbnail': 'https://images.test/thumb.jpg',
  'duration_sec': 600,
  'published_at': '2026-12-10T09:00:00Z',
  'tags': ['breath', 'inner-peace'],
  'link_url': null,
  'link_label': null,
  'locked': false,
  'saved': saved,
  'position_sec': position,
  'completed': completed,
  'body': body,
  'author': 'Dr. Baffour Jan',
  'media': media ?? [_media()],
};

void main() {
  group('a JIVA item as the teaching page', () {
    test('a YouTube teaching opens YouTube', () {
      final detail = teachingDetailFromItem(
        _item(),
        tagNames: {'breath': 'Breath'},
      );
      final teaching = detail.teaching;
      expect(detail.itemId, '0190-quiet');
      expect(teaching.slug, 'the-quiet-mind');
      expect(teaching.topic, 'The Quiet Mind');
      expect(teaching.author, 'Dr. Baffour Jan');
      expect(teaching.description, 'How to find calm.');
      expect(teaching.thumbnailUrl, 'https://images.test/thumb.jpg');
      expect(teaching.durationSeconds, 600);
      expect(teaching.youtubeUrl, 'https://www.youtube.com/watch?v=yt-quiet');
      expect(detail.isYouTubeOnly, isTrue);
      expect(
        [for (final t in teaching.topics) t.name],
        ['Breath', 'Inner Peace'],
      );
      expect(detail.body, 'The **full** text.');
      expect(detail.progress, isNull);
      expect(PlayableItem.fromDetail(detail), isNull);
    });

    test('a file in our storage plays in the app', () {
      final detail = teachingDetailFromItem(
        _item(
          media: [
            _media(
              kind: 'AUDIO',
              provider: 'R2',
              providerId: '',
              url: 'https://media.test/quiet.mp3',
            ),
          ],
          position: 300,
        ),
      );
      expect(detail.hasHostedMedia, isTrue);
      expect(detail.teaching.mediaKind, 'audio');
      expect(detail.progress!.percent, 50);
      final item = PlayableItem.fromDetail(detail)!;
      expect(item.mediaUrl, 'https://media.test/quiet.mp3');
      expect(item.kind, MediaKind.audio);
      expect(item.contentItemId, '0190-quiet');
      expect(item.teachingId, isNull);
      expect(item.tracksProgress, isTrue);
      expect(item.resumeAt, const Duration(seconds: 300));
    });

    test('text alone is a written teaching', () {
      final body = List.filled(450, 'word').join(' ');
      final detail = teachingDetailFromItem(_item(media: [], body: body));
      expect(detail.isWritten, isTrue);
      expect(detail.readMinutes, 2);
      expect(detail.hasMedia, isFalse);
    });

    test('attachments become resources; ones without a link are left out', () {
      final detail = teachingDetailFromItem(
        _item(
          media: [
            _media(),
            _media(
              role: 'ATTACHMENT',
              kind: 'DOCUMENT',
              provider: 'R2',
              providerId: '',
              url: 'https://media.test/sheet.pdf',
              title: 'Worksheet',
            ),
            _media(
              role: 'ATTACHMENT',
              kind: 'AUDIO',
              provider: 'R2',
              providerId: '',
              url: 'https://media.test/guide.mp3',
            ),
            _media(
              role: 'ATTACHMENT',
              kind: 'DOCUMENT',
              provider: 'R2',
              providerId: '',
            ),
          ],
        ),
      );
      expect(
        [for (final r in detail.resources) (r.kind, r.title, r.url)],
        [
          ('pdf', 'Worksheet', 'https://media.test/sheet.pdf'),
          ('audio', 'The Quiet Mind', 'https://media.test/guide.mp3'),
        ],
      );
    });

    test('a finished teaching shows as finished', () {
      final detail = teachingDetailFromItem(
        _item(completed: true, position: 590, saved: true),
      );
      expect(detail.saved, isTrue);
      expect(detail.progress!.completed, isTrue);
      expect(detail.progress!.percent, 100);
    });
  });

  group('the repository', () {
    test('tries the master teachings first, then the other sections', () async {
      final (repo, adapter) = _repo({
        'GET content/channels/INNER_SPACE/items/the-quiet-mind': _item(),
        'GET content/tags': [
          {'slug': 'breath', 'name': 'Breathing'},
        ],
      });
      final detail = await repo.detail('the-quiet-mind');
      expect(detail.teaching.topics.first.name, 'Breathing');
      expect(adapter.calls.where((c) => c.contains('channels')), [
        'GET content/channels/MASTER/items/the-quiet-mind',
        'GET content/channels/INNER_SPACE/items/the-quiet-mind',
      ]);
    });

    test('a locked teaching stops the search with its 403', () async {
      final (repo, adapter) = _repo({
        'GET content/channels/MASTER/items/members': 403,
      });
      await expectLater(
        repo.detail('members'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            403,
          ),
        ),
      );
      expect(adapter.calls.where((c) => c.contains('channels')).length, 1);
    });

    test('not in any section is a 404', () async {
      final (repo, _) = _repo({});
      await expectLater(
        repo.detail('gone'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            404,
          ),
        ),
      );
    });

    test('save, progress and finishing use the item id', () async {
      final (repo, adapter) = _repo({
        'PUT content/items/0190-quiet/saved': 204,
        'DELETE content/items/0190-quiet/saved': 204,
        'PUT content/items/0190-quiet/progress': {
          'content_item_id': '0190-quiet',
          'position_sec': 0,
          'completed_at': null,
        },
      });
      expect(await repo.setSaved('0190-quiet', saved: true), isTrue);
      expect(await repo.setSaved('0190-quiet', saved: false), isFalse);
      await repo.reportItemProgress('0190-quiet', positionSeconds: 42);
      expect(adapter.bodies['PUT content/items/0190-quiet/progress'], {
        'position_sec': 42,
        'completed': false,
      });
      await repo.markCompleted('0190-quiet', durationSeconds: 600);
      expect(adapter.bodies['PUT content/items/0190-quiet/progress'], {
        'position_sec': 600,
        'completed': true,
      });
      expect(adapter.calls, [
        'PUT content/items/0190-quiet/saved',
        'DELETE content/items/0190-quiet/saved',
        'PUT content/items/0190-quiet/progress',
        'PUT content/items/0190-quiet/progress',
      ]);
    });
  });

  group('the library', () {
    Map<String, dynamic> card(String slug, {String? kind = 'VIDEO'}) => {
      ..._item(),
      'slug': slug,
      'media_kind': kind,
      'locked': slug == 'members',
    }..remove('body');

    test('filters, sorting and paging become the JIVA query', () async {
      final (repo, adapter) = _repo({
        'GET content/library': {
          'count': 45,
          'items': [card('a'), card('b', kind: 'AUDIO'), card('c', kind: null)],
          'next_offset': 40,
        },
      });
      final query = const LibraryQuery(
        kinds: {'written', 'audio'},
        topics: {'sleep', 'breath'},
        lengths: {'short'},
        languages: {'fr'},
        sort: LibrarySort.longest,
        search: 'calm',
        freeOnly: true,
      );
      final page = await repo.library(query, page: 3);
      expect(adapter.queries.single, {
        'type': 'TEACHING',
        'kind': 'AUDIO,WRITTEN',
        'tag': 'breath,sleep',
        'length': 'SHORT',
        'language': 'fr',
        'q': 'calm',
        'open': 'true',
        'sort': 'LONGEST',
        'limit': '20',
        'offset': '40',
      });
      expect(page.count, 45);
      expect(page.next, isNotNull);
      expect(
        [for (final t in page.results) t.effectiveKind],
        ['video', 'audio', 'written'],
      );
    });

    test(
      'the last page has no next; course order falls back to newest',
      () async {
        final (repo, adapter) = _repo({
          'GET content/library': {
            'count': 1,
            'items': [card('a')],
            'next_offset': null,
          },
        });
        final page = await repo.library(
          const LibraryQuery(sort: LibrarySort.course, series: 'foundations'),
        );
        expect(page.next, isNull);
        expect(adapter.queries.single['sort'], 'NEWEST');
        expect(adapter.queries.single.containsKey('offset'), isFalse);
      },
    );

    test('the filter sheet count asks for no items', () async {
      final (repo, adapter) = _repo({
        'GET content/library': {'count': 7, 'items': [], 'next_offset': null},
      });
      expect(await repo.count(const LibraryQuery(kinds: {'video'})), 7);
      expect(adapter.queries.single['limit'], '0');
      expect(adapter.queries.single['kind'], 'VIDEO');
    });

    test('facets keep the topic names and language codes', () async {
      final (repo, adapter) = _repo({
        'GET content/library/facets': {
          'total': 5,
          'topics': [
            {'value': 'breath', 'label': 'Breath', 'count': 2},
          ],
          'languages': [
            {'value': 'en', 'label': 'en', 'count': 4},
          ],
        },
      });
      final facets = await repo.facets();
      expect(adapter.queries.single, {'type': 'TEACHING'});
      expect(facets.total, 5);
      expect(
        (facets.topics.single.value, facets.topics.single.label),
        ('breath', 'Breath'),
      );
      expect(facets.languages.single.value, 'en');
    });

    test(
      'teaching languages come from the library; the choice stays local',
      () async {
        final (repo, adapter) = _repo({
          'GET content/library/facets': {
            'total': 2,
            'topics': [],
            'languages': [
              {'value': 'en', 'label': 'en', 'count': 1},
              {'value': 'tw', 'label': 'tw', 'count': 1},
            ],
          },
        });
        final (stored, available) = await repo.contentLanguage();
        expect(stored, isNull);
        expect([for (final l in available) l.value], ['en', 'tw']);
        await repo.saveContentLanguage(
          const ContentLanguagePrefs(languages: ['tw']),
        );
        expect(adapter.calls, ['GET content/library/facets']);
      },
    );

    test('a card carries its topics and its lock', () {
      final locked = teachingFromItem(card('members'));
      expect(locked.isLocked, isTrue);
      expect(locked.isPremium, isTrue);
      expect(
        [for (final t in locked.topics) t.name],
        ['Breath', 'Inner Peace'],
      );
    });
  });
}
