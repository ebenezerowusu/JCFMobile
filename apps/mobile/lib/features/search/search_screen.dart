import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart'
    show IconBadge, TileGrid, homeGutter, textScaleOf;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'search_repository.dart';

/// The categories, in the order of the browse grid and the result chips.
/// The first four are always chips (design 4.13); the rest join them only
/// when a search finds something of theirs.
/// No programmes: JIVA has none to search yet (D-364).
const searchCategories = [
  'teachings',
  'practices',
  'events',
  'centres',
  'announcements',
];

const _alwaysShown = {'teachings', 'practices', 'events'};

/// Icon and tone of a category (or of a result's kind).
(IconData, JcfTone) searchCategoryLook(String category) => switch (category) {
  'teachings' => (Icons.menu_book_rounded, JcfTone.blue),
  'practices' => (Icons.spa_rounded, JcfTone.green),
  'programmes' => (Icons.layers_rounded, JcfTone.orange),
  'events' => (Icons.calendar_month_rounded, JcfTone.purple),
  'centres' => (Icons.location_on_rounded, JcfTone.teal),
  _ => (Icons.campaign_rounded, JcfTone.green),
};

String searchCategoryLabel(AppLocalizations t, String category) =>
    switch (category) {
      'teachings' => t.categoryTeachings,
      'practices' => t.categoryPractices,
      'programmes' => t.categoryProgrammes,
      'events' => t.categoryEvents,
      'centres' => t.categoryCentres,
      _ => t.announcementsTitle,
    };

/// Global search (designs 4.12 and 4.13): recent searches, categories and
/// popular searches while nothing is typed; results with counted filter
/// chips once something is.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _filter = 'all';

  /// A category opened from "Browse by category", listed without a query.
  String? _category;
  List<SearchResult>? _results;
  List<String> _recent = const [];
  bool _loading = false;
  bool _failed = false;

  bool get _showResults => _query.length >= 2 || _category != null;

  @override
  void initState() {
    super.initState();
    ref.read(recentSearchStoreProvider).load().then((items) {
      if (mounted) setState(() => _recent = items);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _run(value));
  }

  Future<void> _run(String value) async {
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _query = query;
        if (_category == null) _results = null;
        _loading = false;
        _failed = false;
      });
      if (_category != null) await _fetch();
      return;
    }
    // Typing leaves a category: the search spans everything again, with
    // the chip still choosing what is shown.
    setState(() {
      _query = query;
      _category = null;
    });
    await _fetch();
  }

  Future<void> _fetch() async {
    final query = _query;
    final category = _category;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await ref
          .read(searchRepositoryProvider)
          .search(query.length >= 2 ? query : '', kind: category);
      final recent = query.length >= 2
          ? await ref.read(recentSearchStoreProvider).add(query)
          : _recent;
      if (!mounted || _query != query || _category != category) return;
      setState(() {
        _results = results;
        _recent = recent;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _search(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    _run(term);
  }

  void _openCategory(String category) {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _category = category;
      _filter = category;
      _results = null;
    });
    _fetch();
  }

  void _backToBrowse() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _category = null;
      _filter = 'all';
      _results = null;
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: _showResults
            ? _buildResults(t, gutter)
            : _buildBrowse(t, gutter),
      ),
    );
  }

  Widget _field(AppLocalizations t, {required bool autofocus}) => SearchField(
    controller: _controller,
    hint: t.searchHint,
    label: t.searchJcfTitle,
    clearLabel: t.clearLabel,
    autofocus: autofocus,
    onChanged: (value) {
      setState(() {});
      _onChanged(value);
    },
    onSubmitted: _run,
    onClear: () {
      _controller.clear();
      _run('');
    },
  );

  // --- Browse (4.12) --------------------------------------------------

  Widget _buildBrowse(AppLocalizations t, double gutter) {
    final popular =
        ref.watch(popularSearchesProvider).asData?.value ?? const [];
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
      children: [
        Semantics(
          header: true,
          child: Text(t.searchJcfTitle, style: JcfText.h1),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _field(t, autofocus: true)),
            const SizedBox(width: 6),
            _LinkButton(
              label: t.searchCancel,
              onTap: () =>
                  context.canPop() ? context.pop() : context.go('/home'),
            ),
          ],
        ),
        if (_recent.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHead(
            title: t.recentSearches,
            action: _LinkButton(
              label: t.clearLabel,
              onTap: () async {
                await ref.read(recentSearchStoreProvider).clear();
                setState(() => _recent = const []);
              },
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              for (final term in _recent.take(6))
                JcfChip(
                  label: term,
                  icon: Icons.schedule_rounded,
                  onTap: () => _search(term),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        _SectionHead(title: t.browseByCategory),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) => TileGrid(
            columns: constraints.maxWidth / textScaleOf(context) < 300 ? 2 : 3,
            runSpacing: 8,
            children: [
              for (final category in searchCategories)
                CategoryTile(
                  category: category,
                  label: searchCategoryLabel(t, category),
                  onTap: () => _openCategory(category),
                ),
            ],
          ),
        ),
        if (popular.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHead(title: t.popularSearches),
          const SizedBox(height: 10),
          JcfCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < popular.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: JcfColors.line),
                  _PopularRow(
                    rank: i + 1,
                    term: popular[i],
                    onTap: () => _search(popular[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  // --- Results (4.13) -------------------------------------------------

  Widget _buildResults(AppLocalizations t, double gutter) {
    final all = _results ?? const <SearchResult>[];
    final counts = <String, int>{
      for (final category in searchCategories)
        category: all.where((r) => r.category == category).length,
    };
    final chips = [
      'all',
      for (final category in searchCategories)
        if (_alwaysShown.contains(category) ||
            counts[category]! > 0 ||
            category == _filter)
          category,
    ];
    final visible = _filter == 'all'
        ? all
        : all.where((r) => r.category == _filter).toList();
    final summary = _query.length >= 2
        ? t.resultsFor(visible.length, _query)
        : t.searchResultsCount(visible.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(gutter - 8, 8, gutter, 0),
          child: Row(
            children: [
              JcfIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onPressed: _backToBrowse,
              ),
              const SizedBox(width: 6),
              Expanded(child: _field(t, autofocus: false)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: JcfSpacing.minTap,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: chips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final key = chips[i];
              final label = key == 'all'
                  ? t.filterAll
                  : searchCategoryLabel(t, key);
              final count = key == 'all' ? all.length : counts[key]!;
              return Semantics(
                button: true,
                selected: key == _filter,
                label: t.searchFilterSemantics(label, count),
                excludeSemantics: true,
                child: JcfChip(
                  label: t.searchFilterCount(label, count),
                  selected: key == _filter,
                  onTap: () => setState(() => _filter = key),
                ),
              );
            },
          ),
        ),
        if (!(_loading && _results == null) && !_failed)
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(summary, style: JcfText.meta),
            ),
          ),
        Expanded(child: _resultList(t, visible, gutter)),
      ],
    );
  }

  Widget _resultList(
    AppLocalizations t,
    List<SearchResult> visible,
    double gutter,
  ) {
    if (_loading && _results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.genericError,
            body: t.learnErrorBody,
            actionLabel: t.learnRetry,
            onAction: _fetch,
          ),
        ],
      );
    }
    if (visible.isEmpty) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.search_off_rounded,
            title: _query.length >= 2
                ? t.noResults(_query)
                : t.searchCategoryEmpty,
            body: '',
          ),
        ],
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(gutter - 4, 10, gutter - 4, 24),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => SearchResultCard(result: visible[i]),
    );
  }
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// The pill search field (4.12/4.13).
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.label,
    required this.clearLabel,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final String label;
  final String clearLabel;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    const pill = BorderRadius.all(Radius.circular(JcfRadii.pill));
    return Semantics(
      textField: true,
      label: label,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: JcfText.body.copyWith(fontSize: 16, color: JcfColors.ink900),
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          hintStyle: JcfText.body.copyWith(color: JcfColors.ink400),
          prefixIcon: const Icon(Icons.search_rounded, color: JcfColors.ink400),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: clearLabel,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: JcfColors.ink400,
                    size: 20,
                  ),
                  onPressed: onClear,
                ),
          filled: true,
          fillColor: JcfColors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: const OutlineInputBorder(
            borderRadius: pill,
            borderSide: BorderSide(color: JcfColors.line),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: pill,
            borderSide: BorderSide(color: JcfColors.line),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: pill,
            borderSide: BorderSide(color: JcfColors.blue600, width: 1.6),
          ),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: JcfText.h3.copyWith(fontSize: 18)),
        ),
      ),
      ?action,
    ],
  );
}

/// A text link with a 48-pixel target ("Cancel", "Clear").
class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: JcfSpacing.minTap,
          minWidth: JcfSpacing.minTap,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(
            widthFactor: 1,
            child: Text(label, style: JcfText.link.copyWith(fontSize: 14)),
          ),
        ),
      ),
    ),
  );
}

/// A "Browse by category" tile: tinted, icon above the name.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.label,
    required this.onTap,
  });

  final String category;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = searchCategoryLook(category);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: tone.surface,
        borderRadius: BorderRadius.circular(JcfRadii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(JcfRadii.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 88),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 26, color: tone.accent),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: JcfText.small.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: JcfColors.ink900,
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

class _PopularRow extends StatelessWidget {
  const _PopularRow({
    required this.rank,
    required this.term,
    required this.onTap,
  });

  final int rank;
  final String term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$rank. $term',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: JcfColors.sky100,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  NumberFormat.decimalPattern(
                    Localizations.localeOf(context).toString(),
                  ).format(rank),
                  textScaler: TextScaler.noScaling,
                  style: JcfText.meta.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: JcfColors.blue800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Shown as people typed it; never re-cased here.
              Expanded(
                child: Text(
                  term,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: JcfColors.ink900,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: JcfColors.ink400,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// One search result (4.13): a tinted kind tile, an eyebrow such as
/// "TEACHING · VIDEO", the title, one meta line, and a "Students" lock
/// badge on anything the reader cannot open yet.
class SearchResultCard extends StatelessWidget {
  const SearchResultCard({super.key, required this.result});

  final SearchResult result;

  String _eyebrow(AppLocalizations t) => switch (result.kind) {
    'video' || 'audio' || 'written' => t.searchEyebrow(
      t.searchKindTeaching,
      result.locked || result.audience == 'students'
          ? t.searchPrivate
          : switch (result.kind) {
              'audio' => t.kindAudio,
              'written' => t.learnTypeWritten,
              _ => t.kindVideo,
            },
    ),
    'course' => t.courseEyebrowPlain,
    'practice' => t.kindPractice,
    'programme' => t.kindProgramme,
    'event' => t.kindEvent,
    'centre' => t.kindCentre,
    _ => t.kindAnnouncement,
  };

  String _meta(BuildContext context, AppLocalizations t) {
    final locale = Localizations.localeOf(context).toString();
    final date = result.date == null ? null : DateTime.tryParse(result.date!);
    final parts = <String>[];
    switch (result.kind) {
      case 'video' || 'audio' || 'written':
        final seconds = result.durationSeconds ?? 0;
        if (seconds > 0) parts.add(t.minutesShort((seconds / 60).ceil()));
        if (result.subtitle.isNotEmpty) parts.add(result.subtitle);
      case 'practice':
        return t.practiceMetaLine(
          result.minutes ?? 0,
          result.isFree ? t.activitiesFree : t.guidedAudio,
        );
      case 'event':
        if (date != null) {
          final local = date.toLocal();
          parts
            ..add(DateFormat.MMMEd(locale).format(local))
            ..add(DateFormat.jm(locale).format(local));
        }
        if (result.subtitle.isNotEmpty) parts.add(result.subtitle);
      case 'centre':
        if (result.subtitle.isNotEmpty) parts.add(result.subtitle);
      default:
        if (date != null) parts.add(DateFormat.yMMMd(locale).format(date));
        if (result.subtitle.isNotEmpty) parts.add(result.subtitle);
    }
    return parts.join(' · ');
  }

  void _open(BuildContext context) {
    switch (result.kind) {
      case 'video' || 'audio' || 'written':
        if (result.slug != null) context.push('/lessons/${result.slug}');
      case 'course':
        if (result.slug != null) context.push('/lessons/series/${result.slug}');
      case 'practice':
        context.go('/practice');
      case 'programme':
        if (result.slug != null) context.push('/programs/${result.slug}');
      case 'event':
        // The event's own detail, not the whole schedule.
        context.push(
          result.id == null ? '/activities' : '/activities/${result.id}',
        );
      case 'announcement':
        context.push(
          result.id == null ? '/announcements' : '/announcements/${result.id}',
        );
      case 'centre':
        showJcfSheet<void>(
          context: context,
          builder: (_) => SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.title, style: JcfText.h2),
                  const SizedBox(height: 4),
                  Text(result.subtitle, style: JcfText.meta),
                  const SizedBox(height: 12),
                  Text(result.description, style: JcfText.body),
                ],
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (icon, tone) = searchCategoryLook(result.category);
    final eyebrow = _eyebrow(t);
    final meta = _meta(context, t);
    final lock = IconBadge(
      label: t.chipStudents,
      icon: Icons.lock_rounded,
      tone: JcfTone.blue,
    );

    return Semantics(
      button: true,
      label: [
        eyebrow,
        result.title,
        if (meta.isNotEmpty) meta,
        if (result.locked) '${t.learnStatusLocked}, ${t.chipStudents}',
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: () => _open(context),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth / textScaleOf(context) < 280;
            return Row(
              children: [
                JcfIconTile(icon: icon, tone: tone, size: 52, rounded: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow.toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          fontSize: 10,
                          letterSpacing: 1.2,
                          color: tone.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        result.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.title,
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          meta,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.meta,
                        ),
                      ],
                      if (result.locked && narrow) ...[
                        const SizedBox(height: 6),
                        lock,
                      ],
                    ],
                  ),
                ),
                if (result.locked && !narrow) ...[
                  const SizedBox(width: 8),
                  lock,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
