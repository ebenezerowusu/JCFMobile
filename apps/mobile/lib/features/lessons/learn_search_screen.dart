import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../search/search_repository.dart' show popularSearchesProvider;
import '../search/search_screen.dart' show SearchField;
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'teaching_models.dart';

/// Learn's own recent searches, on the device only and apart from the
/// global search's.
class LearnRecentSearches {
  static const _key = 'learn.recent_searches';
  static const _max = 8;

  Future<List<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> add(String term) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_key) ?? [];
    items.removeWhere((t) => t.toLowerCase() == term.toLowerCase());
    items.insert(0, term);
    final capped = items.take(_max).toList();
    await prefs.setStringList(_key, capped);
    return capped;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final learnRecentSearchesProvider = Provider<LearnRecentSearches>(
  (ref) => LearnRecentSearches(),
);

/// Teaching search (design 5.3): titles, topics and speakers, with the
/// match in bold. Suggestions come from the reader's recent and the
/// community's popular searches.
///
/// Locked teachings show only to readers who have a path to them: the
/// server leaves them out for a guest, and this screen drops any that
/// still arrive while signed out.
class LearnSearchScreen extends ConsumerStatefulWidget {
  const LearnSearchScreen({super.key});

  @override
  ConsumerState<LearnSearchScreen> createState() => _LearnSearchScreenState();
}

class _LearnSearchScreenState extends ConsumerState<LearnSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<Teaching>? _results;
  int _count = 0;
  List<String> _recent = const [];
  bool _loading = false;
  bool _failed = false;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    ref.read(learnRecentSearchesProvider).load().then((items) {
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
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _run(value));
  }

  Future<void> _run(String value, {bool remember = false}) async {
    final query = value.trim();
    _debounce?.cancel();
    if (query.length < 2) {
      setState(() {
        _query = query;
        _results = null;
        _loading = false;
        _failed = false;
      });
      return;
    }
    final ticket = ++_ticket;
    setState(() {
      _query = query;
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(lessonsRepositoryProvider)
          .library(LibraryQuery(search: query));
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _results = page.results;
        _count = page.count;
        _loading = false;
      });
      if (remember) _remember(query);
    } catch (_) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _remember(String query) async {
    try {
      final recent = await ref.read(learnRecentSearchesProvider).add(query);
      if (mounted) setState(() => _recent = recent);
    } catch (_) {}
  }

  void _search(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _run(term, remember: true);
  }

  void _open(Teaching teaching) {
    if (_query.length >= 2) _remember(_query);
    context.push('/lessons/${teaching.slug}');
  }

  /// Earlier and popular terms that continue what is typed.
  List<String> _suggestions(List<String> popular) {
    final typed = _controller.text.trim().toLowerCase();
    if (typed.length < 2) return const [];
    final seen = <String>{};
    return [
      for (final term in [..._recent, ...popular])
        if (term.toLowerCase().startsWith(typed) &&
            term.toLowerCase() != typed &&
            seen.add(term.toLowerCase()))
          term,
    ].take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final popular =
        ref.watch(popularSearchesProvider).asData?.value ?? const <String>[];

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(gutter - 4, 10, gutter - 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _controller,
                      hint: t.learnSearchTeachings,
                      label: t.learnSearchTeachings,
                      clearLabel: t.clearLabel,
                      autofocus: true,
                      onChanged: _onChanged,
                      onSubmitted: (value) => _run(value, remember: true),
                      onClear: () {
                        _controller.clear();
                        _run('');
                      },
                    ),
                  ),
                  const SizedBox(width: 4),
                  _TextLink(
                    label: t.searchCancel,
                    onTap: () => context.canPop()
                        ? context.pop()
                        : context.go('/lessons'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _query.length < 2
                  ? _browse(t, gutter, popular)
                  : _resultsList(t, gutter, popular),
            ),
          ],
        ),
      ),
    );
  }

  Widget _browse(AppLocalizations t, double gutter, List<String> popular) {
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
      children: [
        Text(t.learnSearchPrompt, style: JcfText.small),
        if (_recent.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(t.recentSearches, style: JcfText.h3),
                ),
              ),
              _TextLink(
                label: t.clearLabel,
                onTap: () async {
                  await ref.read(learnRecentSearchesProvider).clear();
                  if (mounted) setState(() => _recent = const []);
                },
              ),
            ],
          ),
          Wrap(
            spacing: 8,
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
        if (popular.isNotEmpty) ...[
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: Text(t.popularSearches, style: JcfText.h3),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final term in popular)
                JcfChip(
                  label: term,
                  icon: Icons.trending_up_rounded,
                  onTap: () => _search(term),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _resultsList(AppLocalizations t, double gutter, List<String> popular) {
    final suggestions = _suggestions(popular);
    // Locked rows only for a reader with a path to them (signed in).
    final signedIn = ref.watch(isLoggedInProvider);
    final all = _results;
    final results = all == null || signedIn
        ? all
        : all.where((t) => !t.isLocked).toList();
    final count = all == null || results == null
        ? 0
        : _count - (all.length - results.length);
    final typed = _controller.text.trim();
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter - 4, 0, gutter - 4, 24),
      children: [
        for (final term in suggestions)
          Semantics(
            button: true,
            label: term,
            excludeSemantics: true,
            child: InkWell(
              onTap: () => _search(term),
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: JcfColors.ink400,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: term.substring(
                                  0,
                                  typed.length.clamp(0, term.length),
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: term.substring(
                                  typed.length.clamp(0, term.length),
                                ),
                              ),
                            ],
                          ),
                          style: JcfText.body.copyWith(color: JcfColors.ink900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (suggestions.isNotEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: JcfColors.line),
          ),
        if (_failed)
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.genericError,
            body: t.learnErrorBody,
            actionLabel: t.learnRetryLoad,
            onAction: () => _run(_query),
          )
        else if (results == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (results.isEmpty)
          LearningPlaceholder(
            icon: Icons.search_off_rounded,
            title: t.noResults(_query),
            body: '',
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
            child: Semantics(
              liveRegion: true,
              child: Text(
                t.learnSearchResultsEyebrow(count).toUpperCase(),
                style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
              ),
            ),
          ),
          for (final teaching in results) ...[
            _SearchRow(
              key: ValueKey('search-${teaching.id}'),
              teaching: teaching,
              query: _query,
              onTap: () => _open(teaching),
            ),
            const SizedBox(height: 10),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ],
    );
  }
}

/// A result (design 5.3): a tinted format tile, the title with the match
/// highlighted, and "Audio · 14 min · Dr. Baffour Jan".
class _SearchRow extends StatelessWidget {
  const _SearchRow({
    super.key,
    required this.teaching,
    required this.query,
    required this.onTap,
  });

  final Teaching teaching;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (icon, tone) = teachingKindLook(teaching.effectiveKind);
    final meta = teachingMeta(t, teaching, duration: true, language: false);
    final locked = teaching.isLocked;
    return Semantics(
      button: true,
      label: [
        teaching.topic,
        meta,
        if (locked)
          '${t.learnStatusLocked}, ${t.learnLockedPath(teaching.pathName)}',
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 44, rounded: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightedText(
                    text: teaching.topic,
                    query: query,
                    maxLines: 2,
                    style: JcfText.title,
                  ),
                  const SizedBox(height: 2),
                  Text(meta, style: JcfText.meta),
                  if (locked && teaching.pathName.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    LockLine(path: teaching.pathName),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onTap});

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
