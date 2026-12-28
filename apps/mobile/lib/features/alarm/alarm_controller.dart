import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../downloads/download_controller.dart';
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'alarm_models.dart';
import 'alarm_scheduler.dart';

/// What saving the alarm came to.
enum AlarmSaveResult {
  saved,

  /// Saved switched off; nothing is scheduled.
  turnedOff,

  /// No chant chosen.
  chantRequired,

  /// The chant is not on the device: the alarm must work with no signal.
  chantNotDownloaded,

  /// Notifications are off, so it could not ring.
  permissionDenied,
}

@immutable
class AlarmState {
  const AlarmState({this.alarm, this.loaded = false});

  final WakeAlarm? alarm;
  final bool loaded;
}

/// The wake-up chant alarm (design 5.19): kept on the device, scheduled
/// through [AlarmScheduler], and — when it rings and the reader opens
/// it — starts the downloaded chant in the media controller.
class AlarmController extends Notifier<AlarmState> {
  Future<void>? _loading;

  @override
  AlarmState build() => const AlarmState();

  AlarmScheduler get _scheduler => ref.read(alarmSchedulerProvider);

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    WakeAlarm? alarm;
    try {
      alarm = await ref.read(alarmStoreProvider).read();
    } catch (_) {}
    if (ref.mounted) state = AlarmState(alarm: alarm, loaded: true);
  }

  /// The alarm's words, in the app's language.
  AlarmCopy copyFor(String chantTitle) {
    final locale =
        ref.read(appLocaleProvider) ?? ui.PlatformDispatcher.instance.locale;
    AppLocalizations t;
    try {
      t = lookupAppLocalizations(ui.Locale(locale.languageCode));
    } catch (_) {
      t = lookupAppLocalizations(const ui.Locale('en'));
    }
    return AlarmCopy(
      title: t.alarmNotificationTitle,
      body: chantTitle.isEmpty
          ? t.alarmNotificationBodyPlain
          : t.alarmNotificationBody(chantTitle),
      snooze: t.alarmSnoozeAction,
      channelName: t.alarmChannelName,
    );
  }

  bool _chantOnDevice(String trackId) =>
      ref.read(downloadControllerProvider).isDownloaded('track:$trackId');

  /// Saves [alarm] and schedules it. A chant that is not downloaded is
  /// refused: the alarm must ring with no signal.
  Future<AlarmSaveResult> save(WakeAlarm alarm) async {
    await ensureLoaded();
    final trackId = alarm.trackId;
    if (alarm.enabled) {
      if (trackId == null) return AlarmSaveResult.chantRequired;
      await ref.read(downloadControllerProvider.notifier).ensureLoaded();
      if (!_chantOnDevice(trackId)) {
        return AlarmSaveResult.chantNotDownloaded;
      }
      final granted = await _scheduler.requestPermission();
      if (!granted) return AlarmSaveResult.permissionDenied;
    }
    await ref.read(alarmStoreProvider).write(alarm);
    await _scheduler.schedule(alarm, copyFor(alarm.trackTitle));
    if (ref.mounted) state = AlarmState(alarm: alarm, loaded: true);
    return alarm.enabled ? AlarmSaveResult.saved : AlarmSaveResult.turnedOff;
  }

  /// Turns the alarm off without forgetting it.
  Future<void> turnOff() async {
    await ensureLoaded();
    final alarm = state.alarm;
    if (alarm == null) return;
    await save(alarm.copyWith(enabled: false));
  }

  /// Forgets the alarm (sign-out: its chant goes with the downloads).
  Future<void> clear() async {
    try {
      await _scheduler.cancelAll();
    } catch (_) {}
    await ref.read(alarmStoreProvider).write(null);
    if (ref.mounted) state = const AlarmState(loaded: true);
  }

  /// Rings again in [snoozeDuration], and stops the chant for now.
  Future<void> snooze() async {
    await ensureLoaded();
    unawaited(ref.read(mediaControllerProvider.notifier).pause());
    await _scheduler.snooze(
      snoozeDuration,
      copyFor(state.alarm?.trackTitle ?? ''),
    );
  }

  /// Plays the alarm's chant from the device, repeating until stopped,
  /// rising gently when asked. False when there is nothing to play.
  Future<bool> ring() async {
    await ensureLoaded();
    final alarm = state.alarm;
    final trackId = alarm?.trackId;
    if (alarm == null || trackId == null) return false;
    final downloads = ref.read(downloadControllerProvider.notifier);
    await downloads.ensureLoaded();
    final key = 'track:$trackId';
    final record = ref.read(downloadControllerProvider).records[key];
    final item = PlayableItem(
      id: key,
      trackId: trackId,
      trackKind: record?.trackKind ?? 'chant',
      title: record?.title ?? alarm.trackTitle,
      author: record?.subtitle ?? '',
      artworkUrl: record?.imageUrl ?? alarm.trackCoverUrl,
      // The stream is the fallback when the file has gone (expired or
      // removed) and there is signal.
      mediaUrl: record?.url ?? '',
      kind: MediaKind.audio,
      durationSeconds: record?.durationSeconds,
    );
    if (item.mediaUrl.isEmpty && downloads.localPathFor(key) == null) {
      return false;
    }
    final media = ref.read(mediaControllerProvider.notifier);
    media.setRepeat(repeatForever);
    await media.open(item, tracks: [item]);
    if (alarm.riseGently) await media.rampVolume(riseGentlyDuration);
    return true;
  }

  /// Handles an alarm that opened the app. True when the chant started
  /// and the chant player should be shown.
  Future<bool> handleLaunch(AlarmLaunch launch) async {
    if (launch.snooze) {
      await ensureLoaded();
      await _scheduler.snooze(
        snoozeDuration,
        copyFor(state.alarm?.trackTitle ?? ''),
      );
      return false;
    }
    return ring();
  }

  /// Called once at app start: listens for alarm taps and returns the
  /// alarm that launched the app, if one did.
  Future<AlarmLaunch?> start(void Function(AlarmLaunch launch) onOpen) async {
    try {
      await _scheduler.init(onOpen);
      return await _scheduler.launchDetails();
    } catch (_) {
      return null;
    }
  }
}

final alarmControllerProvider = NotifierProvider<AlarmController, AlarmState>(
  AlarmController.new,
);
