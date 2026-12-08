import 'package:flutter/foundation.dart';
import 'package:jcf_models/jcf_models.dart';

/// Programs discover (designs 7.1–7.5): what the lists ask the server for,
/// and what the finder and filter sheet can offer.

/// The programme types, in chip order (D-215). "Online" is not a type: it
/// is [ProgramQuery.onlineOnly].
const programTypes = ['retreat', 'course', 'workshop', 'gathering'];

enum ProgramCost { any, free, paid }

/// The caller's state on a programme, from the server's `state`.
enum ProgramState { open, openingSoon, closed, full, registered }

ProgramState programStateOf(Program p) {
  switch (p.state) {
    case 'registered':
      return ProgramState.registered;
    case 'closed':
      return ProgramState.closed;
    case 'opening_soon':
      return ProgramState.openingSoon;
    case 'full':
      return ProgramState.full;
    case 'open':
      return ProgramState.open;
  }
  // An older server: work it out from the detail's fields.
  if (p.myRegistrationReference != null) return ProgramState.registered;
  if (p.isFull) return ProgramState.full;
  if (!p.registrationOpen) return ProgramState.closed;
  return ProgramState.open;
}

String _isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The filters of `programs/`. It round-trips through a route's query
/// string, so the list (7.5) opened from the home, the finder or a chip
/// is just `/programs/browse?…`.
@immutable
class ProgramQuery {
  const ProgramQuery({
    this.types = const {},
    this.cities = const {},
    this.onlineOnly = false,
    this.inPersonOnly = false,
    this.includeOnline = false,
    this.from,
    this.to,
    this.cost = ProgramCost.any,
    this.eligibleOnly = false,
    this.search = '',
    this.featured = false,
  });

  final Set<String> types;
  final Set<String> cities;

  /// Only online programmes.
  final bool onlineOnly;

  /// Only programmes held in person (the finder with online unticked).
  final bool inPersonOnly;

  /// With [cities]: online programmes as well (the finder's tick box).
  final bool includeOnline;
  final DateTime? from;
  final DateTime? to;
  final ProgramCost cost;
  final bool eligibleOnly;
  final String search;
  final bool featured;

  static const _unset = Object();

  ProgramQuery copyWith({
    Set<String>? types,
    Set<String>? cities,
    bool? onlineOnly,
    bool? inPersonOnly,
    bool? includeOnline,
    Object? from = _unset,
    Object? to = _unset,
    ProgramCost? cost,
    bool? eligibleOnly,
    String? search,
    bool? featured,
  }) => ProgramQuery(
    types: types ?? this.types,
    cities: cities ?? this.cities,
    onlineOnly: onlineOnly ?? this.onlineOnly,
    inPersonOnly: inPersonOnly ?? this.inPersonOnly,
    includeOnline: includeOnline ?? this.includeOnline,
    from: identical(from, _unset) ? this.from : from as DateTime?,
    to: identical(to, _unset) ? this.to : to as DateTime?,
    cost: cost ?? this.cost,
    eligibleOnly: eligibleOnly ?? this.eligibleOnly,
    search: search ?? this.search,
    featured: featured ?? this.featured,
  );

  /// The sheet's "Clear all": every filter off, the search kept.
  ProgramQuery cleared() => ProgramQuery(search: search);

  /// How many filters the sheet has on (the badge on the filter button).
  int get filterCount =>
      types.length +
      cities.length +
      (onlineOnly || inPersonOnly ? 1 : 0) +
      (from != null || to != null ? 1 : 0) +
      (cost != ProgramCost.any ? 1 : 0) +
      (eligibleOnly ? 1 : 0);

  Map<String, String> toParams() => {
    if (types.isNotEmpty) 'type': (types.toList()..sort()).join(','),
    if (cities.isNotEmpty) 'city': (cities.toList()..sort()).join(','),
    if (onlineOnly) 'online': 'true' else if (inPersonOnly) 'online': 'false',
    if (includeOnline && cities.isNotEmpty) 'include_online': 'true',
    if (from != null) 'from': _isoDay(from!),
    if (to != null) 'to': _isoDay(to!),
    if (cost != ProgramCost.any) 'cost': cost.name,
    if (eligibleOnly) 'eligible_only': 'true',
    if (search.trim().isNotEmpty) 'q': search.trim(),
    if (featured) 'featured': 'true',
  };

  factory ProgramQuery.fromParams(Map<String, String> params) {
    Set<String> csv(String? v) => {
      for (final s in (v ?? '').split(','))
        if (s.trim().isNotEmpty) s.trim(),
    };
    bool on(String? v) => v == 'true' || v == '1';
    return ProgramQuery(
      types: csv(params['type']).where(programTypes.contains).toSet(),
      cities: csv(params['city']),
      onlineOnly: on(params['online']),
      inPersonOnly: params['online'] == 'false',
      includeOnline: on(params['include_online']),
      from: DateTime.tryParse(params['from'] ?? ''),
      to: DateTime.tryParse(params['to'] ?? ''),
      cost: switch (params['cost']) {
        'free' => ProgramCost.free,
        'paid' => ProgramCost.paid,
        _ => ProgramCost.any,
      },
      eligibleOnly: on(params['eligible_only']),
      search: params['q'] ?? '',
      featured: on(params['featured']),
    );
  }

  /// The list route for this query.
  String get route {
    final params = toParams();
    if (params.isEmpty) return '/programs/browse';
    return Uri(path: '/programs/browse', queryParameters: params).toString();
  }

  @override
  bool operator ==(Object other) =>
      other is ProgramQuery &&
      setEquals(types, other.types) &&
      setEquals(cities, other.cities) &&
      onlineOnly == other.onlineOnly &&
      inPersonOnly == other.inPersonOnly &&
      includeOnline == other.includeOnline &&
      from == other.from &&
      to == other.to &&
      cost == other.cost &&
      eligibleOnly == other.eligibleOnly &&
      search == other.search &&
      featured == other.featured;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(types),
    Object.hashAllUnordered(cities),
    onlineOnly,
    inPersonOnly,
    includeOnline,
    from,
    to,
    cost,
    eligibleOnly,
    search,
    featured,
  );
}

/// One choice in the finder or the sheet, with how many programmes it has.
class ProgramFacet {
  const ProgramFacet({required this.value, required this.count});

  final String value;
  final int count;
}

/// `programs/facets/`: the types and centre cities that have upcoming
/// programmes the caller can see.
class ProgramFacets {
  const ProgramFacets({
    this.types = const [],
    this.cities = const [],
    this.onlineCount = 0,
    this.total = 0,
  });

  final List<ProgramFacet> types;
  final List<ProgramFacet> cities;
  final int onlineCount;
  final int total;

  static List<ProgramFacet> _facets(Object? value) => [
    for (final row in (value as List<dynamic>? ?? const []))
      if (row is Map<String, dynamic> && row['value'] is String)
        ProgramFacet(
          value: row['value'] as String,
          count: row['count'] as int? ?? 0,
        ),
  ];

  factory ProgramFacets.fromJson(Map<String, dynamic> json) => ProgramFacets(
    types: _facets(json['types']),
    cities: _facets(json['cities']),
    onlineCount: json['online_count'] as int? ?? 0,
    total: json['total'] as int? ?? 0,
  );
}
