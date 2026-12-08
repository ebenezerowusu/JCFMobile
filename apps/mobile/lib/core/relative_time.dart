import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// "Just now", "12 min ago", "2 h ago", "Yesterday", "Mon", "3 Dec" —
/// how long ago something was posted, in the reader's language.
///
/// Calendar days, not 24-hour spans: something from 23:00 yesterday reads
/// "Yesterday" at 08:00, not "9 h ago". Within the last week the weekday
/// stands alone; older dates show day and month, and the year once it is
/// not the current one. [now] is injectable for tests.
String relativeTime(
  AppLocalizations t,
  String locale,
  DateTime when, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final local = when.toLocal();
  final difference = current.difference(local);
  if (difference.isNegative || difference.inMinutes < 1) return t.timeJustNow;

  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;

  if (daysAgo == 0) {
    if (difference.inMinutes < 60) {
      return t.timeMinutesAgo(difference.inMinutes);
    }
    return t.timeHoursAgo(difference.inHours);
  }
  if (daysAgo == 1) return t.timeYesterday;
  if (daysAgo < 7) return DateFormat.E(locale).format(local);
  if (local.year == current.year) return DateFormat.MMMd(locale).format(local);
  return DateFormat.yMMMd(locale).format(local);
}

/// "Today", "Yesterday", "Monday", "3 December" — a calendar day as a
/// heading (history, design 5.23). Same calendar-day rule as
/// [relativeTime]; within the last week the weekday is spelled out.
String relativeDay(
  AppLocalizations t,
  String locale,
  DateTime when, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final local = when.toLocal();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo <= 0) return t.historyToday;
  if (daysAgo == 1) return t.timeYesterday;
  if (daysAgo < 7) return DateFormat.EEEE(locale).format(local);
  if (local.year == current.year) return DateFormat.MMMMd(locale).format(local);
  return DateFormat.yMMMMd(locale).format(local);
}

/// The calendar day of [when], for grouping.
DateTime calendarDay(DateTime when) {
  final local = when.toLocal();
  return DateTime(local.year, local.month, local.day);
}
