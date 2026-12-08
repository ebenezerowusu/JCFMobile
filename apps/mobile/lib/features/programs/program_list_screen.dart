import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'program_discover_models.dart';
import 'program_filter_sheet.dart';
import 'program_widgets.dart';
import 'programs_repository.dart';
import 'registration_widgets.dart' show RegistrationPage;

/// The programme list (design 7.5): one type, the finder's answer, or
/// everything, as cards with the cover, state, dates, place, type,
/// audience and price; soonest first. The filter button opens 7.4.
class ProgramListScreen extends ConsumerStatefulWidget {
  const ProgramListScreen({super.key, this.initial = const ProgramQuery()});

  final ProgramQuery initial;

  @override
  ConsumerState<ProgramListScreen> createState() => _ProgramListScreenState();
}

class _ProgramListScreenState extends ConsumerState<ProgramListScreen> {
  late ProgramQuery _query = widget.initial;
  final List<Program> _more = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  void _setQuery(ProgramQuery query) => setState(() {
    _query = query;
    _more.clear();
    _page = 1;
    _hasMore = false;
  });

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(programsRepositoryProvider)
          .list(_query, _page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _more.addAll(page.results);
        _hasMore = page.next != null;
      });
    } catch (_) {
      // The button stays; the reader can try again.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _openFilters() async {
    final facets =
        ref.read(programFacetsProvider).asData?.value ?? const ProgramFacets();
    final next = await ProgramFilterSheet.show(
      context,
      initial: _query,
      facets: facets,
      count: ref.read(programsRepositoryProvider).count,
    );
    if (next != null && next != _query) _setQuery(next);
  }

  String _title(AppLocalizations t) {
    if (_query.types.length == 1 && !_query.onlineOnly) {
      return programTypePlural(t, _query.types.single);
    }
    if (_query.onlineOnly && _query.types.isEmpty) return t.progOnlineTitle;
    return t.progAllTitle;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    ref.watch(programFacetsProvider);
    final first = ref.watch(programsQueryProvider(_query));
    final filters = _query.filterCount;

    final filterButton = Stack(
      clipBehavior: Clip.none,
      children: [
        JcfIconButton(
          key: const ValueKey('program-list-filters'),
          icon: Icons.tune_rounded,
          tooltip: filters == 0 ? t.progFiltersTitle : t.progFiltersOn(filters),
          onPressed: _openFilters,
        ),
        if (filters > 0)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: JcfColors.blue600,
                  borderRadius: BorderRadius.circular(JcfRadii.pill),
                ),
                child: Text(
                  '$filters',
                  textScaler: TextScaler.noScaling,
                  style: JcfText.meta.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    return RegistrationPage(
      title: _title(t),
      actions: [
        JcfIconButton(
          icon: Icons.search_rounded,
          tooltip: t.progSearchTooltip,
          onPressed: () => context.push(programSearchRoute),
        ),
        const SizedBox(width: 6),
        filterButton,
      ],
      body: RefreshIndicator(
        onRefresh: () async {
          _setQuery(_query);
          ref.invalidate(programsQueryProvider(_query));
        },
        child: first.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => ListView(
            padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 24),
            children: [
              LearningPlaceholder(
                icon: Icons.wifi_off_rounded,
                title: t.genericError,
                body: t.learnErrorBody,
                actionLabel: t.learnRetryLoad,
                onAction: () => ref.invalidate(programsQueryProvider(_query)),
              ),
            ],
          ),
          data: (page) {
            final all = [...page.results, ..._more];
            final canLoadMore = _page == 1 ? page.next != null : _hasMore;
            return ListView(
              padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 32),
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    t.progCount(page.count),
                    key: const ValueKey('program-list-count'),
                    style: JcfText.meta,
                  ),
                ),
                const SizedBox(height: 10),
                if (all.isEmpty)
                  LearningPlaceholder(
                    icon: Icons.search_off_rounded,
                    title: t.progListEmptyTitle,
                    body: t.progListEmptyBody,
                    actionLabel: filters > 0 ? t.progClearFilters : null,
                    onAction: filters > 0
                        ? () => _setQuery(_query.cleared())
                        : null,
                  ),
                for (final p in all) ...[
                  ProgramCard(program: p),
                  const SizedBox(height: 12),
                ],
                if (canLoadMore)
                  JcfButton(
                    key: const ValueKey('program-list-more'),
                    label: t.progShowMore,
                    variant: JcfButtonVariant.soft,
                    loading: _loadingMore,
                    onPressed: _loadMore,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
