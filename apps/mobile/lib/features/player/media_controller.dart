import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../learning/learning_repository.dart';
import '../lessons/learn_home_screen.dart' show learnProgressProvider;
import '../lessons/lessons_repository.dart';
import '../lessons/teaching_models.dart';
import '../music/music_repository.dart';
import 'media_engine.dart';
import 'media_models.dart';

/// How often progress is posted while something plays. Pause, the end
/// and closing post straight away.
const progressInterval = Duration(seconds: 15);

/// Shuffles a playlist (design 5.18). Overridden in tests with a seed.
final shuffleRandomProvider = Provider<Random>((ref) => Random());

/// The one app-wide player (Learn phase 2): the current item, its course
/// queue, position, speed and sleep timer. The video, audio and mini
/// players are views of this; closing the full player leaves it playing.
///
/// Progress goes to `learning/lessons/<id>/progress/` — the endpoint that
/// owns completion (90 %) and the resume position (D-133) — only for a
/// signed-in reader and only for teachings. A JIVA teaching reports to
/// `content/items/<id>/progress`, which keeps only the place and a finished
/// flag, so the app marks it finished at [completedAtPercent].
/// Where a JIVA teaching counts as finished, as the old server decided.
const completedAtPercent = 90;

class MediaController extends Notifier<MediaSessionState> {
  MediaEngine? _engine;
  Timer? _progressTimer;
  Timer? _sleepTimer;
  Timer? _rampTimer;
  (int, int)? _lastReported;
  bool _wasCompleted = false;

  @override
  MediaSessionState build() {
    ref.onDispose(_teardown);
    return const MediaSessionState();
  }

  /// The engine's picture, for the video player.
  MediaEngine? get engine => _engine;

  /// Plays [item] from [from], else its saved position. The same item
  /// already loaded just seeks (a chapter tap) and plays.
  ///
  /// [tracks] is the list a track or playlist entry plays in (designs
  /// 5.15, 5.18): it plays on through it, honouring the repeat count.
  Future<void> open(
    PlayableItem item, {
    Duration? from,
    List<SeriesItem> queue = const [],
    List<PlayableItem>? tracks,
  }) async {
    // A finished, unexpired download plays instead of the stream, so the
    // item works with no signal (designs 5.20, 5.21; D-123).
    item = item.withLocalPath(
      ref.read(downloadControllerProvider.notifier).localPathFor(item.id),
    );
    final engine = _engine;
    if (engine != null && state.item?.id == item.id && !state.hasError) {
      if (tracks != null) _setTracks(tracks);
      if (from != null) await seek(from);
      await play();
      return;
    }
    await _report();
    _disposeEngine();
    _wasCompleted = false;
    _lastReported = null;
    final next = ref.read(mediaEngineFactoryProvider)(item.kind);
    _engine = next;
    state = MediaSessionState(
      item: item,
      queue: queue,
      tracks: (tracks == null || tracks.isEmpty) && item.isTrack
          ? [item]
          : tracks ?? const [],
      // A repeat count belongs to the music session; a teaching opened
      // on its own plays once.
      repeatTarget: item.isTrack || (tracks?.isNotEmpty ?? false)
          ? state.repeatTarget
          : 1,
      speed: state.speed,
      sleep: state.sleep,
      captionsOn: state.captionsOn,
    );
    next.addListener(_onEngine);
    _markPlayed(item);
    await next.load(item, start: from ?? item.resumeAt);
    if (_engine != next) return;
    if (state.speed != 1.0) await next.setSpeed(state.speed);
    await next.play();
  }

  void _setTracks(List<PlayableItem> tracks) => state = MediaSessionState(
    item: state.item,
    queue: state.queue,
    tracks: tracks,
    repeatTarget: state.repeatTarget,
    repeatPass: state.repeatPass,
    ready: state.ready,
    playing: state.playing,
    buffering: state.buffering,
    completed: state.completed,
    position: state.position,
    duration: state.duration,
    speed: state.speed,
    sleep: state.sleep,
    captionsOn: state.captionsOn,
    captionText: state.captionText,
    hasError: state.hasError,
  );

  /// "Recently played" (design 5.15): best effort, signed-in only.
  void _markPlayed(PlayableItem item) {
    final id = item.trackId;
    if (id == null || !ref.read(isLoggedInProvider)) return;
    ref
        .read(musicRepositoryProvider)
        .markPlayed(id)
        .then((_) {
          if (ref.mounted) ref.invalidate(musicHomeProvider);
        })
        .catchError((Object _) {});
  }

  /// Plays [items] in order from [start] — or shuffled, from the first of
  /// the shuffled order (design 5.18 Play / Shuffle).
  Future<void> playTracks(
    List<PlayableItem> items, {
    int start = 0,
    bool shuffle = false,
  }) async {
    if (items.isEmpty) return;
    final order = [...items];
    if (shuffle) order.shuffle(ref.read(shuffleRandomProvider));
    final first = shuffle
        ? order.first
        : order[start.clamp(0, order.length - 1)];
    await open(first, tracks: order);
  }

  /// The next or previous entry of [MediaSessionState.tracks]. Previous
  /// restarts the current one when it is more than three seconds in.
  Future<bool> skipTrack({required bool forward}) async {
    if (!forward && state.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return true;
    }
    final target = forward ? state.nextTrack : state.previousTrack;
    if (target == null) return false;
    await open(target, tracks: state.tracks);
    return true;
  }

  /// Plays a chant [target] times before moving on, or [repeatForever]
  /// (design 5.16). Starts the count again.
  void setRepeat(int target) =>
      state = state.copyWith(repeatTarget: target, repeatPass: 1);

  /// Plays a teaching page's hosted file, with its course as the queue.
  /// False when it has nothing the app can play.
  Future<bool> openDetail(TeachingDetail detail, {Duration? from}) async {
    final item = PlayableItem.fromDetail(detail);
    if (item == null) return false;
    await open(
      item,
      from: from,
      queue: detail.seriesPosition?.items ?? const [],
    );
    return true;
  }

  void _onEngine() {
    final engine = _engine;
    if (engine == null || !ref.mounted) return;
    final v = engine.value;
    final wasPlaying = state.playing;
    state = state.copyWith(
      ready: v.ready,
      playing: v.playing,
      buffering: v.buffering,
      completed: v.completed,
      position: v.position,
      duration: v.duration,
      captionText: v.captionText,
      hasError: v.hasError,
    );
    if (v.playing && !wasPlaying) {
      _startProgressTimer();
    } else if (!v.playing && wasPlaying) {
      _progressTimer?.cancel();
      unawaited(_report());
    }
    if (v.completed && !_wasCompleted) {
      _wasCompleted = true;
      unawaited(_onCompleted());
    } else if (!v.completed) {
      _wasCompleted = false;
    }
  }

  Future<void> _onCompleted() async {
    await _report(complete: true);
    if (!ref.mounted) return;
    // The Learn home's continue card and Continue list move on.
    ref.invalidate(learnProgressProvider);
    if (state.item?.courseLessonId != null) {
      // The course page and cards show the finished lesson.
      ref
        ..invalidate(seriesDetailProvider)
        ..invalidate(seriesListProvider);
    }
    if (state.sleep == SleepTimerChoice.endOfTrack) {
      state = state.copyWith(sleep: SleepTimerChoice.off);
      return;
    }
    // Music (designs 5.16, 5.18): the repeat count first, then on
    // through the list.
    if (state.tracks.isNotEmpty) {
      final engine = _engine;
      final again =
          state.repeatTarget == repeatForever ||
          state.repeatPass < state.repeatTarget;
      if (again && engine != null) {
        state = state.copyWith(repeatPass: state.repeatPass + 1);
        await engine.seek(Duration.zero);
        await engine.play();
        return;
      }
      final next = state.nextTrack;
      if (next != null) await open(next, tracks: state.tracks);
      return;
    }
    // A course plays on, audio only: a video ends on its own page.
    if (state.item?.kind == MediaKind.audio && state.nextInQueue != null) {
      await playNext(kind: MediaKind.audio);
    }
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(progressInterval, (_) => _report());
  }

  Future<void> togglePlay() => state.playing ? pause() : play();

  Future<void> play() async {
    final engine = _engine;
    if (engine == null) return;
    if (state.completed) await engine.seek(Duration.zero);
    await engine.play();
  }

  Future<void> pause() async {
    await _engine?.pause();
    await _report();
  }

  Future<void> seek(Duration position) async {
    final engine = _engine;
    if (engine == null) return;
    final length = state.length;
    var target = position < Duration.zero ? Duration.zero : position;
    if (length > Duration.zero && target > length) target = length;
    await engine.seek(target);
    // Show the new place at once, before the engine reports it.
    state = state.copyWith(position: target, completed: false);
  }

  /// ±10 s on video, ±15 s on audio.
  Future<void> skip(Duration delta) => seek(state.position + delta);

  Future<void> setSpeed(double speed) async {
    state = state.copyWith(speed: speed);
    await _engine?.setSpeed(speed);
  }

  /// Raises the volume from quiet to full over [over] — "Rise gently",
  /// the wake-up chant (design 5.19).
  Future<void> rampVolume(Duration over) async {
    _rampTimer?.cancel();
    final engine = _engine;
    if (engine == null) return;
    const steps = 20;
    var step = 0;
    await engine.setVolume(0.05);
    _rampTimer = Timer.periodic(over ~/ steps, (timer) {
      step++;
      final current = _engine;
      if (current == null || !ref.mounted) {
        timer.cancel();
        return;
      }
      unawaited(current.setVolume((0.05 + 0.95 * step / steps).clamp(0, 1)));
      if (step >= steps) timer.cancel();
    });
  }

  void toggleCaptions() =>
      state = state.copyWith(captionsOn: !state.captionsOn);

  /// Off, 15 / 30 / 45 minutes, or the end of this track.
  void setSleepTimer(SleepTimerChoice choice) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    final duration = choice.duration;
    if (duration != null) {
      _sleepTimer = Timer(duration, () {
        if (!ref.mounted) return;
        state = state.copyWith(sleep: SleepTimerChoice.off);
        unawaited(pause());
      });
    }
    state = state.copyWith(sleep: choice);
  }

  /// Plays the next open lesson of the course when the app can play it
  /// as [kind]. False when there is none, or it needs another screen
  /// (written, YouTube, a different kind of player).
  Future<bool> playNext({required MediaKind kind}) async {
    final next = state.nextInQueue;
    if (next == null) return false;
    return playQueueEntry(next, kind: kind);
  }

  /// Plays a lesson from the queue (design 5.7) when it is open and has
  /// a file of [kind].
  Future<bool> playQueueEntry(
    SeriesItem entry, {
    required MediaKind kind,
  }) async {
    if (entry.locked) return false;
    try {
      final repo = ref.read(lessonsRepositoryProvider);
      final course = entry.courseSlug;
      final detail = course == null
          ? await repo.detail(entry.slug)
          : await repo.courseLesson(
              course,
              entry.slug,
              signedIn: ref.read(isLoggedInProvider),
            );
      if (!ref.mounted) return false;
      final item = PlayableItem.fromDetail(detail);
      if (item == null || item.kind != kind || detail.prerequisite != null) {
        return false;
      }
      await open(item, queue: detail.seriesPosition?.items ?? state.queue);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Retries after a load error, from where it stopped.
  Future<void> retry() async {
    final item = state.item;
    if (item == null) return;
    final at = state.position;
    _disposeEngine();
    state = state.copyWith(hasError: false);
    await open(item, from: at, queue: state.queue, tracks: state.tracks);
  }

  /// Stops and forgets the item (the mini player's close).
  Future<void> close() async {
    await _report();
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _disposeEngine();
    if (ref.mounted) state = const MediaSessionState();
  }

  Future<void> _report({bool complete = false}) async {
    if (!ref.mounted) return;
    final item = state.item;
    if (item == null || !item.tracksProgress) return;
    if (!ref.read(isLoggedInProvider)) return;
    final length = state.length;
    if (length <= Duration.zero) return;
    final percent = complete
        ? 100
        : (state.fraction * 100).round().clamp(0, 100);
    final seconds = complete ? length.inSeconds : state.position.inSeconds;
    final report = (percent, seconds);
    // The same place twice is not news.
    if (report == _lastReported) return;
    _lastReported = report;
    try {
      final itemId = item.contentItemId;
      final lessonId = item.courseLessonId;
      if (lessonId != null) {
        await ref
            .read(lessonsRepositoryProvider)
            .reportLessonProgress(
              lessonId,
              positionSeconds: seconds,
              completed: percent >= completedAtPercent,
            );
      } else if (itemId != null) {
        await ref
            .read(lessonsRepositoryProvider)
            .reportItemProgress(
              itemId,
              positionSeconds: seconds,
              completed: percent >= completedAtPercent,
            );
      } else {
        await ref
            .read(learningRepositoryProvider)
            .reportProgress(
              item.teachingId!,
              percent: percent,
              positionSeconds: seconds,
            );
      }
    } catch (_) {
      // Progress is best effort; the next report carries it.
      _lastReported = null;
    }
  }

  void _disposeEngine() {
    _progressTimer?.cancel();
    _progressTimer = null;
    _rampTimer?.cancel();
    _rampTimer = null;
    final engine = _engine;
    _engine = null;
    engine?.removeListener(_onEngine);
    engine?.dispose();
  }

  void _teardown() {
    _sleepTimer?.cancel();
    _disposeEngine();
  }
}

final mediaControllerProvider =
    NotifierProvider<MediaController, MediaSessionState>(MediaController.new);
