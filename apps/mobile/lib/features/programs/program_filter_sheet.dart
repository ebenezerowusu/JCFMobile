import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show TextWithAction;
import 'program_discover_models.dart';
import 'program_widgets.dart';

/// The programme filters (design 7.4): type, centre, cost, dates and
/// "Only programmes I can join".
///
/// It edits a draft and hands it back only from "Show n programmes", so
/// dismissing it cancels. The count on the button is the server's, for
/// the draft as it stands.
class ProgramFilterSheet extends StatefulWidget {
  const ProgramFilterSheet({
    super.key,
    required this.initial,
    required this.facets,
    required this.count,
  });

  final ProgramQuery initial;
  final ProgramFacets facets;
  final Future<int> Function(ProgramQuery draft) count;

  /// The chosen filters, or null when dismissed.
  static Future<ProgramQuery?> show(
    BuildContext context, {
    required ProgramQuery initial,
    required ProgramFacets facets,
    required Future<int> Function(ProgramQuery draft) count,
  }) => showJcfSheet<ProgramQuery>(
    context: context,
    builder: (_) =>
        ProgramFilterSheet(initial: initial, facets: facets, count: count),
  );

  @override
  State<ProgramFilterSheet> createState() => _ProgramFilterSheetState();
}

class _ProgramFilterSheetState extends State<ProgramFilterSheet> {
  late ProgramQuery _draft = widget.initial;
  int? _count;
  Timer? _debounce;

  /// Drops an answer that arrives after a newer draft was asked about.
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

  void _recount({bool immediate = false}) {
    _debounce?.cancel();
    final ticket = ++_ticket;
    Future<void> run() async {
      try {
        final count = await widget.count(_draft);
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

  void _update(ProgramQuery next) {
    setState(() {
      _draft = next;
      _count = null;
    });
    _recount();
  }

  Set<String> _toggled(Set<String> current, String value) {
    final next = {...current};
    if (!next.remove(value)) next.add(value);
    return next;
  }

  Future<void> _pickDates() async {
    final range = await pickProgramDates(
      context,
      from: _draft.from,
      to: _draft.to,
    );
    if (range != null) {
      _update(_draft.copyWith(from: range.start, to: range.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final media = MediaQuery.of(context);
    final count = _count;
    final canClear = _draft.filterCount > 0;
    final cities = {
      for (final c in widget.facets.cities) c.value,
      ..._draft.cities,
    }.toList();
    final hasDates = _draft.from != null && _draft.to != null;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextWithAction(
              breakpoint: 260,
              text: Semantics(
                header: true,
                child: Text(t.progFiltersTitle, style: JcfText.h2),
              ),
              action: ProgramTextLink(
                key: const ValueKey('program-filter-clear'),
                label: t.progClearAll,
                onTap: canClear ? () => _update(_draft.cleared()) : null,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(top: 6, bottom: 8),
                children: [
                  _group(t.progFilterType, [
                    for (final type in programTypes)
                      JcfChip(
                        key: ValueKey('program-filter-type-$type'),
                        label: programTypeLabel(t, type),
                        selected: _draft.types.contains(type),
                        onTap: () => _update(
                          _draft.copyWith(types: _toggled(_draft.types, type)),
                        ),
                      ),
                    JcfChip(
                      key: const ValueKey('program-filter-online'),
                      label: t.progOnline,
                      selected: _draft.onlineOnly,
                      onTap: () => _update(
                        _draft.copyWith(
                          onlineOnly: !_draft.onlineOnly,
                          inPersonOnly: false,
                        ),
                      ),
                    ),
                  ]),
                  if (cities.isNotEmpty)
                    _group(t.progFilterCentre, [
                      for (final city in cities)
                        JcfChip(
                          key: ValueKey('program-filter-city-$city'),
                          label: city,
                          selected: _draft.cities.contains(city),
                          onTap: () => _update(
                            _draft.copyWith(
                              cities: _toggled(_draft.cities, city),
                            ),
                          ),
                        ),
                    ]),
                  _group(t.progFilterCost, [
                    for (final (cost, label) in [
                      (ProgramCost.any, t.progCostAny),
                      (ProgramCost.free, t.progFree),
                      (ProgramCost.paid, t.progCostPaid),
                    ])
                      JcfChip(
                        key: ValueKey('program-filter-cost-${cost.name}'),
                        label: label,
                        selected: _draft.cost == cost,
                        onTap: () => _update(_draft.copyWith(cost: cost)),
                      ),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.progFilterDates,
                          style: JcfText.small.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JcfColors.ink900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                button: true,
                                label:
                                    '${t.progFilterDates}, ${hasDates ? dateRangeLabel(context, _draft.from!, _draft.to!) : t.progAnyDates}',
                                excludeSemantics: true,
                                child: InkWell(
                                  key: const ValueKey('program-filter-dates'),
                                  onTap: _pickDates,
                                  borderRadius: BorderRadius.circular(
                                    JcfRadii.md,
                                  ),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minHeight: 50,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: JcfColors.white,
                                      borderRadius: BorderRadius.circular(
                                        JcfRadii.md,
                                      ),
                                      border: Border.all(color: JcfColors.line),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 18,
                                          color: JcfColors.ink500,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            hasDates
                                                ? dateRangeLabel(
                                                    context,
                                                    _draft.from!,
                                                    _draft.to!,
                                                  )
                                                : t.progAnyDates,
                                            style: JcfText.body.copyWith(
                                              color: JcfColors.ink900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (hasDates)
                              IconButton(
                                key: const ValueKey(
                                  'program-filter-dates-clear',
                                ),
                                tooltip: t.progClearDates,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => _update(
                                  _draft.copyWith(from: null, to: null),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    key: const ValueKey('program-filter-can-join'),
                    onTap: () => _update(
                      _draft.copyWith(eligibleOnly: !_draft.eligibleOnly),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: JcfSpacing.minTap,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.progFilterCanJoin,
                                  style: JcfText.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: JcfColors.ink900,
                                  ),
                                ),
                                Text(
                                  t.progFilterCanJoinNote,
                                  style: JcfText.meta,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          JcfSwitch(
                            value: _draft.eligibleOnly,
                            onChanged: (on) =>
                                _update(_draft.copyWith(eligibleOnly: on)),
                            semanticsLabel: t.progFilterCanJoin,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: JcfButton(
                key: const ValueKey('program-filter-apply'),
                label: count == null
                    ? t.progShowResults
                    : t.progShowPrograms(count),
                onPressed: count == 0
                    ? null
                    : () => Navigator.of(context).pop(_draft),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(String title, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: JcfText.small.copyWith(
            fontWeight: FontWeight.w700,
            color: JcfColors.ink900,
          ),
        ),
        const SizedBox(height: 2),
        Wrap(spacing: 8, children: chips),
      ],
    ),
  );
}
