import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show IconBadge, textScaleOf;
import 'practice_repository.dart';
import 'practice_session.dart';

/// The longest note kept (the server's limit).
const practiceNoteMax = 1000;

/// Lengths offered when logging by hand, in minutes.
const practiceLogMinutes = [5, 10, 15, 20, 30, 45, 60];

String practiceMoodLabel(AppLocalizations t, PracticeMood mood) =>
    switch (mood) {
      PracticeMood.restless => t.practiceMoodRestless,
      PracticeMood.tired => t.practiceMoodTired,
      PracticeMood.steady => t.practiceMoodSteady,
      PracticeMood.calm => t.practiceMoodCalm,
      PracticeMood.clear => t.practiceMoodClear,
    };

void _home(BuildContext context) => context.go('/practice');

/// "Practice complete" (design 6.6): the summary with the streak, "How
/// do you feel?", a private note, then Save to my tracker or Skip. The
/// session is already logged; Save adds the mood and note (D-163). When
/// the log failed (no signal), Save and Skip log it again.
class PracticeCompleteScreen extends ConsumerStatefulWidget {
  const PracticeCompleteScreen({super.key, required this.completion});

  final PracticeCompletion completion;

  @override
  ConsumerState<PracticeCompleteScreen> createState() =>
      _PracticeCompleteScreenState();
}

class _PracticeCompleteScreenState
    extends ConsumerState<PracticeCompleteScreen> {
  PracticeMood? _mood;
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String get _noteText {
    final text = _note.text.trim();
    return text.length > practiceNoteMax
        ? text.substring(0, practiceNoteMax)
        : text;
  }

  Future<void> _save({required bool withDetails}) async {
    final t = AppLocalizations.of(context)!;
    final c = widget.completion;
    final repo = ref.read(practiceRepositoryProvider);
    final hasDetails = withDetails && (_mood != null || _noteText.isNotEmpty);
    setState(() => _saving = true);
    try {
      if (c.logId != null) {
        if (hasDetails) {
          await repo.updateLog(c.logId!, mood: _mood, note: _noteText);
        }
      } else {
        await repo.log(
          kind: c.kind,
          practiceId: c.practiceId,
          minutes: c.minutes,
          startedAt: c.startedAt,
          mood: withDetails ? _mood : null,
          note: withDetails ? _noteText : '',
        );
      }
      ref.invalidate(practiceSummaryProvider);
      if (!mounted) return;
      if (hasDetails || c.logId == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.practiceSavedSnack)));
      }
      _home(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.practiceSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = widget.completion;
    final loggedIn = ref.watch(isLoggedInProvider);
    final title = c.title.isEmpty ? t.practiceTimerTitle : c.title;
    final streak = c.streakDays;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: JcfColors.green50,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: JcfColors.green.withValues(alpha: 0.08),
                      spreadRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: JcfColors.green,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Semantics(
              header: true,
              child: Text(
                t.practiceCompleteTitle,
                textAlign: TextAlign.center,
                style: JcfText.h1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.practiceCompleteSummary(title, c.minutes),
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
            if (streak != null && streak > 0) ...[
              const SizedBox(height: 10),
              Center(
                child: IconBadge(
                  label: t.dayStreak(streak),
                  icon: Icons.local_fire_department_rounded,
                  tone: JcfTone.orange,
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (loggedIn) ...[
              PracticeMoodPicker(
                selected: _mood,
                onChanged: (mood) => setState(() => _mood = mood),
              ),
              const SizedBox(height: 18),
              PracticeNoteField(controller: _note),
              const SizedBox(height: 24),
              JcfButton(
                label: t.practiceSaveToTracker,
                loading: _saving,
                onPressed: _saving ? null : () => _save(withDetails: true),
              ),
              const SizedBox(height: 6),
              JcfButton(
                label: t.skip,
                variant: JcfButtonVariant.ghost,
                onPressed: _saving ? null : () => _save(withDetails: false),
              ),
            ] else ...[
              JcfNote(
                icon: Icons.person_outline_rounded,
                child: Text(t.practiceGuestCompleteNote),
              ),
              const SizedBox(height: 20),
              JcfButton(label: t.practiceDone, onPressed: () => _home(context)),
            ],
          ],
        ),
      ),
    );
  }
}

/// "How do you feel? (optional)" and the five moods (D-163). Tapping the
/// chosen mood again clears it.
class PracticeMoodPicker extends StatelessWidget {
  const PracticeMoodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PracticeMood? selected;
  final ValueChanged<PracticeMood?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    Widget tile(PracticeMood mood, {double? width}) {
      final on = mood == selected;
      return Semantics(
        button: true,
        selected: on,
        label: practiceMoodLabel(t, mood),
        excludeSemantics: true,
        child: SizedBox(
          width: width,
          child: Material(
            color: on ? JcfColors.sky100 : JcfColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: on ? JcfColors.blue600 : JcfColors.line,
                width: on ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChanged(on ? null : mood),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      practiceMoodLabel(t, mood),
                      textAlign: TextAlign.center,
                      style: JcfText.meta.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: '${t.practiceMoodQuestion} ',
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
            ),
            children: [TextSpan(text: t.practiceOptional, style: JcfText.meta)],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 6.0;
            final each =
                (constraints.maxWidth - gap * 4) / PracticeMood.values.length;
            // Five equal tiles on a phone; wrapping tiles when large type
            // would not fit a word in a fifth of the width.
            if (each >= 62 * textScaleOf(context)) {
              return Row(
                children: [
                  for (final mood in PracticeMood.values) ...[
                    if (mood.index > 0) const SizedBox(width: gap),
                    Expanded(child: tile(mood)),
                  ],
                ],
              );
            }
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final mood in PracticeMood.values) tile(mood)],
            );
          },
        ),
      ],
    );
  }
}

/// "A note for yourself", private to the member (D-163).
class PracticeNoteField extends StatelessWidget {
  const PracticeNoteField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JcfTextField(
          label: t.practiceNoteLabel,
          hint: t.practiceNoteHint,
          controller: controller,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 14,
              color: JcfColors.ink400,
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(t.practiceNotePrivate, style: JcfText.meta)),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Log a practice by hand
// ---------------------------------------------------------------------------

/// "Log a practice" (design 6.6, hand-logged kind): what, how long, when,
/// mood and note — for a practice done away from the app. Opened from the
/// Practice tab's "Log practice" tile.
class PracticeLogScreen extends ConsumerStatefulWidget {
  const PracticeLogScreen({super.key});

  @override
  ConsumerState<PracticeLogScreen> createState() => _PracticeLogScreenState();
}

class _PracticeLogScreenState extends ConsumerState<PracticeLogScreen> {
  String? _practiceId;
  int _minutes = 15;
  bool _yesterday = false;
  PracticeMood? _mood;
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    final note = _note.text.trim();
    try {
      final now = DateTime.now();
      final result = await ref
          .read(practiceRepositoryProvider)
          .log(
            kind: PracticeLogKind.logged,
            practiceId: _practiceId,
            minutes: _minutes,
            // Yesterday at the same time of day; today, now.
            startedAt: _yesterday
                ? now.subtract(const Duration(days: 1))
                : now.subtract(Duration(minutes: _minutes)),
            mood: _mood,
            note: note.length > practiceNoteMax
                ? note.substring(0, practiceNoteMax)
                : note,
          );
      ref.invalidate(practiceSummaryProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.practiceLoggedSnack(result.streakDays))),
      );
      context.canPop() ? context.pop() : _home(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.practiceSaveFailed)));
    }
  }

  Future<void> _pickPractice(List<Practice> practices) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showJcfSheet<String>(
      context: context,
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.practiceLogWhat, style: JcfText.h3),
            const SizedBox(height: 8),
            JcfListRow(
              title: t.practiceLogOwn,
              trailing: _practiceId == null
                  ? const Icon(Icons.check_rounded, color: JcfColors.blue600)
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(''),
            ),
            for (final p in practices)
              JcfListRow(
                title: p.title,
                subtitle: t.minutesShort(p.minutes),
                trailing: _practiceId == p.id
                    ? const Icon(Icons.check_rounded, color: JcfColors.blue600)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(p.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      _practiceId = picked.isEmpty ? null : picked;
      final chosen = practices.where((p) => p.id == picked).firstOrNull;
      if (chosen != null) _minutes = chosen.minutes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final practices = [
      for (final p
          in ref.watch(practiceSummaryProvider).asData?.value?.practices ??
              const <Practice>[])
        if (!p.locked) p,
    ];
    final chosen = practices.where((p) => p.id == _practiceId).firstOrNull;
    final minutes = {...practiceLogMinutes, _minutes}.toList()..sort();

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: JcfText.small.copyWith(
          color: JcfColors.ink900,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : _home(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.practiceLogTitle, style: JcfText.appBar),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(t.practiceLogIntro, style: JcfText.body),
                  const SizedBox(height: 18),
                  label(t.practiceLogWhat),
                  JcfCard(
                    padding: EdgeInsets.zero,
                    child: JcfListRow(
                      title: chosen?.title ?? t.practiceLogOwn,
                      showChevron: true,
                      onTap: () => _pickPractice(practices),
                    ),
                  ),
                  const SizedBox(height: 18),
                  label(t.practiceLogHowLong),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final m in minutes)
                        JcfChip(
                          label: t.minutesShort(m),
                          selected: _minutes == m,
                          onTap: () => setState(() => _minutes = m),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  label(t.practiceLogWhen),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      JcfChip(
                        label: t.practiceLogToday,
                        selected: !_yesterday,
                        onTap: () => setState(() => _yesterday = false),
                      ),
                      JcfChip(
                        label: t.practiceLogYesterday,
                        selected: _yesterday,
                        onTap: () => setState(() => _yesterday = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  PracticeMoodPicker(
                    selected: _mood,
                    onChanged: (mood) => setState(() => _mood = mood),
                  ),
                  const SizedBox(height: 18),
                  PracticeNoteField(controller: _note),
                  const SizedBox(height: 24),
                  JcfButton(
                    label: t.practiceSaveToTracker,
                    loading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
