import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'inspiration_markdown.dart';

/// Body block types the reader knows how to draw (see inspiration_markdown.dart).
/// Anything else is ignored rather than crashing the article.
enum BlockType {
  paragraph,
  heading,
  subheading,
  pullQuote,
  image,
  bulletList,
  numberedList,
  divider,
  unsupported,
}

class InspirationBlock {
  const InspirationBlock({
    required this.id,
    required this.type,
    required this.text,
    required this.source,
    required this.imageUrl,
    required this.altText,
    required this.caption,
    required this.items,
  });

  final int id;
  final BlockType type;
  final String text;
  final String source;
  final String imageUrl;
  final String altText;
  final String caption;
  final List<String> items;
}

class ReflectionPrompt {
  const ReflectionPrompt({
    required this.question,
    required this.guidance,
    required this.status,
  });

  final String question;
  final String guidance;
  final String status; // open | reflected
}

class InspirationAudio {
  const InspirationAudio({
    required this.url,
    required this.title,
    this.durationSeconds,
  });

  final String url;
  final String title;
  final int? durationSeconds;

  factory InspirationAudio.fromJson(Map<String, dynamic> json) =>
      InspirationAudio(
        url: json['url'] as String? ?? '',
        title: json['title'] as String? ?? '',
        durationSeconds: json['duration_sec'] as int?,
      );
}

/// A lightweight inspiration reference: related cards and previous/next.
class InspirationSummary {
  const InspirationSummary({
    required this.id,
    required this.slug,
    required this.category,
    required this.title,
    required this.readingTimeMinutes,
    required this.saved,
    this.imageUrl = '',
    this.publishedAt,
  });

  final String id;
  final String slug;
  final String category;
  final String title;
  final int readingTimeMinutes;
  final bool saved;
  final String imageUrl;
  final DateTime? publishedAt;

  factory InspirationSummary.fromJson(Map<String, dynamic> json) =>
      InspirationSummary(
        id: '${json['id'] ?? ''}',
        slug: json['slug'] as String? ?? '',
        category: json['category'] as String? ?? '',
        title: json['title'] as String? ?? '',
        readingTimeMinutes: json['reading_time_minutes'] as int? ?? 1,
        saved: json['saved'] as bool? ?? false,
        imageUrl: json['cover_image'] as String? ?? '',
        publishedAt: _day(json['date']),
      );
}

class DailyInspirationDetail {
  const DailyInspirationDetail({
    required this.id,
    required this.slug,
    required this.category,
    required this.title,
    required this.primaryQuote,
    required this.shareExcerpt,
    required this.readingTimeMinutes,
    required this.heroImageUrl,
    required this.heroAltText,
    required this.bodyBlocks,
    required this.saved,
    required this.reflected,
    required this.sharingAllowed,
    required this.canonicalUrl,
    required this.related,
    this.author,
    this.publishedAt,
    this.prompt,
    this.audio,
    this.previous,
    this.next,
  });

  final String id;
  final String slug;
  final String category;
  final String title;
  final String primaryQuote;
  final String shareExcerpt;
  final int readingTimeMinutes;
  final String heroImageUrl;
  final String heroAltText;
  final List<InspirationBlock> bodyBlocks;
  final bool saved;
  final bool reflected;
  final bool sharingAllowed;
  final String canonicalUrl;
  final List<InspirationSummary> related;

  /// Not every inspiration is attributed.
  final String? author;
  final DateTime? publishedAt;
  final ReflectionPrompt? prompt;
  final InspirationAudio? audio;
  final InspirationSummary? previous;
  final InspirationSummary? next;

  DailyInspirationDetail copyWith({bool? saved, bool? reflected}) =>
      DailyInspirationDetail(
        id: id,
        slug: slug,
        category: category,
        title: title,
        primaryQuote: primaryQuote,
        shareExcerpt: shareExcerpt,
        readingTimeMinutes: readingTimeMinutes,
        heroImageUrl: heroImageUrl,
        heroAltText: heroAltText,
        bodyBlocks: bodyBlocks,
        saved: saved ?? this.saved,
        reflected: reflected ?? this.reflected,
        sharingAllowed: sharingAllowed,
        canonicalUrl: canonicalUrl,
        related: related,
        author: author,
        publishedAt: publishedAt,
        prompt: prompt,
        audio: audio,
        previous: previous,
        next: next,
      );

  /// Reads the JIVA API's page (`GET /v1/inspirations/{id-or-slug}`). The
  /// body arrives as Markdown and is split into blocks here. The short
  /// reflection opens the body when there is a separate question; otherwise
  /// it is the question, as it always was.
  factory DailyInspirationDetail.fromJson(Map<String, dynamic> json) {
    final audio = json['audio'] as Map<String, dynamic>?;
    final previous = json['previous'] as Map<String, dynamic>?;
    final next = json['next'] as Map<String, dynamic>?;
    final reflection = (json['reflection'] as String? ?? '').trim();
    final question = (json['prompt_question'] as String? ?? '').trim();
    final blocks = markdownToBlocks(json['body'] as String? ?? '');
    if (question.isNotEmpty && reflection.isNotEmpty) {
      blocks.insert(
        0,
        InspirationBlock(
          id: 0,
          type: BlockType.paragraph,
          text: reflection,
          source: '',
          imageUrl: '',
          altText: '',
          caption: '',
          items: const [],
        ),
      );
    }
    final promptQuestion = question.isNotEmpty ? question : reflection;
    final reflected = json['reflected'] as bool? ?? false;
    final author = (json['author'] as String? ?? '').trim();
    return DailyInspirationDetail(
      id: '${json['id'] ?? ''}',
      slug: json['slug'] as String? ?? '',
      category: json['category'] as String? ?? '',
      title: json['title'] as String? ?? '',
      primaryQuote: json['quote'] as String? ?? '',
      shareExcerpt: json['share_excerpt'] as String? ?? '',
      readingTimeMinutes: json['reading_time_minutes'] as int? ?? 1,
      heroImageUrl: json['cover_image'] as String? ?? '',
      heroAltText: json['cover_alt_text'] as String? ?? '',
      bodyBlocks: blocks,
      saved: json['saved'] as bool? ?? false,
      reflected: reflected,
      sharingAllowed: json['sharing_allowed'] as bool? ?? true,
      canonicalUrl: json['canonical_url'] as String? ?? '',
      related: [
        for (final row in (json['more'] as List? ?? []))
          InspirationSummary.fromJson(row as Map<String, dynamic>),
      ],
      author: author.isEmpty ? null : author,
      publishedAt: _day(json['date']),
      prompt: promptQuestion.isEmpty
          ? null
          : ReflectionPrompt(
              question: promptQuestion,
              guidance: json['prompt_guidance'] as String? ?? '',
              status: reflected ? 'reflected' : 'open',
            ),
      audio: audio == null ? null : InspirationAudio.fromJson(audio),
      previous: previous == null ? null : InspirationSummary.fromJson(previous),
      next: next == null ? null : InspirationSummary.fromJson(next),
    );
  }
}

DateTime? _day(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// Thrown when a shared link points at content that no longer exists.
class InspirationNotFound implements Exception {
  const InspirationNotFound();
}

class InspirationDetailRepository {
  InspirationDetailRepository(this._dio);

  final Dio _dio;

  Future<DailyInspirationDetail> load(String identifier) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'inspirations/$identifier',
      );
      return DailyInspirationDetail.fromJson(res.data!);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 404 || status == 410) throw const InspirationNotFound();
      rethrow;
    }
  }

  /// Signed in only. The API answers 204, so success means it holds.
  Future<bool> setSaved(String identifier, {required bool saved}) async {
    final path = 'inspirations/$identifier/saved';
    await (saved ? _dio.put<void>(path) : _dio.delete<void>(path));
    return saved;
  }

  /// Records only that the member paused on the question; nothing they
  /// thought is sent.
  Future<bool> setReflected(
    String identifier, {
    required bool reflected,
  }) async {
    final path = 'inspirations/$identifier/reflection';
    await (reflected ? _dio.put<void>(path) : _dio.delete<void>(path));
    return reflected;
  }
}

final inspirationDetailRepositoryProvider =
    Provider<InspirationDetailRepository>(
      (ref) => InspirationDetailRepository(ref.watch(dioProvider)),
    );

/// The detail payload for one inspiration, keyed by id or slug.
final inspirationDetailProvider = FutureProvider.family
    .autoDispose<DailyInspirationDetail, String>((ref, identifier) {
      return ref.watch(inspirationDetailRepositoryProvider).load(identifier);
    });
