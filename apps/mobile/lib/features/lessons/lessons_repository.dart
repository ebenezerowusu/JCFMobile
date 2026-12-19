import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../home/home_api.dart' show teachingFromItem;
import 'course_api.dart';
import 'course_models.dart';
import 'teaching_api.dart';
import 'teaching_models.dart';

/// Teachings per library page.
const libraryPageSize = 20;

/// The JIVA sections a teaching link may point into, in the order tried.
const teachingChannels = ['MASTER', 'INNER_SPACE', 'FOUNDATION'];

class LessonsRepository {
  LessonsRepository(this._dio);

  final Dio _dio;

  /// The newest teachings, unfiltered (the guest home's public teaching).
  Future<Paginated<Teaching>> list({String? search}) =>
      library(LibraryQuery(search: search ?? ''));

  /// One page of the library (design 5.2) from the JIVA API. [page] is
  /// 1-based.
  Future<Paginated<Teaching>> library(
    LibraryQuery query, {
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'content/library',
      queryParameters: {
        ...query.toParams(),
        'limit': '$libraryPageSize',
        if (page > 1) 'offset': '${(page - 1) * libraryPageSize}',
      },
    );
    final data = res.data ?? const <String, dynamic>{};
    return Paginated(
      count: data['count'] as int? ?? 0,
      results: [
        for (final row in (data['items'] as List? ?? const []))
          teachingFromItem(row as Map<String, dynamic>),
      ],
      next: data['next_offset'] == null ? null : '${data['next_offset']}',
    );
  }

  /// How many teachings [query] finds — the filter sheet's "Show n".
  Future<int> count(LibraryQuery query) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'content/library',
      queryParameters: {...query.toParams(), 'limit': '0'},
    );
    return res.data?['count'] as int? ?? 0;
  }

  /// The filter sheet's topics and languages, with how many teachings each.
  Future<TeachingFacets> facets() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'content/library/facets',
      queryParameters: {'type': 'TEACHING'},
    );
    final data = res.data ?? const <String, dynamic>{};
    FacetValue facet(Object? row) {
      final m = row as Map<String, dynamic>;
      return FacetValue(
        value: m['value'] as String? ?? '',
        label: m['label'] as String? ?? '',
        count: m['count'] as int? ?? 0,
      );
    }

    return TeachingFacets(
      total: data['total'] as int? ?? 0,
      topics: [
        for (final row in (data['topics'] as List? ?? const [])) facet(row),
      ],
      languages: [
        for (final row in (data['languages'] as List? ?? const [])) facet(row),
      ],
    );
  }

  /// The teaching page from the JIVA API. Links carry only the slug, so the
  /// sections are tried in turn: the master's teachings first. A teaching the
  /// reader may not open answers 403 (the screen shows the sign-in gate).
  Future<TeachingDetail> detail(String slug) async {
    final tagNames = _tagNames();
    DioException? notFound;
    for (final channel in teachingChannels) {
      try {
        final res = await _dio.get<Map<String, dynamic>>(
          'content/channels/$channel/items/$slug',
        );
        return teachingDetailFromItem(res.data!, tagNames: await tagNames);
      } on DioException catch (error) {
        if (error.response?.statusCode != 404) rethrow;
        notFound = error;
      }
    }
    throw notFound!;
  }

  /// A lesson opened from its course (design 5.11), with the course
  /// around it. A lesson the reader may not watch answers 403; it comes
  /// back as its locked preview from the course outline.
  Future<TeachingDetail> courseLesson(
    String courseSlug,
    String lessonSlug, {
    required bool signedIn,
  }) async {
    final course = seriesDetail(courseSlug);
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'learning/courses/$courseSlug/lessons/$lessonSlug',
      );
      return teachingDetailFromLesson(res.data!, await course);
    } on DioException catch (error) {
      if (error.response?.statusCode != 403) rethrow;
      return lockedLessonFromOutline(
        await course,
        lessonSlug,
        signedIn: signedIn,
      );
    }
  }

  /// Topic names by slug; plain slugs when they cannot be loaded.
  Future<Map<String, String>> _tagNames() async {
    try {
      final res = await _dio.get<List<dynamic>>('content/tags');
      return {
        for (final row in res.data ?? const [])
          '${(row as Map)['slug']}': '${row['name']}',
      };
    } catch (_) {
      return const {};
    }
  }

  /// For what the in-app players cannot measure (YouTube, a reading).
  Future<void> markCompleted(String itemId, {int? durationSeconds}) async {
    await reportItemProgress(
      itemId,
      positionSeconds: durationSeconds ?? 0,
      completed: true,
    );
  }

  /// Where the member is in a course lesson; `completed` stays set once
  /// sent.
  Future<void> reportLessonProgress(
    String lessonId, {
    required int positionSeconds,
    bool completed = false,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      'learning/lessons/$lessonId/progress',
      data: {'position_sec': positionSeconds, 'completed': completed},
    );
  }

  /// Where the reader is in a teaching. JIVA keeps the place and whether it
  /// was finished; the app decides finished (90 %).
  Future<void> reportItemProgress(
    String itemId, {
    required int positionSeconds,
    bool completed = false,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      'content/items/$itemId/progress',
      data: {'position_sec': positionSeconds, 'completed': completed},
    );
  }

  /// Sets the saved state (signed-in only, D-124). JIVA answers 204, so
  /// success means it holds.
  Future<bool> setSaved(String itemId, {required bool saved}) async {
    final path = 'content/items/$itemId/saved';
    await (saved ? _dio.put<void>(path) : _dio.delete<void>(path));
    return saved;
  }

  /// Every published course (design 5.9), with the member's progress.
  Future<List<SeriesSummary>> series() async {
    final res = await _dio.get<List<dynamic>>('learning/courses');
    return [
      for (final row in res.data ?? const [])
        seriesFromCourse(row as Map<String, dynamic>),
    ];
  }

  /// The course page (design 5.10).
  Future<SeriesDetail> seriesDetail(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>('learning/courses/$slug');
    return seriesDetailFromCourse(res.data!);
  }

  /// The member's progress in a course (design 5.12). Signed-in only;
  /// worked out from the course page.
  Future<CourseProgress> courseProgress(String slug) async =>
      courseProgressFromDetail(await seriesDetail(slug));

  /// The "Start here" course (D-128). The JIVA API has none to mark yet
  /// (D-346), so the card stays hidden.
  Future<SeriesSummary?> startHere() async => null;

  /// The stored teaching-language choice (null: the JIVA API keeps none
  /// yet, D-345) and the languages teachings exist in.
  Future<(ContentLanguagePrefs?, List<FacetValue>)> contentLanguage() async {
    final facets = await this.facets();
    return (null, facets.languages);
  }

  /// The JIVA API has nowhere to keep the choice yet (D-345): it stays on
  /// the device (see [ContentLanguageController]).
  Future<void> saveContentLanguage(ContentLanguagePrefs prefs) async {}

  Future<ContinueLearning> continueLearning() async {
    final res = await _dio.get<Map<String, dynamic>>('learning/summary/');
    return ContinueLearning.fromJson(res.data!);
  }
}

/// Continue Learning summary (design 26).
class ContinueLearning {
  const ContinueLearning({
    required this.activeSeries,
    required this.lessonsCompleted,
    required this.series,
    required this.recentlyViewed,
  });

  final int activeSeries;
  final int lessonsCompleted;
  final List<SeriesProgress> series;
  final List<ViewedLesson> recentlyViewed;

  factory ContinueLearning.fromJson(Map<String, dynamic> json) =>
      ContinueLearning(
        activeSeries: json['active_series'] as int? ?? 0,
        lessonsCompleted: json['lessons_completed'] as int? ?? 0,
        series: [
          for (final row in (json['series'] as List? ?? []))
            SeriesProgress.fromJson(row as Map<String, dynamic>),
        ],
        recentlyViewed: [
          for (final row in (json['recently_viewed'] as List? ?? []))
            ViewedLesson.fromJson(row as Map<String, dynamic>),
        ],
      );
}

class SeriesProgress {
  const SeriesProgress({
    required this.slug,
    required this.title,
    required this.author,
    required this.percent,
    required this.lessonsTotal,
    required this.currentLesson,
    this.resumeSlug,
  });

  final String slug;
  final String title;
  final String author;
  final int percent;
  final int lessonsTotal;
  final int currentLesson;
  final String? resumeSlug;

  factory SeriesProgress.fromJson(Map<String, dynamic> json) => SeriesProgress(
    slug: json['slug'] as String,
    title: json['title'] as String,
    author: json['author'] as String? ?? '',
    percent: json['percent'] as int? ?? 0,
    lessonsTotal: json['lessons_total'] as int? ?? 0,
    currentLesson: json['current_lesson'] as int? ?? 0,
    resumeSlug: json['resume_slug'] as String?,
  );
}

class ViewedLesson {
  const ViewedLesson({
    required this.slug,
    required this.topic,
    required this.mediaKind,
    required this.completed,
    required this.lastViewedAt,
    this.seriesTitle,
    this.durationSeconds,
    this.thumbnailUrl = '',
  });

  final String slug;
  final String topic;
  final String mediaKind;
  final bool completed;
  final DateTime lastViewedAt;
  final String? seriesTitle;
  final int? durationSeconds;
  final String thumbnailUrl;

  factory ViewedLesson.fromJson(Map<String, dynamic> json) => ViewedLesson(
    slug: json['slug'] as String,
    topic: json['topic'] as String,
    mediaKind: json['media_kind'] as String? ?? 'video',
    completed: json['completed'] as bool? ?? false,
    lastViewedAt: DateTime.parse(json['last_viewed_at'] as String),
    seriesTitle: json['series_title'] as String?,
    durationSeconds: json['duration_seconds'] as int?,
    thumbnailUrl: json['thumbnail_url'] as String? ?? '',
  );
}

final lessonsRepositoryProvider = Provider<LessonsRepository>(
  (ref) => LessonsRepository(ref.watch(dioProvider)),
);

/// Lesson list. Re-fetches when auth changes (premium unlocks on login).
final lessonsListProvider = FutureProvider.autoDispose<Paginated<Teaching>>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(lessonsRepositoryProvider).list();
});

/// The teaching page. Re-fetches when auth changes, so signing in from
/// the locked preview unlocks it.
final lessonDetailProvider = FutureProvider.autoDispose
    .family<TeachingDetail, String>((ref, slug) {
      ref.watch(authControllerProvider);
      return ref.watch(lessonsRepositoryProvider).detail(slug);
    });

/// A lesson opened from its course: (course slug, lesson slug).
final courseLessonDetailProvider = FutureProvider.autoDispose
    .family<TeachingDetail, (String, String)>((ref, key) {
      final signedIn = ref.watch(isLoggedInProvider);
      return ref
          .watch(lessonsRepositoryProvider)
          .courseLesson(key.$1, key.$2, signedIn: signedIn);
    });

/// Continue Learning summary for the signed-in member.
final continueLearningProvider = FutureProvider.autoDispose<ContinueLearning?>((
  ref,
) async {
  final loggedIn = ref.watch(isLoggedInProvider);
  if (!loggedIn) return null;
  return ref.watch(lessonsRepositoryProvider).continueLearning();
});

/// The filter sheet's topics and languages.
final teachingFacetsProvider = FutureProvider.autoDispose<TeachingFacets>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(lessonsRepositoryProvider).facets();
});

/// Every published course (the Courses tab, design 5.9). Re-fetches when
/// auth changes: the cards carry the member's progress.
final seriesListProvider = FutureProvider.autoDispose<List<SeriesSummary>>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(lessonsRepositoryProvider).series();
});

/// The course page (design 5.10).
final seriesDetailProvider = FutureProvider.autoDispose
    .family<SeriesDetail, String>((ref, slug) {
      ref.watch(authControllerProvider);
      return ref.watch(lessonsRepositoryProvider).seriesDetail(slug);
    });

/// The member's progress in a course (design 5.12); null for a guest
/// (D-124).
final courseProgressProvider = FutureProvider.autoDispose
    .family<CourseProgress?, String>((ref, slug) async {
      if (!ref.watch(isLoggedInProvider)) return null;
      return ref.watch(lessonsRepositoryProvider).courseProgress(slug);
    });

/// The "Start here" course (design 5.1, D-128).
final startHereProvider = FutureProvider.autoDispose<SeriesSummary?>((ref) {
  return ref.watch(lessonsRepositoryProvider).startHere();
});
