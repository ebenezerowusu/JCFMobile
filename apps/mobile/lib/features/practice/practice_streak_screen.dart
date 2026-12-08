import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'practice_tracking.dart';
import 'practice_tracking_widgets.dart';

/// Streak details (design 6.9): the current streak, the longest and the
/// total days, the 7/21/40/108 milestones reached or not (D-166), and
/// gentle words for a streak that has lapsed — numbers encourage, never
/// scold.
class PracticeStreakScreen extends ConsumerWidget {
  const PracticeStreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final streak = ref.watch(practiceStreakProvider);
    return PracticePage(
      title: t.practiceStreakTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(practiceStreakProvider),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<PracticeStreak>(
              value: streak,
              onRetry: () => ref.invalidate(practiceStreakProvider),
              builder: (data) => _StreakBody(data: data),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakBody extends StatelessWidget {
  const _StreakBody({required this.data});

  final PracticeStreak data;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (noteTitle, noteBody) = data.broken
        ? (
            t.practiceStreakBrokenTitle,
            t.practiceStreakBrokenBody(data.totalDays),
          )
        : data.totalDays == 0
        ? (t.practiceStreakFirstTitle, t.practiceStreakFirstBody)
        : (t.practiceStreakMissTitle, t.practiceStreakMissBody);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Center(
          child: Container(
            width: 132,
            height: 132,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                colors: [Color(0xFFFFE2BF), JcfColors.orange50],
              ),
            ),
            child: Icon(
              data.current > 0
                  ? Icons.local_fire_department_rounded
                  : Icons.local_fire_department_outlined,
              size: 64,
              color: JcfColors.orange,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text(
            t.practiceDaysCount(data.current),
            textAlign: TextAlign.center,
            style: JcfText.display.copyWith(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: JcfColors.ink900,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          t.practiceStreakLongestTotal(data.longest, data.totalDays),
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 22),
        PracticeEyebrow(t.practiceStreakMilestones),
        const SizedBox(height: 10),
        _Milestones(milestones: data.milestones),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: JcfColors.sky50,
            borderRadius: BorderRadius.circular(JcfRadii.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(noteTitle, style: JcfText.h3.copyWith(fontSize: 15)),
              const SizedBox(height: 4),
              Text(
                noteBody,
                style: JcfText.small.copyWith(color: JcfColors.ink700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Milestones extends StatelessWidget {
  const _Milestones({required this.milestones});

  final List<StreakMilestone> milestones;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final columns = (constraints.maxWidth - gap * 3) / 4 >= 72 * scale
            ? 4
            : 2;
        final width =
            (constraints.maxWidth - gap * (columns - 1)) / columns - 0.01;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final m in milestones)
              SizedBox(
                width: width,
                child: _MilestoneTile(milestone: m),
              ),
          ],
        );
      },
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.milestone});

  final StreakMilestone milestone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final reached = milestone.reached;
    final status = reached
        ? t.practiceMilestoneReached
        : t.practiceMilestoneToGo(milestone.toGo);
    final on = milestone.reachedOn;
    final semantics = reached
        ? on == null
              ? t.practiceMilestoneReachedSemantics(milestone.days)
              : t.practiceMilestoneReachedOnSemantics(
                  milestone.days,
                  DateFormat.yMMMMd(locale).format(on),
                )
        : t.practiceMilestoneToGoSemantics(milestone.days, milestone.toGo);
    final fg = reached ? JcfColors.warnInk : JcfColors.ink400;
    return Semantics(
      container: true,
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: reached ? JcfColors.orange50 : JcfColors.white,
          borderRadius: BorderRadius.circular(JcfRadii.md),
          border: Border.all(
            color: reached ? const Color(0xFFF3C58F) : const Color(0xFFCFD8E8),
            width: reached ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              reached ? Icons.check_circle_rounded : Icons.flag_outlined,
              size: 18,
              color: fg,
            ),
            const SizedBox(height: 4),
            Text(
              '${milestone.days}',
              style: JcfText.h2.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            Text(
              t.practiceMilestoneDays(milestone.days),
              textAlign: TextAlign.center,
              style: JcfText.meta.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: JcfColors.ink500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              status,
              textAlign: TextAlign.center,
              style: JcfText.meta.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
