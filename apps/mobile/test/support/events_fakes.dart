import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:jcf_mobile/core/device_calendar.dart';
import 'package:jcf_mobile/features/events/event_reminders.dart';
import 'package:jcf_mobile/features/events/event_services.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_service.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart'
    show DirectionsLauncher, directionsLauncherProvider;

/// Fakes for the events screens (design 8): no plugin, no platform
/// channel, no clock but the one a test sets.

class FakeEventNotifications implements EventReminderNotifications {
  /// id → when it fires, for what is scheduled now.
  final scheduled = <int, DateTime>{};
  final payloads = <int, String>{};
  final bodies = <int, String>{};
  final cancelled = <int>[];

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required EventReminderCopy copy,
    required String payload,
  }) async {
    checkEventReminderId(id);
    scheduled[id] = at;
    payloads[id] = payload;
    bodies[id] = copy.body;
  }

  @override
  Future<void> cancel(int id) async {
    checkEventReminderId(id);
    cancelled.add(id);
    scheduled.remove(id);
  }
}

class MemoryEventReminderStore implements EventReminderStore {
  List<EventReminder> saved = [];

  @override
  Future<List<EventReminder>> read() async => saved;

  @override
  Future<void> write(List<EventReminder> reminders) async =>
      saved = [...reminders];
}

class FakePermissions implements NotificationPermissionService {
  FakePermissions([this.status = NotificationPermissionStatus.authorized]);

  NotificationPermissionStatus status;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<NotificationPermissionStatus> getStatus() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    requests++;
    return status;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsOpened++;
    return true;
  }
}

class FakeCalendarAdder implements CalendarAdder {
  final added = <CalendarEntry>[];
  bool works = true;

  @override
  Future<bool> add(CalendarEntry entry) async {
    added.add(entry);
    return works;
  }
}

class FakeEventDirections implements DirectionsLauncher {
  final calls = <(double?, double?, String)>[];

  @override
  Future<bool> open({
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    calls.add((latitude, longitude, query));
    return true;
  }
}

class FakeEventSharer implements EventSharer {
  final texts = <String>[];

  @override
  Future<bool> share(String text) async {
    texts.add(text);
    return true;
  }
}

class FakeLinkOpener implements EventLinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

/// Everything the events screens reach on the device, faked.
class EventDevice {
  EventDevice({DateTime? now, NotificationPermissionStatus? permission})
    : now = now ?? DateTime.now(),
      permissions = FakePermissions(
        permission ?? NotificationPermissionStatus.authorized,
      );

  DateTime now;
  final notifications = FakeEventNotifications();
  final store = MemoryEventReminderStore();
  final FakePermissions permissions;
  final calendar = FakeCalendarAdder();
  final directions = FakeEventDirections();
  final sharer = FakeEventSharer();
  final links = FakeLinkOpener();

  List<Override> get overrides => [
    eventReminderNotificationsProvider.overrideWithValue(notifications),
    eventReminderStoreProvider.overrideWithValue(store),
    eventClockProvider.overrideWithValue(() => now),
    notificationPermissionServiceProvider.overrideWithValue(permissions),
    calendarAdderProvider.overrideWithValue(calendar),
    directionsLauncherProvider.overrideWithValue(directions),
    eventSharerProvider.overrideWithValue(sharer),
    eventLinkOpenerProvider.overrideWithValue(links),
  ];
}
