import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart' show HighlightedText;
import '../search/search_screen.dart' show SearchField;
import 'program_discover_models.dart';
import 'program_widgets.dart';
import 'programs_repository.dart';

/// The Programs tab's own recent searches, on the device only.
class ProgramRecentSearches {
  static const _key = 'programs.recent_searches';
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

final programRecentSearchesProvider = Provider<ProgramRecentSearches>(
  (ref) => ProgramRecentSearches(),
);

/// Programme search (design 7.3): name, summary, venue, place and centre,
/// with the match marked in the title. Recent searches before typing.
class ProgramSearchScreen extends ConsumerStatefulWidget {
  const ProgramSearchScreen({super.key});

  @override
  ConsumerState<ProgramSearchScreen> createState() =>
      _ProgramSearchScreenState();
}

class _ProgramSearchScreenState extends ConsumerState<ProgramSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  Paginated<Program>? _results;
  List<String> _recent = const [];
  bool _failed = false;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    ref.read(programRecentSearchesProvider).load().then((items) {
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
        _failed = false;
      });
      return;
    }
    final ticket = ++_ticket;
    setState(() {
      _query = query;
      _results = null;
      _failed = false;
    });
    try {
      final page = await ref
          .read(programsRepositoryProvider)
          .list(ProgramQuery(search: query));
      if (!mounted || ticket != _ticket) return;
      setState(() => _results = page);
      if (remember) _remember(query);
    } catch (_) {
      if (!mounted || ticket != _ticket) return;
      setState(() => _failed = true);
    }
  }

  Future<void> _remember(String query) async {
    try {
      final recent = await ref.read(programRecentSearchesProvider).add(query);
      if (mounted) setState(() => _recent = recent);
    } catch (_) {}
  }

  void _search(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _run(term, remember: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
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
                      hint: t.progSearchTooltip,
                      label: t.progSearchTooltip,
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
                  ProgramTextLink(
                    label: t.searchCancel,
                    onTap: () => context.canPop()
                        ? context.pop()
                        : context.go('/programs'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _query.length < 2 ? _browse(t, gutter) : _list(t, gutter),
            ),
          ],
        ),
      ),
    );
  }

  Widget _browse(AppLocalizations t, double gutter) => ListView(
    padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
    children: [
      Text(t.progSearchPrompt, style: JcfText.small),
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
            ProgramTextLink(
              key: const ValueKey('program-search-clear-recent'),
              label: t.clearLabel,
              onTap: () async {
                await ref.read(programRecentSearchesProvider).clear();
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
                key: ValueKey('program-recent-$term'),
                label: term,
                icon: Icons.schedule_rounded,
                onTap: () => _search(term),
              ),
          ],
        ),
      ],
    ],
  );

  Widget _list(AppLocalizations t, double gutter) {
    final page = _results;
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter - 4, 0, gutter - 4, 24),
      children: [
        if (_failed)
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.genericError,
            body: t.learnErrorBody,
            actionLabel: t.learnRetryLoad,
            onAction: () => _run(_query),
          )
        else if (page == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (page.results.isEmpty)
          LearningPlaceholder(
            key: const ValueKey('program-search-empty'),
            icon: Icons.search_off_rounded,
            title: t.noResults(_query),
            body: t.progSearchEmptyBody,
            actionLabel: t.progFinderTooltip,
            onAction: () => context.push(programFinderRoute),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
            child: Semantics(
              liveRegion: true,
              child: Text(
                t.progCount(page.count),
                key: const ValueKey('program-search-count'),
                style: JcfText.meta,
              ),
            ),
          ),
          for (final p in page.results) ...[
            ProgramRow(
              program: p,
              onOpen: () => _remember(_query),
              title: HighlightedText(
                text: p.title,
                query: _query,
                maxLines: 2,
                style: JcfText.title.copyWith(fontSize: 15),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}
