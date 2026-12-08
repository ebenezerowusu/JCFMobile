import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../music/music_models.dart';

/// The kinds the Saved screen groups by (design 5.22), in chip order.
/// The server keeps inspirations, activities and replays in their own
/// tables and lists them here too (D-147).
const savedKinds = [
  'teaching',
  'track',
  'playlist',
  'inspiration',
  'activity',
  'replay',
];

/// One saved thing.
@immutable
class SavedEntry {
  const SavedEntry({
    required this.kind,
    required this.objectId,
    required this.savedAt,
    required this.title,
    this.imageUrl = '',
    this.durationSeconds,
    this.teaching,
    this.track,
    this.playlist,
    this.slug = '',
    this.readMinutes,
  });

  final String kind;
  final int objectId;
  final DateTime savedAt;
  final String title;
  final String imageUrl;
  final int? durationSeconds;
  final Teaching? teaching;
  final Track? track;
  final Playlist? playlist;

  /// An inspiration's slug.
  final String slug;

  /// An inspiration's reading time.
  final int? readMinutes;

  factory SavedEntry.fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String;
    final teaching = json['teaching'] as Map<String, dynamic>?;
    final track = json['track'] as Map<String, dynamic>?;
    final playlist = json['playlist'] as Map<String, dynamic>?;
    final inspiration = json['inspiration'] as Map<String, dynamic>?;
    final teachingModel = teaching == null ? null : Teaching.fromJson(teaching);
    return SavedEntry(
      kind: kind,
      objectId: json['object_id'] as int,
      savedAt:
          DateTime.tryParse(json['saved_at'] as String? ?? '') ??
          DateTime.now(),
      title: json['title'] as String? ?? teachingModel?.topic ?? '',
      imageUrl:
          json['image_url'] as String? ?? teachingModel?.thumbnailUrl ?? '',
      durationSeconds:
          json['duration_seconds'] as int? ?? teachingModel?.durationSeconds,
      teaching: teachingModel,
      track: track == null ? null : Track.fromJson(track),
      playlist: playlist == null ? null : Playlist.fromJson(playlist),
      slug: inspiration?['slug'] as String? ?? '',
      readMinutes: inspiration?['reading_time_minutes'] as int?,
    );
  }
}

@immutable
class SavedPage {
  const SavedPage({this.entries = const [], this.counts = const {}});

  final List<SavedEntry> entries;
  final Map<String, int> counts;

  factory SavedPage.fromJson(Map<String, dynamic> json) {
    final entries = [
      for (final row in (json['results'] as List? ?? const []))
        SavedEntry.fromJson(row as Map<String, dynamic>),
    ];
    final counts = <String, int>{
      for (final e
          in (json['counts'] as Map<String, dynamic>? ?? const {}).entries)
        e.key: e.value as int? ?? 0,
    };
    // An older server sends no counts: count what came.
    if (counts.isEmpty) {
      for (final entry in entries) {
        counts[entry.kind] = (counts[entry.kind] ?? 0) + 1;
      }
    }
    return SavedPage(entries: entries, counts: counts);
  }
}

/// Saving is signed-in only (D-124).
class SavedRepository {
  SavedRepository(this._dio);

  final Dio _dio;

  Future<SavedPage> list() async {
    final res = await _dio.get<Map<String, dynamic>>('saved/');
    return SavedPage.fromJson(res.data ?? const {});
  }

  /// Sets the saved state and answers the state the server now holds.
  Future<bool> setSaved(
    String kind,
    int objectId, {
    required bool saved,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'saved/toggle/',
      data: {'kind': kind, 'object_id': objectId, 'saved': saved},
    );
    return res.data?['saved'] as bool? ?? saved;
  }
}

final savedRepositoryProvider = Provider<SavedRepository>(
  (ref) => SavedRepository(ref.watch(dioProvider)),
);

/// Null for a guest: nothing is fetched without an account.
final savedListProvider = FutureProvider.autoDispose<SavedPage?>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(savedRepositoryProvider).list();
});
