// Saved things from the JIVA API (`GET saved`, `PUT/DELETE
// saved/<kind>/<id>`), read into the app's SavedEntry so the Saved screen
// stays as it is.
//
// JIVA saves teachings (content items), inspirations, events, courses,
// practices, music tracks and JCF playlists. The app calls an event an
// activity. Live replays cannot be saved on JIVA (D-363). A saved track is
// a card with no audio: the Saved screen asks for the track to play it.

import '../home/home_api.dart' show teachingFromItem;
import '../music/music_api.dart' show playlistFromJiva, trackFromJiva;
import 'saved_repository.dart';

/// App kind → JIVA kind; null where JIVA cannot save it.
String? jivaSaveKind(String kind) => switch (kind) {
  'teaching' => 'teaching',
  'inspiration' => 'inspiration',
  'activity' => 'event',
  'course' => 'course',
  'practice' => 'practice',
  'track' => 'track',
  'playlist' => 'playlist',
  _ => null,
};

/// JIVA kind → app kind.
String appSaveKind(String kind) => kind == 'event' ? 'activity' : kind;

/// One JIVA saved entry (`SavedEntryOut`).
SavedEntry savedEntryFromJiva(Map<String, dynamic> json) {
  final kind = appSaveKind(json['kind'] as String? ?? '');
  final item = json['item'] as Map<String, dynamic>?;
  final inspiration = json['inspiration'] as Map<String, dynamic>?;
  final course = json['course'] as Map<String, dynamic>?;
  final practice = json['practice'] as Map<String, dynamic>?;
  final event = json['event'] as Map<String, dynamic>?;
  final track = json['track'] as Map<String, dynamic>?;
  final playlist = json['playlist'] as Map<String, dynamic>?;
  return SavedEntry(
    kind: kind,
    objectId: '${json['id'] ?? ''}',
    savedAt:
        DateTime.tryParse(json['saved_at'] as String? ?? '') ?? DateTime.now(),
    title: json['title'] as String? ?? '',
    imageUrl: json['image'] as String? ?? '',
    durationSeconds: json['duration_sec'] as int?,
    teaching: item == null ? null : teachingFromItem(item),
    track: track == null ? null : trackFromJiva(track),
    playlist: playlist == null ? null : playlistFromJiva(playlist),
    slug:
        (inspiration ??
                course ??
                practice ??
                event ??
                track ??
                playlist)?['slug']
            as String? ??
        '',
    readMinutes: inspiration?['reading_time_minutes'] as int?,
  );
}

/// The list (`SavedListOut`): entries and the count of each kind.
SavedPage savedPageFromJiva(Map<String, dynamic> json) {
  final counts = <String, int>{
    for (final e
        in (json['counts'] as Map<String, dynamic>? ?? const {}).entries)
      appSaveKind(e.key): e.value as int? ?? 0,
  };
  return SavedPage(
    entries: [
      for (final row in (json['items'] as List? ?? const []))
        savedEntryFromJiva(row as Map<String, dynamic>),
    ],
    counts: counts,
  );
}
