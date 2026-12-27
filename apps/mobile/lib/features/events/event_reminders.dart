import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/locale_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../activities/activity_models.dart';
import '../alarm/alarm_scheduler.dart';
import '../notifications/notification_permission_service.dart';
import '../notifications/notification_permission_state.dart';

/// Event reminders (design 8.4, 8.7): kept on the device only and sent as
/// local notifications (D-202, D-238). The server's old reminder flag is
/// no longer read or written by the events screens.

/// The events' notification ids: 7400–7799, away from the alarm
/// (7100–7108), the practice timer (7200–7209) and practice reminders
/// (7300–7399), which this feature never touches.
const eventReminderIdBase = 7400;
const eventReminderIdLast = 7799;

/// Each event with reminders holds a slot of four ids, one per lead time:
/// 100 events at once.
const eventReminderSlots = 100;

/// When an all-day event (a special day) reminds: this local hour.
const allDayReminderHour = 9;

/// How long before the start a reminder fires (design 8.4). For an
/// all-day event only [atStart] (on the day at 9:00) and [oneDay] (the day
/// before at 9:00) apply.
enum ReminderLead { atStart, fifteenMinutes, oneHour, oneDay }

extension ReminderLeadWire on ReminderLead {
  String get wire => switch (this) {
    ReminderLead.atStart => 'start',
    ReminderLead.fifteenMinutes => '15m',
    ReminderLead.oneHour => '1h',
    ReminderLead.oneDay => '1d',
  };

  static ReminderLead? from(Object? raw) {
    for (final lead in ReminderLead.values) {
      if (lead.wire == raw) return lead;
    }
    return null;
  }
}

/// The lead times an event offers.
List<ReminderLead> leadsFor({required bool allDay}) => allDay
    ? const [ReminderLead.atStart, ReminderLead.oneDay]
    : ReminderLead.values;

/// The notification id of [lead] in [slot].
int eventReminderId(int slot, ReminderLead lead) =>
    eventReminderIdBase + slot * ReminderLead.values.length + lead.index;

/// When a reminder for an event starting at [startsAt] fires.
DateTime reminderFireTime(
  DateTime startsAt,
  ReminderLead lead, {
  required bool allDay,
}) {
  if (allDay) {
    final day = DateTime(
      startsAt.year,
      startsAt.month,
      startsAt.day,
      allDayReminderHour,
    );
    return lead == ReminderLead.oneDay
        ? DateTime(day.year, day.month, day.day - 1, allDayReminderHour)
        : day;
  }
  return switch (lead) {
    ReminderLead.atStart => startsAt,
    ReminderLead.fifteenMinutes => startsAt.subtract(
      const Duration(minutes: 15),
    ),
    ReminderLead.oneHour => startsAt.subtract(const Duration(hours: 1)),
    ReminderLead.oneDay => startsAt.subtract(const Duration(days: 1)),
  };
}

/// Payload prefix of every event reminder: the rest is the route a tap
/// opens.
const eventReminderPayloadPrefix = 'event:';

/// The route an event reminder opens.
String eventRoute(Activity activity) =>
    activity.isProgrammeEntry && activity.destination.programSlug.isNotEmpty
    ? '/programs/${activity.destination.programSlug}'
    : '/activities/${activity.id}';

@immutable
class EventReminder {
  const EventReminder({
    required this.eventId,
    required this.slot,
    required this.leads,
    required this.title,
    required this.startsAt,
    required this.allDay,
    required this.route,
  });

  /// Whose reminder this is: an event's id, or a prefixed key for other
  /// dated things ('volunteer:12', 'consultation:4').
  final String eventId;
  final int slot;
  final Set<ReminderLead> leads;
  final String title;

  /// The occurrence the reminders are for — a weekly sitting reminds for
  /// the occurrence that was opened, not every week (D-238).
  final DateTime startsAt;
  final bool allDay;
  final String route;

  Map<String, dynamic> toJson() => {
    'event_id': eventId,
    'slot': slot,
    'leads': [for (final l in leads) l.wire],
    'title': title,
    'starts_at': startsAt.toIso8601String(),
    'all_day': allDay,
    'route': route,
  };

  static EventReminder? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final raw = json['event_id'];
    final slot = json['slot'];
    final starts = DateTime.tryParse(json['starts_at'] as String? ?? '');
    if ((raw is! String && raw is! int) || slot is! int || starts == null) {
      return null;
    }
    final id = '$raw';
    if (slot < 0 || slot >= eventReminderSlots) return null;
    final leads = {
      for (final raw in (json['leads'] as List? ?? const []))
        ?ReminderLeadWire.from(raw),
    };
    if (leads.isEmpty) return null;
    return EventReminder(
      eventId: id,
      slot: slot,
      leads: leads,
      title: json['title'] as String? ?? '',
      startsAt: starts,
      allDay: json['all_day'] as bool? ?? false,
      route: json['route'] as String? ?? '/activities/$id',
    );
  }
}

// ---------------------------------------------------------------------------
// Storage
// ---------------------------------------------------------------------------

abstract class EventReminderStore {
  Future<List<EventReminder>> read();
  Future<void> write(List<EventReminder> reminders);
}

class PrefsEventReminderStore implements EventReminderStore {
  static const _key = 'event_reminders.v1';

  @override
  Future<List<EventReminder>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final slots = <int>{};
      return [
        for (final row in (jsonDecode(raw) as List))
          if (EventReminder.fromJson(row) case final r?)
            if (slots.add(r.slot)) r,
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> write(List<EventReminder> reminders) async {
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

final eventReminderStoreProvider = Provider<EventReminderStore>(
  (ref) => PrefsEventReminderStore(),
);

// ---------------------------------------------------------------------------
// Notifications
// ---------------------------------------------------------------------------

class EventReminderCopy {
  const EventReminderCopy({
    required this.title,
    required this.body,
    required this.channelName,
  });

  final String title;
  final String body;
  final String channelName;
}

/// Schedules one-off event notifications. The app's own contract, so
/// tests run a fake and never reach the plugin.
abstract class EventReminderNotifications {
  Future<void> schedule({
    required int id,
    required DateTime at,
    required EventReminderCopy copy,
    required String payload,
  });

  Future<void> cancel(int id);
}

void checkEventReminderId(int id) {
  if (id < eventReminderIdBase || id > eventReminderIdLast) {
    throw ArgumentError.value(id, 'id', 'outside the event reminders range');
  }
}

class LocalEventReminderNotifications implements EventReminderNotifications {
  LocalEventReminderNotifications(this._alarm);

  /// Shares the alarm's initialised plugin (initialising it again would
  /// replace the tap handler).
  final LocalNotificationsAlarmScheduler _alarm;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required EventReminderCopy copy,
    required String payload,
  }) async {
    checkEventReminderId(id);
    final plugin = await _alarm.ready();
    await plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime(
        tz.local,
        at.year,
        at.month,
        at.day,
        at.hour,
        at.minute,
      ),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'event_reminders',
          copy.channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentSound: true,
        ),
      ),
      // A nudge, not an alarm: needs no "Alarms & reminders" permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: copy.title,
      body: copy.body,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    checkEventReminderId(id);
    final plugin = await _alarm.ready();
    await plugin.cancel(id: id);
  }
}

class _NoEventReminderNotifications implements EventReminderNotifications {
  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required EventReminderCopy copy,
    required String payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {}
}

final eventReminderNotificationsProvider = Provider<EventReminderNotifications>(
  (ref) {
    final alarm = ref.watch(alarmSchedulerProvider);
    return alarm is LocalNotificationsAlarmScheduler
        ? LocalEventReminderNotifications(alarm)
        : _NoEventReminderNotifications();
  },
);

/// "Now", overridden in tests.
final eventClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

/// What saving reminders came to, for the sheet's message.
enum EventReminderOutcome {
  /// Scheduled.
  scheduled,

  /// Saved, but notifications are off; [needsSettings] says whether only
  /// the Settings app can turn them on.
  permissionNeeded,

  /// Every slot is taken (100 events).
  full,

  /// All of the event's reminders were turned off.
  removed,
}

@immutable
class EventRemindersState {
  const EventRemindersState({
    this.reminders = const {},
    this.loaded = false,
    this.permission = NotificationPermissionStatus.unknown,
  });

  /// By event id.
  final Map<String, EventReminder> reminders;
  final bool loaded;
  final NotificationPermissionStatus permission;

  bool isOn(String eventId) => reminders.containsKey(eventId);

  Set<ReminderLead> leadsOf(String eventId) =>
      reminders[eventId]?.leads ?? const {};

  EventRemindersState copyWith({
    Map<String, EventReminder>? reminders,
    bool? loaded,
    NotificationPermissionStatus? permission,
  }) => EventRemindersState(
    reminders: reminders ?? this.reminders,
    loaded: loaded ?? this.loaded,
    permission: permission ?? this.permission,
  );
}

/// Loads, saves and schedules event reminders. Each change cancels the
/// event's own four ids and schedules the chosen ones that are still
/// ahead — never another feature's ids.
class EventRemindersController extends Notifier<EventRemindersState> {
  Future<void>? _loading;

  @override
  EventRemindersState build() {
    Future.microtask(ensureLoaded);
    return const EventRemindersState();
  }

  NotificationPermissionService get _permission =>
      ref.read(notificationPermissionServiceProvider);

  EventReminderNotifications get _notifications =>
      ref.read(eventReminderNotificationsProvider);

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    var list = const <EventReminder>[];
    try {
      list = await ref.read(eventReminderStoreProvider).read();
    } catch (_) {}
    if (!ref.mounted) return;
    state = state.copyWith(
      reminders: {
        for (final r in list) r.eventId: r,
        // Anything saved before the load finished wins.
        ...state.reminders,
      },
      loaded: true,
    );
  }

  /// The slot for [eventId]: its own, else the id's natural slot, else
  /// the next free one. Null when all [eventReminderSlots] are taken.
  int? slotFor(String eventId) {
    final existing = state.reminders[eventId];
    if (existing != null) return existing.slot;
    final used = {for (final r in state.reminders.values) r.slot};
    // A numeric key keeps its natural slot; any other key takes a hash
    // that is the same on every run (String.hashCode need not be).
    final number = int.tryParse(eventId);
    final preferred =
        (number?.abs() ??
            eventId.codeUnits.fold<int>(
              0,
              (h, c) => (h * 31 + c) & 0x3fffffff,
            )) %
        eventReminderSlots;
    for (var i = 0; i < eventReminderSlots; i++) {
      final slot = (preferred + i) % eventReminderSlots;
      if (!used.contains(slot)) return slot;
    }
    return null;
  }

  Future<NotificationPermissionStatus> _status() async {
    try {
      return await _permission.getStatus();
    } catch (_) {
      return NotificationPermissionStatus.error;
    }
  }

  /// Saves [leads] for [activity] (empty turns its reminders off). The
  /// first time, asks for notifications — the save is the reader's
  /// explicit tap, as the primer requires.
  Future<EventReminderOutcome> save(
    Activity activity,
    Set<ReminderLead> leads,
  ) => saveFor(
    eventId: activity.id,
    title: activity.title,
    startsAt: activity.startsAt,
    allDay: activity.allDay,
    route: eventRoute(activity),
    leads: leads,
  );

  /// Saves [leads] for any dated thing with an activity id — an event, or
  /// a live stream (design 9.6, whose id is its activity's and whose
  /// [route] is its player). [askPermission] false never prompts — for
  /// reminders the app sets by itself (consultations, D-262).
  Future<EventReminderOutcome> saveFor({
    required String eventId,
    required String title,
    required DateTime startsAt,
    required bool allDay,
    required String route,
    required Set<ReminderLead> leads,
    bool askPermission = true,
  }) async {
    await ensureLoaded();
    if (leads.isEmpty) {
      await remove(eventId);
      return EventReminderOutcome.removed;
    }
    final slot = slotFor(eventId);
    if (slot == null) return EventReminderOutcome.full;

    var status = await _status();
    if (askPermission &&
        (status == NotificationPermissionStatus.notDetermined ||
            status == NotificationPermissionStatus.unknown)) {
      try {
        status = await _permission.requestPermission();
      } catch (_) {
        status = NotificationPermissionStatus.error;
      }
    }
    if (ref.mounted) state = state.copyWith(permission: status);

    final allowed = leadsFor(allDay: allDay).toSet();
    final reminder = EventReminder(
      eventId: eventId,
      slot: slot,
      leads: leads.intersection(allowed),
      title: title,
      startsAt: startsAt,
      allDay: allDay,
      route: route,
    );
    await _commit({...state.reminders, eventId: reminder});
    await _schedule(reminder);
    return status.isAuthorized
        ? EventReminderOutcome.scheduled
        : EventReminderOutcome.permissionNeeded;
  }

  Future<void> remove(String eventId) async {
    await ensureLoaded();
    final existing = state.reminders[eventId];
    if (existing == null) return;
    await _cancelSlot(existing.slot);
    await _commit({...state.reminders}..remove(eventId));
  }

  /// Forgets every event reminder (sign-out), cancelling only this
  /// feature's ids.
  Future<void> clear() async {
    await ensureLoaded();
    for (final r in state.reminders.values) {
      await _cancelSlot(r.slot);
    }
    await _commit(const {});
  }

  Future<void> openSettings() async {
    try {
      await _permission.openSystemSettings();
    } catch (_) {}
  }

  Future<void> _commit(Map<String, EventReminder> reminders) async {
    if (ref.mounted) state = state.copyWith(reminders: reminders);
    try {
      await ref
          .read(eventReminderStoreProvider)
          .write(reminders.values.toList());
    } catch (_) {}
  }

  Future<void> _cancelSlot(int slot) async {
    try {
      for (final lead in ReminderLead.values) {
        await _notifications.cancel(eventReminderId(slot, lead));
      }
    } catch (e) {
      debugPrint('Event reminders not cancelled: $e');
    }
  }

  Future<void> _schedule(EventReminder reminder) async {
    await _cancelSlot(reminder.slot);
    final now = ref.read(eventClockProvider)();
    try {
      for (final lead in reminder.leads) {
        final at = reminderFireTime(
          reminder.startsAt,
          lead,
          allDay: reminder.allDay,
        );
        // A time already gone is skipped, not fired at once.
        if (!at.isAfter(now)) continue;
        await _notifications.schedule(
          id: eventReminderId(reminder.slot, lead),
          at: at,
          copy: copyFor(reminder, lead),
          payload: '$eventReminderPayloadPrefix${reminder.route}',
        );
      }
    } catch (e) {
      // Without permission the reminders stay saved; the sheet says so.
      debugPrint('Event reminders not scheduled: $e');
    }
  }

  /// The words of a reminder, in the app's language.
  EventReminderCopy copyFor(EventReminder reminder, ReminderLead lead) {
    final locale =
        ref.read(appLocaleProvider) ?? ui.PlatformDispatcher.instance.locale;
    AppLocalizations t;
    try {
      t = lookupAppLocalizations(ui.Locale(locale.languageCode));
    } catch (_) {
      t = lookupAppLocalizations(const ui.Locale('en'));
    }
    final time = DateFormat.jm(locale.languageCode).format(reminder.startsAt);
    final body = reminder.allDay
        ? (lead == ReminderLead.oneDay
              ? t.eventReminderBodyTomorrow
              : t.eventReminderBodyToday)
        : switch (lead) {
            ReminderLead.atStart => t.eventReminderBodyNow,
            ReminderLead.fifteenMinutes => t.eventReminderBody15,
            ReminderLead.oneHour => t.eventReminderBody1h,
            ReminderLead.oneDay => t.eventReminderBodyTomorrowAt(time),
          };
    return EventReminderCopy(
      title: reminder.title,
      body: body,
      channelName: t.eventReminderChannel,
    );
  }
}

final eventRemindersProvider =
    NotifierProvider<EventRemindersController, EventRemindersState>(
      EventRemindersController.new,
    );
