import 'package:flutter/foundation.dart';

import '../lessons/teaching_models.dart';

/// What the app plays itself (Learn phase 2).
enum MediaKind { audio, video }

/// The playback speeds offered (designs 5.6, 5.7).
const playbackSpeeds = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

/// The audio player's sleep timer (design 5.7).
enum SleepTimerChoice { off, minutes15, minutes30, minutes45, endOfTrack }

extension SleepTimerDuration on SleepTimerChoice {
  /// How long the timer runs; null for off and end of track.
  Duration? get duration => switch (this) {
    SleepTimerChoice.minutes15 => const Duration(minutes: 15),
    SleepTimerChoice.minutes30 => const Duration(minutes: 30),
    SleepTimerChoice.minutes45 => const Duration(minutes: 45),
    _ => null,
  };
}

/// One thing to play: a teaching's hosted file, an inspiration's audio
/// or a Music & chants track (neither has a [teachingId], so no progress
/// is reported for them).
@immutable
class PlayableItem {
  const PlayableItem({
    required this.id,
    required this.title,
    required this.mediaUrl,
    required this.kind,
    this.teachingId,
    this.contentItemId,
    this.courseLessonId,
    this.trackId,
    this.trackKind = '',
    this.slug,
    this.author = '',
    this.artworkUrl = '',
    this.durationSeconds,
    this.captionsUrl = '',
    this.chapters = const [],
    this.seriesTitle = '',
    this.seriesIndex,
    this.seriesTotal,
    this.resumeAt,
    this.localPath,
  });

  /// Unique across kinds of content ("teaching:12", "inspiration:4").
  final String id;
  final String title;
  final String mediaUrl;
  final MediaKind kind;
  final int? teachingId;

  /// A teaching from the JIVA API (its item's UUID): progress goes to
  /// `content/items/<id>/progress` instead of the old lesson endpoint.
  final String? contentItemId;

  /// A JIVA course lesson (its UUID): progress goes to
  /// `learning/lessons/<id>/progress`.
  final String? courseLessonId;

  /// Progress is reported for teachings and lessons only.
  bool get tracksProgress =>
      teachingId != null || contentItemId != null || courseLessonId != null;

  /// A Music & chants track (designs 5.15–5.18): opens the chant player.
  final int? trackId;

  /// chant / song / instrumental / sleep, for a track.
  final String trackKind;
  final String? slug;
  final String author;
  final String artworkUrl;
  final int? durationSeconds;
  final String captionsUrl;
  final List<TeachingChapter> chapters;
  final String seriesTitle;
  final int? seriesIndex;
  final int? seriesTotal;

  /// Where to start when nothing else says (the saved position).
  final Duration? resumeAt;

  /// A downloaded copy on the device (designs 5.20, 5.21): played instead
  /// of [mediaUrl], so it works with no signal.
  final String? localPath;

  bool get isTrack => trackId != null;

  bool get isOffline => localPath != null;

  /// The same item, played from a downloaded file.
  PlayableItem withLocalPath(String? path) => PlayableItem(
    id: id,
    title: title,
    mediaUrl: mediaUrl,
    kind: kind,
    teachingId: teachingId,
    contentItemId: contentItemId,
    courseLessonId: courseLessonId,
    trackId: trackId,
    trackKind: trackKind,
    slug: slug,
    author: author,
    artworkUrl: artworkUrl,
    durationSeconds: durationSeconds,
    captionsUrl: captionsUrl,
    chapters: chapters,
    seriesTitle: seriesTitle,
    seriesIndex: seriesIndex,
    seriesTotal: seriesTotal,
    resumeAt: resumeAt,
    localPath: path,
  );

  bool get hasCaptions => captionsUrl.isNotEmpty && kind == MediaKind.video;

  /// A teaching's hosted file, or null when it has none. A written
  /// teaching with an audio file plays as audio ("Listen", design 5.8).
  static PlayableItem? fromDetail(TeachingDetail detail) {
    final teaching = detail.teaching;
    if (teaching.mediaUrl.isEmpty || detail.locked) return null;
    final kind = teaching.mediaKind == 'audio' || detail.isWritten
        ? MediaKind.audio
        : MediaKind.video;
    final series = detail.seriesPosition;
    return PlayableItem(
      // Course lessons all carry teaching id 0, so their own id keeps
      // them apart (and they cannot be downloaded).
      id: detail.lessonId.isNotEmpty
          ? 'lesson:${detail.lessonId}'
          : 'teaching:${teaching.id}',
      teachingId: detail.itemId.isEmpty && detail.lessonId.isEmpty
          ? teaching.id
          : null,
      contentItemId: detail.itemId.isEmpty ? null : detail.itemId,
      courseLessonId: detail.lessonId.isEmpty ? null : detail.lessonId,
      slug: teaching.slug,
      title: teaching.topic,
      author: teaching.author,
      artworkUrl: teaching.thumbnailUrl,
      mediaUrl: teaching.mediaUrl,
      kind: kind,
      durationSeconds: teaching.durationSeconds,
      captionsUrl: detail.captionsUrl,
      chapters: detail.chapters,
      seriesTitle: series?.seriesTitle ?? '',
      seriesIndex: series?.index,
      seriesTotal: series?.total,
      resumeAt: resumePoint(detail.progress, teaching.durationSeconds),
    );
  }
}

/// Where to pick up: the saved position, unless the teaching was finished
/// or the position is within the last ten seconds — then from the start.
Duration? resumePoint(SavedProgress? progress, int? durationSeconds) {
  final position = progress?.positionSeconds;
  if (progress == null || progress.completed || position == null) return null;
  if (position <= 0) return null;
  if (durationSeconds != null && position >= durationSeconds - 10) {
    return null;
  }
  return Duration(seconds: position);
}

/// How many times a chant plays before moving on (design 5.16). [forever]
/// repeats until stopped.
const repeatForever = 0;

/// The repeat counts offered, then forever.
const repeatChoices = [1, 2, 3, 5, 7, 10, repeatForever];

/// Everything the players and the mini player show.
@immutable
class MediaSessionState {
  const MediaSessionState({
    this.item,
    this.queue = const [],
    this.tracks = const [],
    this.repeatTarget = 1,
    this.repeatPass = 1,
    this.ready = false,
    this.playing = false,
    this.buffering = false,
    this.completed = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.sleep = SleepTimerChoice.off,
    this.captionsOn = false,
    this.captionText = '',
    this.hasError = false,
  });

  final PlayableItem? item;

  /// The course's lessons when the item is part of one.
  final List<SeriesItem> queue;

  /// A playlist or the music library's list, in play order (designs
  /// 5.15, 5.18). Empty when the item is not part of one.
  final List<PlayableItem> tracks;

  /// Plays of the current item before moving on: 1 is once,
  /// [repeatForever] never stops.
  final int repeatTarget;

  /// Which play this is, from 1.
  final int repeatPass;
  final bool ready;
  final bool playing;
  final bool buffering;
  final bool completed;
  final Duration position;
  final Duration duration;
  final double speed;
  final SleepTimerChoice sleep;
  final bool captionsOn;
  final String captionText;
  final bool hasError;

  bool get isActive => item != null;

  bool get repeating => repeatTarget != 1;

  /// Where the item sits in [tracks], or -1.
  int get trackIndex {
    final id = item?.id;
    return tracks.indexWhere((t) => t.id == id);
  }

  PlayableItem? get nextTrack {
    final at = trackIndex;
    return at >= 0 && at + 1 < tracks.length ? tracks[at + 1] : null;
  }

  PlayableItem? get previousTrack {
    final at = trackIndex;
    return at > 0 ? tracks[at - 1] : null;
  }

  /// The known length: the engine's, else the server's.
  Duration get length => duration > Duration.zero
      ? duration
      : Duration(seconds: item?.durationSeconds ?? 0);

  /// 0.0 to 1.0.
  double get fraction {
    final total = length.inMilliseconds;
    if (total <= 0) return 0;
    return (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  /// The chapter playing now (the last one started), or -1.
  int get chapterIndex {
    final chapters = item?.chapters ?? const <TeachingChapter>[];
    var index = -1;
    for (var i = 0; i < chapters.length; i++) {
      if (position.inSeconds >= chapters[i].atSeconds) index = i;
    }
    return index;
  }

  /// The first open lesson after the current one in the queue.
  SeriesItem? get nextInQueue {
    final slug = item?.slug;
    final at = queue.indexWhere((q) => q.slug == slug);
    if (at < 0) return null;
    for (final entry in queue.skip(at + 1)) {
      if (!entry.locked) return entry;
    }
    return null;
  }

  MediaSessionState copyWith({
    bool? ready,
    bool? playing,
    bool? buffering,
    bool? completed,
    Duration? position,
    Duration? duration,
    double? speed,
    SleepTimerChoice? sleep,
    bool? captionsOn,
    String? captionText,
    bool? hasError,
    int? repeatTarget,
    int? repeatPass,
  }) => MediaSessionState(
    item: item,
    queue: queue,
    tracks: tracks,
    repeatTarget: repeatTarget ?? this.repeatTarget,
    repeatPass: repeatPass ?? this.repeatPass,
    ready: ready ?? this.ready,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    completed: completed ?? this.completed,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    speed: speed ?? this.speed,
    sleep: sleep ?? this.sleep,
    captionsOn: captionsOn ?? this.captionsOn,
    captionText: captionText ?? this.captionText,
    hasError: hasError ?? this.hasError,
  );
}
