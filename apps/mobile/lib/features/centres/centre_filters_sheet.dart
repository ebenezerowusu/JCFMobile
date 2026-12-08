import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'centre_finder_controller.dart' show kindLabel;
import 'centre_models.dart';

/// Centre filters (design 14.4): country, kind of place, meeting days,
/// wheelchair access and a children's programme — only facts JCF records
/// for every centre (D-46). "Show N centres" counts before closing.
Future<CentreFilters?> showCentreFiltersSheet(
  BuildContext context, {
  required CentreList list,
  required CentreFilters initial,
  required String query,
}) => showJcfSheet<CentreFilters>(
  context: context,
  builder: (_) => _FiltersSheet(list: list, initial: initial, query: query),
);

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({
    required this.list,
    required this.initial,
    required this.query,
  });

  final CentreList list;
  final CentreFilters initial;
  final String query;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late CentreFilters _f = widget.initial;

  int get _count => widget.list.centres
      .where((c) => _f.matches(c) && centreMatches(c, widget.query))
      .length;

  Widget _group(String label, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: JcfText.title.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final kinds = {for (final c in widget.list.centres) c.kind};
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(t.centresFiltersTitle, style: JcfText.h2),
                  ),
                ),
                TextButton(
                  key: const ValueKey('filters-clear'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => setState(() => _f = const CentreFilters()),
                  child: Text(t.centresClear, style: JcfText.link),
                ),
              ],
            ),
            if (widget.list.countries.length > 1)
              _group(t.centresCountry, [
                for (final country in widget.list.countries)
                  JcfChip(
                    label: country,
                    selected: _f.country == country,
                    onTap: () => setState(
                      () => _f = _f.copyWith(
                        country: () => _f.country == country ? null : country,
                      ),
                    ),
                  ),
              ]),
            _group(t.centresKindLabel, [
              for (final kind in centreKinds)
                if (kinds.contains(kind) || _f.kind == kind)
                  JcfChip(
                    label: kindLabel(t, kind),
                    selected: _f.kind == kind,
                    onTap: () => setState(
                      () => _f = _f.copyWith(
                        kind: () => _f.kind == kind ? null : kind,
                      ),
                    ),
                  ),
            ]),
            _group(t.centresMeetsOn, [
              for (final (key, label) in [
                ('weekdays', t.centresWeekdays),
                ('saturday', t.centresSaturday),
                ('sunday', t.centresSunday),
              ])
                JcfChip(
                  key: ValueKey('meets-$key'),
                  label: label,
                  selected: _f.meets == key,
                  onTap: () => setState(
                    () => _f = _f.copyWith(
                      meets: () => _f.meets == key ? null : key,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 14),
            JcfCard(
              flat: true,
              padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 4, 2),
              child: Column(
                children: [
                  for (final (key, label, value) in [
                    ('wheelchair', t.centresWheelchair, _f.wheelchair),
                    ('children', t.centresChildren, _f.children),
                  ])
                    Row(
                      children: [
                        Expanded(child: Text(label, style: JcfText.body)),
                        JcfSwitch(
                          key: ValueKey('filter-$key'),
                          value: value,
                          semanticsLabel: label,
                          onChanged: (v) => setState(
                            () => _f = key == 'wheelchair'
                                ? _f.copyWith(wheelchair: v)
                                : _f.copyWith(children: v),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            JcfButton(
              key: const ValueKey('filters-apply'),
              label: t.centresShowCount(_count),
              onPressed: () => Navigator.of(context).pop(_f),
            ),
          ],
        ),
      ),
    );
  }
}
