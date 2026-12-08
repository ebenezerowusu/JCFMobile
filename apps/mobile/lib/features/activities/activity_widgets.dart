import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../core/remote_image.dart' show RemoteImage;
import '../events/event_format.dart';
import 'activity_models.dart';


/// Packaged artwork for an activity, chosen by the server's `image_key`.
///
/// The server sends a key rather than a bundled path so new categories can
/// be styled without shipping an app update, and an unknown key falls back
/// to a neutral card instead of a broken image.
String activityAsset(String imageKey, String activityType) {
  const byKey = {
    'featured_banner': 'featured_banner',
    'guided_meditation': 'guided_meditation',
    'workshop': 'workshop',
    'retreat': 'retreat',
    'online_teaching': 'online_teaching',
  };
  const byType = {
    'meditation': 'guided_meditation',
    'workshop': 'workshop',
    'retreat': 'retreat',
    'teaching': 'online_teaching',
    'satsang': 'featured_banner',
    'community': 'featured_banner',
  };
  final name = byKey[imageKey] ?? byType[activityType] ?? 'featured_banner';
  return 'assets/images/upcoming_activities/upcoming_activities_$name.webp';
}

/// The localized label for an activity's format.
String formatLabel(AppLocalizations t, ActivityFormat format) =>
    switch (format) {
      ActivityFormat.online => t.activitiesFormatOnline,
      ActivityFormat.inPerson => t.activitiesFormatInPerson,
      ActivityFormat.hybrid => t.activitiesFormatHybrid,
    };

/// "Today" / "Tomorrow" / a written date, for a list section heading.
String dayHeading(AppLocalizations t, String locale, DateTime day,
    DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final difference = day.difference(today).inDays;
  if (difference == 0) return t.activitiesToday;
  if (difference == 1) return t.activitiesTomorrow;
  return DateFormat('EEEE, d MMMM', locale).format(day);
}

/// The time line under a title: a clock range, or "All day".
String timeLine(AppLocalizations t, String locale, Activity activity) {
  if (activity.allDay) return t.activitiesAllDay;
  final start = DateFormat.jm(locale).format(activity.startsAt);
  final end = DateFormat.jm(locale).format(activity.endsAt);
  return '$start – $end';
}

/// The one-line eyebrow over a day's activities: "Today · Wed 3 Dec",
/// or the written date further out. Upper-cased where it is drawn.
String dayEyebrow(AppLocalizations t, String locale, DateTime day,
    DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final difference = day.difference(today).inDays;
  final date = DateFormat('EEE d MMM', locale).format(day);
  if (difference == 0) return '${t.activitiesToday} · $date';
  if (difference == 1) return '${t.activitiesTomorrow} · $date';
  return DateFormat('EEEE d MMM', locale).format(day);
}

/// The clock in a card's time column, split as the design draws it:
/// "6:00" over "AM" where the locale uses a 12-hour clock, and "18:00"
/// alone where it does not.
({String time, String period}) clockParts(String locale, DateTime at) {
  final twelveHour = DateFormat.jm(locale).pattern?.contains('a') ?? false;
  if (!twelveHour) {
    return (time: DateFormat.Hm(locale).format(at), period: '');
  }
  return (
    time: DateFormat('h:mm', locale).format(at),
    period: DateFormat('a', locale).format(at),
  );
}

/// "45 min", "2 hr" — or nothing for an all-day or multi-day activity,
/// whose length the time column already says.
String durationLabel(AppLocalizations t, Activity activity) {
  if (activity.allDay) return '';
  final minutes = activity.durationMinutes > 0
      ? activity.durationMinutes
      : activity.endsAt.difference(activity.startsAt).inMinutes;
  if (minutes <= 0 || minutes >= 24 * 60) return '';
  if (minutes < 120) return t.minutesShort(minutes);
  return t.hoursShort((minutes / 60).round());
}

/// The one badge a compact card has room for, in the order it matters:
/// a cancellation, live now, a locked or audience-limited activity,
/// starting soon, then the format.
({String label, JcfTone tone, bool isFormat}) primaryBadge(
    AppLocalizations t, Activity activity) {
  if (activity.cancelled) {
    return (label: t.activitiesCancelled, tone: JcfTone.rose, isFormat: false);
  }
  if (activity.isLiveNow) {
    return (label: t.statusLive, tone: JcfTone.live, isFormat: false);
  }
  final audience = activity.access.requiredAudience;
  if (!activity.access.allowed) {
    return (
      label: activity.access.signInRequired
          ? t.activitiesSignInToJoin
          : audience == 'students'
              ? t.activitiesStudentsOnly
              : t.activitiesMembersOnly,
      tone: JcfTone.purple,
      isFormat: false,
    );
  }
  if (audience == 'members') {
    return (label: t.chipMembers, tone: JcfTone.purple, isFormat: false);
  }
  if (audience == 'students') {
    return (label: t.chipStudents, tone: JcfTone.purple, isFormat: false);
  }
  if (activity.startingSoon) {
    return (
      label: t.statusStartingSoon,
      tone: JcfTone.orange,
      isFormat: false
    );
  }
  return (
    label: formatLabel(t, activity.format),
    tone: activity.format == ActivityFormat.inPerson
        ? JcfTone.teal
        : JcfTone.blue,
    isFormat: true,
  );
}

/// Every badge an activity carries, for the detail sheet.
List<Widget> activityBadges(AppLocalizations t, Activity activity) {
  final first = primaryBadge(t, activity);
  return [
    JcfBadge(
      label: first.label,
      tone: first.tone,
      dot: first.tone == JcfTone.live,
    ),
    if (activity.activityTypeLabel.isNotEmpty)
      JcfBadge(label: activity.activityTypeLabel),
    if (!first.isFormat)
      JcfBadge(
        label: formatLabel(t, activity.format),
        tone: activity.format == ActivityFormat.inPerson
            ? JcfTone.teal
            : JcfTone.blue,
      ),
  ];
}

/// What the registration button says and whether it can be pressed.
/// Derived from the server's state — never from the dates on the card.
({String label, bool enabled, bool destructive}) registrationCta(
    AppLocalizations t, String locale, Activity activity) {
  final registration = activity.registration;
  if (registration.mine == MyRegistration.registered) {
    return (
      label: t.activitiesCancelRegistration,
      enabled: !activity.cancelled,
      destructive: true
    );
  }
  if (registration.mine == MyRegistration.waitlisted) {
    return (
      label: t.activitiesCancelRegistration,
      enabled: !activity.cancelled,
      destructive: true
    );
  }
  return switch (registration.state) {
    RegistrationState.open => (
        label: t.activitiesRegister,
        enabled: true,
        destructive: false
      ),
    RegistrationState.waitlist => (
        label: t.activitiesJoinWaitlist,
        enabled: true,
        destructive: false
      ),
    RegistrationState.full => (
        label: t.activitiesRegistrationFull,
        enabled: false,
        destructive: false
      ),
    RegistrationState.closed => (
        label: t.activitiesRegistrationClosed,
        enabled: false,
        destructive: false
      ),
    RegistrationState.opensLater => (
        label: t.activitiesRegistrationOpensOn(
            registration.opensAt == null
                ? ''
                : DateFormat('d MMM', locale).format(registration.opensAt!)),
        enabled: false,
        destructive: false
      ),
    RegistrationState.external => (
        label: t.activitiesRegisterExternally,
        enabled: true,
        destructive: false
      ),
    RegistrationState.cancelled => (
        label: t.activitiesCancelled,
        enabled: false,
        destructive: false
      ),
    RegistrationState.notRequired => (
        label: '',
        enabled: false,
        destructive: false
      ),
  };
}

/// One row of the schedule (design 4.7): the start time, a divider, the
/// title with one badge and a meta line, and the reminder bell. Saving,
/// registering and the full details live in the detail sheet.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.onOpen,
    required this.onReminder,
    this.reminderOn = false,
  });

  final Activity activity;
  final VoidCallback onOpen;

  /// Opens the reminder sheet (design 8.4).
  final VoidCallback onReminder;

  /// Whether this phone holds a reminder for the event (D-202) — not the
  /// server's old flag.
  final bool reminderOn;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final repeats = recurrenceText(t, locale, activity);
    final badge = primaryBadge(t, activity);
    final clock = clockParts(locale, activity.startsAt);
    final registration = activity.registration;
    final duration = durationLabel(t, activity);
    final inPerson = activity.format != ActivityFormat.online;
    final meta = [
      activity.fee.free ? t.activitiesFree : activity.fee.display,
      if (inPerson && activity.locationLine.isNotEmpty)
        activity.locationLine
      else if (!badge.isFormat)
        formatLabel(t, activity.format),
      if (duration.isNotEmpty) duration,
      if (registration.required_ && registration.nearlyFull)
        t.activitiesSeatsLeft(registration.seatsLeft!),
    ].where((part) => part.isNotEmpty).join(' · ');

    return Opacity(
      // A cancelled activity stays in place and greys out: removing it
      // would leave someone wondering whether they misremembered the day.
      opacity: activity.cancelled ? 0.62 : 1,
      child: JcfCard(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
        onTap: onOpen,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Semantics(
                button: true,
                label: _semanticLabel(t, locale),
                excludeSemantics: true,
                child: SizedBox(
                  width: (54 * scale).clamp(54.0, 86.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: activity.allDay
                        ? [
                            Text(
                              t.activitiesAllDay,
                              textAlign: TextAlign.center,
                              style: JcfText.meta.copyWith(
                                fontWeight: FontWeight.w700,
                                color: JcfColors.ink900,
                              ),
                            ),
                          ]
                        : [
                            Text(
                              clock.time,
                              maxLines: 1,
                              style: JcfText.title.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (clock.period.isNotEmpty)
                              Text(clock.period, style: JcfText.meta),
                          ],
                  ),
                ),
              ),
              // The category's colour (design 8.1 legend) as the divider.
              Container(
                key: ValueKey('activity-category-${activity.category.name}'),
                width: 3,
                margin: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: activity.category.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!activity.access.allowed) ...[
                            const Padding(
                              padding: EdgeInsetsDirectional.only(
                                top: 2,
                                end: 4,
                              ),
                              child: Icon(
                                Icons.lock_rounded,
                                size: 14,
                                color: JcfColors.ink500,
                              ),
                            ),
                          ],
                          Expanded(
                            child: Text(
                              activity.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.title,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          JcfBadge(
                            label: badge.label,
                            tone: badge.tone,
                            dot: badge.tone == JcfTone.live,
                          ),
                          if (meta.isNotEmpty)
                            Text(
                              meta,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.meta,
                            ),
                        ],
                      ),
                      if (repeats.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          key: const ValueKey('activity-recurring'),
                          children: [
                            const Icon(
                              Icons.repeat_rounded,
                              size: 14,
                              color: JcfColors.blue700,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                repeats,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: JcfText.meta.copyWith(
                                  color: JcfColors.blue700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (activity.rescheduledNote.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${t.activitiesRescheduled} · ${activity.rescheduledNote}',
                          style: JcfText.meta.copyWith(
                            color: JcfColors.warnInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Center(
                child: IconButton(
                  onPressed: onReminder,
                  tooltip: reminderOn ? t.reminderOnLabel : t.setReminderLabel,
                  constraints: const BoxConstraints.tightFor(
                    width: JcfSpacing.minTap,
                    height: JcfSpacing.minTap,
                  ),
                  icon: Icon(
                    reminderOn
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    size: 22,
                    color: reminderOn ? JcfColors.blue700 : JcfColors.ink500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _semanticLabel(AppLocalizations t, String locale) {
    final badge = primaryBadge(t, activity);
    final parts = <String>[
      activity.title,
      DateFormat('EEEE d MMMM', locale).format(activity.startsAt),
      timeLine(t, locale, activity),
      badge.label,
      if (activity.locationLine.isNotEmpty) activity.locationLine,
      if (!badge.isFormat) formatLabel(t, activity.format),
      activity.category.label(t),
      if (activity.isRecurring) recurrenceText(t, locale, activity),
      if (activity.rescheduledNote.isNotEmpty) activity.rescheduledNote,
    ];
    return parts.join('. ');
  }
}

/// The banner above the list (about 132 high, the artwork behind it). The
/// server picks it; the app only draws it.
class FeaturedActivityCard extends StatelessWidget {
  const FeaturedActivityCard({
    super.key,
    required this.activity,
    required this.onOpen,
  });

  final Activity activity;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final eyebrow =
        '${t.activitiesFeaturedEyebrow} · '
        '${DateFormat('EEE d MMM', locale).format(activity.startsAt)}';
    final registration = activity.registration;
    final meta = activity.featuredBlurb.isNotEmpty
        ? activity.featuredBlurb
        : [
            if (activity.locationLine.isNotEmpty) activity.locationLine,
            formatLabel(t, activity.format),
            if (registration.required_ && (registration.seatsLeft ?? 0) > 0)
              t.activitiesSeatsLeft(registration.seatsLeft!),
          ].join(' · ');

    return Semantics(
      button: true,
      label: '$eyebrow. ${activity.title}. $meta',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: JcfColors.cosmic900,
          child: InkWell(
            onTap: onOpen,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 132),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RemoteImage(
                      url: activity.imageUrl,
                      asset: activityAsset(
                          activity.imageKey, activity.activityType),
                      width: double.infinity,
                      height: 132,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xD9060E4A), Color(0x00060E4A)],
                          stops: [0, 0.75],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eyebrow.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.sky200,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activity.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.h3.copyWith(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.small.copyWith(
                            color: JcfColors.line,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The week strip (design 4.7): seven 64-high day tiles, a dot under each
/// day that has something on it. The first weekday follows the locale, so a
/// Sunday column never leads for a reader whose week starts on Monday.
/// A compact month line above it pages between weeks.
class WeekSelector extends StatelessWidget {
  const WeekSelector({
    super.key,
    required this.weekStart,
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.onPreviousWeek,
    required this.onNextWeek,
    this.days = const {},
  });

  final DateTime weekStart;
  final DateTime? selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;

  /// What the calendar endpoint knows about each day, keyed by local date.
  final Map<DateTime, CalendarDay> days;

  /// The start of the week containing [day], honouring the locale's own
  /// first weekday.
  static DateTime startOfWeek(BuildContext context, DateTime day) {
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    // DateTime.weekday is 1..7 with Monday = 1; firstDayOfWeekIndex is
    // 0..6 with Sunday = 0.
    final weekdayIndex = day.weekday % 7;
    final delta = (weekdayIndex - first + 7) % 7;
    return DateTime(day.year, day.month, day.day)
        .subtract(Duration(days: delta));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final week = [
      for (var i = 0; i < 7; i++)
        DateTime(weekStart.year, weekStart.month, weekStart.day + i)
    ];
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy', locale).format(week[3]),
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.ink900,
                ),
              ),
            ),
            IconButton(
              onPressed: onPreviousWeek,
              tooltip: t.activitiesPreviousWeek,
              icon: const Icon(Icons.chevron_left_rounded),
              color: JcfColors.ink500,
            ),
            IconButton(
              onPressed: onNextWeek,
              tooltip: t.activitiesNextWeek,
              icon: const Icon(Icons.chevron_right_rounded),
              color: JcfColors.ink500,
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: _DayTile(
                  key: ValueKey('week-day-${week[i].day}'),
                  day: week[i],
                  locale: locale,
                  count: days[week[i]]?.count ?? 0,
                  isSelected: selected != null && _sameDay(week[i], selected!),
                  isToday: _sameDay(week[i], today),
                  isPast: week[i].isBefore(today),
                  onTap: () => onSelect(week[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    super.key,
    required this.day,
    required this.locale,
    required this.count,
    required this.isSelected,
    required this.isToday,
    required this.isPast,
    required this.onTap,
  });

  final DateTime day;
  final String locale;
  final int count;
  final bool isSelected;
  final bool isToday;
  final bool isPast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? Colors.white
        : isPast
            ? JcfColors.ink400
            : JcfColors.ink900;
    return Semantics(
      selected: isSelected,
      button: true,
      label: DateFormat('EEEE d MMMM', locale).format(day),
      value: count == 0 ? null : '$count',
      excludeSemantics: true,
      child: Material(
        color: isSelected ? JcfColors.blue600 : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.md),
          side: isToday && !isSelected
              ? const BorderSide(color: JcfColors.blue600, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE', locale).format(day),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: foreground.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('d', locale).format(day),
                    maxLines: 1,
                    style: JcfText.h3.copyWith(
                      fontWeight: FontWeight.w800,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    key: count > 0 ? const ValueKey('week-day-dot') : null,
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: count == 0
                          ? Colors.transparent
                          : isSelected
                              ? Colors.white
                              : JcfColors.blue600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A month grid with a density dot under each day that has something on it.
class ActivityCalendarGrid extends StatelessWidget {
  const ActivityCalendarGrid({
    super.key,
    required this.month,
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final DateTime month;
  final List<CalendarDay> days;
  final DateTime? selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final leading = (firstOfMonth.weekday % 7 - first + 7) % 7;
    final daysInMonth =
        DateTime(month.year, month.month + 1, 0).day;
    final byDay = {
      for (final day in days)
        DateTime(day.date.year, day.date.month, day.date.day): day
    };
    final cells = <Widget>[];

    for (var i = 0; i < 7; i++) {
      final sample = DateTime(2024, 1, 7 + ((first + i) % 7));
      cells.add(Center(
        child: Text(
          DateFormat('EEE', locale).format(sample),
          style: JcfText.meta.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ));
    }
    for (var i = 0; i < leading; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      cells.add(_CalendarCell(
        date: date,
        locale: locale,
        entry: byDay[date],
        isSelected: selected != null &&
            WeekSelector._sameDay(date, selected!),
        isToday: WeekSelector._sameDay(date, today),
        onTap: () => onSelect(date),
      ));
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.82,
      children: cells,
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.date,
    required this.locale,
    required this.entry,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final String locale;
  final CalendarDay? entry;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final count = entry?.count ?? 0;
    final present = entry?.present ?? const <EventCategory>[];
    // One dot per category on the day, in legend order (design 8.1). An
    // older server without categories gets up to three plain dots.
    final dots = <Color>[
      if (present.isNotEmpty)
        for (final category in present) category.color
      else
        for (var i = 0; i < count.clamp(0, 3); i++)
          entry?.hasLive == true && i == 0
              ? JcfColors.live
              : JcfColors.blue600,
    ];
    return Semantics(
      selected: isSelected,
      button: true,
      label: calendarDayLabel(t, locale, date, entry),
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('calendar-day-${date.day}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? JcfColors.blue600 : Colors.transparent,
                shape: BoxShape.circle,
                border: isToday && !isSelected
                    ? Border.all(color: JcfColors.blue600, width: 1.4)
                    : null,
              ),
              child: Text(
                '${date.day}',
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : count > 0
                          ? JcfColors.ink900
                          : JcfColors.ink400,
                ),
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (index, color) in dots.indexed)
                    Container(
                      key: ValueKey('calendar-dot-$index'),
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The colour key under the calendar (design 8.1): centre, online,
/// programme, special day.
class EventCategoryLegend extends StatelessWidget {
  const EventCategoryLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: t.eventsLegendLabel,
      child: Wrap(
        key: const ValueKey('events-legend'),
        spacing: 14,
        runSpacing: 6,
        children: [
          for (final category in EventCategory.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: category.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  category.label(t),
                  style: JcfText.meta.copyWith(color: JcfColors.ink500),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The grey blocks shown while the first page loads, in the compact
/// card's shape.
class ActivitySkeleton extends StatelessWidget {
  const ActivitySkeleton({super.key});

  @override
  Widget build(BuildContext context) => JcfCard(
        flat: true,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _block(54, 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(double.infinity, 14),
                  const SizedBox(height: 8),
                  _block(140, 12, radius: JcfRadii.pill),
                ],
              ),
            ),
          ],
        ),
      );

  static Widget _block(double width, double height, {double radius = 6}) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

/// An empty or failed list, with one thing to do about it.
class ActivityPlaceholder extends StatelessWidget {
  const ActivityPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 44),
        child: Column(
          children: [
            JcfIconTile(icon: icon, size: 62),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: JcfText.h3),
            const SizedBox(height: 6),
            Text(body, textAlign: TextAlign.center, style: JcfText.small),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              JcfButton(
                label: actionLabel!,
                size: JcfButtonSize.small,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      );
}
