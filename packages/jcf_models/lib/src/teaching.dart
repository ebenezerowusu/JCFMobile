/// A topic a teaching is tagged with (Awareness, Healing…), edited by staff.
class TopicRef {
  const TopicRef({required this.slug, required this.name});

  final String slug;
  final String name;

  factory TopicRef.fromJson(Map<String, dynamic> json) => TopicRef(
        slug: json['slug'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}

/// A lesson/teaching (mirrors the API's teaching serializers).
class Teaching {
  const Teaching({
    required this.id,
    required this.slug,
    required this.topic,
    this.author = '',
    required this.format,
    required this.language,
    required this.tier,
    required this.mediaKind,
    required this.isLocked,
    this.durationSeconds,
    this.thumbnailUrl = '',
    this.seriesSlug,
    this.description = '',
    this.youtubeUrl = '',
    this.mediaUrl = '',
    this.kind = '',
    this.lessonType = '',
    this.topics = const [],
    this.pathName = '',
    this.createdAt,
  });

  final int id;
  final String slug;
  final String topic;
  final String author;
  final String format;
  final String language;
  final String tier; // 'general' | 'premium'
  final String mediaKind; // 'video' | 'audio'
  final bool isLocked;
  final int? durationSeconds;
  final String thumbnailUrl;
  final String? seriesSlug;

  /// video | audio | written — the library's format, derived on the server
  /// from the lesson type and media kind. Empty from an older server.
  final String kind;
  final String lessonType;
  final List<TopicRef> topics;

  /// What opens a locked teaching ("InnerSpace path"); empty when open.
  final String pathName;
  final DateTime? createdAt;

  // Detail-only fields
  final String description;
  final String youtubeUrl;
  final String mediaUrl;

  bool get isPremium => tier == 'premium';

  bool get isFree => !isPremium;

  /// [kind], falling back to the media kind for an older server.
  String get effectiveKind => kind.isNotEmpty ? kind : mediaKind;

  factory Teaching.fromJson(Map<String, dynamic> json) => Teaching(
        id: json['id'] as int,
        slug: json['slug'] as String,
        topic: json['topic'] as String,
        author: json['author'] as String? ?? '',
        format: json['format'] as String? ?? '',
        language: json['language'] as String? ?? '',
        tier: json['tier'] as String? ?? 'general',
        mediaKind: json['media_kind'] as String? ?? 'video',
        isLocked: json['is_locked'] as bool? ?? false,
        durationSeconds: json['duration_seconds'] as int?,
        thumbnailUrl: json['thumbnail_url'] as String? ?? '',
        seriesSlug: json['series'] as String?,
        description: json['description'] as String? ?? '',
        youtubeUrl: json['youtube_url'] as String? ?? '',
        mediaUrl: json['media_url'] as String? ?? '',
        kind: json['kind'] as String? ?? '',
        lessonType: json['lesson_type'] as String? ?? '',
        topics: [
          for (final row in (json['topics'] as List? ?? const []))
            if (row is Map<String, dynamic>) TopicRef.fromJson(row),
        ],
        pathName: json['path_name'] as String? ?? '',
        createdAt: json['created_at'] is String
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}
