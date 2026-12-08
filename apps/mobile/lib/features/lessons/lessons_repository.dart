import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'course_models.dart';
import 'teaching_models.dart';

class LessonsRepository {
  LessonsRepository(this._dio);

  final Dio _dio;

  /// The newest teachings, unfiltered (the guest home's public teaching).
  Future<Paginated<Teaching>> list({String? search}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'teachings/',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return Paginated.fromJson(res.data!, Teaching.fromJson);
  }

  /// One page of the library (design 5.2). [page] is 1-based.
  Future<Paginated<Teaching>> library(
    LibraryQuery query, {
    int page = 1,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'teachings/',
      queryParameters: {...query.toParams(), if (page > 1) 'page': '$page'},
    );
    return Paginated.fromJson(res.data!, Teaching.fromJson);
  }

  /// How many teachings [query] finds — the filter sheet's "Show n".
  Future<int> count(LibraryQuery query) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'teachings/',
      queryParameters: {...query.toParams(), 'count_only': '1'},
    );
    return res.data?['count'] as int? ?? 0;
  }

  Future<TeachingFacets> facets() async {
    final res = await _dio.get<Map<String, dynamic>>('teachings/facets/');
    return TeachingFacets.fromJson(res.data ?? const {});
  }

  /// The teaching page, or its locked preview (`locked: true`).
  Future<TeachingDetail> detail(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>('teachings/$slug/');
    return TeachingDetail.fromJson(res.data!);
  }

  Future<void> markCompleted(String slug) async {
    await _dio.post('teachings/$slug/progress/', data: {'completed': true});
  }

  /// Sets the saved state (signed-in only, D-124) and answers the state
  /// the server now holds.
  Future<bool> setSaved(int teachingId, {required bool saved}) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'saved/toggle/',
      data: {'kind': 'teaching', 'object_id': teachingId, 'saved': saved},
    );
    return res.data?['saved'] as bool? ?? saved;
  }

  Future<List<SeriesSummary>> series() async {
    final res = await _dio.get<Map<String, dynamic>>('series/');
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        SeriesSummary.fromJson(row as Map<String, dynamic>),
    ];
  }

  /// The course page (design 5.10).
  Future<SeriesDetail> seriesDetail(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>('series/$slug/');
    return SeriesDetail.fromJson(res.data!);
  }

  /// The member's progress in a course (design 5.12). Signed-in only.
  Future<CourseProgress> courseProgress(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>('series/$slug/progress/');
    return CourseProgress.fromJson(res.data!);
  }

  /// The "Start here" course (D-128), or null.
  Future<SeriesSummary?> startHere() async {
    final res = await _dio.get<Map<String, dynamic>>('series/start-here/');
    final row = res.data?['series'] as Map<String, dynamic>?;
    return row == null ? null : SeriesSummary.fromJson(row);
  }

  /// The stored teaching-language choice (null when none is stored) and
  /// the languages that have content.
  Future<(ContentLanguagePrefs?, List<FacetValue>)> contentLanguage() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'preferences/content-language/',
    );
    final data = res.data ?? const <String, dynamic>{};
    final available = TeachingFacets.languagesFromJson(
      data['available'] as List?,
    );
    final stored = data['stored'] as bool? ?? false;
    if (!stored) return (null, available);
    return (
      ContentLanguagePrefs(
        languages: [
          for (final code in (data['languages'] as List? ?? const []))
            code as String,
        ],
        fallbackEnglish: data['fallback_english'] as bool? ?? true,
        available: available,
      ),
      available,
    );
  }

  Future<void> saveContentLanguage(ContentLanguagePrefs prefs) async {
    await _dio.put<Map<String, dynamic>>(
      'preferences/content-language/',
      data: {
        'languages': prefs.languages,
        'fallback_english': prefs.fallbackEnglish,
      },
    );
  }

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
