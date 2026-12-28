import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../music/music_models.dart';
import 'saved_api.dart';

/// The kinds the Saved screen groups by (design 5.22), in chip order.
/// JIVA saves teachings, inspirations, events (activities), courses and
/// practices; music and replays are not on JIVA yet (D-363) and show only
/// if something brings them back.
const savedKinds = [
  'teaching',
  'course',
  'practice',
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

  /// A JIVA id (a UUID).
  final String objectId;
  final DateTime savedAt;
  final String title;
  final String imageUrl;
  final int? durationSeconds;
  final Teaching? teaching;
  final Track? track;
  final Playlist? playlist;

  /// The slug of an inspiration, event, course or practice.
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
      objectId: '${json['object_id'] ?? ''}',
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

  /// Whether [kind] can be saved on JIVA. Music and replays cannot yet
  /// (D-363): their screens hide Save while this is false.
  static bool canSave(String kind) => jivaSaveKind(kind) != null;

  Future<SavedPage> list() async {
    final res = await _dio.get<Map<String, dynamic>>('saved');
    return savedPageFromJiva(res.data ?? const {});
  }

  /// Sets the saved state (`PUT` saves, `DELETE` unsaves, so a retry
  /// cannot flip it back) and answers the state the server now holds.
  Future<bool> setSaved(
    String kind,
    String objectId, {
    required bool saved,
  }) async {
    final jiva = jivaSaveKind(kind);
    if (jiva == null) {
      throw UnsupportedError('$kind cannot be saved yet.');
    }
    final path = 'saved/$jiva/$objectId';
    final res = await (saved
        ? _dio.put<Map<String, dynamic>>(path)
        : _dio.delete<Map<String, dynamic>>(path));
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
