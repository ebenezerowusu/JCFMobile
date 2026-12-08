import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'music_models.dart';

/// Music & chants and playlists (designs 5.15–5.18). Member playlists
/// are signed-in only (D-124) and private (D-125).
class MusicRepository {
  MusicRepository(this._dio);

  final Dio _dio;

  Future<MusicHome> home() async {
    final res = await _dio.get<Map<String, dynamic>>('music/home/');
    return MusicHome.fromJson(res.data ?? const {});
  }

  Future<List<Track>> tracks(TrackQuery query) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'music/tracks/',
      queryParameters: {
        if (query.kind.isNotEmpty) 'kind': query.kind,
        if (query.search.isNotEmpty) 'search': query.search,
      },
    );
    return [
      for (final row in (res.data?['results'] as List? ?? const []))
        Track.fromJson(row as Map<String, dynamic>),
    ];
  }

  /// With the words, their meaning and the share link (5.16).
  Future<Track> track(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('music/tracks/$id/');
    return Track.fromJson(res.data!);
  }

  /// "Recently played"; signed-in only.
  Future<void> markPlayed(int id) async {
    await _dio.post<void>('music/tracks/$id/played/');
  }

  /// JCF's playlists, the playlist of the week first.
  Future<List<Playlist>> curated() async {
    final res = await _dio.get<Map<String, dynamic>>('playlists/');
    return _playlists(res.data);
  }

  Future<List<Playlist>> mine() async {
    final res = await _dio.get<Map<String, dynamic>>('playlists/mine/');
    return _playlists(res.data);
  }

  Future<Playlist> playlist(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('playlists/$id/');
    return Playlist.fromJson(res.data!);
  }

  Future<Playlist> create(String title) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'playlists/mine/',
      data: {'title': title},
    );
    return Playlist.fromJson(res.data!);
  }

  Future<Playlist> rename(int id, String title) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      'playlists/$id/',
      data: {'title': title},
    );
    return Playlist.fromJson(res.data!);
  }

  Future<void> delete(int id) async {
    await _dio.delete<void>('playlists/$id/');
  }

  /// Adds a track or teaching; false when it was already there.
  Future<bool> addItem(
    int playlistId, {
    required String kind,
    required int objectId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'playlists/$playlistId/items/',
      data: {'kind': kind, 'object_id': objectId},
    );
    return res.data?['added'] as bool? ?? true;
  }

  Future<Playlist> removeItem(int playlistId, int itemId) async {
    final res = await _dio.delete<Map<String, dynamic>>(
      'playlists/$playlistId/items/$itemId/',
    );
    return Playlist.fromJson(res.data!);
  }

  Future<Playlist> reorder(int playlistId, List<int> itemIds) async {
    final res = await _dio.put<Map<String, dynamic>>(
      'playlists/$playlistId/items/order/',
      data: {'item_ids': itemIds},
    );
    return Playlist.fromJson(res.data!);
  }

  List<Playlist> _playlists(Map<String, dynamic>? data) => [
    for (final row in (data?['results'] as List? ?? const []))
      Playlist.fromJson(row as Map<String, dynamic>),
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

final trackDetailProvider = FutureProvider.autoDispose.family<Track, int>((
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

final playlistDetailProvider = FutureProvider.autoDispose.family<Playlist, int>(
  (ref, id) {
    ref.watch(authControllerProvider);
    return ref.watch(musicRepositoryProvider).playlist(id);
  },
);
