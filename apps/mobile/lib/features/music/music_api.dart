import 'package:jcf_models/jcf_models.dart';

import 'music_models.dart';

/// The JIVA API's Music & chants (`/v1/music/...`) as the app's models.
///
/// JIVA lists a track the reader may not play as `locked` with no audio;
/// the app leaves those out, as the old API did (it never listed them).
/// JIVA does not offer tracks for download yet, so [Track.download] is
/// never available (D-391).

/// The app's lower-case kind (chant, song, …) as JIVA's, and back.
String jivaTrackKind(String kind) => kind.toUpperCase();

String _appKind(Object? kind) => '${kind ?? 'CHANT'}'.toLowerCase();

/// A JIVA track (`TrackOut` / `TrackDetailOut`).
Track trackFromJiva(Map<String, dynamic> json) => Track(
  id: '${json['id'] ?? ''}',
  slug: json['slug'] as String? ?? '',
  title: json['title'] as String? ?? '',
  kind: _appKind(json['kind']),
  credit: json['credit'] as String? ?? '',
  durationSeconds: json['duration_sec'] as int?,
  fileSizeBytes: json['size_bytes'] as int?,
  coverUrl: json['cover_image'] as String? ?? '',
  audioUrl: json['audio_url'] as String? ?? '',
  language: json['language'] as String? ?? '',
  saved: json['saved'] as bool? ?? false,
  words: json['words'] as String? ?? '',
  meaning: json['meaning'] as String? ?? '',
  shareUrl: json['share_url'] as String? ?? '',
);

bool _playable(Map<String, dynamic> track) =>
    !(track['locked'] as bool? ?? false);

/// The tracks the reader may play, in order.
List<Track> tracksFromJiva(Object? rows) => [
  for (final row in (rows as List? ?? const []).cast<Map<String, dynamic>>())
    if (_playable(row)) trackFromJiva(row),
];

/// A JIVA playlist (`PlaylistOut`, or `PlaylistDetailOut` with `items`).
Playlist playlistFromJiva(Map<String, dynamic> json) {
  final entries = <PlaylistEntry>[];
  final media = <String, String>{};
  for (final row
      in (json['items'] as List? ?? const []).cast<Map<String, dynamic>>()) {
    final id = '${row['id']}';
    final track = row['track'] as Map<String, dynamic>?;
    final teaching = row['teaching'] as Map<String, dynamic>?;
    if (track != null) {
      if (_playable(track)) {
        entries.add(PlaylistEntry(id: id, track: trackFromJiva(track)));
      }
    } else if (teaching != null) {
      entries.add(
        PlaylistEntry(
          id: id,
          teaching: _teaching(teaching),
          teachingItemId: '${teaching['id']}',
        ),
      );
      media[id] = teaching['audio_url'] as String? ?? '';
    }
  }
  final hasItems = json['items'] is List;
  return Playlist(
    id: '${json['id'] ?? ''}',
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    coverUrl: json['cover_image'] as String? ?? '',
    isCurated: json['is_curated'] as bool? ?? true,
    isMine: json['is_mine'] as bool? ?? false,
    isFeatured: json['is_featured'] as bool? ?? false,
    saved: json['saved'] as bool? ?? false,
    itemCount: hasItems ? entries.length : json['item_count'] as int? ?? 0,
    trackCount: hasItems
        ? entries.where((e) => e.isTrack).length
        : json['track_count'] as int? ?? 0,
    teachingCount: json['teaching_count'] as int? ?? 0,
    chantCount: hasItems
        ? entries.where((e) => e.track?.kind == 'chant').length
        : json['chant_count'] as int? ?? 0,
    totalDurationSeconds: json['total_duration_sec'] as int? ?? 0,
    totalSizeBytes: json['total_size_bytes'] as int?,
    entries: entries,
    teachingMedia: media,
  );
}

/// A teaching in a playlist (`TeachingEntryOut`) as the app's card.
Teaching _teaching(Map<String, dynamic> json) => Teaching(
  id: 0,
  slug: json['slug'] as String? ?? '',
  topic: json['title'] as String? ?? '',
  format: '',
  language: 'en',
  tier: (json['locked'] as bool? ?? false) ? 'premium' : 'general',
  mediaKind: json['media_kind'] == 'AUDIO' ? 'audio' : 'video',
  kind: json['media_kind'] == null ? 'written' : '',
  isLocked: json['locked'] as bool? ?? false,
  durationSeconds: json['duration_sec'] as int?,
  thumbnailUrl: json['thumbnail'] as String? ?? '',
  description: json['summary'] as String? ?? '',
);

/// `GET /v1/music/home`.
MusicHome musicHomeFromJiva(Map<String, dynamic> json) {
  final featured = json['featured'] as Map<String, dynamic>?;
  return MusicHome(
    featured: featured == null ? null : playlistFromJiva(featured),
    kindCounts: {
      for (final row
          in (json['kinds'] as List? ?? const []).cast<Map<String, dynamic>>())
        _appKind(row['value']): row['count'] as int? ?? 0,
    },
    recent: tracksFromJiva(json['recent']),
  );
}
