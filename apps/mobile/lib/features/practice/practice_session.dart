import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../auth/auth_controller.dart';
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'practice_repository.dart';
import 'practice_services.dart';

/// What the "Practice complete" screen (design 6.6) shows and saves.
///
/// [logId] is set once the session is on the server; when logging failed
/// (no signal) it is null and the complete screen logs it on Save.
@immutable
class PracticeCompletion {
  const PracticeCompletion({
    required this.kind,
    required this.title,
    required this.minutes,
    this.practiceId,
    this.startedAt,
    this.logId,
    this.streakDays,
  });

  final PracticeLogKind kind;
  final String title;
  final int minutes;
  final String? practiceId;
  final DateTime? startedAt;
  final String? logId;
  final int? streakDays;

  bool get logged => logId != null;
}

/// Logs a finished session for a signed-in member and says how it went.
/// Never throws: a failed log comes back without a [PracticeCompletion.logId]
/// for the complete screen to retry.
Future<PracticeCompletion> logSession(
  Ref ref, {
  required PracticeLogKind kind,
  required String title,
  required int minutes,
  String? practiceId,
  DateTime? startedAt,
}) async {
  final draft = PracticeCompletion(
    kind: kind,
    title: title,
    minutes: minutes,
    practiceId: practiceId,
    startedAt: startedAt,
  );
  // Waits for the session to be known: a cold start straight into a
  // practice must not lose the log.
  Member? member;
  try {
    member = await ref.read(authControllerProvider.future);
  } catch (_) {}
  if (member == null) return draft;
  try {
    final result = await ref
        .read(practiceRepositoryProvider)
        .log(
          kind: kind,
          practiceId: practiceId,
          minutes: minutes,
          startedAt: startedAt,
        );
    ref.invalidate(practiceSummaryProvider);
    return PracticeCompletion(
      kind: kind,
      title: title,
      minutes: minutes,
      practiceId: practiceId,
      startedAt: startedAt,
      logId: result.id,
      streakDays: result.streakDays,
    );
  } catch (_) {
    return draft;
  }
}

/// Logs a session from a widget (the guided session, design 6.4).
class PracticeSessionLogger {
  PracticeSessionLogger(this._ref);

  final Ref _ref;

  Future<PracticeCompletion> log({
    required PracticeLogKind kind,
    required String title,
    required int minutes,
    String? practiceId,
    DateTime? startedAt,
  }) => logSession(
    _ref,
    kind: kind,
    title: title,
    minutes: minutes,
    practiceId: practiceId,
    startedAt: startedAt,
  );
}

final practiceSessionLoggerProvider = Provider<PracticeSessionLogger>(
  PracticeSessionLogger.new,
);

/// Whole minutes of a session cut short: what was practised, at least
/// one; null under a minute, which is not worth a log.
int? practisedMinutes(Duration elapsed) =>
    elapsed.inSeconds < 60 ? null : elapsed.inMinutes;

// ---------------------------------------------------------------------------
// Guided session item
// ---------------------------------------------------------------------------

/// The media-controller id prefix of a guided practice; the mini player
/// opens its session screen.
const practiceItemPrefix = 'practice:';

/// The id prefix of the timer's background sound; the mini player opens
/// the timer.
const practiceSoundPrefix = 'practice-sound:';

PlayableItem practicePlayable(Practice practice) => PlayableItem(
  id: '$practiceItemPrefix${practice.slug.isEmpty ? practice.id : practice.slug}',
  title: practice.title,
  mediaUrl: practice.audioUrl,
  kind: MediaKind.audio,
  author: practice.guide,
  artworkUrl: practice.imageUrl,
  durationSeconds: practice.minutes * 60,
);

// ---------------------------------------------------------------------------
// Timer (design 6.5)
// ---------------------------------------------------------------------------

enum TimerPhase { setup, running, paused }

/// The timer's background sounds.
enum TimerSound { none, rain }

/// Interval bell choices, in minutes.
const timerIntervalChoices = [1, 2, 3, 5, 10, 15];

/// Preset lengths, in minutes.
const timerPresets = [5, 10, 15, 20, 30];

const timerMinMinutes = 1;
const timerMaxMinutes = 120;

@immutable
class PracticeTimerState {
  const PracticeTimerState({
    this.phase = TimerPhase.setup,
    this.minutes = 15,
    this.remaining = const Duration(minutes: 15),
    this.intervalOn = true,
    this.intervalMinutes = 5,
    this.sound = TimerSound.none,
    this.practiceId,
    this.title,
    this.startedAt,
    this.endAt,
    this.completion,
  });

  final TimerPhase phase;

  /// The chosen length.
  final int minutes;
  final Duration remaining;
  final bool intervalOn;
  final int intervalMinutes;
  final TimerSound sound;

  /// A library practice timed in silence (no guided audio yet).
  final String? practiceId;
  final String? title;
  final DateTime? startedAt;

  /// When a running session ends, by the wall clock.
  final DateTime? endAt;

  /// Set when a session has finished and been logged; the screen moves on
  /// to "Practice complete" and calls [PracticeTimerController.reset].
  final PracticeCompletion? completion;

  Duration get total => Duration(minutes: minutes);
  Duration get elapsed => total - remaining;
  bool get active => phase != TimerPhase.setup;

  /// 0 (just started) to 1 (done).
  double get fraction {
    final all = total.inMilliseconds;
    if (all <= 0) return 0;
    return (elapsed.inMilliseconds / all).clamp(0.0, 1.0);
  }

  PracticeTimerState copyWith({
    TimerPhase? phase,
    int? minutes,
    Duration? remaining,
    bool? intervalOn,
    int? intervalMinutes,
    TimerSound? sound,
    DateTime? startedAt,
    DateTime? endAt,
    bool clearEnd = false,
    PracticeCompletion? completion,
  }) => PracticeTimerState(
    phase: phase ?? this.phase,
    minutes: minutes ?? this.minutes,
    remaining: remaining ?? this.remaining,
    intervalOn: intervalOn ?? this.intervalOn,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    sound: sound ?? this.sound,
    practiceId: practiceId,
    title: title,
    startedAt: startedAt ?? this.startedAt,
    endAt: clearEnd ? null : endAt ?? this.endAt,
    completion: completion ?? this.completion,
  );
}

/// The silent-sitting timer: app-wide, so it survives leaving the screen,
/// and timed by the wall clock, so a session that went on while the app
/// was suspended still ends on time. The end bell is also scheduled as a
/// local notification, heard with the app in the background.
class PracticeTimerController extends Notifier<PracticeTimerState> {
  Timer? _ticker;
  int _bellsRung = 0;
  TimerAlertCopy? _copy;
  bool _ownsSound = false;

  /// How late a finish may be noticed and still ring in the app; later
  /// than this, the notification already rang.
  static const _lateBell = Duration(seconds: 5);

  @override
  PracticeTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const PracticeTimerState();
  }

  DateTime _now() => ref.read(practiceClockProvider)();

  /// A fresh setup, optionally for a library practice with no audio.
  void prepare({String? practiceId, String? title, int? minutes}) {
    if (state.active) return;
    final length = (minutes ?? state.minutes).clamp(
      timerMinMinutes,
      timerMaxMinutes,
    );
    state = PracticeTimerState(
      minutes: length,
      remaining: Duration(minutes: length),
      intervalOn: state.intervalOn,
      intervalMinutes: state.intervalMinutes,
      sound: state.sound,
      practiceId: practiceId,
      title: title,
    );
  }

  void setMinutes(int minutes) {
    if (state.active) return;
    final length = minutes.clamp(timerMinMinutes, timerMaxMinutes);
    state = state.copyWith(
      minutes: length,
      remaining: Duration(minutes: length),
    );
  }

  void setInterval(bool on) => state = state.copyWith(intervalOn: on);

  void setIntervalMinutes(int minutes) =>
      state = state.copyWith(intervalMinutes: minutes, intervalOn: true);

  void setSound(TimerSound sound) {
    if (state.active) return;
    state = state.copyWith(sound: sound);
  }

  Future<void> start(TimerAlertCopy copy) async {
    if (state.active) return;
    _copy = copy;
    _bellsRung = 0;
    final now = _now();
    final endAt = now.add(state.total);
    state = state.copyWith(
      phase: TimerPhase.running,
      remaining: state.total,
      startedAt: now,
      endAt: endAt,
    );
    _startTicker();
    await ref.read(screenAwakeProvider).enable();
    await ref.read(practiceEndAlertProvider).schedule(endAt, copy);
    await _startSound();
    await ref.read(practiceBellsProvider).ring();
  }

  Future<void> pause() async {
    if (state.phase != TimerPhase.running) return;
    _ticker?.cancel();
    final remaining = _remaining();
    state = state.copyWith(
      phase: TimerPhase.paused,
      remaining: remaining,
      clearEnd: true,
    );
    await ref.read(practiceEndAlertProvider).cancel();
    if (_ownsSound) await ref.read(mediaControllerProvider.notifier).pause();
  }

  Future<void> resume() async {
    if (state.phase != TimerPhase.paused) return;
    final endAt = _now().add(state.remaining);
    state = state.copyWith(phase: TimerPhase.running, endAt: endAt);
    _startTicker();
    final copy = _copy;
    if (copy != null) {
      await ref.read(practiceEndAlertProvider).schedule(endAt, copy);
    }
    if (_ownsSound) await ref.read(mediaControllerProvider.notifier).play();
  }

  /// Ends early: logs what was practised (a minute or more) and returns
  /// the completion, or null when there was nothing worth logging.
  Future<PracticeCompletion?> end() async {
    if (!state.active) return null;
    final remaining = state.phase == TimerPhase.running
        ? _remaining()
        : state.remaining;
    final elapsed = state.total - remaining;
    await _stop();
    final minutes = practisedMinutes(elapsed);
    if (minutes == null) {
      reset();
      return null;
    }
    final completion = await _log(minutes);
    if (ref.mounted) state = state.copyWith(completion: completion);
    return completion;
  }

  /// Back to setup after the complete screen has taken over.
  void reset() {
    _ticker?.cancel();
    state = PracticeTimerState(
      minutes: state.minutes,
      remaining: state.total,
      intervalOn: state.intervalOn,
      intervalMinutes: state.intervalMinutes,
      sound: state.sound,
    );
  }

  Duration _remaining() {
    final endAt = state.endAt;
    if (endAt == null) return state.remaining;
    final left = endAt.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// One second on (public for tests that drive the clock).
  Future<void> tick() async {
    if (state.phase != TimerPhase.running) return;
    final remaining = _remaining();
    state = state.copyWith(remaining: remaining);
    if (remaining <= Duration.zero) {
      await _finish();
      return;
    }
    if (state.intervalOn && state.intervalMinutes > 0) {
      final every = Duration(minutes: state.intervalMinutes);
      final due = state.elapsed.inSeconds ~/ every.inSeconds;
      if (due > _bellsRung) {
        _bellsRung = due;
        await ref.read(practiceBellsProvider).ring();
      }
    }
  }

  Future<void> _finish() async {
    final endAt = state.endAt;
    final late = endAt != null && _now().difference(endAt) > _lateBell;
    _ticker?.cancel();
    await _stop(cancelAlert: !late);
    if (!late) await ref.read(practiceBellsProvider).ring();
    final completion = await _log(state.minutes);
    if (ref.mounted) {
      state = state.copyWith(remaining: Duration.zero, completion: completion);
    }
  }

  Future<void> _stop({bool cancelAlert = true}) async {
    _ticker?.cancel();
    if (cancelAlert) await ref.read(practiceEndAlertProvider).cancel();
    await ref.read(screenAwakeProvider).disable();
    await _stopSound();
  }

  Future<PracticeCompletion> _log(int minutes) => logSession(
    ref,
    kind: PracticeLogKind.timer,
    title: state.title ?? '',
    minutes: minutes,
    practiceId: state.practiceId,
    startedAt: state.startedAt,
  );

  Future<void> _startSound() async {
    final media = ref.read(mediaControllerProvider.notifier);
    if (state.sound == TimerSound.none) {
      // Silence means silence: a teaching left playing pauses.
      if (ref.read(mediaControllerProvider).playing) await media.pause();
      return;
    }
    final item = PlayableItem(
      id: '${practiceSoundPrefix}rain',
      title: _copy?.soundTitle ?? '',
      author: state.title ?? '',
      mediaUrl: 'asset:///$practiceRainAsset',
      kind: MediaKind.audio,
    );
    _ownsSound = true;
    await media.open(item, tracks: [item]);
    media.setRepeat(repeatForever);
  }

  Future<void> _stopSound() async {
    if (!_ownsSound) return;
    _ownsSound = false;
    final current = ref.read(mediaControllerProvider).item;
    if (current != null && current.id.startsWith(practiceSoundPrefix)) {
      await ref.read(mediaControllerProvider.notifier).close();
    }
  }
}

final practiceTimerProvider =
    NotifierProvider<PracticeTimerController, PracticeTimerState>(
      PracticeTimerController.new,
    );
