import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'practice_complete_screen.dart'
    show PracticeMoodPicker, PracticeNoteField, practiceNoteMax;
import 'practice_repository.dart';
import 'practice_tracking.dart';
import 'practice_tracking_widgets.dart';

/// How long a deleted session can be brought back.
const practiceUndoWindow = Duration(seconds: 5);

/// Practice history (design 6.17): every session, newest first, grouped
/// by month with each month's days and time, filtered by kind. A tap
/// opens the session to change its mood and private note or delete it
/// (D-163) — a delete can be undone for a few seconds before it is sent.
class PracticeHistoryScreen extends ConsumerStatefulWidget {
  const PracticeHistoryScreen({super.key});

  @override
  ConsumerState<PracticeHistoryScreen> createState() =>
      _PracticeHistoryScreenState();
}

class _PracticeHistoryScreenState extends ConsumerState<PracticeHistoryScreen> {
  PracticeLogKind? _kind;
  final _entries = <PracticeLogEntry>[];
  final _months = <String, PracticeMonthTotals>{};
  final _hidden = <String>{};
  int _page = 0;
  bool _hasNext = false;
  bool _loading = false;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() {
    _generation++;
    _entries.clear();
    _months.clear();
    _page = 0;
    _hasNext = false;
    return _loadMore();
  }

  Future<void> _loadMore() async {
    final generation = _generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(practiceTrackingRepositoryProvider)
          .history(kind: _kind, page: _page + 1);
      if (!mounted || generation != _generation) return;
      setState(() {
        _entries.addAll(page.results);
        _months.addAll(page.months);
        _page = page.page;
        _hasNext = page.hasNext;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _filter(PracticeLogKind? kind) {
    if (kind == _kind) return;
    setState(() => _kind = kind);
    _reload();
  }

  Future<void> _open(PracticeLogEntry entry) async {
    final result = await showJcfSheet<_EditResult>(
      context: context,
      builder: (_) => _EditSheet(entry: entry),
    );
    if (!mounted || result == null) return;
    if (result.deleted) {
      _deleteWithUndo(entry);
    } else if (result.updated != null) {
      setState(() {
        final i = _entries.indexWhere((e) => e.id == entry.id);
        if (i >= 0) _entries[i] = result.updated!;
      });
    }
  }

  /// Hides the session at once and sends the delete when the undo window
  /// closes without Undo.
  void _deleteWithUndo(PracticeLogEntry entry) {
    final t = AppLocalizations.of(context)!;
    final repo = ref.read(practiceRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _hidden.add(entry.id));
    var undone = false;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(t.practiceHistoryDeleted),
        duration: practiceUndoWindow,
        // A snack bar with an action stays by default; the undo window
        // must close so the delete is sent.
        persist: false,
        action: SnackBarAction(
          label: t.practiceHistoryUndo,
          onPressed: () {
            undone = true;
            if (mounted) setState(() => _hidden.remove(entry.id));
          },
        ),
      ),
    );
    unawaited(
      controller.closed.then((_) async {
        if (undone) return;
        try {
          await repo.deleteLog(entry.id);
          if (mounted) {
            setState(() {
              _entries.removeWhere((e) => e.id == entry.id);
              _hidden.remove(entry.id);
            });
          }
          // The numbers that counted it.
          container.invalidate(practiceSummaryProvider);
          container.invalidate(practiceTodayProvider);
          container.invalidate(practiceCalendarProvider);
          container.invalidate(practiceDayLogsProvider);
          container.invalidate(practiceStreakProvider);
          container.invalidate(practiceStatsProvider);
        } catch (_) {
          if (!mounted) return;
          setState(() => _hidden.remove(entry.id));
          messenger.showSnackBar(
            SnackBar(content: Text(t.practiceHistoryDeleteFailed)),
          );
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final visible = [
      for (final e in _entries)
        if (!_hidden.contains(e.id)) e,
    ];
    final padding = practicePagePadding(context);
    return PracticePage(
      title: t.practiceHistoryTitle,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: padding.copyWith(top: 4),
          children: [
            Semantics(
              container: true,
              label: t.practiceHistoryFilter,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (kind, label) in [
                    (null, t.practiceHistoryAll),
                    (PracticeLogKind.guided, t.practiceKindGuided),
                    (PracticeLogKind.timer, t.practiceKindTimer),
                    (PracticeLogKind.logged, t.practiceKindLogged),
                  ])
                    JcfChip(
                      label: label,
                      selected: _kind == kind,
                      onTap: () => _filter(kind),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (visible.isEmpty && _loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visible.isEmpty && _failed)
              LearningPlaceholder(
                compact: true,
                icon: Icons.wifi_off_rounded,
                title: t.practiceTrackingError,
                body: t.learnErrorBody,
                actionLabel: t.learnRetry,
                onAction: _reload,
              )
            else if (visible.isEmpty)
              JcfNote(
                icon: Icons.history_rounded,
                child: Text(
                  _kind == null
                      ? t.practiceHistoryEmpty
                      : t.practiceHistoryEmptyKind,
                ),
              )
            else ...[
              ..._grouped(context, visible),
              if (_hasNext || _failed) ...[
                const SizedBox(height: 12),
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      t.practiceTrackingError,
                      textAlign: TextAlign.center,
                      style: JcfText.small,
                    ),
                  ),
                JcfButton(
                  label: _failed ? t.learnRetry : t.practiceHistoryLoadMore,
                  variant: JcfButtonVariant.outline,
                  loading: _loading,
                  onPressed: _loading ? null : _loadMore,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _grouped(BuildContext context, List<PracticeLogEntry> rows) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final out = <Widget>[];
    String? current;
    for (final entry in rows) {
      final key = monthKey(entry.date);
      if (key != current) {
        current = key;
        final totals = _months[key];
        out.add(
          Padding(
            padding: EdgeInsets.only(top: out.isEmpty ? 6 : 16, bottom: 8),
            child: PracticeEyebrow(
              DateFormat.yMMMM(locale).format(entry.date),
              trailing: totals == null
                  ? null
                  : t.practiceHistoryMonthSummary(
                      totals.days,
                      practiceDuration(t, totals.minutes),
                    ),
            ),
          ),
        );
      } else {
        out.add(const SizedBox(height: 8));
      }
      out.add(PracticeHistoryRow(entry: entry, onTap: () => _open(entry)));
    }
    return out;
  }
}

/// One history row (design 6.17): the day, the practice, "6:10 AM · 20
/// min · Calm" and the kind badge.
class PracticeHistoryRow extends StatelessWidget {
  const PracticeHistoryRow({super.key, required this.entry, this.onTap});

  final PracticeLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final title = practiceEntryTitle(t, entry);
    final meta = practiceEntryMeta(
      context,
      entry,
      withKind: false,
      withMood: true,
    );
    final kind = practiceKindLabel(t, entry.kind);
    final day = DateFormat.MMMMEEEEd(locale).format(entry.date);
    return Semantics(
      button: onTap != null,
      label: '$day. $title. $meta. $kind',
      hint: t.practiceHistoryEditHint,
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 44,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${entry.date.day}',
                      style: JcfText.title.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(locale).format(entry.date),
                        style: JcfText.meta.copyWith(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(
                width: 17,
                thickness: 1,
                color: JcfColors.line,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: JcfText.title.copyWith(fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(meta, style: JcfText.meta),
                    if (entry.note.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 12,
                            color: JcfColors.ink400,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              entry.note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.meta.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              JcfBadge(label: kind, tone: practiceKindBadgeTone(entry.kind)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditResult {
  const _EditResult.updated(PracticeLogEntry this.updated) : deleted = false;
  const _EditResult.deleted() : updated = null, deleted = true;

  final PracticeLogEntry? updated;
  final bool deleted;
}

/// A session's mood and private note, editable, and its delete (with a
/// confirm).
class _EditSheet extends ConsumerStatefulWidget {
  const _EditSheet({required this.entry});

  final PracticeLogEntry entry;

  @override
  ConsumerState<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<_EditSheet> {
  late PracticeMood? _mood = widget.entry.mood;
  late final _note = TextEditingController(text: widget.entry.note);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    var note = _note.text.trim();
    if (note.length > practiceNoteMax) {
      note = note.substring(0, practiceNoteMax);
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(practiceRepositoryProvider)
          .updateLog(widget.entry.id, mood: _mood, note: note);
      if (!mounted) return;
      Navigator.of(context).pop(
        _EditResult.updated(widget.entry.copyWith(mood: _mood, note: note)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.practiceHistoryDeleteTitle),
        content: Text(t.practiceHistoryDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.practiceHistoryKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: JcfColors.rose),
            child: Text(t.practiceHistoryDelete),
          ),
        ],
      ),
    );
    if (sure == true && mounted) {
      Navigator.of(context).pop(const _EditResult.deleted());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final entry = widget.entry;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(practiceEntryTitle(t, entry), style: JcfText.h3),
          ),
          const SizedBox(height: 2),
          Text(
            [
              DateFormat.MMMMEEEEd(locale).format(entry.date),
              practiceEntryMeta(context, entry),
            ].join(' · '),
            style: JcfText.small,
          ),
          const SizedBox(height: 16),
          PracticeMoodPicker(
            selected: _mood,
            onChanged: (mood) => setState(() => _mood = mood),
          ),
          const SizedBox(height: 14),
          PracticeNoteField(controller: _note),
          if (_failed) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.error_outline_rounded,
              tone: JcfTone.rose,
              child: Text(t.practiceSaveFailed),
            ),
          ],
          const SizedBox(height: 16),
          AdaptiveButtonRow(
            children: [
              JcfButton(
                label: t.practiceHistoryDelete,
                icon: Icons.delete_outline_rounded,
                variant: JcfButtonVariant.danger,
                onPressed: _saving ? null : _delete,
              ),
              JcfButton(
                label: t.saveAction,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
