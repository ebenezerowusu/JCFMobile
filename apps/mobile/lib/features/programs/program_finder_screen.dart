import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'program_discover_models.dart';
import 'program_widgets.dart';
import 'programs_repository.dart';

enum FinderWhen { any, thisMonth, next3Months, picked }

/// The programme finder (design 7.2): three plain questions — what,
/// where, when — instead of a wall of filters. The button shows the
/// server's count and opens the list (7.5) with the answers.
class ProgramFinderScreen extends ConsumerStatefulWidget {
  const ProgramFinderScreen({super.key, this.today});

  /// For tests: the day "this month" counts from.
  final DateTime? today;

  @override
  ConsumerState<ProgramFinderScreen> createState() =>
      _ProgramFinderScreenState();
}

class _ProgramFinderScreenState extends ConsumerState<ProgramFinderScreen> {
  String? _type;
  String? _city;
  bool _includeOnline = true;
  FinderWhen _when = FinderWhen.any;
  DateTimeRange? _picked;

  int? _count;
  Timer? _debounce;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    _recount(immediate: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  DateTime get _today {
    final now = widget.today ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  ProgramQuery get _query {
    final today = _today;
    final (from, to) = switch (_when) {
      FinderWhen.any => (null, null),
      FinderWhen.thisMonth => (today, DateTime(today.year, today.month + 1, 0)),
      FinderWhen.next3Months => (
        today,
        DateTime(today.year, today.month + 3, today.day),
      ),
      FinderWhen.picked => (_picked?.start, _picked?.end),
    };
    return ProgramQuery(
      types: {?_type},
      cities: {?_city},
      includeOnline: _city != null && _includeOnline,
      // Online unticked: in-person programmes only.
      inPersonOnly: !_includeOnline,
      from: from,
      to: to,
    );
  }

  void _recount({bool immediate = false}) {
    _debounce?.cancel();
    final ticket = ++_ticket;
    final query = _query;
    Future<void> run() async {
      try {
        final count = await ref.read(programsRepositoryProvider).count(query);
        if (mounted && ticket == _ticket) setState(() => _count = count);
      } catch (_) {
        if (mounted && ticket == _ticket) setState(() => _count = null);
      }
    }

    if (immediate) {
      run();
    } else {
      _debounce = Timer(const Duration(milliseconds: 250), run);
    }
  }

  void _set(VoidCallback change) {
    setState(() {
      change();
      _count = null;
    });
    _recount();
  }

  Future<void> _pickDates() async {
    final range = await pickProgramDates(
      context,
      from: _picked?.start,
      to: _picked?.end,
    );
    if (range != null) {
      _set(() {
        _picked = range;
        _when = FinderWhen.picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final facets = ref.watch(programFacetsProvider).asData?.value;
    final cities = facets?.cities ?? const <ProgramFacet>[];
    final count = _count;

    final types = <(String?, String, IconData, JcfTone)>[
      for (final type in programTypes)
        (
          type,
          programTypeLabel(t, type),
          programTypeLook(type).$1,
          programTypeLook(type).$2,
        ),
      (null, t.progFinderNotSure, Icons.help_outline_rounded, JcfTone.teal),
    ];

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.close_rounded,
                    tooltip: t.closeLabel,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/programs'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.progFinderTooltip, style: JcfText.h2),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 16),
                children: [
                  _Question(t.progFinderWhat),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 300;
                      final width = wide
                          ? (constraints.maxWidth - 10) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final (type, label, icon, tone) in types)
                            SizedBox(
                              width: width,
                              child: _TypeTile(
                                key: ValueKey('finder-type-${type ?? 'any'}'),
                                label: label,
                                icon: icon,
                                tone: tone,
                                selected: _type == type,
                                onTap: () => _set(() => _type = type),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _Question(t.progFinderWhere),
                  Wrap(
                    spacing: 8,
                    children: [
                      JcfChip(
                        key: const ValueKey('finder-city-any'),
                        label: t.progFinderAnywhere,
                        selected: _city == null,
                        onTap: () => _set(() => _city = null),
                      ),
                      for (final c in cities)
                        JcfChip(
                          key: ValueKey('finder-city-${c.value}'),
                          label: c.value,
                          icon: Icons.place_rounded,
                          selected: _city == c.value,
                          onTap: () => _set(() => _city = c.value),
                        ),
                    ],
                  ),
                  InkWell(
                    key: const ValueKey('finder-include-online'),
                    onTap: () => _set(() => _includeOnline = !_includeOnline),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: JcfSpacing.minTap,
                      ),
                      child: Row(
                        children: [
                          ExcludeSemantics(
                            child: Checkbox(
                              value: _includeOnline,
                              onChanged: (v) =>
                                  _set(() => _includeOnline = v ?? false),
                            ),
                          ),
                          Expanded(
                            child: Semantics(
                              checked: _includeOnline,
                              child: Text(
                                t.progFinderIncludeOnline,
                                style: JcfText.body.copyWith(
                                  color: JcfColors.ink900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _Question(t.progFinderWhen),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (value, label) in [
                        (FinderWhen.any, t.progWhenAny),
                        (FinderWhen.thisMonth, t.progWhenThisMonth),
                        (FinderWhen.next3Months, t.progWhenNext3Months),
                      ])
                        JcfChip(
                          key: ValueKey('finder-when-${value.name}'),
                          label: label,
                          selected: _when == value,
                          onTap: () => _set(() => _when = value),
                        ),
                      JcfChip(
                        key: const ValueKey('finder-when-picked'),
                        label: _when == FinderWhen.picked && _picked != null
                            ? dateRangeLabel(
                                context,
                                _picked!.start,
                                _picked!.end,
                              )
                            : t.progWhenPickDates,
                        icon: Icons.calendar_today_rounded,
                        selected: _when == FinderWhen.picked,
                        onTap: _pickDates,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
              child: Semantics(
                liveRegion: true,
                child: JcfButton(
                  key: const ValueKey('finder-show'),
                  label: count == null
                      ? t.progShowResults
                      : t.progShowPrograms(count),
                  onPressed: count == 0
                      ? null
                      : () => context.push(_query.route),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(header: true, child: Text(text, style: JcfText.h3)),
  );
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final JcfTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: JcfColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? JcfColors.blue600 : const Color(0xFFDCE6F7),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                JcfIconTile(icon: icon, tone: tone, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: JcfText.title.copyWith(fontSize: 14),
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
