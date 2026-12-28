import 'package:flutter/foundation.dart';
import 'package:jcf_models/jcf_models.dart';

import '../downloads/download_models.dart';
import '../player/media_models.dart';

/// Music & chants (designs 5.15–5.18). The JIVA API's answers are mapped
/// into these in music_api.dart; `fromJson` reads the older shape (saved
/// items, tests).

/// The library's chips, in the design's order.
const trackKinds = ['chant', 'song', 'instrumental', 'sleep'];

/// One track: a chant, song, instrumental or sleep audio.
@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.kind,
    this.slug = '',
    this.credit = '',
    this.durationSeconds,
    this.fileSizeBytes,
    this.coverUrl = '',
    this.audioUrl = '',
    this.language = '',
    this.saved = false,
    this.words = '',
    this.meaning = '',
    this.shareUrl = '',
    this.download = const DownloadOffer(),
  });

  final String id;
  final String slug;
  final String title;
  final String kind;
  final String credit;
  final int? durationSeconds;
  final int? fileSizeBytes;
  final String coverUrl;
  final String audioUrl;
  final String language;
  final bool saved;

  /// Only on the detail.
  final String words;
  final String meaning;
  final String shareUrl;

  /// Whether this reader may take it offline, and the file (D-123).
  final DownloadOffer download;

  factory Track.fromJson(Map<String, dynamic> json) => Track(
    id: '${json['id']}',
    slug: json['slug'] as String? ?? '',
    title: json['title'] as String? ?? '',
    kind: json['kind'] as String? ?? 'chant',
    credit: json['credit'] as String? ?? '',
    durationSeconds: json['duration_seconds'] as int?,
    fileSizeBytes: json['file_size_bytes'] as int?,
    coverUrl: json['cover_url'] as String? ?? '',
    audioUrl: json['audio_url'] as String? ?? '',
    language: json['language'] as String? ?? '',
    saved: json['saved'] as bool? ?? false,
    words: json['words'] as String? ?? '',
    meaning: json['meaning'] as String? ?? '',
    shareUrl: json['share_url'] as String? ?? '',
    download: DownloadOffer.fromJson(json['download']),
  );

  /// What the media controller plays.
  PlayableItem toPlayable() => PlayableItem(
    id: 'track:$id',
    trackId: id,
    trackKind: kind,
    title: title,
    author: credit,
    artworkUrl: coverUrl,
    mediaUrl: audioUrl,
    kind: MediaKind.audio,
    durationSeconds: durationSeconds,
  );
}

/// One entry of a playlist: a track or a teaching (D-125).
@immutable
class PlaylistEntry {
  const PlaylistEntry({
    required this.id,
    this.track,
    this.teaching,
    this.teachingItemId,
  });

  /// The playlist item's own id (for remove and reorder).
  final String id;
  final Track? track;
  final Teaching? teaching;

  /// A JIVA teaching's item id: where its listening progress goes.
  final String? teachingItemId;

  bool get isTrack => track != null;

  String get title => track?.title ?? teaching?.topic ?? '';

  int? get durationSeconds =>
      track?.durationSeconds ?? teaching?.durationSeconds;

  String get imageUrl => track?.coverUrl ?? teaching?.thumbnailUrl ?? '';

  /// What the playlist plays, or null for an entry that opens its own
  /// page (a video, written or locked teaching).
  PlayableItem? playable([String teachingMediaUrl = '']) {
    final track = this.track;
    if (track != null) {
      return track.audioUrl.isEmpty ? null : track.toPlayable();
    }
    final teaching = this.teaching;
    if (teaching == null || teaching.isLocked || teachingMediaUrl.isEmpty) {
      return null;
    }
    final itemId = teachingItemId;
    return PlayableItem(
      id: 'teaching:${itemId ?? teaching.id}',
      teachingId: itemId == null ? teaching.id : null,
      contentItemId: itemId,
      slug: teaching.slug,
      title: teaching.topic,
      author: teaching.author,
      artworkUrl: teaching.thumbnailUrl,
      mediaUrl: teachingMediaUrl,
      kind: MediaKind.audio,
      durationSeconds: teaching.durationSeconds,
    );
  }
}

/// A playlist, with its entries on the detail.
@immutable
class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    this.description = '',
    this.coverUrl = '',
    this.isCurated = true,
    this.isMine = false,
    this.isFeatured = false,
    this.saved = false,
    this.itemCount = 0,
    this.trackCount = 0,
    this.teachingCount = 0,
    this.chantCount = 0,
    this.totalDurationSeconds = 0,
    this.totalSizeBytes,
    this.entries = const [],
    this.teachingMedia = const {},
  });

  final String id;
  final String title;
  final String description;
  final String coverUrl;
  final bool isCurated;
  final bool isMine;
  final bool isFeatured;
  final bool saved;
  final int itemCount;
  final int trackCount;
  final int teachingCount;

  /// Entries that are chants, when the detail is known; else the track
  /// count stands in.
  final int chantCount;
  final int totalDurationSeconds;
  final int? totalSizeBytes;
  final List<PlaylistEntry> entries;

  /// A teaching entry's playable audio URL, by entry id.
  final Map<String, String> teachingMedia;

  /// Everything the list can play, in order (Play / Shuffle).
  List<PlayableItem> get playables => [
    for (final entry in entries) ?entry.playable(teachingMedia[entry.id] ?? ''),
  ];

  Playlist copyWith({
    String? title,
    bool? saved,
    List<PlaylistEntry>? entries,
  }) {
    final list = entries ?? this.entries;
    final changed = entries != null;
    return Playlist(
      id: id,
      title: title ?? this.title,
      description: description,
      coverUrl: coverUrl,
      isCurated: isCurated,
      isMine: isMine,
      isFeatured: isFeatured,
      saved: saved ?? this.saved,
      itemCount: changed ? list.length : itemCount,
      trackCount: changed ? list.where((e) => e.isTrack).length : trackCount,
      teachingCount: changed
          ? list.where((e) => !e.isTrack).length
          : teachingCount,
      chantCount: changed
          ? list.where((e) => e.track?.kind == 'chant').length
          : chantCount,
      totalDurationSeconds: changed
          ? list.fold(0, (sum, e) => sum + (e.durationSeconds ?? 0))
          : totalDurationSeconds,
      totalSizeBytes: totalSizeBytes,
      entries: list,
      teachingMedia: teachingMedia,
    );
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final entries = <PlaylistEntry>[];
    final media = <String, String>{};
    for (final raw in (json['items'] as List? ?? const [])) {
      final row = raw as Map<String, dynamic>;
      final id = '${row['id']}';
      final track = row['track'] as Map<String, dynamic>?;
      final teaching = row['teaching'] as Map<String, dynamic>?;
      if (track != null) {
        entries.add(PlaylistEntry(id: id, track: Track.fromJson(track)));
      } else if (teaching != null) {
        entries.add(
          PlaylistEntry(id: id, teaching: Teaching.fromJson(teaching)),
        );
        media[id] = teaching['media_url'] as String? ?? '';
      }
    }
    final hasItems = json['items'] is List;
    return Playlist(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      coverUrl: json['cover_url'] as String? ?? '',
      isCurated: json['is_curated'] as bool? ?? true,
      isMine: json['is_mine'] as bool? ?? false,
      isFeatured: json['is_featured'] as bool? ?? false,
      saved: json['saved'] as bool? ?? false,
      itemCount: json['item_count'] as int? ?? entries.length,
      trackCount: json['track_count'] as int? ?? 0,
      teachingCount: json['teaching_count'] as int? ?? 0,
      chantCount:
          json['chant_count'] as int? ??
          (hasItems
              ? entries.where((e) => e.track?.kind == 'chant').length
              : -1),
      totalDurationSeconds: json['total_duration_seconds'] as int? ?? 0,
      totalSizeBytes: json['total_size_bytes'] as int?,
      entries: entries,
      teachingMedia: media,
    );
  }
}

/// The top of Music & chants (design 5.15).
@immutable
class MusicHome {
  const MusicHome({
    this.featured,
    this.kindCounts = const {},
    this.recent = const [],
  });

  final Playlist? featured;
  final Map<String, int> kindCounts;
  final List<Track> recent;

  factory MusicHome.fromJson(Map<String, dynamic> json) => MusicHome(
    featured: json['featured'] == null
        ? null
        : Playlist.fromJson(json['featured'] as Map<String, dynamic>),
    kindCounts: {
      for (final row in (json['kinds'] as List? ?? const []))
        (row as Map<String, dynamic>)['value'] as String:
            row['count'] as int? ?? 0,
    },
    recent: [
      for (final row in (json['recent'] as List? ?? const []))
        Track.fromJson(row as Map<String, dynamic>),
    ],
  );
}

/// What the tracks list is asked for.
@immutable
class TrackQuery {
  const TrackQuery({this.kind = 'chant', this.search = ''});

  final String kind;
  final String search;

  @override
  bool operator ==(Object other) =>
      other is TrackQuery && other.kind == kind && other.search == search;

  @override
  int get hashCode => Object.hash(kind, search);
}
