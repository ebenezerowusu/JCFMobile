import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'centre_models.dart';
import 'centre_services.dart';

// ---------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------

/// "Sun", "Wed" for ISO weekday [weekday] (1 = Monday).
String weekdayShort(String locale, int weekday) =>
    DateFormat.E(locale).format(DateTime(2024, 1, weekday)); // 1 Jan 2024: Mon

/// "8:00 AM" (or "08:00") for "HH:MM".
String clockLabel(String locale, String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 0;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return DateFormat.jm(locale).format(DateTime(2024, 1, 1, h, m));
}

/// "Sun 8:00 AM · Wed 5:30 PM": a centre's week in one line (14.2).
String meetingLine(String locale, List<ServiceTime> times) {
  final seen = <String>{};
  final parts = <String>[];
  for (final s in times) {
    final part =
        '${weekdayShort(locale, s.weekday)} ${clockLabel(locale, s.time)}';
    if (seen.add(part)) parts.add(part);
  }
  return parts.take(3).join(' · ');
}

/// "2.4" under 10 km, "21" above.
String distanceNumber(String locale, double km) => km < 10
    ? NumberFormat('0.0', locale).format(km)
    : NumberFormat('#,##0', locale).format(km.round());

String kindLabel(AppLocalizations t, String kind) => switch (kind) {
  'home_circle' => t.centresKindHomeCircle,
  'retreat_house' => t.centresKindRetreat,
  _ => t.centresKindCentre,
};

/// The next occurrence, in the reader's own time: "Sun 6 Dec, 8:00 AM".
String nextWhen(String locale, DateTime when) {
  final local = when.toLocal();
  return '${DateFormat.MMMEd(locale).format(local)}, '
      '${DateFormat.jm(locale).format(local)}';
}

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

enum FinderView { map, list }

@immutable
class CentreFinderState {
  const CentreFinderState({
    this.origin,
    this.query = '',
    this.filters = const CentreFilters(),
    this.view = FinderView.list,
    this.selectedId,
    this.locating = false,
  });

  /// The reader's position after "Near me"; null until then.
  final LatLng? origin;
  final String query;
  final CentreFilters filters;
  final FinderView view;
  final String? selectedId;
  final bool locating;

  CentreFinderState copyWith({
    LatLng? Function()? origin,
    String? query,
    CentreFilters? filters,
    FinderView? view,
    String? Function()? selectedId,
    bool? locating,
  }) => CentreFinderState(
    origin: origin != null ? origin() : this.origin,
    query: query ?? this.query,
    filters: filters ?? this.filters,
    view: view ?? this.view,
    selectedId: selectedId != null ? selectedId() : this.selectedId,
    locating: locating ?? this.locating,
  );
}

class CentreFinderController extends Notifier<CentreFinderState> {
  @override
  CentreFinderState build() => const CentreFinderState();

  void setQuery(String query) => state = state.copyWith(query: query);
  void setFilters(CentreFilters filters) =>
      state = state.copyWith(filters: filters);
  void setView(FinderView view) => state = state.copyWith(view: view);
  void select(String? id) => state = state.copyWith(selectedId: () => id);

  /// "Near me": one position, then the list re-sorts by distance.
  Future<LocationOutcome> locate() async {
    state = state.copyWith(locating: true);
    final result = await ref.read(locationServiceProvider).currentPosition();
    state = state.copyWith(
      locating: false,
      origin: result.position == null ? null : () => result.position,
    );
    return result.outcome;
  }
}

final centreFinderProvider =
    NotifierProvider.autoDispose<CentreFinderController, CentreFinderState>(
      CentreFinderController.new,
    );

/// The full list for the current origin (filters and search apply on the
/// device, so the filter sheet can count before it closes).
final centreListProvider = FutureProvider.autoDispose<CentreList>((ref) {
  ref.watch(authControllerProvider);
  final origin = ref.watch(centreFinderProvider.select((s) => s.origin));
  return ref.watch(centreRepositoryProvider).centres(origin: origin);
});

/// What the list and map show: the full list, searched and filtered.
List<Centre> visibleCentres(CentreList list, CentreFinderState state) => [
  for (final c in list.centres)
    if (state.filters.matches(c) && centreMatches(c, state.query)) c,
];

/// One centre's page (14.5). The distance comes from the finder's row,
/// which the page receives as `extra`.
final centreDetailProvider = FutureProvider.autoDispose.family<Centre, String>((
  ref,
  id,
) {
  ref.watch(authControllerProvider);
  return ref.watch(centreRepositoryProvider).centre(id);
});
