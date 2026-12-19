import 'package:flutter/foundation.dart';
import 'package:jcf_models/jcf_models.dart';

import '../downloads/download_models.dart';

/// Learn models (designs 5.1–5.5, 5.13, 5.14, 5.27) that only the app's
/// Learn screens use. The shared [Teaching] row lives in jcf_models.

/// How the library is sorted (design 5.2).
enum LibrarySort { newest, oldest, shortest, longest, course }

/// Length buckets in the filter sheet (design 5.4). The server owns the
/// boundaries: under 10 minutes, 10–30, over 30.
const libraryLengths = ['short', 'medium', 'long'];

/// The library's formats, in chip order (design 5.2).
const libraryKinds = ['video', 'audio', 'written'];

/// Everything that narrows the library. One value, so a change resets
/// paging in one place.
@immutable
class LibraryQuery {
  const LibraryQuery({
    this.kinds = const {},
    this.topics = const {},
    this.lengths = const {},
    this.languages = const {},
    this.sort = LibrarySort.newest,
    this.series,
    this.search = '',
    this.freeOnly = false,
    this.downloadedOnly = false,
  });

  final Set<String> kinds;
  final Set<String> topics;
  final Set<String> lengths;
  final Set<String> languages;
  final LibrarySort sort;

  /// A course's slug: its lessons, in course order.
  final String? series;
  final String search;

  /// Only teachings open to everyone ("See similar free teachings").
  final bool freeOnly;

  /// Only what is on the device (design 5.3, downloads 5.20): answered
  /// from the local downloads, so it works with no signal.
  final bool downloadedOnly;

  /// What the filter button's badge counts: everything chosen in the
  /// sheet except formats, which the chips above already show.
  int get sheetCount =>
      topics.length +
      lengths.length +
      languages.length +
      (downloadedOnly ? 1 : 0);

  bool get hasFilters =>
      kinds.isNotEmpty || sheetCount > 0 || freeOnly || search.isNotEmpty;

  LibraryQuery copyWith({
    Set<String>? kinds,
    Set<String>? topics,
    Set<String>? lengths,
    Set<String>? languages,
    LibrarySort? sort,
    String? search,
    bool? freeOnly,
    bool? downloadedOnly,
  }) => LibraryQuery(
    kinds: kinds ?? this.kinds,
    topics: topics ?? this.topics,
    lengths: lengths ?? this.lengths,
    languages: languages ?? this.languages,
    sort: sort ?? this.sort,
    series: series,
    search: search ?? this.search,
    freeOnly: freeOnly ?? this.freeOnly,
    downloadedOnly: downloadedOnly ?? this.downloadedOnly,
  );

  /// Clears what the sheet's "Clear all" clears; the course, the search
  /// and the sort stay.
  LibraryQuery cleared() => LibraryQuery(
    sort: sort,
    series: series,
    search: search,
    freeOnly: freeOnly,
  );

  /// The JIVA library's query (`GET /v1/content/library`): teachings in
  /// every section; members-only ones come back locked. "Course order" and
  /// [series] have no JIVA equivalent yet and fall back to newest (D-345).
  Map<String, String> toParams() {
    String join(Iterable<String> values) => (values.toList()..sort()).join(',');
    return {
      'type': 'TEACHING',
      if (kinds.isNotEmpty) 'kind': join(kinds.map((k) => k.toUpperCase())),
      if (topics.isNotEmpty) 'tag': join(topics),
      if (lengths.isNotEmpty)
        'length': join(lengths.map((l) => l.toUpperCase())),
      if (languages.isNotEmpty) 'language': join(languages),
      if (search.isNotEmpty) 'q': search,
      if (freeOnly) 'open': 'true',
      'sort': switch (sort) {
        LibrarySort.oldest => 'OLDEST',
        LibrarySort.shortest => 'SHORTEST',
        LibrarySort.longest => 'LONGEST',
        LibrarySort.newest || LibrarySort.course => 'NEWEST',
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      other is LibraryQuery &&
      setEquals(other.kinds, kinds) &&
      setEquals(other.topics, topics) &&
      setEquals(other.lengths, lengths) &&
      setEquals(other.languages, languages) &&
      other.sort == sort &&
      other.series == series &&
      other.search == search &&
      other.freeOnly == freeOnly &&
      other.downloadedOnly == downloadedOnly;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(kinds),
    Object.hashAllUnordered(topics),
    Object.hashAllUnordered(lengths),
    Object.hashAllUnordered(languages),
    sort,
    series,
    search,
    freeOnly,
    downloadedOnly,
  );
}

/// A value the filter sheet offers, with how many teachings carry it.
@immutable
class FacetValue {
  const FacetValue({
    required this.value,
    required this.label,
    required this.count,
  });

  final String value;
  final String label;
  final int count;
}

/// What the filter sheet and the language screen may offer (only values
/// that have content).
@immutable
class TeachingFacets {
  const TeachingFacets({
    this.total = 0,
    this.topics = const [],
    this.languages = const [],
  });

  final int total;
  final List<FacetValue> topics;
  final List<FacetValue> languages;

  factory TeachingFacets.fromJson(Map<String, dynamic> json) => TeachingFacets(
    total: json['total'] as int? ?? 0,
    topics: [
      for (final row in (json['topics'] as List? ?? const []))
        FacetValue(
          value: row['slug'] as String,
          label: row['name'] as String? ?? '',
          count: row['count'] as int? ?? 0,
        ),
    ],
    languages: languagesFromJson(json['languages'] as List?),
  );

  static List<FacetValue> languagesFromJson(List? rows) => [
    for (final row in (rows ?? const []))
      FacetValue(
        value: row['code'] as String,
        label: row['label'] as String? ?? '',
        count: row['count'] as int? ?? 0,
      ),
  ];
}

@immutable
class TeachingChapter {
  const TeachingChapter({required this.atSeconds, required this.title});

  final int atSeconds;
  final String title;

  factory TeachingChapter.fromJson(Map<String, dynamic> json) =>
      TeachingChapter(
        atSeconds: json['at_seconds'] as int? ?? 0,
        title: json['title'] as String? ?? '',
      );
}

/// The lesson to finish first (design 5.14). Built from the teaching
/// page's `prerequisite` or a Continue learning lesson's.
@immutable
class PrerequisiteInfo {
  const PrerequisiteInfo({
    required this.title,
    this.slug,
    this.lessonType,
    this.durationSeconds,
    this.status,
  });

  final String title;
  final String? slug;

  /// video | audio | written | reflection | … — for the row's icon.
  final String? lessonType;
  final int? durationSeconds;

  /// not_started | in_progress | completed
  final String? status;
}

/// Why a locked teaching is locked, and what opens it (design 5.13).
@immutable
class LockedAccess {
  const LockedAccess({
    required this.reason,
    this.pathName = '',
    this.levelName = '',
    this.aboutUrl = '',
  });

  /// sign_in (a guest) | tier (a member who is not yet a student)
  final String reason;
  final String pathName;
  final String levelName;
  final String aboutUrl;

  bool get needsSignIn => reason == 'sign_in';

  factory LockedAccess.fromJson(Map<String, dynamic>? json) => LockedAccess(
    reason: json?['reason'] as String? ?? 'tier',
    pathName: json?['path_name'] as String? ?? '',
    levelName: json?['level_name'] as String? ?? '',
    aboutUrl: json?['about_url'] as String? ?? '',
  );
}

/// The same teaching in another language ("Also in Twi", design 5.8).
@immutable
class TeachingTranslation {
  const TeachingTranslation({
    required this.slug,
    required this.language,
    this.topic = '',
  });

  final String slug;
  final String language;
  final String topic;

  factory TeachingTranslation.fromJson(Map<String, dynamic> json) =>
      TeachingTranslation(
        slug: json['slug'] as String,
        language: json['language'] as String? ?? '',
        topic: json['topic'] as String? ?? '',
      );
}

/// One lesson of the course a teaching belongs to — the audio queue and
/// the video player's "Next teaching" (designs 5.6, 5.7).
@immutable
class SeriesItem {
  const SeriesItem({
    required this.id,
    required this.slug,
    required this.topic,
    this.author = '',
    this.kind = 'video',
    this.durationSeconds,
    this.thumbnailUrl = '',
    this.locked = false,
    this.courseSlug,
  });

  final int id;
  final String slug;

  /// Set for a JIVA course lesson, which is opened through its course.
  final String? courseSlug;
  final String topic;
  final String author;

  /// video | audio | written
  final String kind;
  final int? durationSeconds;
  final String thumbnailUrl;
  final bool locked;

  factory SeriesItem.fromJson(Map<String, dynamic> json) => SeriesItem(
    id: json['id'] as int,
    slug: json['slug'] as String,
    topic: json['topic'] as String? ?? '',
    author: json['author'] as String? ?? '',
    kind: json['kind'] as String? ?? 'video',
    durationSeconds: json['duration_seconds'] as int?,
    thumbnailUrl: json['thumbnail_url'] as String? ?? '',
    locked: json['is_locked'] as bool? ?? false,
  );
}

/// The lesson before or after this one in its course (design 5.11).
@immutable
class CourseNeighbour {
  const CourseNeighbour({
    required this.slug,
    required this.title,
    required this.index,
    this.locked = false,
  });

  final String slug;
  final String title;

  /// 1-based, across the course.
  final int index;
  final bool locked;

  static CourseNeighbour? fromJson(Map<String, dynamic>? json) =>
      json == null || json['slug'] == null
      ? null
      : CourseNeighbour(
          slug: json['slug'] as String,
          title: json['title'] as String? ?? '',
          index: json['index'] as int? ?? 1,
          locked: json['is_locked'] as bool? ?? false,
        );
}

/// Where a teaching sits in its course: "3 of 6", the queue, its module
/// and the lessons either side.
@immutable
class SeriesPosition {
  const SeriesPosition({
    required this.seriesTitle,
    required this.index,
    required this.total,
    this.items = const [],
    this.seriesSlug = '',
    this.moduleIndex,
    this.moduleTitle = '',
    this.moduleLessonIndex,
    this.moduleLessonCount,
    this.previousLesson,
    this.nextLesson,
  });

  final String seriesTitle;
  final String seriesSlug;

  /// 1-based; null for a lesson outside any module.
  final int? moduleIndex;
  final String moduleTitle;
  final int? moduleLessonIndex;
  final int? moduleLessonCount;

  /// The lessons either side in course order, locked or not.
  final CourseNeighbour? previousLesson;
  final CourseNeighbour? nextLesson;

  /// 1-based.
  final int index;
  final int total;
  final List<SeriesItem> items;

  /// The first open lesson after this one, or null at the end.
  SeriesItem? get next {
    for (final item in items.skip(index)) {
      if (!item.locked) return item;
    }
    return null;
  }

  static SeriesPosition? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return SeriesPosition(
      seriesTitle: json['series_title'] as String? ?? '',
      seriesSlug: json['series_slug'] as String? ?? '',
      index: json['index'] as int? ?? 1,
      total: json['total'] as int? ?? 1,
      moduleIndex: json['module_index'] as int?,
      moduleTitle: json['module_title'] as String? ?? '',
      moduleLessonIndex: json['module_lesson_index'] as int?,
      moduleLessonCount: json['module_lesson_count'] as int?,
      previousLesson: CourseNeighbour.fromJson(
        json['previous'] as Map<String, dynamic>?,
      ),
      nextLesson: CourseNeighbour.fromJson(
        json['next'] as Map<String, dynamic>?,
      ),
      items: [
        for (final row in (json['items'] as List? ?? const []))
          SeriesItem.fromJson(row as Map<String, dynamic>),
      ],
    );
  }
}

/// Something to take away from a lesson (design 5.11). It follows the
/// teaching's tier: only an open teaching page carries resources.
@immutable
class TeachingResource {
  const TeachingResource({
    required this.id,
    required this.title,
    required this.kind,
    required this.url,
  });

  final int id;
  final String title;

  /// pdf | link | audio
  final String kind;
  final String url;

  factory TeachingResource.fromJson(Map<String, dynamic> json) =>
      TeachingResource(
        id: json['id'] as int? ?? 0,
        title: json['title'] as String? ?? '',
        kind: json['kind'] as String? ?? 'link',
        url: json['url'] as String? ?? '',
      );
}

/// The signed-in reader's saved place in a teaching.
@immutable
class SavedProgress {
  const SavedProgress({
    this.percent = 0,
    this.positionSeconds,
    this.completed = false,
  });

  final int percent;
  final int? positionSeconds;
  final bool completed;

  static SavedProgress? fromJson(Map<String, dynamic>? json) => json == null
      ? null
      : SavedProgress(
          percent: json['percent'] as int? ?? 0,
          positionSeconds: json['position_seconds'] as int?,
          completed: json['completed'] as bool? ?? false,
        );
}

/// The teaching page (design 5.5), or its locked preview (5.13).
@immutable
class TeachingDetail {
  const TeachingDetail({
    required this.teaching,
    this.itemId = '',
    this.lessonId = '',
    this.locked = false,
    this.chapters = const [],
    this.saved = false,
    this.shareUrl = '',
    this.access,
    this.prerequisite,
    this.captionsUrl = '',
    this.body = '',
    this.readMinutes,
    this.translations = const [],
    this.seriesPosition,
    this.progress,
    this.resources = const [],
    this.download = const DownloadOffer(),
  });

  final Teaching teaching;

  /// The JIVA API's id for the item (a UUID): saving and progress use it.
  final String itemId;

  /// A course lesson's id in the JIVA API (a UUID): its progress goes to
  /// `learning/lessons/<id>/progress`. Lessons cannot be saved.
  final String lessonId;
  final bool locked;
  final List<TeachingChapter> chapters;
  final bool saved;
  final String shareUrl;

  /// Present only when [locked].
  final LockedAccess? access;

  /// Present only when this lesson needs another finished first and it
  /// is not yet.
  final PrerequisiteInfo? prerequisite;

  /// WebVTT captions for the video (D-111); empty when there are none.
  final String captionsUrl;

  /// A written teaching's text, in Markdown (D-134).
  final String body;

  /// The server's read time from the body's word count.
  final int? readMinutes;
  final List<TeachingTranslation> translations;
  final SeriesPosition? seriesPosition;

  /// Null for a guest or before the first open.
  final SavedProgress? progress;

  /// Worksheets, links and audio (design 5.11).
  final List<TeachingResource> resources;

  /// Whether this reader may take it offline, by quality (D-123).
  final DownloadOffer download;

  bool get hasMedia =>
      teaching.youtubeUrl.isNotEmpty || teaching.mediaUrl.isNotEmpty;

  /// A file the app can play itself (R2-hosted).
  bool get hasHostedMedia => teaching.mediaUrl.isNotEmpty;

  /// Only a YouTube link: opens YouTube (D-121).
  bool get isYouTubeOnly => !hasHostedMedia && teaching.youtubeUrl.isNotEmpty;

  bool get isWritten => teaching.effectiveKind == 'written';

  /// Something the Play (or Read) button can open.
  bool get isOpenable => isWritten || hasMedia;

  /// Whether Save applies: only JIVA items (and the old server's
  /// teachings) can be saved, not course lessons.
  bool get canSave => lessonId.isEmpty;

  TeachingDetail copyWith({bool? saved, String? itemId}) => TeachingDetail(
    teaching: teaching,
    itemId: itemId ?? this.itemId,
    lessonId: lessonId,
    locked: locked,
    chapters: chapters,
    saved: saved ?? this.saved,
    shareUrl: shareUrl,
    access: access,
    prerequisite: prerequisite,
    captionsUrl: captionsUrl,
    body: body,
    readMinutes: readMinutes,
    translations: translations,
    seriesPosition: seriesPosition,
    progress: progress,
    resources: resources,
    download: download,
  );

  factory TeachingDetail.fromJson(Map<String, dynamic> json) {
    final pre = json['prerequisite'] as Map<String, dynamic>?;
    final blocks =
        pre != null &&
        (pre['required'] as bool? ?? false) &&
        !(pre['satisfied'] as bool? ?? true);
    final locked = json['locked'] as bool? ?? false;
    return TeachingDetail(
      teaching: Teaching.fromJson(json),
      locked: locked,
      chapters: [
        for (final row in (json['chapters'] as List? ?? const []))
          TeachingChapter.fromJson(row as Map<String, dynamic>),
      ],
      saved: json['saved'] as bool? ?? false,
      shareUrl: json['share_url'] as String? ?? '',
      access: locked
          ? LockedAccess.fromJson(json['access'] as Map<String, dynamic>?)
          : null,
      prerequisite: blocks
          ? PrerequisiteInfo(
              title: pre['prerequisite_title'] as String? ?? '',
              slug: _nonEmpty(pre['prerequisite_lesson_slug'] as String?),
              lessonType: pre['prerequisite_lesson_type'] as String?,
              durationSeconds: pre['prerequisite_duration_seconds'] as int?,
              status: pre['prerequisite_status'] as String?,
            )
          : null,
      captionsUrl: json['captions_url'] as String? ?? '',
      body: json['body'] as String? ?? '',
      readMinutes: json['read_minutes'] as int?,
      translations: [
        for (final row in (json['translations'] as List? ?? const []))
          TeachingTranslation.fromJson(row as Map<String, dynamic>),
      ],
      seriesPosition: SeriesPosition.fromJson(
        json['series_position'] as Map<String, dynamic>?,
      ),
      progress: SavedProgress.fromJson(
        json['progress'] as Map<String, dynamic>?,
      ),
      resources: [
        for (final row in (json['resources'] as List? ?? const []))
          TeachingResource.fromJson(row as Map<String, dynamic>),
      ],
      download: DownloadOffer.fromJson(json['download']),
    );
  }
}

String? _nonEmpty(String? value) =>
    value == null || value.isEmpty ? null : value;

/// A course in the Courses tab and the "Start here" card (design 5.1).
@immutable
class SeriesSummary {
  const SeriesSummary({
    required this.id,
    required this.slug,
    required this.title,
    this.description = '',
    this.coverUrl = '',
    this.category = 'other',
    this.teachingCount = 0,
    this.totalDurationSeconds = 0,
    this.isFree = true,
    this.firstLessonSlug,
    this.facilitator = '',
    this.moduleCount = 0,
    this.audience = 'public',
    this.progress,
  });

  /// The JIVA API's course id (a UUID), or the old server's number.
  final String id;
  final String slug;
  final String title;
  final String description;
  final String coverUrl;
  final String category;
  final int teachingCount;
  final int totalDurationSeconds;
  final bool isFree;
  final String? firstLessonSlug;
  final String facilitator;
  final int moduleCount;

  /// public | members | students | mixed — the card's badge (D-141).
  final String audience;

  /// The signed-in reader's progress; null for a guest or an older
  /// server.
  final CourseProgressSummary? progress;

  /// Started and not finished, or finished: what the card's badge and
  /// bar show instead of the audience.
  bool get isStarted => progress != null && progress!.status != 'not_started';

  factory SeriesSummary.fromJson(Map<String, dynamic> json) => SeriesSummary(
    id: '${json['id']}',
    slug: json['slug'] as String,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    coverUrl: json['cover_url'] as String? ?? '',
    category: json['category'] as String? ?? 'other',
    teachingCount:
        json['lesson_count'] as int? ?? json['teaching_count'] as int? ?? 0,
    totalDurationSeconds: json['total_duration_seconds'] as int? ?? 0,
    isFree: json['is_free'] as bool? ?? true,
    firstLessonSlug: json['first_lesson_slug'] as String?,
    facilitator: json['facilitator'] as String? ?? '',
    moduleCount: json['module_count'] as int? ?? 0,
    audience:
        json['audience'] as String? ??
        ((json['is_free'] as bool? ?? true) ? 'public' : 'students'),
    progress: CourseProgressSummary.fromJson(
      json['progress'] as Map<String, dynamic>?,
    ),
  );
}

/// A course's progress on its card and page.
@immutable
class CourseProgressSummary {
  const CourseProgressSummary({
    this.percent = 0,
    this.status = 'not_started',
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
  });

  final int percent;

  /// not_started | in_progress | completed
  final String status;
  final int lessonsDone;
  final int lessonsTotal;

  static CourseProgressSummary? fromJson(Map<String, dynamic>? json) =>
      json == null
      ? null
      : CourseProgressSummary(
          percent: ((json['percent'] as num?) ?? 0).round().clamp(0, 100),
          status: json['status'] as String? ?? 'not_started',
          lessonsDone: json['lessons_done'] as int? ?? 0,
          lessonsTotal: json['lessons_total'] as int? ?? 0,
        );
}

/// The teaching-language choice (design 5.27). Empty [languages] means
/// every language.
@immutable
class ContentLanguagePrefs {
  const ContentLanguagePrefs({
    this.languages = const [],
    this.fallbackEnglish = true,
    this.available = const [],
  });

  final List<String> languages;
  final bool fallbackEnglish;

  /// Languages that have teachings, with counts, from the server.
  final List<FacetValue> available;

  /// The library's default language filter. Teachings are not linked
  /// across languages (D-10), so "fall back to English" adds English.
  Set<String> get libraryLanguages => languages.isEmpty
      ? const {}
      : {...languages, if (fallbackEnglish) 'english'};

  ContentLanguagePrefs copyWith({
    List<String>? languages,
    bool? fallbackEnglish,
    List<FacetValue>? available,
  }) => ContentLanguagePrefs(
    languages: languages ?? this.languages,
    fallbackEnglish: fallbackEnglish ?? this.fallbackEnglish,
    available: available ?? this.available,
  );
}
