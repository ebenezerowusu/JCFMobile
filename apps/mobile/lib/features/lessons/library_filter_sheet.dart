import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show TextWithAction;
import 'learn_widgets.dart';
import 'teaching_models.dart';

/// The library's filter sheet (design 5.4).
///
/// It edits a *draft* and hands it back only from "Show n teachings", so
/// half-made choices never reload the list behind it and dismissing the
/// sheet really does cancel. The count on the button is the server's,
/// for the draft as it stands.
class LibraryFilterSheet extends StatefulWidget {
  const LibraryFilterSheet({
    super.key,
    required this.initial,
    required this.facets,
    required this.count,
  });

  final LibraryQuery initial;
  final TeachingFacets facets;
  final Future<int> Function(LibraryQuery draft) count;

  /// The chosen filters, or null when dismissed.
  static Future<LibraryQuery?> show(
    BuildContext context, {
    required LibraryQuery initial,
    required TeachingFacets facets,
    required Future<int> Function(LibraryQuery draft) count,
  }) => showJcfSheet<LibraryQuery>(
    context: context,
    builder: (_) =>
        LibraryFilterSheet(initial: initial, facets: facets, count: count),
  );

  @override
  State<LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends State<LibraryFilterSheet> {
  late LibraryQuery _draft = widget.initial;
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

  void _update(LibraryQuery next) {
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final media = MediaQuery.of(context);
    final count = _count;
    final canClear = _draft.kinds.isNotEmpty || _draft.sheetCount > 0;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The title and "Clear all" side by side, or stacked when
            // large text would squeeze the title a letter per line.
            TextWithAction(
              breakpoint: 260,
              text: Semantics(
                header: true,
                child: Text(t.learnFilterSheetTitle, style: JcfText.h2),
              ),
              action: Semantics(
                button: true,
                enabled: canClear,
                label: t.learnFilterClear,
                excludeSemantics: true,
                child: InkWell(
                  onTap: canClear ? () => _update(_draft.cleared()) : null,
                  borderRadius: BorderRadius.circular(JcfRadii.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: JcfSpacing.minTap,
                      minWidth: JcfSpacing.minTap,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          t.learnFilterClear,
                          style: JcfText.link.copyWith(
                            fontSize: 14,
                            color: canClear ? null : JcfColors.ink400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(top: 6, bottom: 8),
                children: [
                  _group(t.learnFilterFormat, [
                    for (final kind in libraryKinds)
                      JcfChip(
                        label: teachingKindLabel(t, kind),
                        selected: _draft.kinds.contains(kind),
                        onTap: () => _update(
                          _draft.copyWith(kinds: _toggled(_draft.kinds, kind)),
                        ),
                      ),
                  ]),
                  if (widget.facets.topics.isNotEmpty)
                    _group(t.learnFilterTopic, [
                      for (final topic in widget.facets.topics)
                        JcfChip(
                          label: topic.label,
                          selected: _draft.topics.contains(topic.value),
                          onTap: () => _update(
                            _draft.copyWith(
                              topics: _toggled(_draft.topics, topic.value),
                            ),
                          ),
                        ),
                    ]),
                  // One language is no choice at all.
                  if (widget.facets.languages.length > 1)
                    _group(t.learnFilterLanguage, [
                      for (final language in widget.facets.languages)
                        JcfChip(
                          label: contentLanguageName(
                            t,
                            language.value,
                            language.label,
                          ),
                          selected: _draft.languages.contains(language.value),
                          onTap: () => _update(
                            _draft.copyWith(
                              languages: _toggled(
                                _draft.languages,
                                language.value,
                              ),
                            ),
                          ),
                        ),
                    ]),
                  _group(t.learnFilterLength, [
                    for (final (value, label) in [
                      ('short', t.learnLengthShort),
                      ('medium', t.learnLengthMedium),
                      ('long', t.learnLengthLong),
                    ])
                      JcfChip(
                        label: label,
                        selected: _draft.lengths.contains(value),
                        onTap: () => _update(
                          _draft.copyWith(
                            lengths: _toggled(_draft.lengths, value),
                          ),
                        ),
                      ),
                  ]),
                  // Only what is on the device (design 5.20).
                  InkWell(
                    key: const ValueKey('filter-downloaded'),
                    onTap: () => _update(
                      _draft.copyWith(downloadedOnly: !_draft.downloadedOnly),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.learnFilterDownloaded,
                                style: JcfText.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: JcfColors.ink900,
                                ),
                              ),
                              Text(
                                t.learnFilterDownloadedNote,
                                style: JcfText.meta,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        JcfSwitch(
                          value: _draft.downloadedOnly,
                          onChanged: (on) =>
                              _update(_draft.copyWith(downloadedOnly: on)),
                          semanticsLabel: t.learnFilterDownloaded,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: JcfButton(
                label: count == null
                    ? t.learnShowResults
                    : t.learnShowTeachings(count),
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
