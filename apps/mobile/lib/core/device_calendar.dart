import 'package:add_2_calendar/add_2_calendar.dart' as cal;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Add to calendar", shared by programmes (7.22) and events (8.5): the
/// phone's own event editor opens with the entry filled in, so the reader
/// picks the calendar and confirms there. Behind the app's own contract
/// so tests never reach the plugin.

@immutable
class CalendarEntry {
  const CalendarEntry({
    required this.title,
    required this.start,
    required this.end,
    this.allDay = true,
    this.location = '',
    this.notes = '',
    this.url = '',
    this.alert,
    this.repeatsWeekly = false,
  });

  final String title;
  final DateTime start;

  /// For an all-day entry, the last day (inclusive); otherwise the end
  /// time.
  final DateTime end;
  final bool allDay;
  final String location;

  /// Directions and the event link go here (design 8.5).
  final String notes;
  final String url;

  /// How long before the start the calendar should alert (iOS takes it
  /// from the entry; Android's editor sets its own).
  final Duration? alert;

  /// Every week from [start], with no end: a centre's weekly gathering
  /// (design 14.6).
  final bool repeatsWeekly;
}

abstract class CalendarAdder {
  /// Opens the phone's own event editor with [entry] filled in. False when
  /// it could not (no calendar app, or access refused).
  Future<bool> add(CalendarEntry entry);
}

class DeviceCalendarAdder implements CalendarAdder {
  const DeviceCalendarAdder();

  /// The plugin's event for [entry]; separate so its mapping is testable.
  static cal.Event eventFor(CalendarEntry entry) {
    final start = entry.allDay
        ? DateTime(entry.start.year, entry.start.month, entry.start.day)
        : entry.start;
    final end = entry.allDay
        ? DateTime(entry.end.year, entry.end.month, entry.end.day, 23, 59)
        : entry.end;
    return cal.Event(
      title: entry.title,
      description: entry.notes,
      location: entry.location,
      startDate: start,
      endDate: end,
      allDay: entry.allDay,
      recurrence: entry.repeatsWeekly
          ? cal.Recurrence(frequency: cal.Frequency.weekly)
          : null,
      iosParams: cal.IOSParams(
        reminder: entry.alert,
        url: entry.url.isEmpty ? null : entry.url,
      ),
    );
  }

  @override
  Future<bool> add(CalendarEntry entry) async {
    try {
      return await cal.Add2Calendar.addEvent2Cal(eventFor(entry));
    } catch (_) {
      return false;
    }
  }
}

final calendarAdderProvider = Provider<CalendarAdder>(
  (ref) => const DeviceCalendarAdder(),
);
