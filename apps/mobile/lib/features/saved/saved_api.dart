// Saved things from the JIVA API (`GET saved`, `PUT/DELETE
// saved/<kind>/<id>`), read into the app's SavedEntry so the Saved screen
// stays as it is.
//
// JIVA saves teachings (content items), inspirations, events, courses and
// practices. The app calls an event an activity. Music (tracks and
// playlists) and live replays are not on JIVA yet, so they cannot be saved
// there (D-363).

import '../home/home_api.dart' show teachingFromItem;
import 'saved_repository.dart';

/// App kind → JIVA kind; null where JIVA cannot save it.
String? jivaSaveKind(String kind) => switch (kind) {
  'teaching' => 'teaching',
  'inspiration' => 'inspiration',
  'activity' => 'event',
  'course' => 'course',
  'practice' => 'practice',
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
  return SavedEntry(
    kind: kind,
    objectId: '${json['id'] ?? ''}',
    savedAt:
        DateTime.tryParse(json['saved_at'] as String? ?? '') ?? DateTime.now(),
    title: json['title'] as String? ?? '',
    imageUrl: json['image'] as String? ?? '',
    durationSeconds: json['duration_sec'] as int?,
    teaching: item == null ? null : teachingFromItem(item),
    slug:
        (inspiration ?? course ?? practice ?? event)?['slug'] as String? ?? '',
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
