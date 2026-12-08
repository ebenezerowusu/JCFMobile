import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'content_language.dart';
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'library_filter_sheet.dart';
import 'teaching_models.dart';

String librarySortLabel(AppLocalizations t, LibrarySort sort) => switch (sort) {
  LibrarySort.newest => t.learnSortNewest,
  LibrarySort.oldest => t.learnSortOldest,
  LibrarySort.shortest => t.learnSortShortest,
  LibrarySort.longest => t.learnSortLongest,
  LibrarySort.course => t.learnSortCourse,
};

/// The teachings library (design 5.2): format chips, the filter button
/// with its count, the result count and sort, then the list.
///
/// Used inside Learn home's Teachings tab and as its own screen
/// ([LibraryScreen]). Unless [useLanguagePrefs] is false, the reader's
/// teaching languages (5.27) are the starting language filter.
class LibraryView extends ConsumerStatefulWidget {
  const LibraryView({
    super.key,
    this.seed = const LibraryQuery(),
    this.useLanguagePrefs = true,
  });

  final LibraryQuery seed;
  final bool useLanguagePrefs;

  @override
  ConsumerState<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends ConsumerState<LibraryView> {
  final _scroll = ScrollController();

  LibraryQuery? _query;

  /// The teaching languages the list was last seeded from (5.27).
  Set<String>? _languages;
  List<Teaching> _items = const [];
  int _count = 0;
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _failed = false;

  /// Drops a page that lands after a newer query started.
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    if (!widget.useLanguagePrefs) {
      _start(widget.seed);
      return;
    }
    // Start once the reader's teaching languages are known, or could not
    // be — an unreachable preference must not leave the list empty.
    ref
        .read(contentLanguageProvider.future)
        .then<void>(
          (prefs) {
            if (mounted && _query == null) _seedFromPrefs(prefs);
          },
          onError: (Object _) {
            if (mounted && _query == null) _seedFromPrefs(null);
          },
        );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) _loadMore();
  }

  void _start(LibraryQuery query) {
    _query = query;
    _load();
  }

  Future<void> _load() async {
    final query = _query;
    if (query == null) return;
    final ticket = ++_ticket;
    setState(() {
      _loading = true;
      _failed = false;
    });
    if (query.downloadedOnly) {
      final local = await _downloaded(query);
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _items = local;
        _count = local.length;
        _page = 1;
        _hasMore = false;
        _loading = false;
      });
      return;
    }
    try {
      final page = await ref.read(lessonsRepositoryProvider).library(query);
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _items = page.results;
        _count = page.count;
        _page = 1;
        _hasMore = page.next != null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  /// "Downloaded only": the teachings on the device, from the local
  /// downloads, narrowed by format and search. No network needed.
  Future<List<Teaching>> _downloaded(LibraryQuery query) async {
    await ref.read(downloadControllerProvider.notifier).ensureLoaded();
    final search = query.search.toLowerCase();
    return [
      for (final r in ref.read(downloadControllerProvider).done)
        if (!r.isTrack &&
            (query.kinds.isEmpty || query.kinds.contains(r.mediaKind)) &&
            (search.isEmpty || r.title.toLowerCase().contains(search)))
          Teaching.fromJson({
            'id': r.objectId,
            'slug': r.slug,
            'topic': r.title,
            'author': r.subtitle,
            'media_kind': r.mediaKind,
            'kind': r.mediaKind,
            'duration_seconds': r.durationSeconds,
            'thumbnail_url': r.imageUrl,
          }),
    ];
  }

  Future<int> _countFor(LibraryQuery draft) async => draft.downloadedOnly
      ? (await _downloaded(draft)).length
      : ref.read(lessonsRepositoryProvider).count(draft);

  Future<void> _loadMore() async {
    final query = _query;
    if (query == null || !_hasMore || _loadingMore || _loading) return;
    final ticket = _ticket;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(lessonsRepositoryProvider)
          .library(query, page: _page + 1);
      if (!mounted || ticket != _ticket) return;
      final seen = {for (final item in _items) item.id};
      setState(() {
        _items = [..._items, ...page.results.where((t) => seen.add(t.id))];
        _page += 1;
        _hasMore = page.next != null;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || ticket != _ticket) return;
      setState(() => _loadingMore = false);
    }
  }

  void _apply(LibraryQuery query) {
    if (query == _query) return;
    setState(() => _items = const []);
    _start(query);
  }

  void _seedFromPrefs(ContentLanguagePrefs? prefs) {
    _languages = prefs?.libraryLanguages;
    _start(
      widget.seed.copyWith(
        languages: prefs?.libraryLanguages ?? widget.seed.languages,
      ),
    );
  }

  Future<void> _openFilters() async {
    final query = _query;
    if (query == null) return;
    TeachingFacets facets;
    try {
      facets = await ref.read(teachingFacetsProvider.future);
    } catch (_) {
      facets = const TeachingFacets();
    }
    if (!mounted) return;
    final chosen = await LibraryFilterSheet.show(
      context,
      initial: query,
      facets: facets,
      count: _countFor,
    );
    if (chosen != null) _apply(chosen);
  }

  Future<void> _openSort() async {
    final query = _query;
    if (query == null) return;
    final t = AppLocalizations.of(context)!;
    final options = [
      if (query.series != null) LibrarySort.course,
      LibrarySort.newest,
      LibrarySort.oldest,
      LibrarySort.shortest,
      LibrarySort.longest,
    ];
    final chosen = await showJcfSheet<LibrarySort>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(t.learnSortTitle, style: JcfText.h2),
              ),
              const SizedBox(height: 8),
              for (final option in options)
                Semantics(
                  selected: option == query.sort,
                  child: JcfListRow(
                    title: librarySortLabel(t, option),
                    trailing: option == query.sort
                        ? const Icon(
                            Icons.check_rounded,
                            color: JcfColors.blue600,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) _apply(query.copyWith(sort: chosen));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (widget.useLanguagePrefs) {
      // Follow the reader's teaching languages when they change (5.27).
      ref.listen(contentLanguageProvider, (previous, next) {
        final after = next.isLoading
            ? null
            : next.asData?.value.libraryLanguages;
        final query = _query;
        final before = _languages;
        if (query != null &&
            after != null &&
            (before == null || !_sameSet(before, after))) {
          _languages = after;
          _apply(query.copyWith(languages: after));
        }
      });
    }
    // Locked rows change with the reader, so a sign-in reloads the list.
    ref.listen(isLoggedInProvider, (previous, next) {
      if (previous != next && _query != null) _load();
    });

    final query = _query ?? widget.seed;
    final gutter = homeGutter(context) - 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: Row(
            children: [
              for (final kind in ['', ...libraryKinds]) ...[
                JcfChip(
                  label: kind.isEmpty
                      ? t.filterAll
                      : teachingKindLabel(t, kind),
                  selected: kind.isEmpty
                      ? query.kinds.isEmpty
                      : query.kinds.contains(kind),
                  onTap: () =>
                      _apply(query.copyWith(kinds: kind.isEmpty ? {} : {kind})),
                ),
                const SizedBox(width: 8),
              ],
              JcfChip(
                key: const ValueKey('library-filters'),
                label: t.learnFilterCount(query.sheetCount),
                icon: Icons.filter_alt_outlined,
                selected: query.sheetCount > 0,
                onTap: _openFilters,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter + 4, 2, gutter, 2),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _loading && _items.isEmpty
                        ? ''
                        : t.learnTeachingCount(_count),
                    style: JcfText.meta,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: t.learnSortSemantics(librarySortLabel(t, query.sort)),
                excludeSemantics: true,
                child: InkWell(
                  onTap: _openSort,
                  borderRadius: BorderRadius.circular(JcfRadii.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: JcfSpacing.minTap,
                      minWidth: JcfSpacing.minTap,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            librarySortLabel(t, query.sort),
                            style: JcfText.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: JcfColors.blue700,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down_rounded,
                            color: JcfColors.blue700,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _list(t, query, gutter)),
      ],
    );
  }

  Widget _list(AppLocalizations t, LibraryQuery query, double gutter) {
    if (_loading && _items.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
        children: [
          for (var i = 0; i < 4; i++) ...[
            Container(
              height: 86,
              decoration: BoxDecoration(
                color: JcfColors.sky100,
                borderRadius: BorderRadius.circular(JcfRadii.lg),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      );
    }
    if (_failed) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.learnLoadTeachingFailed,
            body: t.learnErrorBody,
            actionLabel: t.learnRetryLoad,
            onAction: _load,
          ),
        ],
      );
    }
    if (_items.isEmpty) {
      final filtered = query.kinds.isNotEmpty || query.sheetCount > 0;
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.search_off_rounded,
            title: filtered
                ? t.learnFiltersEmptyTitle
                : t.learnLibraryEmptyTitle,
            body: filtered ? t.learnFiltersEmptyBody : t.learnLibraryEmptyBody,
            actionLabel: filtered ? t.learnResetFilters : null,
            onAction: filtered
                ? () => _apply(query.cleared().copyWith(kinds: const {}))
                : null,
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
        itemCount: _items.length + (_loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              ),
            );
          }
          final teaching = _items[index];
          return TeachingRow(
            key: ValueKey('teaching-${teaching.id}'),
            teaching: teaching,
            onTap: () => context.push('/lessons/${teaching.slug}'),
          );
        },
      ),
    );
  }
}

bool _sameSet(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

/// The library on its own (design 5.2), from "See all", a course or
/// "See similar free teachings".
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    super.key,
    this.seriesSlug,
    this.title,
    this.topic,
    this.freeOnly = false,
  });

  final String? seriesSlug;
  final String? title;
  final String? topic;
  final bool freeOnly;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final series = seriesSlug;
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: (title == null || title!.isEmpty)
                  ? t.learnTabTeachings
                  : title!,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
              actions: [
                JcfIconButton(
                  icon: Icons.search_rounded,
                  tooltip: t.learnSearchTeachings,
                  onPressed: () => context.push('/lessons/search'),
                ),
              ],
            ),
            Expanded(
              child: LibraryView(
                // A course lists all its lessons in its own order.
                useLanguagePrefs: series == null,
                seed: LibraryQuery(
                  series: series,
                  sort: series == null
                      ? LibrarySort.newest
                      : LibrarySort.course,
                  topics: topic == null || topic!.isEmpty ? const {} : {topic!},
                  freeOnly: freeOnly,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
