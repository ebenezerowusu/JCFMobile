// Events from the JIVA API (`GET events`, `GET events/<id>`), read into the
// app's Activity, so the list, calendar and event page stay as they are.
//
// JIVA's events carry less than the app was designed for: no categories
// beyond centre and online, no repeats, fees, facilitators, languages,
// saves or audiences. Those parts read as their plain defaults (D-347).

import 'activity_models.dart';

/// An event with no end time is taken to last this long.
const defaultEventLength = Duration(hours: 1);

/// "Starting soon" this close to the start.
const startingSoonWindow = Duration(minutes: 30);

/// One JIVA event as the app's [Activity]. [now] decides "live now" and
/// "starting soon".
Activity activityFromEvent(Map<String, dynamic> json, {DateTime? now}) {
  final at = now ?? DateTime.now();
  final id = '${json['id']}';
  final format = switch (json['format']) {
    'ONLINE' => ActivityFormat.online,
    'HYBRID' => ActivityFormat.hybrid,
    _ => ActivityFormat.inPerson,
  };
  final startsAt = DateTime.parse(json['starts_at'] as String).toLocal();
  final ends = json['ends_at'] as String?;
  final endsAt = ends == null
      ? startsAt.add(defaultEventLength)
      : DateTime.parse(ends).toLocal();
  final cancelled = json['status'] == 'CANCELLED';
  final centre = json['centre'] as Map<String, dynamic>?;
  final location = json['location'] as String? ?? '';
  final centreName = centre?['name'] as String? ?? '';
  final online = format != ActivityFormat.inPerson;
  final live =
      online && !cancelled && !at.isBefore(startsAt) && at.isBefore(endsAt);

  return Activity(
    id: id,
    kind: online ? 'live' : 'gathering',
    activityType: 'other',
    activityTypeLabel: '',
    title: json['title'] as String? ?? '',
    summary: json['summary'] as String? ?? '',
    startsAt: startsAt,
    endsAt: endsAt,
    allDay: false,
    durationMinutes: endsAt.difference(startsAt).inMinutes,
    format: format,
    formatLabel: '',
    // The venue first, then its centre when the venue does not name it.
    locationLine: [
      if (location.isNotEmpty) location,
      if (centreName.isNotEmpty && !location.contains(centreName)) centreName,
    ].join(' · '),
    language: '',
    imageUrl: json['cover_image'] as String? ?? '',
    imageKey: '',
    access: const ActivityAccess(
      allowed: true,
      signInRequired: false,
      reason: '',
      requiredAudience: 'public',
    ),
    registration: registrationFromEvent(json),
    fee: const ActivityFee(free: true, display: ''),
    destination: ActivityDestination(type: 'activity', eventId: id),
    category: online && !(format == ActivityFormat.hybrid && centre != null)
        ? EventCategory.online
        : EventCategory.centre,
    venue: location,
    city: '',
    onlinePlatform: '',
    // By slug: JIVA finds a centre by id or slug, so the event page can
    // open the centre and its events.
    centre: centre == null || '${centre['slug'] ?? ''}'.isEmpty
        ? null
        : EventCentre(id: '${centre['slug']}', name: centreName),
    programSlug: '',
    onlineJoin: onlineJoinFromEvent(json['online_join']),
    occurrenceKey: id,
    audience: 'public',
    cancelled: cancelled,
    isLiveNow: live,
    startingSoon:
        !cancelled &&
        at.isBefore(startsAt) &&
        startsAt.difference(at) <= startingSoonWindow,
  );
}

/// The place at an event. JIVA answers every event (GOING / NOT_GOING),
/// limited or not; an event with an outside sign-up page sends people
/// there instead.
ActivityRegistrationInfo registrationFromEvent(Map<String, dynamic> json) {
  final outside = json['registration_url'] as String? ?? '';
  final capacity = json['capacity'] as int?;
  final spotsLeft = json['spots_left'] as int?;
  final going = json['my_rsvp'] == 'GOING';
  final state = switch (json['status']) {
    'CANCELLED' => RegistrationState.cancelled,
    _ when outside.isNotEmpty => RegistrationState.external,
    _ when spotsLeft == 0 && !going => RegistrationState.full,
    _ => RegistrationState.open,
  };
  return ActivityRegistrationInfo(
    required_: true,
    state: state,
    mine: going ? MyRegistration.registered : MyRegistration.none,
    capacity: capacity,
    seatsLeft: spotsLeft,
    externalUrl: outside,
  );
}

/// JIVA's reasons, in the app's words (OnlineJoin.reason).
OnlineJoin onlineJoinFromEvent(Object? json) {
  if (json is! Map<String, dynamic>) return const OnlineJoin();
  return OnlineJoin(
    available: json['available'] as bool? ?? false,
    url: json['url'] as String? ?? '',
    reason: switch (json['reason']) {
      'NOT_ONLINE' => 'not_online',
      'SIGN_IN' => 'sign_in',
      'RSVP' => 'register',
      'NO_LINK' => 'no_link',
      '' || null => '',
      // ENDED, CANCELLED: nothing to offer, nothing to explain.
      _ => 'not_online',
    },
  );
}

/// The list's chips and search, applied here: JIVA filters events by days
/// and centre only. Chips it cannot answer (my centre, programmes, special
/// days) and paid-only show nothing rather than everything.
bool matchesQuery(Activity a, ActivityQuery query) {
  final primary = switch (query.primary) {
    PrimaryFilter.all => true,
    PrimaryFilter.live => a.isLiveNow,
    PrimaryFilter.online => a.format != ActivityFormat.inPerson,
    PrimaryFilter.inPerson => a.format != ActivityFormat.online,
    PrimaryFilter.myCentre ||
    PrimaryFilter.programmes ||
    PrimaryFilter.specialDays => false,
  };
  if (!primary) return false;
  if (query.fee == FeeFilter.paid || query.types.isNotEmpty) return false;
  final q = query.search.trim().toLowerCase();
  if (q.isEmpty) return true;
  return a.title.toLowerCase().contains(q) ||
      a.summary.toLowerCase().contains(q) ||
      a.locationLine.toLowerCase().contains(q);
}

/// The calendar's days, from a month of events.
List<CalendarDay> calendarFromActivities(Iterable<Activity> activities) {
  final days = <DateTime, List<Activity>>{};
  for (final a in activities) {
    final day = DateTime(a.startsAt.year, a.startsAt.month, a.startsAt.day);
    (days[day] ??= []).add(a);
  }
  return [
    for (final entry in days.entries)
      CalendarDay(
        date: entry.key,
        count: entry.value.length,
        hasLive: entry.value.any((a) => a.format != ActivityFormat.inPerson),
        categories: {
          for (final category in EventCategory.values)
            if (entry.value.any((a) => a.category == category))
              category: entry.value.where((a) => a.category == category).length,
        },
      ),
  ]..sort((a, b) => a.date.compareTo(b.date));
}
