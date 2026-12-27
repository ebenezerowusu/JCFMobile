// Centres from the JIVA API (`GET centres`, `GET centres/<id>`), read into
// the app's Centre so the finder, map and centre page stay as they are.
//
// JIVA's centres have no kind (centre or group), area, access notes,
// children's programme, directions or first-visit notes, or office hours
// yet: those read as their plain defaults (D-348).

import 'centre_models.dart';

/// Old-API centre ids are numbers; JIVA's are UUIDs (or a slug in a link).
/// A number goes to the old API until the feature that sent it moves.
bool isLegacyCentreId(String id) => int.tryParse(id) != null;

/// One JIVA centre as the app's [Centre]. [now] decides which sitting is
/// on now.
Centre centreFromJiva(Map<String, dynamic> json, {DateTime? now}) {
  final at = now ?? DateTime.now();
  final leader = json['leader'] as Map<String, dynamic>?;
  final times = [
    for (final (i, row) in (json['service_times'] as List? ?? const [])
        .indexed)
      _serviceTime(row as Map<String, dynamic>, i + 1, at),
  ];
  final upcoming = [...times]
    ..sort((a, b) => a.nextStartsAt!.compareTo(b.nextStartsAt!));
  return Centre(
    id: '${json['id']}',
    name: json['name'] as String? ?? '',
    city: json['city'] as String? ?? '',
    country: json['country'] as String? ?? '',
    imageUrl: json['image'] as String? ?? '',
    latitude: _number(json['latitude']),
    longitude: _number(json['longitude']),
    distanceKm: (json['distance_km'] as num?)?.toDouble(),
    isMyCentre: json['is_my_centre'] as bool? ?? false,
    isFollowing: json['is_following'] as bool? ?? false,
    serviceTimes: times,
    address: json['address'] as String? ?? '',
    description: json['description'] as String? ?? '',
    leaderName: leader?['name'] as String? ?? '',
    leaderTitle: leader?['title'] as String? ?? '',
    leaderAvatarUrl: leader?['image'] as String? ?? '',
    phone: json['contact_phone'] as String? ?? '',
    email: json['contact_email'] as String? ?? '',
    whatsappLink: json['whatsapp_link'] as String? ?? '',
    telegramLink: json['telegram_link'] as String? ?? '',
    // Guests are told a centre has groups without being given the links.
    hasGroupLinks:
        (json['has_group_links'] as bool? ?? false) &&
        json['whatsapp_link'] == null &&
        json['telegram_link'] == null,
    nextSitting: upcoming.firstOrNull,
    upcomingEventsCount: json['upcoming_events_count'] as int? ?? 0,
  );
}

ServiceTime _serviceTime(Map<String, dynamic> json, int key, DateTime now) {
  final minutes = json['duration_minutes'] as int? ?? 60;
  final next = DateTime.parse(json['next_starts_at'] as String).toLocal();
  return ServiceTime(
    // JIVA's sittings are not events: a key for the page's rows.
    activityId: key,
    title: json['title'] as String? ?? '',
    weekday: json['weekday'] as int? ?? 7,
    time: json['time'] as String? ?? '',
    durationMinutes: minutes,
    nextStartsAt: next,
    onNow:
        !now.isBefore(next) &&
        now.isBefore(next.add(Duration(minutes: minutes))),
  );
}

/// The finder's list, with the countries and cities its filters offer.
CentreList centreListFromJiva(
  List<dynamic> rows, {
  bool sortedByDistance = false,
  DateTime? now,
}) {
  final centres = [
    for (final row in rows) centreFromJiva(row as Map<String, dynamic>, now: now),
  ];
  final cities = <(String, String), int>{};
  for (final c in centres) {
    if (c.city.isEmpty) continue;
    cities.update((c.city, c.country), (n) => n + 1, ifAbsent: () => 1);
  }
  return CentreList(
    centres: centres,
    countries: ({for (final c in centres) if (c.country.isNotEmpty) c.country}
        .toList()
      ..sort()),
    cities: [
      for (final e in cities.entries) CityCount(e.key.$1, e.key.$2, e.value),
    ]..sort((a, b) => b.count.compareTo(a.count)),
    sortedByDistance: sortedByDistance,
  );
}

double? _number(Object? raw) => switch (raw) {
  num n => n.toDouble(),
  String s => double.tryParse(s),
  _ => null,
};
