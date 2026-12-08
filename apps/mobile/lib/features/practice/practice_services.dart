import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../alarm/alarm_scheduler.dart';

/// Device services a practice session uses (designs 6.4, 6.5), each
/// behind the app's own contract so widget tests run fakes and never reach
/// a platform channel.

/// "Now", overridden in tests: the timer counts from the wall clock, so a
/// session that went on while the app was suspended still ends on time.
final practiceClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

// ---------------------------------------------------------------------------
// Screen on
// ---------------------------------------------------------------------------

/// Keeps the screen on during a session.
abstract class ScreenAwake {
  Future<void> enable();
  Future<void> disable();
}

class WakelockScreenAwake implements ScreenAwake {
  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {
      // Best effort: the session works with the screen dimming too.
    }
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }
}

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => WakelockScreenAwake(),
);

// ---------------------------------------------------------------------------
// Bells
// ---------------------------------------------------------------------------

/// The packaged singing-bowl bell.
const practiceBellAsset = 'audio/practice_bell.wav';

/// The timer's background sound, a packaged loop played through the media
/// controller (so it keeps going with the screen off).
const practiceRainAsset = 'assets/audio/practice_rain.wav';

/// Rings the timer's interval and end bells (design 6.5).
abstract class PracticeBells {
  Future<void> ring();
  Future<void> dispose();
}

/// A short-sound player of its own: the media controller's single
/// just_audio player may be busy with the background sound, and
/// just_audio_background allows only one.
class AudioplayersBells implements PracticeBells {
  ap.AudioPlayer? _player;

  Future<ap.AudioPlayer> _ensure() async {
    final existing = _player;
    if (existing != null) return existing;
    final player = ap.AudioPlayer();
    // No audio focus on Android: taking it would pause the background
    // sound, which plays in another player of this app.
    await player.setAudioContext(
      ap.AudioContext(
        android: const ap.AudioContextAndroid(
          audioFocus: ap.AndroidAudioFocus.none,
          contentType: ap.AndroidContentType.sonification,
        ),
        iOS: ap.AudioContextIOS(category: ap.AVAudioSessionCategory.playback),
      ),
    );
    await player.setReleaseMode(ap.ReleaseMode.stop);
    _player = player;
    return player;
  }

  @override
  Future<void> ring() async {
    try {
      final player = await _ensure();
      await player.stop();
      await player.play(ap.AssetSource(practiceBellAsset));
    } catch (_) {
      // A missed bell must never stop the timer.
    }
  }

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } catch (_) {}
  }
}

final practiceBellsProvider = Provider<PracticeBells>((ref) {
  final bells = AudioplayersBells();
  ref.onDispose(bells.dispose);
  return bells;
});

// ---------------------------------------------------------------------------
// End bell while the app is away
// ---------------------------------------------------------------------------

/// The practice timer's notification id. Its own range, 7200–7209, away
/// from the wake-up alarm's 7100–7108, which it never touches.
const practiceTimerNotificationId = 7200;

/// Words of the end-bell notification, already localised by the caller.
class TimerAlertCopy {
  const TimerAlertCopy({
    required this.title,
    required this.body,
    required this.channelName,
    this.soundTitle = '',
  });

  final String title;
  final String body;
  final String channelName;

  /// The background sound's name, for the mini player and lock screen.
  final String soundTitle;
}

/// Rings the end of a timer session with a local notification, so it is
/// heard even when the app is in the background or suspended.
abstract class PracticeEndAlert {
  Future<void> schedule(DateTime at, TimerAlertCopy copy);
  Future<void> cancel();
}

class LocalNotificationsEndAlert implements PracticeEndAlert {
  LocalNotificationsEndAlert(this._alarm);

  /// Shares the alarm's initialised plugin instead of initialising it
  /// again, which would replace the alarm's tap handler.
  final LocalNotificationsAlarmScheduler _alarm;

  @override
  Future<void> schedule(DateTime at, TimerAlertCopy copy) async {
    try {
      final plugin = await _alarm.ready();
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await android?.canScheduleExactNotifications() ?? true;
      await plugin.zonedSchedule(
        id: practiceTimerNotificationId,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'practice_timer',
            copy.channelName,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
          ),
          // In the foreground the app rings its own bell instead.
          iOS: const DarwinNotificationDetails(
            presentAlert: false,
            presentBanner: false,
            presentList: true,
            presentSound: false,
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        title: copy.title,
        body: copy.body,
        payload: 'practice-timer',
      );
    } catch (e) {
      // Without notification permission the in-app bell still rings when
      // the app is open.
      debugPrint('Practice timer alert not scheduled: $e');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      final plugin = await _alarm.ready();
      await plugin.cancel(id: practiceTimerNotificationId);
    } catch (_) {}
  }
}

/// Does nothing: for a scheduler the app cannot share (tests use fakes).
class _NoEndAlert implements PracticeEndAlert {
  @override
  Future<void> schedule(DateTime at, TimerAlertCopy copy) async {}

  @override
  Future<void> cancel() async {}
}

final practiceEndAlertProvider = Provider<PracticeEndAlert>((ref) {
  final alarm = ref.watch(alarmSchedulerProvider);
  return alarm is LocalNotificationsAlarmScheduler
      ? LocalNotificationsEndAlert(alarm)
      : _NoEndAlert();
});
