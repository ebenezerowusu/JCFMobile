import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'alarm_models.dart';

/// The words a ringing alarm shows, already localised by the caller.
class AlarmCopy {
  const AlarmCopy({
    required this.title,
    required this.body,
    required this.snooze,
    required this.channelName,
  });

  final String title;
  final String body;
  final String snooze;
  final String channelName;
}

/// What opened the app from an alarm.
class AlarmLaunch {
  const AlarmLaunch({this.snooze = false});

  /// The reader pressed Snooze on the notification.
  final bool snooze;
}

/// Payload of every alarm notification.
const alarmPayload = 'wake-alarm';

/// The action id of Snooze on the notification.
const alarmSnoozeAction = 'wake-alarm-snooze';

/// Schedules the wake-up alarm (design 5.19; D-09). The app's own
/// contract, so tests run a fake and never reach the plugin.
///
/// Android: an alarm-clock notification at the exact time, on an alarm
/// channel with a full-screen intent; opening it starts the chant.
/// iOS: a notification with the system sound — iOS lets no app play its
/// own long audio at a set time while it is not running, and caps
/// notification sounds at 30 seconds — and the chant starts when the
/// reader opens it (D-09, D-156).
abstract class AlarmScheduler {
  /// Starts listening for taps; [onOpen] runs for a tap while the app is
  /// running, and is returned by [launchDetails] for a cold start.
  Future<void> init(void Function(AlarmLaunch launch) onOpen);

  /// Asks for what the alarm needs. False when notifications are off.
  Future<bool> requestPermission();

  /// Replaces whatever is scheduled with [alarm] (nothing when off).
  Future<void> schedule(WakeAlarm alarm, AlarmCopy copy);

  /// Rings once more after [after].
  Future<void> snooze(Duration after, AlarmCopy copy);

  Future<void> cancelAll();

  /// What opened the app, when an alarm did.
  Future<AlarmLaunch?> launchDetails();
}

/// Notification ids: the base for a one-off, base + weekday (1–7) for a
/// repeating day, and the snooze.
const _baseId = 7100;
const _snoozeId = _baseId + 8;

class LocalNotificationsAlarmScheduler implements AlarmScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  void Function(AlarmLaunch launch)? _onOpen;

  /// Taps on the app's other device notifications (practice reminders,
  /// design 6.16), by payload. The plugin has one tap handler, so it
  /// lives here with the alarm's.
  void Function(String payload)? onOtherTap;

  Future<void> _ensure() => _ready ??= _initialise();

  Future<void> _initialise() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // An unknown zone keeps UTC; the time shown is still the reader's,
      // since it is converted from local wall time below.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked when the reader saves an alarm, not at
        // start (the app's notification primer owns the first ask).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != alarmPayload) {
          if (payload != null) onOtherTap?.call(payload);
          return;
        }
        _onOpen?.call(
          AlarmLaunch(snooze: response.actionId == alarmSnoozeAction),
        );
      },
    );
  }

  /// The initialised plugin, for other device notifications that must
  /// not re-initialise it (that would replace the alarm's tap handler) —
  /// the practice timer's end bell (design 6.5).
  Future<FlutterLocalNotificationsPlugin> ready() async {
    await _ensure();
    return _plugin;
  }

  @override
  Future<void> init(void Function(AlarmLaunch launch) onOpen) {
    _onOpen = onOpen;
    return _ensure();
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    await _ensure();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    final android = _android;
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission() ?? true;
    // Exact timing needs "Alarms & reminders" on Android 12+. Without it
    // the alarm still rings, only within a few minutes (D-157).
    if ((await android.canScheduleExactNotifications()) == false) {
      await android.requestExactAlarmsPermission();
    }
    return granted;
  }

  Future<NotificationDetails> _details(AlarmCopy copy, bool snooze) async =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'wake_alarm',
          copy.channelName,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          playSound: true,
          enableVibration: true,
          actions: [
            if (snooze)
              AndroidNotificationAction(
                alarmSnoozeAction,
                copy.snooze,
                showsUserInterface: true,
              ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentSound: true,
          // "Time sensitive" needs an entitlement the app does not have
          // yet (D-158); active is the honest level.
          interruptionLevel: InterruptionLevel.active,
        ),
      );

  Future<AndroidScheduleMode> _mode() async {
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    return exact
        ? AndroidScheduleMode.alarmClock
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  tz.TZDateTime _zoned(DateTime local) => tz.TZDateTime(
    tz.local,
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
  );

  @override
  Future<void> schedule(WakeAlarm alarm, AlarmCopy copy) async {
    await _ensure();
    await _cancelScheduled();
    if (!alarm.enabled || alarm.trackId == null) return;
    final details = await _details(copy, alarm.snooze);
    final mode = await _mode();
    final now = DateTime.now();
    if (alarm.days.isEmpty) {
      await _plugin.zonedSchedule(
        id: _baseId,
        scheduledDate: _zoned(nextRing(alarm, now)),
        notificationDetails: details,
        androidScheduleMode: mode,
        title: copy.title,
        body: copy.body,
        payload: alarmPayload,
      );
      return;
    }
    for (final day in alarm.days) {
      await _plugin.zonedSchedule(
        id: _baseId + day,
        scheduledDate: _zoned(nextRingOn(day, alarm.hour, alarm.minute, now)),
        notificationDetails: details,
        androidScheduleMode: mode,
        title: copy.title,
        body: copy.body,
        payload: alarmPayload,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> snooze(Duration after, AlarmCopy copy) async {
    await _ensure();
    await _plugin.zonedSchedule(
      id: _snoozeId,
      scheduledDate: _zoned(DateTime.now().add(after)),
      notificationDetails: await _details(copy, true),
      androidScheduleMode: await _mode(),
      title: copy.title,
      body: copy.body,
      payload: alarmPayload,
    );
  }

  Future<void> _cancelScheduled() async {
    for (var id = _baseId; id <= _snoozeId; id++) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> cancelAll() async {
    await _ensure();
    await _cancelScheduled();
  }

  @override
  Future<AlarmLaunch?> launchDetails() async {
    await _ensure();
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details?.didNotificationLaunchApp != true ||
        response?.payload != alarmPayload) {
      return null;
    }
    return AlarmLaunch(snooze: response?.actionId == alarmSnoozeAction);
  }

  /// The payload of another notification that launched the app (a
  /// practice reminder), if one did.
  Future<String?> otherLaunchPayload() async {
    await _ensure();
    final details = await _plugin.getNotificationAppLaunchDetails();
    final payload = details?.notificationResponse?.payload;
    if (details?.didNotificationLaunchApp != true || payload == alarmPayload) {
      return null;
    }
    return payload;
  }
}

final alarmSchedulerProvider = Provider<AlarmScheduler>(
  (ref) => LocalNotificationsAlarmScheduler(),
);

// ---------------------------------------------------------------------------
// Storage
// ---------------------------------------------------------------------------

/// Keeps the alarm on the device (it is never sent to the server).
abstract class AlarmStore {
  Future<WakeAlarm?> read();
  Future<void> write(WakeAlarm? alarm);
}

class PrefsAlarmStore implements AlarmStore {
  static const _key = 'wake_alarm.v1';

  @override
  Future<WakeAlarm?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return WakeAlarm.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(WakeAlarm? alarm) async {
    final prefs = await SharedPreferences.getInstance();
    if (alarm == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, jsonEncode(alarm.toJson()));
    }
  }
}

final alarmStoreProvider = Provider<AlarmStore>((ref) => PrefsAlarmStore());
