import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:video_player/video_player.dart';

import '../../core/webvtt_captions.dart';
import 'media_models.dart';

/// What an engine reports.
@immutable
class EngineState {
  const EngineState({
    this.ready = false,
    this.playing = false,
    this.buffering = false,
    this.completed = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.captionText = '',
    this.hasError = false,
  });

  final bool ready;
  final bool playing;
  final bool buffering;
  final bool completed;
  final Duration position;
  final Duration duration;
  final String captionText;
  final bool hasError;

  EngineState copyWith({
    bool? ready,
    bool? playing,
    bool? buffering,
    bool? completed,
    Duration? position,
    Duration? duration,
    String? captionText,
    bool? hasError,
  }) => EngineState(
    ready: ready ?? this.ready,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    completed: completed ?? this.completed,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    captionText: captionText ?? this.captionText,
    hasError: hasError ?? this.hasError,
  );
}

/// The app's own playback contract for teachings.
///
/// The media controller talks to this, never to a package, so tests run
/// a fake and never reach a platform channel, and an engine can change
/// without touching the screens.
abstract class MediaEngine extends ValueNotifier<EngineState> {
  MediaEngine() : super(const EngineState());

  Future<void> load(PlayableItem item, {Duration? start});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);

  /// 0–1. The wake-up chant rises gently with it (design 5.19).
  Future<void> setVolume(double volume) async {}

  /// The video picture; nothing for audio.
  Widget buildSurface() => const SizedBox.shrink();
}

/// Builds an engine for a kind of media. Overridden in tests.
final mediaEngineFactoryProvider = Provider<MediaEngine Function(MediaKind)>(
  (ref) =>
      (kind) => kind == MediaKind.audio ? JustAudioEngine() : VideoEngine(),
);

// ---------------------------------------------------------------------------
// Audio: just_audio + just_audio_background (lock screen, notification)
// ---------------------------------------------------------------------------

/// Background audio with lock-screen and notification controls.
///
/// just_audio_background allows one player at a time; the media
/// controller only ever holds one engine, and disposes the old one before
/// creating the next.
class JustAudioEngine extends MediaEngine {
  JustAudioEngine() {
    _subscriptions.addAll([
      _player.playerStateStream.listen((s) {
        value = value.copyWith(
          playing: s.playing,
          buffering:
              s.processingState == ProcessingState.buffering ||
              s.processingState == ProcessingState.loading,
          completed: s.processingState == ProcessingState.completed,
          ready:
              s.processingState == ProcessingState.ready ||
              s.processingState == ProcessingState.completed ||
              value.ready,
        );
      }, onError: (_) => value = value.copyWith(hasError: true)),
      _player.positionStream.listen((p) => value = value.copyWith(position: p)),
      _player.durationStream.listen(
        (d) => value = value.copyWith(duration: d ?? Duration.zero),
      ),
    ]);
  }

  final _player = AudioPlayer();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  static bool _sessionConfigured = false;

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    if (!_sessionConfigured) {
      _sessionConfigured = true;
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    }
    try {
      final tag = MediaItem(
        id: item.id,
        title: item.title,
        artist: item.author.isEmpty ? null : item.author,
        album: item.seriesTitle.isEmpty ? null : item.seriesTitle,
        artUri: item.artworkUrl.isEmpty ? null : Uri.tryParse(item.artworkUrl),
        duration: item.durationSeconds == null
            ? null
            : Duration(seconds: item.durationSeconds!),
      );
      final local = item.localPath;
      await _player.setAudioSource(
        // A downloaded copy plays with no signal (designs 5.20, 5.21).
        local != null
            ? AudioSource.file(local, tag: tag)
            : AudioSource.uri(Uri.parse(item.mediaUrl), tag: tag),
        initialPosition: start,
      );
      value = value.copyWith(ready: true, hasError: false);
    } catch (_) {
      value = value.copyWith(hasError: true);
    }
  }

  @override
  Future<void> play() async {
    // Not awaited: just_audio's play() completes when playback stops.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Video: video_player, with WebVTT captions (D-111)
// ---------------------------------------------------------------------------

class VideoEngine extends MediaEngine {
  VideoPlayerController? _controller;
  bool _disposed = false;

  @override
  Future<void> load(PlayableItem item, {Duration? start}) async {
    final captions = item.captionsUrl.isEmpty
        ? null
        : loadWebVttCaptions(item.captionsUrl);
    final local = item.localPath;
    // A downloaded copy plays with no signal (designs 5.20, 5.21).
    final controller = local != null
        ? VideoPlayerController.file(File(local), closedCaptionFile: captions)
        : VideoPlayerController.networkUrl(
            Uri.parse(item.mediaUrl),
            closedCaptionFile: captions,
          );
    _controller = controller;
    controller.addListener(_onUpdate);
    try {
      await controller.initialize();
      if (_disposed) return;
      if (start != null && start > Duration.zero) {
        await controller.seekTo(start);
      }
      value = value.copyWith(
        ready: true,
        duration: controller.value.duration,
        hasError: false,
      );
    } catch (_) {
      if (!_disposed) value = value.copyWith(hasError: true);
    }
  }

  void _onUpdate() {
    final controller = _controller;
    if (controller == null || _disposed) return;
    final v = controller.value;
    final duration = v.duration;
    value = value.copyWith(
      playing: v.isPlaying,
      buffering: v.isBuffering,
      position: v.position,
      duration: duration,
      completed:
          v.isInitialized &&
          duration > Duration.zero &&
          !v.isPlaying &&
          v.position >= duration,
      captionText: v.caption.text,
      hasError: v.hasError,
    );
  }

  @override
  Future<void> play() async => _controller?.play();

  @override
  Future<void> pause() async => _controller?.pause();

  @override
  Future<void> seek(Duration position) async => _controller?.seekTo(position);

  @override
  Future<void> setSpeed(double speed) async =>
      _controller?.setPlaybackSpeed(speed);

  @override
  Future<void> setVolume(double volume) async => _controller?.setVolume(volume);

  @override
  Widget buildSurface() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.expand();
    }
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.removeListener(_onUpdate);
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }
}

/// Initialises background audio once, before the first player exists.
/// Called from main(); never in tests.
Future<void> initBackgroundAudio() => JustAudioBackground.init(
  androidNotificationChannelId: 'org.jancosmicfoundation.jcf_mobile.audio',
  androidNotificationChannelName: 'Teaching audio',
  androidNotificationOngoing: true,
);
