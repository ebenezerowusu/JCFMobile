import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'music_api.dart';
import 'music_models.dart';

/// Music & chants and playlists (designs 5.15–5.18). Member playlists
/// are signed-in only (D-124) and private (D-125).
class MusicRepository {
  MusicRepository(this._dio);

  final Dio _dio;

  Future<MusicHome> home() async {
    final res = await _dio.get<Map<String, dynamic>>('music/home');
    return musicHomeFromJiva(res.data ?? const {});
  }

  Future<List<Track>> tracks(TrackQuery query) async {
    final res = await _dio.get<List<dynamic>>(
      'music/tracks',
      queryParameters: {
        if (query.kind.isNotEmpty) 'kind': jivaTrackKind(query.kind),
        if (query.search.isNotEmpty) 'q': query.search,
      },
    );
    return tracksFromJiva(res.data);
  }

  /// With the words, their meaning and the share link (5.16).
  Future<Track> track(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('music/tracks/$id');
    return trackFromJiva(res.data!);
  }

  /// "Recently played"; signed-in only.
  Future<void> markPlayed(String id) async {
    await _dio.post<void>('music/tracks/$id/played');
  }

  /// Saves or unsaves a track (signed-in only, D-124). JIVA answers 204,
  /// so success means it holds.
  Future<bool> setTrackSaved(String id, {required bool saved}) async {
    final path = 'music/tracks/$id/saved';
    await (saved ? _dio.put<void>(path) : _dio.delete<void>(path));
    return saved;
  }

  /// Saves or unsaves a playlist (signed-in only).
  Future<bool> setPlaylistSaved(String id, {required bool saved}) async {
    final path = 'music/playlists/$id/saved';
    await (saved ? _dio.put<void>(path) : _dio.delete<void>(path));
    return saved;
  }

  /// JCF's playlists, the playlist of the week first.
  Future<List<Playlist>> curated() async {
    final res = await _dio.get<List<dynamic>>('music/playlists');
    return _playlists(res.data);
  }

  Future<List<Playlist>> mine() async {
    final res = await _dio.get<List<dynamic>>('music/playlists/mine');
    return _playlists(res.data);
  }

  Future<Playlist> playlist(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('music/playlists/$id');
    return playlistFromJiva(res.data!);
  }

  Future<Playlist> create(String title) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'music/playlists/mine',
      data: {'title': title},
    );
    return playlistFromJiva(res.data!);
  }

  Future<Playlist> rename(String id, String title) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      'music/playlists/$id',
      data: {'title': title},
    );
    return playlistFromJiva(res.data!);
  }

  Future<void> delete(String id) async {
    await _dio.delete<void>('music/playlists/$id');
  }

  /// Adds a track or teaching (`kind` track | teaching); false when it was
  /// already there.
  Future<bool> addItem(
    String playlistId, {
    required String kind,
    required String objectId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'music/playlists/$playlistId/items',
      data: {'kind': kind.toUpperCase(), 'id': objectId},
    );
    return res.data?['added'] as bool? ?? true;
  }

  Future<Playlist> removeItem(String playlistId, String itemId) async {
    final res = await _dio.delete<Map<String, dynamic>>(
      'music/playlists/$playlistId/items/$itemId',
    );
    return playlistFromJiva(res.data!);
  }

  Future<Playlist> reorder(String playlistId, List<String> itemIds) async {
    final res = await _dio.put<Map<String, dynamic>>(
      'music/playlists/$playlistId/items/order',
      data: {'item_ids': itemIds},
    );
    return playlistFromJiva(res.data!);
  }

  List<Playlist> _playlists(List<dynamic>? rows) => [
    for (final row in rows ?? const [])
      playlistFromJiva(row as Map<String, dynamic>),
  ];
}

final musicRepositoryProvider = Provider<MusicRepository>(
  (ref) => MusicRepository(ref.watch(dioProvider)),
);

/// Re-fetched when auth changes: tiers open more tracks, and "Recently
/// played" is the member's own.
final musicHomeProvider = FutureProvider.autoDispose<MusicHome>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(musicRepositoryProvider).home();
});

final tracksProvider = FutureProvider.autoDispose
    .family<List<Track>, TrackQuery>((ref, query) {
      ref.watch(authControllerProvider);
      return ref.watch(musicRepositoryProvider).tracks(query);
    });

final trackDetailProvider = FutureProvider.autoDispose.family<Track, String>((
  ref,
  id,
) {
  ref.watch(authControllerProvider);
  return ref.watch(musicRepositoryProvider).track(id);
});

final curatedPlaylistsProvider = FutureProvider.autoDispose<List<Playlist>>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(musicRepositoryProvider).curated();
});

/// The member's own playlists; empty for a guest (D-124).
final myPlaylistsProvider = FutureProvider.autoDispose<List<Playlist>>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return const [];
  return ref.watch(musicRepositoryProvider).mine();
});

final playlistDetailProvider = FutureProvider.autoDispose
    .family<Playlist, String>((ref, id) {
      ref.watch(authControllerProvider);
      return ref.watch(musicRepositoryProvider).playlist(id);
    });
