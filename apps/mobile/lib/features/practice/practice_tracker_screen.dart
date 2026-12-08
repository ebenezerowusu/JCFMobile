import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'practice_repository.dart';
import 'practice_services.dart' show practiceClockProvider;
import 'practice_tracking.dart';
import 'practice_tracking_widgets.dart';

/// The daily tracker (design 6.7): today's minutes and streak, this
/// week against the member's goal (D-164), what was logged today, a
/// hand log, and the way into the calendar, streak, statistics, history
/// and reminders. Opened from the Practice home's week card (D-180).
class PracticeTrackerScreen extends ConsumerWidget {
  const PracticeTrackerScreen({super.key});

  Future<void> _logByHand(BuildContext context, WidgetRef ref) async {
    await context.push('/practice-log');
    ref.invalidate(practiceTodayProvider);
    ref.invalidate(practiceSummaryProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final today = ref.watch(practiceTodayProvider);
    final now = ref.watch(practiceClockProvider)();
    return PracticePage(
      title: t.practiceTrackerTitle,
      actions: [
        JcfIconButton(
          icon: Icons.calendar_month_outlined,
          tooltip: t.practiceCalendarTitle,
          onPressed: () => context.push('/practice/calendar'),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(practiceTodayProvider),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<PracticeToday?>(
              value: today,
              onRetry: () => ref.invalidate(practiceTodayProvider),
              builder: (data) {
                if (data == null) return const SizedBox.shrink();
                return _TrackerBody(
                  data: data,
                  today: DateUtils.dateOnly(now),
                  onLog: () => _logByHand(context, ref),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackerBody extends StatelessWidget {
  const _TrackerBody({
    required this.data,
    required this.today,
    required this.onLog,
  });

  final PracticeToday data;
  final DateTime today;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PracticeStatRow(
          children: [
            PracticeStatTile(
              value: practiceDuration(t, data.minutes),
              label: t.practiceTrackerToday,
            ),
            PracticeStatTile(
              value: t.practiceDaysCount(data.streakDays),
              label: t.practiceTrackerStreak,
              onTap: () => context.push('/practice/streak'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _WeekCard(data: data, today: today),
        const SizedBox(height: 18),
        PracticeEyebrow(t.practiceTrackerLoggedToday),
        const SizedBox(height: 8),
        if (data.sessions.isEmpty)
          JcfNote(
            icon: Icons.spa_rounded,
            child: Text(t.practiceTrackerNothingToday),
          )
        else
          for (var i = 0; i < data.sessions.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            PracticeSessionRow(entry: data.sessions[i]),
          ],
        const SizedBox(height: 12),
        JcfButton(
          label: t.practiceTrackerLogByHand,
          icon: Icons.add_rounded,
          variant: JcfButtonVariant.outline,
          onPressed: onLog,
        ),
        const SizedBox(height: 22),
        PracticeEyebrow(t.practiceTrackerMore),
        const SizedBox(height: 8),
        JcfCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (icon, label, route) in [
                (
                  Icons.calendar_month_outlined,
                  t.practiceCalendarTitle,
                  '/practice/calendar',
                ),
                (
                  Icons.local_fire_department_outlined,
                  t.practiceStreakTitle,
                  '/practice/streak',
                ),
                (
                  Icons.bar_chart_rounded,
                  t.practiceStatsTitle,
                  '/practice/stats',
                ),
                (
                  Icons.history_rounded,
                  t.practiceHistoryTitle,
                  '/practice/history',
                ),
                (
                  Icons.notifications_none_rounded,
                  t.practiceRemindersTitle,
                  '/practice/reminders',
                ),
              ])
                JcfListRow(
                  leading: Icon(icon, color: JcfColors.blue700),
                  title: label,
                  showChevron: true,
                  onTap: () => context.push(route),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "This week · 4 of 5 days" with the bars and the goal (D-164).
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.data, required this.today});

  final PracticeToday data;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  t.practiceTrackerThisWeek,
                  style: JcfText.h3.copyWith(fontSize: 15),
                ),
              ),
              Text(
                t.practiceWeekSemantics(data.weekDaysDone, data.weeklyGoal),
                style: JcfText.small,
              ),
            ],
          ),
          const SizedBox(height: 12),
          PracticeWeekBars(week: data.week, today: today),
          const SizedBox(height: 12),
          if (data.goalMet)
            JcfNote(
              icon: Icons.check_circle_rounded,
              tone: JcfTone.green,
              child: Text(t.practiceGoalMet),
            ),
          if (data.goalMet) const SizedBox(height: 8),
          Semantics(
            button: true,
            label: t.practiceGoalChangeSemantics(data.weeklyGoal),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showWeeklyGoalSheet(context, data.weeklyGoal),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
                child: Row(
                  children: [
                    const Icon(
                      Icons.flag_outlined,
                      size: 20,
                      color: JcfColors.blue700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.practiceGoalLine(data.weeklyGoal),
                        style: JcfText.small.copyWith(
                          color: JcfColors.ink900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(t.practiceGoalChange, style: JcfText.link),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
