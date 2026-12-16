import 'package:jcf_models/jcf_models.dart';

import 'teaching_models.dart';

/// The JIVA API's item page (`GET /v1/content/channels/{channel}/items/{slug}`,
/// an `ItemOut`) as the teaching page's model.
///
/// What JIVA has: the text (Markdown), the main video or audio, attachments,
/// tags, saved and the reader's place. What it has not (yet): chapters,
/// captions, other-language teachings, a course around it, a lesson to finish
/// first, downloads and a web page to share; those parts of the page stay
/// hidden (D-344).
TeachingDetail teachingDetailFromItem(
  Map<String, dynamic> json, {
  Map<String, String> tagNames = const {},
}) {
  final media = [
    for (final row in (json['media'] as List? ?? const []))
      row as Map<String, dynamic>,
  ];
  final primary = media.where((m) => m['role'] == 'PRIMARY').firstOrNull;
  final body = json['body'] as String? ?? '';
  final duration =
      primary?['duration_sec'] as int? ?? json['duration_sec'] as int?;
  final position = json['position_sec'] as int? ?? 0;
  final completed = json['completed'] as bool? ?? false;
  final tags = [
    for (final slug in (json['tags'] as List? ?? const []))
      TopicRef(slug: '$slug', name: tagNames['$slug'] ?? _titleCase('$slug')),
  ];

  return TeachingDetail(
    itemId: '${json['id'] ?? ''}',
    teaching: Teaching(
      id: 0,
      slug: json['slug'] as String? ?? '',
      topic: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      format: '',
      language: json['language'] as String? ?? 'en',
      tier: 'general',
      mediaKind: primary?['kind'] == 'AUDIO' ? 'audio' : 'video',
      isLocked: false,
      durationSeconds: duration,
      thumbnailUrl:
          json['thumbnail'] as String? ?? json['cover_image'] as String? ?? '',
      description: json['summary'] as String? ?? '',
      youtubeUrl: _externalUrl(primary),
      mediaUrl: primary?['url'] as String? ?? '',
      kind: primary == null && body.trim().isNotEmpty ? 'written' : '',
      topics: tags,
      createdAt: json['published_at'] is String
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
    ),
    saved: json['saved'] as bool? ?? false,
    body: body,
    readMinutes: body.trim().isEmpty ? null : readMinutesFor(body),
    progress: position > 0 || completed
        ? SavedProgress(
            percent: completed
                ? 100
                : duration == null || duration <= 0
                ? 0
                : (position * 100 ~/ duration).clamp(0, 100),
            positionSeconds: position,
            completed: completed,
          )
        : null,
    resources: [
      for (final (index, m) in media.indexed)
        if (m['role'] == 'ATTACHMENT' && _resourceUrl(m).isNotEmpty)
          TeachingResource(
            id: index,
            title: (m['title'] as String? ?? '').isNotEmpty
                ? m['title'] as String
                : json['title'] as String? ?? '',
            kind: switch (m['kind']) {
              'DOCUMENT' => 'pdf',
              'AUDIO' when m['provider'] == 'R2' => 'audio',
              _ => 'link',
            },
            url: _resourceUrl(m),
          ),
    ],
  );
}

/// About 200 words a minute, never less than one.
int readMinutesFor(String body) {
  final words = body.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  return words <= 200 ? 1 : (words / 200).round();
}

/// A YouTube or Vimeo video's page, opened outside the app (D-121).
String _externalUrl(Map<String, dynamic>? media) {
  final id = media?['provider_id'] as String? ?? '';
  if (id.isEmpty) return '';
  return switch (media?['provider']) {
    'YOUTUBE' => 'https://www.youtube.com/watch?v=$id',
    'VIMEO' => 'https://vimeo.com/$id',
    _ => '',
  };
}

String _resourceUrl(Map<String, dynamic> media) =>
    media['url'] as String? ?? _externalUrl(media);

String _titleCase(String slug) => slug
    .split(RegExp('[-_]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
