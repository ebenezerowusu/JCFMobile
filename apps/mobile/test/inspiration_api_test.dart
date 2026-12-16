import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/inspiration/inspiration_detail_repository.dart';
import 'package:jcf_mobile/features/inspiration/inspiration_markdown.dart';
import 'package:jcf_mobile/features/inspiration/share_card/share_card_models.dart';

/// The inspiration page reads the JIVA API: these check the paths it calls,
/// how the JIVA page becomes the reader's model and how its Markdown body
/// becomes blocks.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" (without /v1/) → JSON body, or an int status.
  final Map<String, Object> routes;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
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

(Dio, _FakeAdapter) _dio(Map<String, Object> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (dio, adapter);
}

Map<String, dynamic> _card(String slug, {bool saved = false}) => {
  'id': '0190-$slug',
  'slug': slug,
  'date': '2026-12-14',
  'title': 'Card $slug',
  'category': 'Stillness',
  'cover_image': 'https://images.test/$slug.jpg',
  'reading_time_minutes': 2,
  'saved': saved,
};

Map<String, dynamic> _page({
  String reflection = 'Sit for a minute.',
  String question = 'What is still in you?',
  Map<String, dynamic>? audio,
}) => {
  'id': '0190-be-still',
  'slug': 'be-still',
  'date': '2026-12-15',
  'title': 'Be Still',
  'category': 'Awareness',
  'quote': 'Stillness is where you begin.',
  'author': 'Dr. Baffour Jan',
  'reflection': reflection,
  'cover_image': 'https://images.test/lake.jpg',
  'related_item': null,
  'body': '## Why it matters\n\nA **calm** mind sees.',
  'reading_time_minutes': 3,
  'cover_alt_text': 'A lake at dawn',
  'prompt_question': question,
  'prompt_guidance': 'Take a breath first.',
  'share_excerpt': 'Stillness is where you begin.',
  'sharing_allowed': true,
  'canonical_url': 'https://www.jancosmicfoundation.org/inspirations/be-still',
  'saved': true,
  'reflected': false,
  'audio': audio,
  'more': [_card('one'), _card('two', saved: true)],
  'previous': _card('yesterday'),
  'next': null,
};

void main() {
  group('the page from the JIVA API', () {
    test('loads by id or slug without a trailing slash', () async {
      final (dio, adapter) = _dio({'GET inspirations/be-still': _page()});
      final page = await InspirationDetailRepository(dio).load('be-still');
      expect(adapter.calls, ['GET inspirations/be-still']);
      expect(page.id, '0190-be-still');
      expect(page.primaryQuote, 'Stillness is where you begin.');
      expect(page.heroImageUrl, 'https://images.test/lake.jpg');
      expect(page.heroAltText, 'A lake at dawn');
      expect(page.publishedAt, DateTime(2026, 12, 15));
      expect((page.saved, page.reflected), (true, false));
      expect(page.canonicalUrl, endsWith('/inspirations/be-still'));
    });

    test('the reflection opens the body when there is a question', () async {
      final page = DailyInspirationDetail.fromJson(_page());
      expect(page.prompt!.question, 'What is still in you?');
      expect(page.prompt!.guidance, 'Take a breath first.');
      expect(page.prompt!.status, 'open');
      expect(
        [for (final b in page.bodyBlocks) (b.type, b.text)],
        [
          (BlockType.paragraph, 'Sit for a minute.'),
          (BlockType.subheading, 'Why it matters'),
          (BlockType.paragraph, 'A calm mind sees.'),
        ],
      );
    });

    test('without a question the reflection becomes the question', () {
      final page = DailyInspirationDetail.fromJson(_page(question: ''));
      expect(page.prompt!.question, 'Sit for a minute.');
      expect(page.bodyBlocks.first.type, BlockType.subheading);
      final none = DailyInspirationDetail.fromJson(
        _page(question: '', reflection: ''),
      );
      expect(none.prompt, isNull);
    });

    test('more, previous and next become summaries', () {
      final page = DailyInspirationDetail.fromJson(_page());
      expect([for (final r in page.related) r.slug], ['one', 'two']);
      expect(page.related[1].saved, isTrue);
      expect(page.related[0].imageUrl, 'https://images.test/one.jpg');
      expect(page.previous!.slug, 'yesterday');
      expect(page.previous!.publishedAt, DateTime(2026, 12, 14));
      expect(page.next, isNull);
    });

    test('audio carries its url and length', () {
      final page = DailyInspirationDetail.fromJson(
        _page(
          audio: {
            'url': 'https://media.test/still.mp3',
            'title': 'Be Still',
            'duration_sec': 120,
          },
        ),
      );
      expect(page.audio!.url, 'https://media.test/still.mp3');
      expect(page.audio!.durationSeconds, 120);
      expect(DailyInspirationDetail.fromJson(_page()).audio, isNull);
    });

    test('a page that is gone is reported as not found', () async {
      final (dio, _) = _dio({});
      expect(
        InspirationDetailRepository(dio).load('gone'),
        throwsA(isA<InspirationNotFound>()),
      );
    });

    test('save and reflect use PUT and DELETE', () async {
      final (dio, adapter) = _dio({
        'PUT inspirations/be-still/saved': 204,
        'DELETE inspirations/be-still/saved': 204,
        'PUT inspirations/be-still/reflection': 204,
        'DELETE inspirations/be-still/reflection': 204,
      });
      final repo = InspirationDetailRepository(dio);
      expect(await repo.setSaved('be-still', saved: true), isTrue);
      expect(await repo.setSaved('be-still', saved: false), isFalse);
      expect(await repo.setReflected('be-still', reflected: true), isTrue);
      expect(await repo.setReflected('be-still', reflected: false), isFalse);
      expect(adapter.calls, [
        'PUT inspirations/be-still/saved',
        'DELETE inspirations/be-still/saved',
        'PUT inspirations/be-still/reflection',
        'DELETE inspirations/be-still/reflection',
      ]);
    });

    test('a failed save is not reported as saved', () async {
      final (dio, _) = _dio({'PUT inspirations/be-still/saved': 401});
      expect(
        InspirationDetailRepository(dio).setSaved('be-still', saved: true),
        throwsA(isA<DioException>()),
      );
    });
  });

  test('share data from the JIVA API', () async {
    final (dio, adapter) = _dio({
      'GET inspirations/be-still/share-data': {
        'id': '0190-be-still',
        'slug': 'be-still',
        'share_excerpt': 'Stillness is where you begin.',
        'author': 'Dr. Baffour Jan',
        'category': 'Awareness',
        'date': '2026-12-15',
        'canonical_url':
            'https://www.jancosmicfoundation.org/inspirations/be-still',
        'website_label': 'jancosmicfoundation.org',
        'sharing_allowed': true,
        'default_template_id': 'cosmic',
        'templates': [
          {
            'id': 'cosmic',
            'name': 'Cosmic',
            'recommended_text_color': 'light',
            'formats': ['square', 'story'],
          },
          {
            'id': 'light',
            'name': 'Light',
            'recommended_text_color': 'dark',
            'formats': ['square'],
          },
        ],
      },
    });
    final data = await ShareCardRepository(dio).load('be-still');
    expect(adapter.calls, ['GET inspirations/be-still/share-data']);
    expect(data.inspirationId, '0190-be-still');
    expect(data.websiteLabel, 'jancosmicfoundation.org');
    expect(data.sourceLabel, 'Dr. Baffour Jan');
    expect(data.templates.first.supports(ShareCardFormat.story), isTrue);
    expect(data.templates[1].recommendedTextColor, ShareCardTextColorMode.dark);
  });

  test('designs without artwork in this release are left out', () {
    final data = ShareCardData.fromJson({
      'id': '0190-be-still',
      'templates': [
        {
          'id': 'aurora', // added by staff before an app release has it
          'name': 'Aurora',
          'recommended_text_color': 'light',
          'formats': ['square', 'story'],
        },
        {
          'id': 'dawn', // only square artwork ships
          'name': 'Dawn',
          'recommended_text_color': 'light',
          'formats': ['square', 'story'],
        },
      ],
    });
    expect([for (final t in data.templates) t.id], ['dawn']);
    expect(data.templates.single.formats, [ShareCardFormat.square]);
  });

  group('Markdown body', () {
    List<(BlockType, String)> read(String md) => [
      for (final b in markdownToBlocks(md))
        (b.type, b.items.isEmpty ? b.text : b.items.join('|')),
    ];

    test('headings, rules and paragraphs', () {
      expect(read('# Title\n\nOne line\nwraps on.\n\n---\n\n### Small'), [
        (BlockType.heading, 'Title'),
        (BlockType.paragraph, 'One line wraps on.'),
        (BlockType.divider, ''),
        (BlockType.subheading, 'Small'),
      ]);
    });

    test('a quote keeps its source', () {
      final blocks = markdownToBlocks(
        '> Be here.\n> Now.\n> — Dr. Baffour Jan',
      );
      expect(blocks.single.type, BlockType.pullQuote);
      expect(blocks.single.text, 'Be here. Now.');
      expect(blocks.single.source, 'Dr. Baffour Jan');
    });

    test('lists, even right under a paragraph', () {
      expect(read('Try this:\n- breathe\n- *notice*\n\n1. sit\n2) rest'), [
        (BlockType.paragraph, 'Try this:'),
        (BlockType.bulletList, 'breathe|notice'),
        (BlockType.numberedList, 'sit|rest'),
      ]);
    });

    test('an image on its own line', () {
      final block = markdownToBlocks(
        '![A lake](https://images.test/a.jpg)',
      ).single;
      expect(block.type, BlockType.image);
      expect(
        (block.imageUrl, block.altText),
        ('https://images.test/a.jpg', 'A lake'),
      );
    });

    test('inline marks become plain text', () {
      expect(
        plainText(
          r'**Bold**, _soft_, `code`, [a link](https://x.test) and 2\*3',
        ),
        'Bold, soft, code, a link and 2*3',
      );
      expect(plainText('snake_case_words stay'), 'snake_case_words stay');
    });

    test('an empty body has no blocks', () {
      expect(markdownToBlocks('  \n\n'), isEmpty);
    });
  });
}
