import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/config.dart' show findCentreUrl;
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'centre_filters_sheet.dart';
import 'centre_finder_controller.dart';
import 'centre_map_view.dart';
import 'centre_models.dart';
import 'centre_services.dart';

const centreFallbackImage =
    'assets/images/member_home/member_home_community_announcement.webp';

/// Opens a centre's page with the finder's row in hand.
void openCentre(BuildContext context, Centre centre) =>
    context.push('/centres/${centre.id}', extra: centre);

/// Centre finder (design 14.1–14.4): search, a list and a simple map of
/// the same results, filters, and "Near me". Without location the list is
/// sorted by country and city, so everything still works.
class CentreFinderScreen extends ConsumerStatefulWidget {
  const CentreFinderScreen({super.key});

  @override
  ConsumerState<CentreFinderScreen> createState() => _CentreFinderScreenState();
}

class _CentreFinderScreenState extends ConsumerState<CentreFinderScreen> {
  final _search = TextEditingController();
  final _focus = FocusNode();
  bool _searching = false;
  List<String> _recent = const [];

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _searching = _focus.hasFocus);
    });
    ref.read(centrePrefsProvider).recentSearches().then((r) {
      if (mounted) setState(() => _recent = r);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _setQuery(String q, {bool remember = false}) {
    if (_search.text != q) _search.text = q;
    ref.read(centreFinderProvider.notifier).setQuery(q);
    if (remember) {
      final prefs = ref.read(centrePrefsProvider);
      prefs.addRecentSearch(q).then((_) => prefs.recentSearches()).then((r) {
        if (mounted) setState(() => _recent = r);
      });
    }
  }

  Future<void> _nearMe() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final go = await showJcfSheet<bool>(
      context: context,
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconTile(
                  icon: Icons.near_me_outlined,
                  tone: JcfTone.blue,
                  rounded: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(t.centresLocationPrimerTitle, style: JcfText.h2),
              const SizedBox(height: 6),
              Text(t.centresLocationPrimerBody, style: JcfText.body),
              const SizedBox(height: 16),
              JcfButton(
                key: const ValueKey('location-allow'),
                label: t.centresLocationAllow,
                onPressed: () => Navigator.of(sheet).pop(true),
              ),
              const SizedBox(height: 8),
              JcfButton(
                label: t.centresNotNow,
                variant: JcfButtonVariant.ghost,
                onPressed: () => Navigator.of(sheet).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (go != true || !mounted) return;
    final outcome = await ref.read(centreFinderProvider.notifier).locate();
    final message = switch (outcome) {
      LocationOutcome.found => null,
      LocationOutcome.denied => t.centresLocationDenied,
      LocationOutcome.deniedForever => t.centresLocationDenied,
      LocationOutcome.serviceOff => t.centresLocationServiceOff,
      LocationOutcome.failed => t.centresLocationFailed,
    };
    if (message == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: outcome == LocationOutcome.deniedForever
            ? SnackBarAction(
                label: t.centresLocationOpenSettings,
                onPressed: () =>
                    ref.read(locationServiceProvider).openSettings().ignore(),
              )
            : null,
      ),
    );
  }

  Future<void> _filters(CentreList list) async {
    final state = ref.read(centreFinderProvider);
    final picked = await showCentreFiltersSheet(
      context,
      list: list,
      initial: state.filters,
      query: state.query,
    );
    if (picked != null) {
      ref.read(centreFinderProvider.notifier).setFilters(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(centreFinderProvider);
    final async = ref.watch(centreListProvider);
    final list = async.asData?.value;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.centresTitle, style: JcfText.h2),
                    ),
                  ),
                  if (state.locating)
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    )
                  else
                    JcfIconButton(
                      key: const ValueKey('near-me'),
                      icon: Icons.near_me_outlined,
                      tooltip: t.centresNearMe,
                      onPressed: _nearMe,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Semantics(
                label: t.centresSearchLabel,
                textField: true,
                child: TextField(
                  key: const ValueKey('centre-search'),
                  controller: _search,
                  focusNode: _focus,
                  textInputAction: TextInputAction.search,
                  onChanged: _setQuery,
                  onSubmitted: (q) => _setQuery(q, remember: true),
                  decoration: InputDecoration(
                    hintText: t.centresSearchHint,
                    filled: true,
                    fillColor: JcfColors.white,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: t.centresClearSearch,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => _setQuery(''),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      borderSide: const BorderSide(color: JcfColors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      borderSide: const BorderSide(color: JcfColors.line),
                    ),
                  ),
                ),
              ),
            ),
            if (!_searching) _modeChips(t, state, list),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.wifi_off_rounded,
                      title: t.centresErrorTitle,
                      body: t.learnErrorBody,
                      actionLabel: t.learnRetry,
                      onAction: () => ref.invalidate(centreListProvider),
                    ),
                    // D-95: the website stays as the fallback when the
                    // finder cannot load.
                    Center(
                      child: TextButton(
                        key: const ValueKey('centres-website'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => ref
                            .read(centreLauncherProvider)
                            .openLink(findCentreUrl)
                            .ignore(),
                        child: Text(t.centresErrorWebsite, style: JcfText.link),
                      ),
                    ),
                  ],
                ),
                data: (list) => _searching
                    ? _searchPanel(t, list, state.query)
                    : state.view == FinderView.map
                    ? CentreMapView(
                        centres: visibleCentres(list, state),
                        origin: state.origin,
                        selectedId: state.selectedId,
                        onSelect: (id) =>
                            ref.read(centreFinderProvider.notifier).select(id),
                        onOpen: (c) => openCentre(context, c),
                      )
                    : _list(t, list, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChips(
    AppLocalizations t,
    CentreFinderState state,
    CentreList? list,
  ) {
    final count = state.filters.count;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final chips = [
      JcfChip(
        key: const ValueKey('view-map'),
        label: t.centresViewMap,
        icon: Icons.map_outlined,
        selected: state.view == FinderView.map,
        onTap: () =>
            ref.read(centreFinderProvider.notifier).setView(FinderView.map),
      ),
      JcfChip(
        key: const ValueKey('view-list'),
        label: t.centresViewList,
        icon: Icons.view_list_rounded,
        selected: state.view == FinderView.list,
        onTap: () =>
            ref.read(centreFinderProvider.notifier).setView(FinderView.list),
      ),
      JcfChip(
        key: const ValueKey('centre-filters'),
        label: count == 0 ? t.centresFilters : t.centresFiltersCount(count),
        icon: Icons.tune_rounded,
        selected: count > 0,
        onTap: list == null ? null : () => _filters(list),
      ),
    ];
    return SizedBox(
      height: JcfSpacing.minTap + 12 * (scale - 1).clamp(0.0, 2.0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  Widget _list(AppLocalizations t, CentreList list, CentreFinderState state) {
    final rows = visibleCentres(list, state);
    if (rows.isEmpty) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.location_searching_rounded,
            title: t.centresEmptyTitle,
            body: t.centresEmptyBody,
            actionLabel: state.filters.count > 0 ? t.centresClearFilters : null,
            onAction: state.filters.count > 0
                ? () => ref
                      .read(centreFinderProvider.notifier)
                      .setFilters(const CentreFilters())
                : null,
          ),
          const _NoCentreNearCard(),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(centreListProvider);
        await ref.read(centreListProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              list.sortedByDistance
                  ? t.centresSortedByDistance
                  : t.centresSortedByPlace,
              style: JcfText.small,
            ),
          ),
          for (final c in rows) ...[
            CentreRow(centre: c, onTap: () => openCentre(context, c)),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  /// Search (14.3): matching centres, cities with a count, recent
  /// searches, and a way forward when there is no centre nearby.
  Widget _searchPanel(AppLocalizations t, CentreList list, String query) {
    final q = query.trim().toLowerCase();
    final centres = q.isEmpty
        ? const <Centre>[]
        : list.centres.where((c) => centreMatches(c, q)).take(6).toList();
    final cities = q.isEmpty
        ? const <CityCount>[]
        : list.cities
              .where((c) => c.city.toLowerCase().contains(q))
              .take(4)
              .toList();
    Widget eyebrow(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
        ),
      ),
    );
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        if (centres.isNotEmpty) ...[
          eyebrow(t.centresSearchCentres),
          for (final c in centres)
            JcfListRow(
              key: ValueKey('search-centre-${c.id}'),
              leading: const JcfIconTile(
                icon: Icons.place_outlined,
                tone: JcfTone.blue,
                size: 40,
                rounded: true,
              ),
              title: c.name,
              subtitle: [
                c.placeLine,
                c.country,
              ].where((s) => s.isNotEmpty).join(' · '),
              onTap: () {
                _setQuery(query, remember: true);
                _focus.unfocus();
                openCentre(context, c);
              },
            ),
        ],
        if (cities.isNotEmpty) ...[
          eyebrow(t.centresSearchCities),
          for (final city in cities)
            JcfListRow(
              title: '${city.city}, ${city.country}',
              trailing: Text(
                t.centresCityCount(city.count),
                style: JcfText.meta,
              ),
              onTap: () {
                _setQuery(city.city, remember: true);
                _focus.unfocus();
              },
            ),
        ],
        if (q.isNotEmpty && centres.isEmpty && cities.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(t.centresEmptyTitle, style: JcfText.title),
          ),
        if (_recent.isNotEmpty && q.isEmpty) ...[
          eyebrow(t.centresSearchRecent),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in _recent)
                JcfChip(
                  label: r,
                  onTap: () {
                    _setQuery(r);
                    _focus.unfocus();
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        const _NoCentreNearCard(),
      ],
    );
  }
}

/// "No centre near you?" (14.3).
class _NoCentreNearCard extends ConsumerWidget {
  const _NoCentreNearCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: JcfCard(
        flat: true,
        color: JcfColors.sky50,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.centresNoneNearTitle, style: JcfText.h3),
            const SizedBox(height: 4),
            Text(t.centresNoneNearBody, style: JcfText.small),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              onPressed: () => ref
                  .read(centreLauncherProvider)
                  .openLink(findCentreUrl)
                  .ignore(),
              child: Text(t.centresContactFoundation, style: JcfText.link),
            ),
          ],
        ),
      ),
    );
  }
}

/// One centre in the list (14.2): picture, name, "My centre", place, its
/// week, and the distance when known.
class CentreRow extends StatelessWidget {
  const CentreRow({super.key, required this.centre, required this.onTap});

  final Centre centre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final week = centre.serviceTimes.isEmpty
        ? (centre.kind == 'retreat_house' ? t.centresKindRetreat : '')
        : meetingLine(locale, centre.serviceTimes);
    final distance = centre.distanceKm == null
        ? ''
        : t.centresKm(distanceNumber(locale, centre.distanceKm!));
    return Semantics(
      button: true,
      label: [
        centre.name,
        if (centre.isMyCentre) t.centresMyCentre,
        if (centre.placeLine.isNotEmpty) centre.placeLine,
        if (week.isNotEmpty) week,
        if (distance.isNotEmpty) distance,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        key: ValueKey('centre-row-${centre.id}'),
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: RemoteImage(
                url: centre.imageUrl,
                asset: centreFallbackImage,
                width: 56,
                height: 56,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(centre.name, style: JcfText.title),
                      if (centre.isMyCentre)
                        JcfBadge(label: t.centresMyCentre, tone: JcfTone.blue),
                    ],
                  ),
                  if (centre.placeLine.isNotEmpty)
                    Text(centre.placeLine, style: JcfText.meta),
                  if (week.isNotEmpty)
                    Text(
                      week,
                      style: JcfText.small,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (distance.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(distance, style: JcfText.small),
            ],
          ],
        ),
      ),
    );
  }
}
