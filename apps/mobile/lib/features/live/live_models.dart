import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'live_api.dart';

/// Server-authoritative event state. The app may show a provisional value
/// from timestamps but always reconciles with the server.
enum LiveStatus {
  scheduled,
  startingSoon,
  live,
  ended,
  replayProcessing,
  replayAvailable,
  cancelled,
  rescheduled,
  unavailable;

  static LiveStatus parse(String? value) => switch (value) {
    'scheduled' => LiveStatus.scheduled,
    'starting_soon' => LiveStatus.startingSoon,
    'live' => LiveStatus.live,
    'ended' => LiveStatus.ended,
    'replay_processing' => LiveStatus.replayProcessing,
    'replay_available' => LiveStatus.replayAvailable,
    'cancelled' => LiveStatus.cancelled,
    'rescheduled' => LiveStatus.rescheduled,
    _ => LiveStatus.unavailable,
  };

  bool get isBeforeStart =>
      this == LiveStatus.scheduled || this == LiveStatus.startingSoon;
}

class LiveFacilitator {
  const LiveFacilitator({
    required this.displayName,
    required this.role,
    required this.avatarUrl,
    required this.verified,
    this.id,
  });

  final String displayName;
  final String role;
  final String avatarUrl;
  final bool verified;
  final String? id;

  /// Initials stand in for a real person who has no approved portrait —
  /// a stock face is never attached to their name.
  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

class LiveStream {
  const LiveStream({
    required this.playbackUrl,
    required this.playbackType,
    required this.dvrEnabled,
    required this.lowLatency,
    required this.captionsUrl,
    required this.pipAllowed,
  });

  final String playbackUrl;
  final String playbackType;
  final bool dvrEnabled;
  final bool lowLatency;
  final String captionsUrl;
  final bool pipAllowed;
}

/// A chapter of a replay (design 9.11).
class ReplayChapter {
  const ReplayChapter({required this.at, required this.title});

  final Duration at;
  final String title;
}

class ReplayMedia {
  const ReplayMedia({
    required this.playbackUrl,
    required this.processingStatus,
    required this.thumbnailUrl,
    this.durationSeconds,
    this.captionsUrl = '',
    this.chapters = const [],
    this.progressSeconds = 0,
  });

  final String playbackUrl;
  final String processingStatus;
  final String thumbnailUrl;
  final int? durationSeconds;
  final String captionsUrl;

  /// In order, from the server.
  final List<ReplayChapter> chapters;

  /// Where this member stopped, as the server last heard (0 for a guest).
  final int progressSeconds;

  bool get ready => processingStatus == 'available' && playbackUrl.isNotEmpty;
}

/// What gifts during a stream support (design 9.8).
class LiveCause {
  const LiveCause({
    required this.id,
    required this.title,
    this.goalAmount = 0,
    this.raisedAmount = 0,
    this.progressPercent = 0,
  });

  /// The campaign's slug.
  final String id;
  final String title;
  final double goalAmount;
  final double raisedAmount;
  final int progressPercent;

  bool get hasGoal => goalAmount > 0;
}

/// Giving during a stream (S-03): the give sheet's data.
class LiveGiving {
  const LiveGiving({
    required this.enabled,
    this.currency = 'GHS',
    this.suggestedAmounts = const [20, 50, 100],
    this.cause,
    this.sessionGiftCount = 0,
    this.sessionTotal = 0,
  });

  final bool enabled;
  final String currency;
  final List<int> suggestedAmounts;

  /// Null for general giving.
  final LiveCause? cause;
  final int sessionGiftCount;
  final double sessionTotal;
}

class LiveChatConfig {
  const LiveChatConfig({
    required this.enabled,
    required this.visibleToGuests,
    required this.authRequiredToPost,
    required this.slowModeSeconds,
    required this.maxMessageLength,
    required this.readOnly,
  });

  final bool enabled;
  final bool visibleToGuests;
  final bool authRequiredToPost;
  final int slowModeSeconds;
  final int maxMessageLength;

  /// True when this member is muted for the session.
  final bool readOnly;
}

class LiveAccess {
  const LiveAccess({
    required this.allowed,
    required this.requiredTier,
    required this.signInRequired,
  });

  final bool allowed;
  final String requiredTier;
  final bool signInRequired;
}

class LiveEventDetail {
  const LiveEventDetail({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.posterUrl,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.language,
    required this.category,
    required this.venue,
    required this.viewerCount,
    required this.viewerCountVisible,
    required this.chat,
    required this.access,
    required this.reminderEnabled,
    required this.saved,
    required this.sharingAllowed,
    required this.canonicalUrl,
    this.facilitator,
    this.stream,
    this.replay,
    this.cancellationNote = '',
    this.joinedCount = 0,
    this.giving,
    this.giveCauseSlug = '',
    this.questionsEnabled = false,
    this.questionsOpen = false,
  });

  final String id;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String posterUrl;
  final LiveStatus status;
  final DateTime startsAt;
  final DateTime endsAt;
  final String language;
  final String category;
  final String venue;
  final int viewerCount;
  final bool viewerCountVisible;
  final LiveChatConfig chat;
  final LiveAccess access;
  final bool reminderEnabled;
  final bool saved;
  final bool sharingAllowed;
  final String canonicalUrl;
  final LiveFacilitator? facilitator;
  final LiveStream? stream;
  final ReplayMedia? replay;
  final String cancellationNote;

  /// Whether the session takes questions (design 10): the player's
  /// Questions tab reads them from the session's queue.
  final bool questionsEnabled;
  final bool questionsOpen;

  /// Everyone who played the stream ("Joined live", design 9.9).
  final int joinedCount;

  /// Null when the server sends none (older servers): Give opens the
  /// causes list instead of the give sheet.
  final LiveGiving? giving;

  /// The cause the stream supports (its campaign's slug), or '' for none.
  /// Until gifts can be linked to a stream (D-421), Give opens this cause.
  final String giveCauseSlug;

  /// Giving during the stream is open (design 9.8).
  bool get canGiveHere => giving?.enabled ?? false;

  /// The join window opens 15 minutes before the start (server rule).
  static const joinWindow = Duration(minutes: 15);

  /// Before the join window: the stream detail page (9.2), not yet the
  /// waiting room (9.14).
  bool isPreLive(DateTime now) =>
      status.isBeforeStart && startsAt.difference(now) > joinWindow;

  /// What should actually play right now, if anything.
  String? get playableUrl {
    if (status == LiveStatus.live) return stream?.playbackUrl;
    if (status == LiveStatus.replayAvailable && (replay?.ready ?? false)) {
      return replay!.playbackUrl;
    }
    return null;
  }

  bool get isReplay => status == LiveStatus.replayAvailable;

  LiveEventDetail copyWith({bool? saved, bool? reminderEnabled}) =>
      LiveEventDetail(
        id: id,
        title: title,
        shortDescription: shortDescription,
        fullDescription: fullDescription,
        posterUrl: posterUrl,
        status: status,
        startsAt: startsAt,
        endsAt: endsAt,
        language: language,
        category: category,
        venue: venue,
        viewerCount: viewerCount,
        viewerCountVisible: viewerCountVisible,
        chat: chat,
        access: access,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        saved: saved ?? this.saved,
        sharingAllowed: sharingAllowed,
        canonicalUrl: canonicalUrl,
        facilitator: facilitator,
        stream: stream,
        replay: replay,
        cancellationNote: cancellationNote,
        joinedCount: joinedCount,
        giving: giving,
        questionsEnabled: questionsEnabled,
        questionsOpen: questionsOpen,
      );
}

class LiveChatMessage {
  const LiveChatMessage({
    required this.id,
    required this.displayName,
    required this.role,
    required this.text,
    required this.deleted,
    required this.pinned,
    required this.createdAt,
    this.contactId,
    this.pending = false,
    this.failed = false,
  });

  final String id;
  final String displayName;
  final String role; // participant | facilitator | moderator | system
  final String text;
  final bool deleted;
  final bool pinned;
  final DateTime createdAt;

  /// Stands for the author within this stream (never their id), so their
  /// messages can be hidden after blocking them.
  final String? contactId;

  /// Local-only flags for a message that has not been accepted yet.
  final bool pending;
  final bool failed;
}

class LiveChatPage {
  const LiveChatPage({
    required this.enabled,
    required this.messages,
    this.pinned,
  });

  final bool enabled;
  final List<LiveChatMessage> messages;
  final LiveChatMessage? pinned;
}

/// Thrown when chat is closed to this viewer.
class LiveChatForbidden implements Exception {
  const LiveChatForbidden();
}

class LiveEventNotFound implements Exception {
  const LiveEventNotFound();
}

class LiveRepository {
  LiveRepository(this._dio);

  final Dio _dio;

  Future<LiveEventDetail> load(String eventId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('live/$eventId');
      return liveDetailFromJiva(res.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) throw const LiveEventNotFound();
      rethrow;
    }
  }

  /// Chat is read through a cursor, so the same contract works whether the
  /// transport is polling today or a socket later.
  Future<LiveChatPage> chat(String eventId, {String? after}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'live/$eventId/chat',
        queryParameters: after == null ? null : {'after': after},
      );
      return chatPageFromJiva(res.data!);
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 401 || code == 403) throw const LiveChatForbidden();
      rethrow;
    }
  }

  Future<LiveChatMessage> send(String eventId, String text) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'live/$eventId/chat',
      data: {'text': text},
    );
    return chatMessageFromJiva(res.data!);
  }

  Future<void> report(String eventId, String messageId) =>
      _dio.post('live/$eventId/chat/$messageId/report');

  /// Hides the author of [messageId] from this member's chat.
  Future<void> block(String eventId, String messageId) =>
      _dio.post('live/$eventId/chat/$messageId/block');

  Future<Map<String, int>> react(String eventId, String kind) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'live/$eventId/reactions',
      data: {'kind': kind.toUpperCase()},
    );
    final counts = res.data?['counts'] as Map<String, dynamic>? ?? const {};
    return {
      for (final e in counts.entries) e.key.toLowerCase(): e.value as int,
    };
  }

  Future<bool> setSaved(String eventId, {required bool saved}) async {
    final path = 'live/$eventId/saved';
    saved ? await _dio.put<void>(path) : await _dio.delete<void>(path);
    return saved;
  }

  /// Heartbeat for the concurrent-viewer count. Sent once playback starts,
  /// never merely because the screen opened.
  Future<int> heartbeat(String eventId, String key) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'live/$eventId/viewers',
      data: {'key': key},
    );
    return res.data?['viewer_count'] as int? ?? 0;
  }

  Future<void> endViewerSession(String eventId, String key) =>
      _dio.delete('live/$eventId/viewers', queryParameters: {'key': key});
}

final liveRepositoryProvider = Provider<LiveRepository>(
  (ref) => LiveRepository(ref.watch(dioProvider)),
);

final liveEventProvider = FutureProvider.family
    .autoDispose<LiveEventDetail, String>((ref, id) {
      return ref.watch(liveRepositoryProvider).load(id);
    });
