import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/activity_models.dart';

/// How each event category looks (design 8.1 legend): colour, tone and
/// icon, in one place so the calendar, list and detail agree.
extension EventCategoryStyle on EventCategory {
  JcfTone get tone => switch (this) {
    EventCategory.centre => JcfTone.teal,
    EventCategory.online => JcfTone.blue,
    EventCategory.programme => JcfTone.orange,
    EventCategory.specialDay => JcfTone.purple,
  };

  Color get color => switch (this) {
    EventCategory.centre => JcfColors.teal,
    EventCategory.online => JcfColors.blue600,
    EventCategory.programme => JcfColors.orange,
    EventCategory.specialDay => JcfColors.purple,
  };

  IconData get icon => switch (this) {
    EventCategory.centre => Icons.place_rounded,
    EventCategory.online => Icons.desktop_windows_rounded,
    EventCategory.programme => Icons.layers_rounded,
    EventCategory.specialDay => Icons.star_rounded,
  };

  /// The short legend label.
  String label(AppLocalizations t) => switch (this) {
    EventCategory.centre => t.eventsCategoryCentre,
    EventCategory.online => t.eventsCategoryOnline,
    EventCategory.programme => t.eventsCategoryProgramme,
    EventCategory.specialDay => t.eventsCategorySpecialDay,
  };

  /// The badge on the detail page ("Centre gathering").
  String longLabel(AppLocalizations t) => switch (this) {
    EventCategory.centre => t.eventsCategoryCentreLong,
    EventCategory.online => t.eventsCategoryOnlineLong,
    EventCategory.programme => t.eventsCategoryProgramme,
    EventCategory.specialDay => t.eventsCategorySpecialDay,
  };

  /// "2 online sessions", for a calendar day's spoken label.
  String count(AppLocalizations t, int n) => switch (this) {
    EventCategory.centre => t.eventsDayCentre(n),
    EventCategory.online => t.eventsDayOnline(n),
    EventCategory.programme => t.eventsDayProgramme(n),
    EventCategory.specialDay => t.eventsDaySpecial(n),
  };
}

/// A weekday's name in the reader's language ([weekday] 1 = Monday).
String weekdayName(String locale, int weekday) =>
    DateFormat.EEEE(locale).format(DateTime(2024, 1, weekday));

/// "Every Sunday · 8:00 AM", "Every year on 24 December", with ", until
/// …" when the series ends. Empty for a one-off event.
String recurrenceText(AppLocalizations t, String locale, Activity activity) {
  final rule = activity.recurrence;
  if (rule == null) return '';
  String text;
  if (rule.frequency == RecurrenceFrequency.yearly) {
    text = t.eventsRecurringYearly(
      DateFormat('d MMMM', locale).format(activity.startsAt),
    );
  } else {
    final day = weekdayName(locale, rule.weekday);
    if (activity.allDay || rule.hour == null) {
      text = t.eventsRecurringWeekly(day);
    } else {
      final time = DateFormat.jm(
        locale,
      ).format(DateTime(2024, 1, 1, rule.hour!, rule.minute ?? 0));
      text = t.eventsRecurringWeeklyAt(day, time);
    }
  }
  final until = rule.until;
  if (until == null) return text;
  return t.eventsRecurringUntil(
    text,
    DateFormat('d MMM yyyy', locale).format(until),
  );
}

/// What a calendar day says to a screen reader: the date, then the
/// count of each category on it (design 8.1).
String calendarDayLabel(
  AppLocalizations t,
  String locale,
  DateTime date,
  CalendarDay? entry,
) {
  final day = DateFormat('EEEE d MMMM', locale).format(date);
  if (entry == null || entry.count == 0) return '$day. ${t.eventsDayNothing}';
  final parts = [
    for (final category in entry.present)
      category.count(t, entry.categories[category]!),
  ];
  if (parts.isEmpty) parts.add(t.eventsDayCount(entry.count));
  return '$day. ${parts.join(', ')}';
}
