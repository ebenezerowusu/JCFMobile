import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';

/// One row of the global search results (design 31).
class SearchResult {
  const SearchResult({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.audience,
    this.slug,
    this.id,
    this.thumbnailUrl = '',
    this.durationSeconds,
    this.minutes,
    this.date,
    this.locked = false,
    this.isFree = false,
  });

  /// video | audio | written | course | practice | programme | event |
  /// centre | announcement
  final String kind;
  final String title;
  final String subtitle;
  final String description;
  final String audience;
  final String? slug;

  /// A JIVA id (a UUID).
  final String? id;
  final String thumbnailUrl;
  final int? durationSeconds;
  final int? minutes;
  final String? date;
  final bool locked;

  /// A free intro practice (practices only).
  final bool isFree;

  /// The filter chip this result counts towards (design 4.13).
  String get category => switch (kind) {
    'video' || 'audio' || 'written' || 'course' => 'teachings',
    'practice' => 'practices',
    'programme' => 'programmes',
    'event' => 'events',
    'centre' => 'centres',
    _ => 'announcements',
  };

  factory SearchResult.fromJson(Map<String, dynamic> json) => SearchResult(
    kind: json['kind'] as String,
    title: json['title'] as String? ?? '',
    subtitle: json['subtitle'] as String? ?? '',
    description: json['description'] as String? ?? '',
    audience: json['audience'] as String? ?? 'public',
    slug: json['slug'] as String?,
    id: json['id'] == null ? null : '${json['id']}',
    thumbnailUrl: json['thumbnail_url'] as String? ?? '',
    durationSeconds: json['duration_seconds'] as int?,
    minutes: json['minutes'] as int?,
    date: json['date'] as String?,
    locked: json['locked'] as bool? ?? false,
    isFree: json['is_free'] as bool? ?? false,
  );
}

class SearchRepository {
  SearchRepository(this._dio);

  final Dio _dio;

  /// Searches every domain, or one with [kind] (teachings, practices,
  /// events, centres, announcements; JIVA has no programmes, D-364). A
  /// [kind] with an empty [query] lists that category.
  Future<List<SearchResult>> search(String query, {String? kind}) async {
    if (kind == 'programmes') return const [];
    final res = await _dio.get<Map<String, dynamic>>(
      'search',
      queryParameters: {if (query.isNotEmpty) 'q': query, 'kind': ?kind},
    );
    return [
      for (final row in (res.data?['results'] as List? ?? []))
        searchResultFromJiva(row as Map<String, dynamic>),
    ];
  }

  Future<List<String>> popular() async {
    final res = await _dio.get<Map<String, dynamic>>('search/popular');
    return [for (final t in (res.data?['results'] as List? ?? [])) t as String];
  }
}

/// One JIVA result (`SearchResultOut`) as the app's [SearchResult]. JIVA
/// sends `thumbnail` and `duration_sec`; a practice's minutes come from its
/// audio's length.
SearchResult searchResultFromJiva(Map<String, dynamic> json) {
  final seconds = json['duration_sec'] as int?;
  return SearchResult.fromJson({
    ...json,
    'thumbnail_url': json['thumbnail'] ?? '',
    'duration_seconds': seconds,
    'minutes': json['kind'] == 'practice' && seconds != null
        ? (seconds / 60).ceil()
        : null,
  });
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(ref.watch(dioProvider)),
);

final popularSearchesProvider = FutureProvider.autoDispose<List<String>>((ref) {
  return ref.watch(searchRepositoryProvider).popular();
});

/// Recent searches live on the device only (design 30).
class RecentSearchStore {
  static const _key = 'recent_searches';
  static const _max = 8;

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  Future<List<String>> add(String term) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_key) ?? [];
    items.removeWhere((t) => t.toLowerCase() == term.toLowerCase());
    items.insert(0, term);
    final capped = items.take(_max).toList();
    await prefs.setStringList(_key, capped);
    return capped;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final recentSearchStoreProvider = Provider<RecentSearchStore>(
  (ref) => RecentSearchStore(),
);
