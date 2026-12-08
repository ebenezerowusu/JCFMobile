import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/locale_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../alarm/alarm_models.dart' show nextRingOn;
import '../alarm/alarm_scheduler.dart';
import '../engagement/notification_routes.dart'
    show notificationDataFromPayload, routeForNotificationData;
import '../notifications/notification_permission_service.dart';
import '../notifications/notification_permission_state.dart';
import 'practice_services.dart' show practiceClockProvider;

/// Practice reminders (design 6.16): the reader's own times, kept on the
/// device only (D-171) and sent as local notifications.

/// The reminders' notification ids: 7300–7399, away from the alarm's
/// 7100–7108 and the timer's 7200–7209, which they never touch. Each
/// reminder has a slot; its weekdays are slot × 7 + (weekday − 1).
const practiceReminderIdBase = 7300;
const practiceReminderIdLast = 7399;

/// At most this many reminders (10 × 7 ids fit the range).
const practiceReminderMax = 10;

/// A reminder's label, at most this long.
const practiceReminderLabelMax = 40;

/// Payload of every reminder notification: a tap opens the Practice tab.
const practiceReminderPayload = 'practice-reminder';

/// The notification id of [weekday] (1–7) for the reminder in [slot].
int practiceReminderId(int slot, int weekday) =>
    practiceReminderIdBase + slot * 7 + (weekday - 1);

/// Where a tapped notification's payload leads; null for one that is not
/// the app's to route here. Event reminders (design 8.4) carry their
/// route after `event:`; a server notification shown locally carries its
/// typed data after `notification:` and goes through the allowlisted
/// notification router (design 13, D-271).
String? routeForNotificationPayload(String? payload) {
  if (payload == practiceReminderPayload) return '/practice';
  final data = notificationDataFromPayload(payload);
  if (data != null) return routeForNotificationData(data) ?? '/notifications';
  if (payload != null && payload.startsWith('event:/')) {
    return payload.substring('event:'.length);
  }
  return null;
}

@immutable
class PracticeReminder {
  const PracticeReminder({
    required this.slot,
    this.hour = 6,
    this.minute = 0,
    this.days = const {1, 2, 3, 4, 5, 6, 7},
    this.label = '',
    this.enabled = true,
  });

  /// 0 … [practiceReminderMax] − 1; fixes its notification ids.
  final int slot;
  final int hour;
  final int minute;

  /// [DateTime.monday] (1) … [DateTime.sunday] (7); never empty.
  final Set<int> days;
  final String label;
  final bool enabled;

  PracticeReminder copyWith({
    int? hour,
    int? minute,
    Set<int>? days,
    String? label,
    bool? enabled,
  }) => PracticeReminder(
    slot: slot,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    days: days ?? this.days,
    label: label ?? this.label,
    enabled: enabled ?? this.enabled,
  );

  /// Minutes after midnight, for ordering.
  int get minuteOfDay => hour * 60 + minute;

  Map<String, dynamic> toJson() => {
    'slot': slot,
    'hour': hour,
    'minute': minute,
    'days': days.toList()..sort(),
    'label': label,
    'enabled': enabled,
  };

  static PracticeReminder? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final slot = json['slot'];
    if (slot is! int || slot < 0 || slot >= practiceReminderMax) return null;
    final days = {
      for (final d in (json['days'] as List? ?? const []))
        if (d is int && d >= 1 && d <= 7) d,
    };
    if (days.isEmpty) return null;
    final label = json['label'] as String? ?? '';
    return PracticeReminder(
      slot: slot,
      hour: (json['hour'] as int? ?? 6).clamp(0, 23),
      minute: (json['minute'] as int? ?? 0).clamp(0, 59),
      days: days,
      label: label.length > practiceReminderLabelMax
          ? label.substring(0, practiceReminderLabelMax)
          : label,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

// ---------------------------------------------------------------------------
// Storage
// ---------------------------------------------------------------------------

/// Keeps reminders on the device (D-171): they are never sent anywhere.
abstract class PracticeReminderStore {
  Future<List<PracticeReminder>> read();
  Future<void> write(List<PracticeReminder> reminders);
}

class PrefsPracticeReminderStore implements PracticeReminderStore {
  static const _key = 'practice_reminders.v1';

  @override
  Future<List<PracticeReminder>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final slots = <int>{};
      return [
        for (final row in (jsonDecode(raw) as List))
          if (PracticeReminder.fromJson(row) case final r?)
            if (slots.add(r.slot)) r,
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> write(List<PracticeReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    if (reminders.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(
        _key,
        jsonEncode([for (final r in reminders) r.toJson()]),
      );
    }
  }
}

final practiceReminderStoreProvider = Provider<PracticeReminderStore>(
  (ref) => PrefsPracticeReminderStore(),
);

// ---------------------------------------------------------------------------
// Notifications
// ---------------------------------------------------------------------------

/// The words of a reminder, already localised by the caller.
class PracticeReminderCopy {
  const PracticeReminderCopy({
    required this.title,
    required this.body,
    required this.channelName,
  });

  final String title;
  final String body;
  final String channelName;
}

/// Schedules one weekly notification per reminder day. The app's own
/// contract, so tests run a fake and never reach the plugin.
abstract class PracticeReminderNotifications {
  Future<void> scheduleWeekly({
    required int id,
    required DateTime first,
    required PracticeReminderCopy copy,
  });

  Future<void> cancel(int id);
}

class LocalPracticeReminderNotifications
    implements PracticeReminderNotifications {
  LocalPracticeReminderNotifications(this._alarm);

  /// Shares the alarm's initialised plugin (initialising it again would
  /// replace the tap handler).
  final LocalNotificationsAlarmScheduler _alarm;

  static void _checkId(int id) {
    if (id < practiceReminderIdBase || id > practiceReminderIdLast) {
      throw ArgumentError.value(id, 'id', 'outside the reminders range');
    }
  }

  @override
  Future<void> scheduleWeekly({
    required int id,
    required DateTime first,
    required PracticeReminderCopy copy,
  }) async {
    _checkId(id);
    final plugin = await _alarm.ready();
    await plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime(
        tz.local,
        first.year,
        first.month,
        first.day,
        first.hour,
        first.minute,
      ),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'practice_reminders',
          copy.channelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentSound: true,
        ),
      ),
      // A nudge, not an alarm: a few minutes either way is fine, and it
      // needs no "Alarms & reminders" permission on Android.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: copy.title,
      body: copy.body,
      payload: practiceReminderPayload,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  @override
  Future<void> cancel(int id) async {
    _checkId(id);
    final plugin = await _alarm.ready();
    await plugin.cancel(id: id);
  }
}

class _NoReminderNotifications implements PracticeReminderNotifications {
  @override
  Future<void> scheduleWeekly({
    required int id,
    required DateTime first,
    required PracticeReminderCopy copy,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}

final practiceReminderNotificationsProvider =
    Provider<PracticeReminderNotifications>((ref) {
      final alarm = ref.watch(alarmSchedulerProvider);
      return alarm is LocalNotificationsAlarmScheduler
          ? LocalPracticeReminderNotifications(alarm)
          : _NoReminderNotifications();
    });

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

@immutable
class PracticeRemindersState {
  const PracticeRemindersState({
    this.reminders = const [],
    this.loaded = false,
    this.permission = NotificationPermissionStatus.unknown,
  });

  /// In time order.
  final List<PracticeReminder> reminders;
  final bool loaded;
  final NotificationPermissionStatus permission;

  bool get canAdd => reminders.length < practiceReminderMax;

  /// Notifications are off while a reminder is on: the banner shows.
  bool get blocked =>
      permission == NotificationPermissionStatus.notDetermined ||
      permission == NotificationPermissionStatus.denied ||
      permission.needsSettings;

  PracticeRemindersState copyWith({
    List<PracticeReminder>? reminders,
    bool? loaded,
    NotificationPermissionStatus? permission,
  }) => PracticeRemindersState(
    reminders: reminders ?? this.reminders,
    loaded: loaded ?? this.loaded,
    permission: permission ?? this.permission,
  );
}

/// Loads, saves and schedules the reminders. Every change re-syncs the
/// notifications: it cancels the reminders' own ids and schedules the
/// ones switched on — never another feature's ids.
class PracticeRemindersController extends Notifier<PracticeRemindersState> {
  Future<void>? _loading;

  @override
  PracticeRemindersState build() => const PracticeRemindersState();

  NotificationPermissionService get _permission =>
      ref.read(notificationPermissionServiceProvider);

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    var reminders = const <PracticeReminder>[];
    try {
      reminders = await ref.read(practiceReminderStoreProvider).read();
    } catch (_) {}
    final status = await _status();
    if (!ref.mounted) return;
    state = state.copyWith(
      reminders: _sorted(reminders),
      loaded: true,
      permission: status,
    );
  }

  Future<NotificationPermissionStatus> _status() async {
    try {
      return await _permission.getStatus();
    } catch (_) {
      return NotificationPermissionStatus.error;
    }
  }

  /// Re-reads the permission (the reader may have changed it in
  /// Settings).
  Future<void> refreshPermission() async {
    final status = await _status();
    if (ref.mounted) state = state.copyWith(permission: status);
  }

  /// Asks for notifications from an explicit tap; when only Settings can
  /// help, opens it.
  Future<void> turnOnNotifications() async {
    final current = await _status();
    if (current.canRequest) {
      final status = await _permission.requestPermission();
      if (ref.mounted) state = state.copyWith(permission: status);
      if (status.isAuthorized) await _sync();
      return;
    }
    if (!current.isAuthorized) await _permission.openSystemSettings();
    await refreshPermission();
  }

  static List<PracticeReminder> _sorted(List<PracticeReminder> list) =>
      [...list]..sort((a, b) {
        final byTime = a.minuteOfDay.compareTo(b.minuteOfDay);
        return byTime != 0 ? byTime : a.slot.compareTo(b.slot);
      });

  /// The lowest free slot, or null when [practiceReminderMax] are set.
  int? nextSlot() {
    final used = {for (final r in state.reminders) r.slot};
    for (var slot = 0; slot < practiceReminderMax; slot++) {
      if (!used.contains(slot)) return slot;
    }
    return null;
  }

  /// Adds or replaces [reminder] (by slot). The first time a reminder is
  /// switched on and notifications were never asked, asks (the save is
  /// the reader's explicit tap). Saved either way; the screen's banner
  /// says when notifications are off.
  Future<void> save(PracticeReminder reminder) async {
    await ensureLoaded();
    if (reminder.enabled) {
      final status = await _status();
      var next = status;
      if (status == NotificationPermissionStatus.notDetermined) {
        next = await _permission.requestPermission();
      }
      if (ref.mounted) state = state.copyWith(permission: next);
    }
    final list = [
      for (final r in state.reminders)
        if (r.slot != reminder.slot) r,
      reminder,
    ];
    await _commit(list);
  }

  Future<void> setEnabled(PracticeReminder reminder, bool enabled) =>
      save(reminder.copyWith(enabled: enabled));

  Future<void> delete(PracticeReminder reminder) async {
    await ensureLoaded();
    await _commit([
      for (final r in state.reminders)
        if (r.slot != reminder.slot) r,
    ]);
  }

  /// Forgets every reminder (sign-out).
  Future<void> clear() async {
    await ensureLoaded();
    await _commit(const []);
  }

  Future<void> _commit(List<PracticeReminder> list) async {
    final sorted = _sorted(list);
    if (ref.mounted) state = state.copyWith(reminders: sorted);
    try {
      await ref.read(practiceReminderStoreProvider).write(sorted);
    } catch (_) {}
    await _sync();
  }

  /// The reminders' words, in the app's language.
  PracticeReminderCopy copyFor(PracticeReminder reminder) {
    final locale =
        ref.read(appLocaleProvider) ?? ui.PlatformDispatcher.instance.locale;
    AppLocalizations t;
    try {
      t = lookupAppLocalizations(ui.Locale(locale.languageCode));
    } catch (_) {
      t = lookupAppLocalizations(const ui.Locale('en'));
    }
    return PracticeReminderCopy(
      title: reminder.label.isEmpty
          ? t.practiceReminderNotificationTitle
          : reminder.label,
      body: t.practiceReminderNotificationBody,
      channelName: t.practiceReminderChannel,
    );
  }

  Future<void> _sync() async {
    final notifications = ref.read(practiceReminderNotificationsProvider);
    final now = ref.read(practiceClockProvider)();
    try {
      for (var slot = 0; slot < practiceReminderMax; slot++) {
        for (var day = 1; day <= 7; day++) {
          await notifications.cancel(practiceReminderId(slot, day));
        }
      }
      for (final reminder in state.reminders) {
        if (!reminder.enabled) continue;
        final copy = copyFor(reminder);
        for (final day in reminder.days) {
          await notifications.scheduleWeekly(
            id: practiceReminderId(reminder.slot, day),
            first: nextRingOn(day, reminder.hour, reminder.minute, now),
            copy: copy,
          );
        }
      }
    } catch (e) {
      // Without permission the reminders stay saved; the banner says so.
      debugPrint('Practice reminders not scheduled: $e');
    }
  }
}

final practiceRemindersProvider =
    NotifierProvider<PracticeRemindersController, PracticeRemindersState>(
      PracticeRemindersController.new,
    );
