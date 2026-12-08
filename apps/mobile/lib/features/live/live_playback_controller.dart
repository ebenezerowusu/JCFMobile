import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import '../../core/webvtt_captions.dart';

/// What the player exposes to the UI.
class LivePlaybackState {
  const LivePlaybackState({
    this.initialized = false,
    this.playing = false,
    this.buffering = false,
    this.muted = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.error,
    this.captionsOn = false,
    this.captionText = '',
    this.speed = 1.0,
  });

  final bool initialized;
  final bool playing;
  final bool buffering;
  final bool muted;
  final Duration position;
  final Duration duration;
  final Object? error;

  /// Whether the viewer asked for captions.
  final bool captionsOn;

  /// The caption cue at the current position ('' between cues).
  final String captionText;

  /// Playback speed (replays, design 9.12).
  final double speed;

  bool get hasError => error != null;

  LivePlaybackState copyWith({
    bool? initialized,
    bool? playing,
    bool? buffering,
    bool? muted,
    Duration? position,
    Duration? duration,
    Object? error,
    bool clearError = false,
    bool? captionsOn,
    String? captionText,
    double? speed,
  }) => LivePlaybackState(
    initialized: initialized ?? this.initialized,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    muted: muted ?? this.muted,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    error: clearError ? null : (error ?? this.error),
    captionsOn: captionsOn ?? this.captionsOn,
    captionText: captionText ?? this.captionText,
    speed: speed ?? this.speed,
  );
}

/// The application's own playback contract.
///
/// Widgets talk to this, never to the video package, so swapping the
/// engine later (for PiP, DRM or low-latency HLS) does not reach the UI.
abstract class LivePlaybackController extends ValueNotifier<LivePlaybackState> {
  LivePlaybackController() : super(const LivePlaybackState());

  /// [captionsUrl] is a WebVTT file; empty when the stream has none.
  Future<void> initialize(String url, {String captionsUrl = ''});
  Future<void> play();
  Future<void> pause();
  Future<void> setMuted(bool muted);
  Future<void> seekTo(Duration position);

  /// Shows or hides captions (only meaningful when a captions file exists).
  void setCaptions(bool on) => value = value.copyWith(captionsOn: on);

  /// Playback speed for a replay; a live stream stays at 1×.
  Future<void> setSpeed(double speed) async =>
      value = value.copyWith(speed: speed);

  /// Jump back to the live edge (DVR only).
  Future<void> jumpToLive();
  Future<void> retry();

  /// The rendering surface for the current engine.
  Widget buildSurface();
}

/// `video_player` implementation. HLS on iOS and Android via the platform
/// players.
class VideoPlayerPlaybackController extends LivePlaybackController {
  VideoPlayerController? _controller;
  String? _url;
  String _captionsUrl = '';
  bool _disposed = false;

  @override
  Future<void> initialize(String url, {String captionsUrl = ''}) async {
    _url = url;
    _captionsUrl = captionsUrl;
    await _controller?.dispose();
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      closedCaptionFile: captionsUrl.isEmpty
          ? null
          : loadWebVttCaptions(captionsUrl),
    );
    _controller = controller;
    controller.addListener(_onUpdate);
    try {
      await controller.initialize();
      if (_disposed) return;
      value = value.copyWith(
        initialized: true,
        duration: controller.value.duration,
        clearError: true,
      );
    } catch (error) {
      if (_disposed) return;
      value = value.copyWith(initialized: false, error: error);
    }
  }

  void _onUpdate() {
    final controller = _controller;
    if (controller == null || _disposed) return;
    final v = controller.value;
    value = value.copyWith(
      playing: v.isPlaying,
      buffering: v.isBuffering,
      position: v.position,
      duration: v.duration,
      muted: v.volume == 0,
      captionText: v.caption.text,
      error: v.hasError ? v.errorDescription : null,
      clearError: !v.hasError,
    );
  }

  @override
  Future<void> play() async => _controller?.play();

  @override
  Future<void> pause() async => _controller?.pause();

  @override
  Future<void> setMuted(bool muted) async {
    await _controller?.setVolume(muted ? 0 : 1);
    value = value.copyWith(muted: muted);
  }

  @override
  Future<void> seekTo(Duration position) async => _controller?.seekTo(position);

  @override
  Future<void> setSpeed(double speed) async {
    await _controller?.setPlaybackSpeed(speed);
    value = value.copyWith(speed: speed);
  }

  @override
  Future<void> jumpToLive() async {
    final controller = _controller;
    if (controller == null) return;
    await controller.seekTo(controller.value.duration);
    await controller.play();
  }

  @override
  Future<void> retry() async {
    final url = _url;
    if (url == null) return;
    value = LivePlaybackState(captionsOn: value.captionsOn);
    await initialize(url, captionsUrl: _captionsUrl);
    await play();
  }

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

/// A no-op engine for tests and for states with nothing to play.
class InertPlaybackController extends LivePlaybackController {
  @override
  Future<void> initialize(String url, {String captionsUrl = ''}) async {
    value = value.copyWith(initialized: true);
  }

  @override
  Future<void> play() async => value = value.copyWith(playing: true);

  @override
  Future<void> pause() async => value = value.copyWith(playing: false);

  @override
  Future<void> setMuted(bool muted) async =>
      value = value.copyWith(muted: muted);

  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);

  @override
  Future<void> jumpToLive() async =>
      value = value.copyWith(position: value.duration, playing: true);

  @override
  Future<void> retry() async =>
      value = const LivePlaybackState(initialized: true);

  @override
  Widget buildSurface() => const SizedBox.expand();
}
