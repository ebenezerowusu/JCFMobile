// Live streams from the JIVA API (`GET live`, `live/<id>`, its chat), read
// into the app's Live models so the hub, player and replay screens stay as
// they are.
//
// JIVA's states and kinds are upper case (`REPLAY_AVAILABLE`, `THANKS`); the
// app's models keep their lower-case names. Who may watch is JIVA's
// visibility: members of Inner Space read as the "students" tier, Foundation
// members as "members". Giving during a stream is not on JIVA yet (D-421):
// the player's Give opens the causes list.

import 'live_catalog.dart';
import 'live_models.dart';

String _s(Object? v) => v is String ? v : '';

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

DateTime _time(Object? v) =>
    DateTime.tryParse(_s(v))?.toLocal() ??
    DateTime.fromMillisecondsSinceEpoch(0);

Map<String, dynamic> _map(Object? v) =>
    v is Map<String, dynamic> ? v : const <String, dynamic>{};

/// JIVA's `access` as the app's tiers.
LiveAccess liveAccessFromJiva(Object? json) {
  final a = _map(json);
  final tier = switch ((a['visibility'], a['program'])) {
    ('PROGRAM_MEMBERS', 'INNER_SPACE') => 'students',
    ('PROGRAM_MEMBERS', _) => 'members',
    _ => 'public',
  };
  return LiveAccess(
    allowed: a['allowed'] as bool? ?? true,
    requiredTier: tier,
    signInRequired: a['sign_in_required'] as bool? ?? false,
  );
}

List<ReplayChapter> _chapters(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map && row['at_sec'] is int && _s(row['title']).isNotEmpty)
      ReplayChapter(
        at: Duration(seconds: row['at_sec'] as int),
        title: row['title'] as String,
      ),
]..sort((a, b) => a.at.compareTo(b.at));

/// A hub card or list row.
LiveStreamCard liveCardFromJiva(Map<String, dynamic> json) {
  final replay = json['replay'] as Map<String, dynamic>?;
  final startsAt = _time(json['starts_at']);
  final endsAt = _time(json['ends_at']);
  return LiveStreamCard(
    id: '${json['id']}',
    title: _s(json['title']),
    status: LiveStatus.parse(_s(json['status']).toLowerCase()),
    startsAt: startsAt,
    endsAt: endsAt,
    access: liveAccessFromJiva(json['access']),
    durationMinutes: endsAt.difference(startsAt).inMinutes,
    posterUrl: _s(json['cover_image']),
    category: _s(json['category']),
    facilitatorName: _s(json['host_name']),
    viewerCount: _intOrNull(json['viewer_count']),
    replayDurationSeconds: _intOrNull(replay?['duration_sec']),
    chaptersCount: _intOrNull(replay?['chapters_count']) ?? 0,
    progressSeconds: _intOrNull(replay?['position_sec']) ?? 0,
    completed: replay?['completed'] as bool? ?? false,
  );
}

List<LiveStreamCard> _cards(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map<String, dynamic>) liveCardFromJiva(row),
];

LiveHub liveHubFromJiva(Map<String, dynamic> json) => LiveHub(
  liveNow: _cards(json['live_now']),
  upcoming: _cards(json['upcoming']),
  replays: _cards(json['replays']),
);

LiveCardPage liveCardPageFromJiva(Map<String, dynamic> json) => LiveCardPage(
  results: _cards(json['results']),
  categories: [
    for (final c in (json['categories'] as List? ?? const []))
      if (c is String && c.isNotEmpty) c,
  ],
  nextPage: _intOrNull(json['next_page']),
);

/// Everything the player needs (`GET live/<id>`).
LiveEventDetail liveDetailFromJiva(Map<String, dynamic> json) {
  final host = json['host'] as Map<String, dynamic>?;
  final stream = json['stream'] as Map<String, dynamic>?;
  final replay = json['replay_detail'] as Map<String, dynamic>?;
  final chat = _map(json['chat']);
  final questions = _map(json['questions']);
  return LiveEventDetail(
    id: '${json['id']}',
    title: _s(json['title']),
    shortDescription: _s(json['summary']),
    fullDescription: _s(json['body']).isNotEmpty
        ? _s(json['body'])
        : _s(json['summary']),
    posterUrl: _s(json['cover_image']),
    status: LiveStatus.parse(_s(json['status']).toLowerCase()),
    startsAt: _time(json['starts_at']),
    endsAt: _time(json['ends_at']),
    language: _s(json['language']),
    category: _s(json['category']),
    venue: _s(json['location']),
    viewerCount: _intOrNull(json['viewer_count']) ?? 0,
    viewerCountVisible: json['viewer_count_visible'] as bool? ?? false,
    chat: LiveChatConfig(
      enabled: chat['enabled'] as bool? ?? false,
      visibleToGuests: chat['visible_to_guests'] as bool? ?? false,
      // JIVA always needs a signed-in member to post.
      authRequiredToPost: true,
      slowModeSeconds: _intOrNull(chat['slow_mode_seconds']) ?? 0,
      maxMessageLength: _intOrNull(chat['max_message_length']) ?? 300,
      readOnly: chat['muted'] as bool? ?? false,
    ),
    access: liveAccessFromJiva(json['access']),
    // Reminders are kept on the device (event_reminders.dart).
    reminderEnabled: false,
    saved: json['saved'] as bool? ?? false,
    sharingAllowed: json['sharing_allowed'] as bool? ?? true,
    canonicalUrl: _s(json['share_url']),
    facilitator: host == null
        ? null
        : LiveFacilitator(
            displayName: _s(host['name']),
            role: _s(host['role']),
            avatarUrl: _s(host['portrait']),
            verified: false,
          ),
    stream: stream == null
        ? null
        : LiveStream(
            playbackUrl: _s(stream['playback_url']),
            playbackType: _s(stream['playback_type']).toLowerCase(),
            dvrEnabled: stream['dvr_enabled'] as bool? ?? false,
            lowLatency: stream['low_latency'] as bool? ?? false,
            captionsUrl: _s(stream['captions_url']),
            pipAllowed: true,
          ),
    replay: replay == null
        ? null
        : ReplayMedia(
            playbackUrl: _s(replay['url']),
            processingStatus: _s(replay['status']).toLowerCase(),
            thumbnailUrl: _s(replay['thumbnail']),
            durationSeconds: _intOrNull(replay['duration_sec']),
            captionsUrl: _s(replay['captions_url']),
            chapters: _chapters(replay['chapters']),
            progressSeconds: _intOrNull(replay['position_sec']) ?? 0,
          ),
    cancellationNote: _s(json['rescheduled_note']),
    joinedCount: _intOrNull(json['joined_count']) ?? 0,
    // Gifts cannot be linked to a stream on JIVA yet (D-421): without
    // giving data the player's Give opens the stream's cause, if it has
    // one and giving is on, else the causes list.
    giving: null,
    giveCauseSlug: _map(json['giving'])['enabled'] == true
        ? _s(_map(_map(json['giving'])['campaign'])['slug'])
        : '',
    questionsEnabled: questions['enabled'] as bool? ?? false,
    questionsOpen: questions['open'] as bool? ?? false,
  );
}

LiveChatMessage chatMessageFromJiva(Map<String, dynamic> json) =>
    LiveChatMessage(
      id: '${json['id']}',
      displayName: _s(json['display_name']),
      role: switch (json['role']) {
        'HOST' => 'facilitator',
        'MODERATOR' => 'moderator',
        _ => 'participant',
      },
      text: _s(json['text']),
      deleted: json['hidden'] as bool? ?? false,
      pinned: json['pinned'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(_s(json['created_at']))?.toLocal() ??
          DateTime.now(),
      // Nobody blocks themselves: their own messages carry no author.
      contactId: (json['mine'] as bool? ?? false)
          ? null
          : json['author_key'] as String?,
    );

LiveChatPage chatPageFromJiva(Map<String, dynamic> json) => LiveChatPage(
  enabled: json['enabled'] as bool? ?? false,
  messages: [
    for (final row in (json['results'] as List? ?? const []))
      if (row is Map<String, dynamic>) chatMessageFromJiva(row),
  ],
  pinned: json['pinned'] is Map<String, dynamic>
      ? chatMessageFromJiva(json['pinned'] as Map<String, dynamic>)
      : null,
);
