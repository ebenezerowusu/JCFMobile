import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../activities/home_feed.dart';
import '../auth/auth_controller.dart';
import '../lessons/lessons_repository.dart';

/// What the home screens read from the JIVA API.
///
/// Home-only on purpose: it builds the cards the home already draws
/// (teachings, announcements, events, continue watching) from the JIVA API's
/// content, events and learning endpoints. The screens those cards open still
/// read their own data until they move to the JIVA API too.
///
/// JIVA ids are UUIDs while the app's shared card models still carry the old
/// numeric ids; the home cards never use those ids (they open by slug or open
/// a list), so they are left at 0 here.
class HomeApi {
  HomeApi(this._dio);

  final Dio _dio;

  /// The newest teachings in the Teachings channel, locked ones included
  /// (the guest home picks the first it may open).
  Future<List<Teaching>> teachings() async {
    final res = await _dio.get<Map<String, dynamic>>(
      'content/items',
      queryParameters: {'channel': 'MASTER', 'type': 'TEACHING', 'limit': 10},
    );
    return [
      for (final row in (res.data?['items'] as List? ?? const []))
        teachingFromItem(row as Map<String, dynamic>),
    ];
  }

  /// Live announcements the viewer may open and has not dismissed.
  Future<List<Announcement>> announcements() async {
    final res = await _dio.get<List<dynamic>>('content/announcements');
    return [
      for (final row in res.data ?? const [])
        announcementFromItem(row as Map<String, dynamic>),
    ];
  }

  /// Upcoming events, soonest first; cancelled ones are left out.
  Future<List<ActivityItem>> upcomingEvents() async {
    final res = await _dio.get<List<dynamic>>(
      'events',
      queryParameters: {'when': 'upcoming', 'limit': 10},
    );
    return [
      for (final row in res.data ?? const [])
        if ((row as Map<String, dynamic>)['status'] != 'CANCELLED')
          activityFromEvent(row),
    ];
  }

  /// Teachings the member started and has not finished, as the "Continue
  /// learning" card's series (one teaching each).
  Future<ContinueLearning> continueWatching() async {
    final res = await _dio.get<List<dynamic>>('content/me/continue');
    final series = [
      for (final row in res.data ?? const [])
        seriesFromItem(row as Map<String, dynamic>),
    ];
    return ContinueLearning(
      activeSeries: series.length,
      lessonsCompleted: 0,
      series: series,
      recentlyViewed: const [],
    );
  }

  /// Inner Space lessons started and not finished, most recent first.
  Future<List<Map<String, dynamic>>> continueLessons() async {
    final res = await _dio.get<List<dynamic>>('learning/me/continue');
    return [
      for (final row in res.data ?? const []) row as Map<String, dynamic>,
    ];
  }

  /// Published courses with the viewer's completed counts.
  Future<List<Map<String, dynamic>>> courses() async {
    final res = await _dio.get<List<dynamic>>('learning/courses');
    return [
      for (final row in res.data ?? const []) row as Map<String, dynamic>,
    ];
  }
}

// --- Mapping JIVA rows onto the home's cards -------------------------------------

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// A JIVA content card (`ItemCardOut`) as the home's teaching card.
Teaching teachingFromItem(Map<String, dynamic> json) {
  final locked = json['locked'] as bool? ?? false;
  final mediaKind = json['media_kind'] as String?;
  return Teaching(
    id: 0,
    slug: json['slug'] as String? ?? '',
    topic: json['title'] as String? ?? '',
    format: '',
    language: json['language'] as String? ?? 'en',
    tier: locked ? 'premium' : 'general',
    mediaKind: mediaKind == 'AUDIO' ? 'audio' : 'video',
    // No main video or audio: a written teaching.
    kind: json.containsKey('media_kind') && mediaKind == null ? 'written' : '',
    topics: [
      for (final slug in (json['tags'] as List? ?? const []))
        TopicRef(slug: '$slug', name: topicName('$slug')),
    ],
    isLocked: locked,
    durationSeconds: json['duration_sec'] as int?,
    thumbnailUrl:
        json['thumbnail'] as String? ?? json['cover_image'] as String? ?? '',
    description: json['summary'] as String? ?? '',
    createdAt: _date(json['published_at']),
  );
}

/// A JIVA announcement (an `ItemCardOut` of type ANNOUNCEMENT).
Announcement announcementFromItem(Map<String, dynamic> json) => Announcement(
  id: '${json['id'] ?? ''}',
  title: json['title'] as String? ?? '',
  body: json['summary'] as String? ?? '',
  summary: json['summary'] as String? ?? '',
  audience: 'all',
  imageUrl:
      json['cover_image'] as String? ?? json['thumbnail'] as String? ?? '',
  createdAt: json['published_at'] as String?,
);

/// A JIVA event (`EventOut`) as the home's "Upcoming" item.
ActivityItem activityFromEvent(Map<String, dynamic> json) {
  final starts = _date(json['starts_at']) ?? DateTime.now();
  final ends = _date(json['ends_at']);
  final centre = json['centre'] as Map<String, dynamic>?;
  final location = (json['location'] as String? ?? '').trim();
  return ActivityItem(
    kind: 'gathering',
    title: json['title'] as String? ?? '',
    description: json['summary'] as String? ?? '',
    startsAt: starts,
    allDay: false,
    venue: location.isNotEmpty ? location : centre?['name'] as String? ?? '',
    audience: 'public',
    liveSoon: false,
    reminderSet: false,
    durationMinutes: ends?.difference(starts).inMinutes,
  );
}

/// A started JIVA content item as a one-teaching "series".
SeriesProgress seriesFromItem(Map<String, dynamic> json) {
  final duration = json['duration_sec'] as int? ?? 0;
  final position = json['position_sec'] as int? ?? 0;
  final slug = json['slug'] as String? ?? '';
  return SeriesProgress(
    slug: slug,
    title: json['title'] as String? ?? '',
    author: '',
    percent: duration > 0 ? (position * 100 ~/ duration).clamp(0, 100) : 0,
    lessonsTotal: 1,
    currentLesson: 1,
    resumeSlug: slug,
  );
}

// --- Providers -----------------------------------------------------------------------

final homeApiProvider = Provider<HomeApi>(
  (ref) => HomeApi(ref.watch(dioProvider)),
);

/// Re-fetched on sign-in and sign-out: signing in opens locked items.
final homeTeachingsProvider = FutureProvider.autoDispose<List<Teaching>>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(homeApiProvider).teachings();
});

final homeAnnouncementsProvider =
    FutureProvider.autoDispose<List<Announcement>>((ref) {
      ref.watch(authControllerProvider);
      return ref.watch(homeApiProvider).announcements();
    });

final homeEventsProvider = FutureProvider.autoDispose<List<ActivityItem>>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(homeApiProvider).upcomingEvents();
});

/// Null for a guest: continue watching is personal.
final homeContinueProvider = FutureProvider.autoDispose<ContinueLearning?>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(homeApiProvider).continueWatching();
});

/// A topic's name from its slug, until cards carry names ("inner-peace" →
/// "Inner Peace").
String topicName(String slug) => slug
    .split(RegExp('[-_]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
