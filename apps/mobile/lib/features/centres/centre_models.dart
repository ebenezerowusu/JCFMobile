import 'package:flutter/foundation.dart';

/// Centre finder data (design 14), as `GET centres/` and `centres/<id>/`
/// send it (JCFAdmin mobile_api/centres_api.py).

/// One weekly gathering: a centre's service time (14.6). These are the
/// centre's weekly repeating events (D-273).
@immutable
class ServiceTime {
  const ServiceTime({
    required this.activityId,
    required this.title,
    required this.weekday,
    required this.time,
    this.durationMinutes = 60,
    this.audience = 'public',
    this.nextStartsAt,
    this.onNow = false,
    this.noteForNext = '',
  });

  final int activityId;
  final String title;

  /// 1 (Monday) … 7 (Sunday), in the centre's time zone.
  final int weekday;

  /// "HH:MM" in the centre's time zone.
  final String time;
  final int durationMinutes;
  final String audience;
  final DateTime? nextStartsAt;
  final bool onNow;

  /// A change for the next sitting only ("the sitting moves to the upper
  /// hall"), shown as "This Sunday only: …" (14.6). Empty when none.
  final String noteForNext;

  factory ServiceTime.fromJson(Map<String, dynamic> json) => ServiceTime(
    activityId: json['activity_id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    weekday: json['weekday'] as int? ?? 7,
    time: json['time'] as String? ?? '',
    durationMinutes: json['duration_minutes'] as int? ?? 60,
    audience: json['audience'] as String? ?? 'public',
    nextStartsAt: DateTime.tryParse(json['next_starts_at'] as String? ?? ''),
    onNow: json['on_now'] as bool? ?? false,
    noteForNext: json['note_for_next'] as String? ?? '',
  );
}

/// A centre's office hours and whether it is open now (14.7, 14.9).
@immutable
class OfficeHours {
  const OfficeHours({
    required this.days,
    required this.opens,
    required this.closes,
    this.openNow = false,
    this.nextOpen,
  });

  final List<int> days;
  final String opens;
  final String closes;
  final bool openNow;

  /// When the office next opens, with the centre's offset.
  final DateTime? nextOpen;

  factory OfficeHours.fromJson(Map<String, dynamic> json) => OfficeHours(
    days: [
      for (final d in (json['days'] as List? ?? const []))
        if (d is int) d,
    ],
    opens: json['opens'] as String? ?? '',
    closes: json['closes'] as String? ?? '',
    openNow: json['open_now'] as bool? ?? false,
    nextOpen: DateTime.tryParse(json['next_open'] as String? ?? ''),
  );
}

/// The kinds of place (D-45).
const centreKinds = ['centre', 'home_circle', 'retreat_house'];

@immutable
class Centre {
  const Centre({
    required this.id,
    required this.name,
    this.kind = 'centre',
    this.city = '',
    this.area = '',
    this.country = '',
    this.imageUrl = '',
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.wheelchairAccess = false,
    this.childrensProgramme = false,
    this.isMyCentre = false,
    this.isFollowing = false,
    this.serviceTimes = const [],
    this.address = '',
    this.description = '',
    this.directionsNote = '',
    this.firstVisitNote = '',
    this.leaderName = '',
    this.leaderTitle = '',
    this.leaderAvatarUrl = '',
    this.phone = '',
    this.email = '',
    this.whatsappLink = '',
    this.telegramLink = '',
    this.hasGroupLinks = false,
    this.office,
    this.nextSitting,
    this.upcomingEventsCount = 0,
  });

  /// JIVA's id (a UUID), or a number for an old-API centre.
  final String id;
  final String name;
  final String kind;
  final String city;
  final String area;
  final String country;
  final String imageUrl;

  /// Null for a home circle (D-45) or a centre without a pin.
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final bool wheelchairAccess;
  final bool childrensProgramme;
  final bool isMyCentre;
  final bool isFollowing;
  final List<ServiceTime> serviceTimes;

  // Detail only.
  final String address;
  final String description;
  final String directionsNote;
  final String firstVisitNote;
  final String leaderName;
  final String leaderTitle;
  final String leaderAvatarUrl;
  final String phone;
  final String email;
  final String whatsappLink;
  final String telegramLink;

  /// True when the centre has group links a guest cannot see (D-48).
  final bool hasGroupLinks;
  final OfficeHours? office;
  final ServiceTime? nextSitting;
  final int upcomingEventsCount;

  bool get hasCoordinates => latitude != null && longitude != null;

  /// "East Legon, Accra" — the place line in lists.
  String get placeLine => [area, city].where((s) => s.isNotEmpty).join(', ');

  /// Days of the week it meets.
  Set<int> get meetingDays => {for (final s in serviceTimes) s.weekday};

  factory Centre.fromJson(Map<String, dynamic> json) {
    final leader = json['leader'] is Map
        ? Map<String, dynamic>.from(json['leader'] as Map)
        : const <String, dynamic>{};
    return Centre(
      id: '${json['id']}',
      name: json['name'] as String? ?? '',
      kind: json['kind'] as String? ?? 'centre',
      city: json['city'] as String? ?? '',
      area: json['area'] as String? ?? '',
      country: json['country'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      wheelchairAccess: json['wheelchair_access'] as bool? ?? false,
      childrensProgramme: json['childrens_programme'] as bool? ?? false,
      isMyCentre: json['is_my_centre'] as bool? ?? false,
      isFollowing: json['is_following'] as bool? ?? false,
      serviceTimes: [
        for (final s in (json['service_times'] as List? ?? const []))
          if (s is Map) ServiceTime.fromJson(Map<String, dynamic>.from(s)),
      ],
      address: json['address'] as String? ?? '',
      description: json['description'] as String? ?? '',
      directionsNote: json['directions_note'] as String? ?? '',
      firstVisitNote: json['first_visit_note'] as String? ?? '',
      leaderName: leader['name'] as String? ?? '',
      leaderTitle: leader['title'] as String? ?? '',
      leaderAvatarUrl: leader['avatar_url'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      whatsappLink: json['whatsapp_link'] as String? ?? '',
      telegramLink: json['telegram_link'] as String? ?? '',
      hasGroupLinks: json['has_group_links'] as bool? ?? false,
      office: json['office'] is Map
          ? OfficeHours.fromJson(
              Map<String, dynamic>.from(json['office'] as Map),
            )
          : null,
      nextSitting: json['next_sitting'] is Map
          ? ServiceTime.fromJson(
              Map<String, dynamic>.from(json['next_sitting'] as Map),
            )
          : null,
      upcomingEventsCount: json['upcoming_events_count'] as int? ?? 0,
    );
  }

  Centre copyWith({bool? isFollowing, List<ServiceTime>? serviceTimes}) =>
      Centre(
        id: id,
        name: name,
        kind: kind,
        city: city,
        area: area,
        country: country,
        imageUrl: imageUrl,
        latitude: latitude,
        longitude: longitude,
        distanceKm: distanceKm,
        wheelchairAccess: wheelchairAccess,
        childrensProgramme: childrensProgramme,
        isMyCentre: isMyCentre,
        isFollowing: isFollowing ?? this.isFollowing,
        serviceTimes: serviceTimes ?? this.serviceTimes,
        address: address,
        description: description,
        directionsNote: directionsNote,
        firstVisitNote: firstVisitNote,
        leaderName: leaderName,
        leaderTitle: leaderTitle,
        leaderAvatarUrl: leaderAvatarUrl,
        phone: phone,
        email: email,
        whatsappLink: whatsappLink,
        telegramLink: telegramLink,
        hasGroupLinks: hasGroupLinks,
        office: office,
        nextSitting: nextSitting,
        upcomingEventsCount: upcomingEventsCount,
      );
}

@immutable
class CityCount {
  const CityCount(this.city, this.country, this.count);

  final String city;
  final String country;
  final int count;
}

@immutable
class CentreList {
  const CentreList({
    this.centres = const [],
    this.countries = const [],
    this.cities = const [],
    this.sortedByDistance = false,
  });

  final List<Centre> centres;
  final List<String> countries;
  final List<CityCount> cities;
  final bool sortedByDistance;

  factory CentreList.fromJson(Map<String, dynamic> json) => CentreList(
    centres: [
      for (final c in (json['results'] as List? ?? const []))
        if (c is Map) Centre.fromJson(Map<String, dynamic>.from(c)),
    ],
    countries: [
      for (final c in (json['countries'] as List? ?? const []))
        if (c is String) c,
    ],
    cities: [
      for (final c in (json['cities'] as List? ?? const []))
        if (c is Map)
          CityCount(
            c['city'] as String? ?? '',
            c['country'] as String? ?? '',
            c['count'] as int? ?? 0,
          ),
    ],
    sortedByDistance: json['sorted_by'] == 'distance',
  );
}

/// The filter sheet (14.4). Applied on the device to the full list so the
/// sheet can say "Show 9 centres" before it closes.
@immutable
class CentreFilters {
  const CentreFilters({
    this.country,
    this.kind,
    this.meets,
    this.wheelchair = false,
    this.children = false,
  });

  final String? country;
  final String? kind;

  /// weekdays | saturday | sunday
  final String? meets;
  final bool wheelchair;
  final bool children;

  int get count =>
      (country != null ? 1 : 0) +
      (kind != null ? 1 : 0) +
      (meets != null ? 1 : 0) +
      (wheelchair ? 1 : 0) +
      (children ? 1 : 0);

  bool matches(Centre c) {
    if (country != null && c.country != country) return false;
    if (kind != null && c.kind != kind) return false;
    if (meets != null) {
      final days = switch (meets) {
        'weekdays' => {1, 2, 3, 4, 5},
        'saturday' => {6},
        'sunday' => {7},
        _ => <int>{},
      };
      if (c.meetingDays.intersection(days).isEmpty) return false;
    }
    if (wheelchair && !c.wheelchairAccess) return false;
    if (children && !c.childrensProgramme) return false;
    return true;
  }

  CentreFilters copyWith({
    String? Function()? country,
    String? Function()? kind,
    String? Function()? meets,
    bool? wheelchair,
    bool? children,
  }) => CentreFilters(
    country: country != null ? country() : this.country,
    kind: kind != null ? kind() : this.kind,
    meets: meets != null ? meets() : this.meets,
    wheelchair: wheelchair ?? this.wheelchair,
    children: children ?? this.children,
  );
}

/// Whether [c] matches a search for [query] (name, area, city, country).
bool centreMatches(Centre c, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return [
    c.name,
    c.area,
    c.city,
    c.country,
  ].any((v) => v.toLowerCase().contains(q));
}
