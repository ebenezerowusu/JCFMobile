import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'practice_complete_screen.dart' show practiceMoodLabel;
import 'practice_repository.dart';
import 'practice_tracking.dart';

// ---------------------------------------------------------------------------
// Labels
// ---------------------------------------------------------------------------

/// "35 min", "2 h", "1 h 15 min".
String practiceDuration(AppLocalizations t, int minutes) {
  if (minutes < 60) return t.minutesShort(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? t.practiceDurationHours(hours)
      : t.practiceDurationHoursMinutes(hours, rest);
}

String practiceKindLabel(AppLocalizations t, PracticeLogKind kind) =>
    switch (kind) {
      PracticeLogKind.guided => t.practiceKindGuided,
      PracticeLogKind.timer => t.practiceKindTimer,
      PracticeLogKind.logged => t.practiceKindLogged,
    };

IconData practiceKindIcon(PracticeLogKind kind) => switch (kind) {
  PracticeLogKind.guided => Icons.spa_outlined,
  PracticeLogKind.timer => Icons.timer_outlined,
  PracticeLogKind.logged => Icons.edit_note_rounded,
};

JcfTone practiceKindTone(PracticeLogKind kind) => switch (kind) {
  PracticeLogKind.guided => JcfTone.green,
  PracticeLogKind.timer => JcfTone.blue,
  PracticeLogKind.logged => JcfTone.orange,
};

/// The badge tone in history (design 6.17).
JcfTone practiceKindBadgeTone(PracticeLogKind kind) => switch (kind) {
  PracticeLogKind.guided => JcfTone.blue,
  PracticeLogKind.timer => JcfTone.purple,
  PracticeLogKind.logged => JcfTone.orange,
};

/// A session's name: its practice, else "Silent sitting" for a timer or
/// "My own practice" for a hand log.
String practiceEntryTitle(AppLocalizations t, PracticeLogEntry entry) {
  if (entry.practiceTitle.isNotEmpty) return entry.practiceTitle;
  return entry.kind == PracticeLogKind.timer
      ? t.practiceTimerTitle
      : t.practiceLogOwn;
}

/// The same for a most-practised row.
String practiceTopTitle(AppLocalizations t, PracticeTopRow row) {
  if (row.title.isNotEmpty) return row.title;
  return row.kind == PracticeLogKind.timer
      ? t.practiceTimerTitle
      : t.practiceLogOwn;
}

/// "6:10 AM", in the reader's language and clock.
String practiceClock(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  final use24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
  return (use24 ? DateFormat.Hm(locale) : DateFormat.jm(locale)).format(time);
}

/// "6:10 AM · 20 min · Guided" (6.7) — the kind left out when the row
/// shows it as a badge (6.17), and the mood added there.
String practiceEntryMeta(
  BuildContext context,
  PracticeLogEntry entry, {
  bool withKind = true,
  bool withMood = false,
}) {
  final t = AppLocalizations.of(context)!;
  return [
    if (entry.hasTime) practiceClock(context, entry.time),
    t.minutesShort(entry.minutes),
    if (withKind) practiceKindLabel(t, entry.kind),
    if (withMood && entry.mood != null) practiceMoodLabel(t, entry.mood!),
  ].join(' · ');
}

// ---------------------------------------------------------------------------
// Page frame
// ---------------------------------------------------------------------------

/// A Practice sub-page: back, title and optional actions over [body].
class PracticePage extends StatelessWidget {
  const PracticePage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final String title;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/practice'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: JcfText.h2,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// The padding a tracking page's list uses.
EdgeInsets practicePagePadding(BuildContext context) {
  final gutter = homeGutter(context);
  return EdgeInsets.fromLTRB(gutter, 8, gutter, 32);
}

/// The loading / error / data frame every tracking page shares.
class PracticeAsync<T> extends StatelessWidget {
  const PracticeAsync({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => LearningPlaceholder(
        compact: true,
        icon: Icons.wifi_off_rounded,
        title: t.practiceTrackingError,
        body: t.learnErrorBody,
        actionLabel: t.learnRetry,
        onAction: onRetry,
      ),
      data: builder,
    );
  }
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// The canvas `.stat`: a big value over a meta label.
class PracticeStatTile extends StatelessWidget {
  const PracticeStatTile({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    label: '$value, $label',
    excludeSemantics: true,
    child: JcfCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: JcfText.h2.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: JcfText.meta),
          ],
        ),
      ),
    ),
  );
}

/// Tiles side by side, or two to a row (then one) when they would be
/// squeezed at the reader's text size.
class PracticeStatRow extends StatelessWidget {
  const PracticeStatRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        var columns = children.length;
        while (columns > 1 &&
            (constraints.maxWidth - gap * (columns - 1)) / columns <
                96 * scale) {
          columns--;
        }
        final width =
            (constraints.maxWidth - gap * (columns - 1)) / columns - 0.01;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// One session (designs 6.7, 6.8): kind icon, practice, time, minutes,
/// kind.
class PracticeSessionRow extends StatelessWidget {
  const PracticeSessionRow({super.key, required this.entry, this.onTap});

  final PracticeLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final title = practiceEntryTitle(t, entry);
    final meta = practiceEntryMeta(context, entry);
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$title. $meta',
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            JcfIconTile(
              icon: practiceKindIcon(entry.kind),
              tone: practiceKindTone(entry.kind),
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: JcfText.title.copyWith(fontSize: 14.5)),
                  const SizedBox(height: 2),
                  Text(meta, style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// This week's bars (design 6.7): minutes per day, Monday first, each
/// read out as "Monday, 20 minutes".
class PracticeWeekBars extends StatelessWidget {
  const PracticeWeekBars({super.key, required this.week, required this.today});

  final List<PracticeDayTotal> week;
  final DateTime today;

  static const _height = 72.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final letter = DateFormat('ccccc', locale);
    final name = DateFormat.EEEE(locale);
    final most = week.fold<int>(1, (m, d) => d.minutes > m ? d.minutes : m);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < week.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              container: true,
              label: t.practiceDayMinutesSemantics(
                name.format(week[i].date),
                week[i].minutes,
              ),
              excludeSemantics: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: _height,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: week[i].minutes == 0
                            ? 6
                            : (week[i].minutes / most * _height).clamp(
                                10,
                                _height,
                              ),
                        decoration: BoxDecoration(
                          color: week[i].minutes == 0
                              ? JcfColors.sky100
                              : JcfColors.blue600,
                          borderRadius: BorderRadius.circular(8),
                          border: DateUtils.isSameDay(week[i].date, today)
                              ? Border.all(color: JcfColors.blue800, width: 2)
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    letter.format(week[i].date),
                    maxLines: 1,
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// An eyebrow heading in a page ("LOGGED TODAY").
class PracticeEyebrow extends StatelessWidget {
  const PracticeEyebrow(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final eyebrow = Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
      ),
    );
    if (trailing == null) return eyebrow;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 2,
      children: [
        eyebrow,
        Text(trailing!, style: JcfText.meta),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Weekly goal (D-164)
// ---------------------------------------------------------------------------

/// Picks the weekly goal, 1–7 days. Returns the new goal, or null when
/// the sheet is closed without saving. Saves to the server and refreshes
/// every number that shows it.
Future<int?> showWeeklyGoalSheet(BuildContext context, int current) {
  return showJcfSheet<int>(
    context: context,
    builder: (_) => _WeeklyGoalSheet(current: current),
  );
}

class _WeeklyGoalSheet extends ConsumerStatefulWidget {
  const _WeeklyGoalSheet({required this.current});

  final int current;

  @override
  ConsumerState<_WeeklyGoalSheet> createState() => _WeeklyGoalSheetState();
}

class _WeeklyGoalSheetState extends ConsumerState<_WeeklyGoalSheet> {
  late int _goal = widget.current.clamp(weeklyGoalMin, weeklyGoalMax);
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final saved = await ref
          .read(practiceTrackingRepositoryProvider)
          .setWeeklyGoal(_goal);
      refreshPracticeNumbers(ref);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.practiceGoalTitle, style: JcfText.h3),
          ),
          const SizedBox(height: 4),
          Text(t.practiceGoalIntro, style: JcfText.small),
          const SizedBox(height: 14),
          Semantics(
            container: true,
            label: t.practiceGoalPickerLabel,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var days = weeklyGoalMin; days <= weeklyGoalMax; days++)
                  _GoalChoice(
                    days: days,
                    selected: days == _goal,
                    onTap: () => setState(() => _goal = days),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            t.practiceGoalDaysAWeek(_goal),
            textAlign: TextAlign.center,
            style: JcfText.title,
          ),
          if (_failed) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.error_outline_rounded,
              tone: JcfTone.rose,
              child: Text(t.practiceGoalSaveFailed),
            ),
          ],
          const SizedBox(height: 16),
          JcfButton(
            label: t.saveAction,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _GoalChoice extends StatelessWidget {
  const _GoalChoice({
    required this.days,
    required this.selected,
    required this.onTap,
  });

  final int days;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      selected: selected,
      label: t.practiceGoalDaysAWeek(days),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: JcfSpacing.minTap,
          height: JcfSpacing.minTap,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? JcfColors.blue600 : JcfColors.sky50,
            border: Border.all(
              color: selected ? JcfColors.blue600 : JcfColors.line,
            ),
          ),
          child: Text(
            '$days',
            style: JcfText.title.copyWith(
              color: selected ? JcfColors.white : JcfColors.ink900,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
