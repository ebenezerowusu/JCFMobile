import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'practice_services.dart' show practiceClockProvider;
import 'practice_tracking.dart';
import 'practice_tracking_widgets.dart';

/// Practice statistics (design 6.10): this week, month or year — time
/// practised, sessions and the average session, a bar chart, the most
/// practised practices and when in the day the member practises.
class PracticeStatsScreen extends ConsumerStatefulWidget {
  const PracticeStatsScreen({super.key});

  @override
  ConsumerState<PracticeStatsScreen> createState() =>
      _PracticeStatsScreenState();
}

class _PracticeStatsScreenState extends ConsumerState<PracticeStatsScreen> {
  PracticeStatsRange _range = PracticeStatsRange.week;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final stats = ref.watch(practiceStatsProvider(_range));
    final today = DateUtils.dateOnly(ref.watch(practiceClockProvider)());
    return PracticePage(
      title: t.practiceStatsTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(practiceStatsProvider(_range)),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            Semantics(
              container: true,
              label: t.practiceStatsRangeLabel,
              child: JcfSegmented<PracticeStatsRange>(
                segments: [
                  (PracticeStatsRange.week, t.practiceStatsWeek),
                  (PracticeStatsRange.month, t.practiceStatsMonth),
                  (PracticeStatsRange.year, t.practiceStatsYear),
                ],
                selected: _range,
                onChanged: (value) => setState(() => _range = value),
              ),
            ),
            const SizedBox(height: 12),
            PracticeAsync<PracticeStats>(
              value: stats,
              onRetry: () => ref.invalidate(practiceStatsProvider(_range)),
              builder: (data) => _StatsBody(data: data, today: today),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.data, required this.today});

  final PracticeStats data;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final chartTitle = switch (data.range) {
      PracticeStatsRange.week => t.practiceStatsPerDay,
      PracticeStatsRange.month => t.practiceStatsPerWeek,
      PracticeStatsRange.year => t.practiceStatsPerMonth,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PracticeStatRow(
          children: [
            PracticeStatTile(
              value: practiceDuration(t, data.totalMinutes),
              label: t.practiceStatsPractised,
            ),
            PracticeStatTile(
              value: '${data.sessions}',
              label: t.practiceStatsSessions(data.sessions),
            ),
            PracticeStatTile(
              value: t.minutesShort(data.averageMinutes),
              label: t.practiceStatsAverage,
            ),
          ],
        ),
        const SizedBox(height: 12),
        JcfCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  chartTitle,
                  style: JcfText.h3.copyWith(fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              PracticeBarChart(
                range: data.range,
                bars: data.series,
                today: today,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (data.sessions == 0)
          JcfNote(
            icon: Icons.spa_rounded,
            child: Text(switch (data.range) {
              PracticeStatsRange.week => t.practiceStatsEmptyWeek,
              PracticeStatsRange.month => t.practiceStatsEmptyMonth,
              PracticeStatsRange.year => t.practiceStatsEmptyYear,
            }),
          )
        else ...[
          _MostPractised(rows: data.mostPractised),
          const SizedBox(height: 12),
          _TimeOfDay(data: data),
        ],
      ],
    );
  }
}

/// A plain bar chart (no chart package): one bar a day, week or month,
/// the current one solid. Each bar reads out its period and minutes.
class PracticeBarChart extends StatelessWidget {
  const PracticeBarChart({
    super.key,
    required this.range,
    required this.bars,
    required this.today,
  });

  final PracticeStatsRange range;
  final List<PracticeStatsBar> bars;
  final DateTime today;

  static const _height = 120.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final most = bars.fold<int>(1, (m, b) => b.minutes > m ? b.minutes : m);
    final (
      String Function(DateTime) axis,
      String Function(DateTime) spoken,
    ) = switch (range) {
      PracticeStatsRange.week => (
        DateFormat('ccccc', locale).format,
        DateFormat.MMMMEEEEd(locale).format,
      ),
      PracticeStatsRange.month => (
        DateFormat.d(locale).format,
        (DateTime d) =>
            t.practiceStatsWeekOf(DateFormat.MMMMd(locale).format(d)),
      ),
      PracticeStatsRange.year => (
        DateFormat('MMMMM', locale).format,
        DateFormat.MMMM(locale).format,
      ),
    };
    final showValues = range != PracticeStatsRange.year;
    final gap = range == PracticeStatsRange.year ? 4.0 : 10.0;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: Semantics(
                  container: true,
                  label: t.practiceDayMinutesSemantics(
                    spoken(bars[i].start),
                    bars[i].minutes,
                  ),
                  excludeSemantics: true,
                  child: _Bar(
                    bar: bars[i],
                    most: most,
                    height: _height,
                    current: bars[i].contains(today),
                    showValue: showValues,
                    axis: axis(bars[i].start),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.bar,
    required this.most,
    required this.height,
    required this.current,
    required this.showValue,
    required this.axis,
  });

  final PracticeStatsBar bar;
  final int most;
  final double height;
  final bool current;
  final bool showValue;
  final String axis;

  @override
  Widget build(BuildContext context) {
    final fill = bar.minutes == 0
        ? 4.0
        : (bar.minutes / most * height).clamp(6.0, height);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showValue)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              bar.minutes == 0 ? '' : '${bar.minutes}',
              maxLines: 1,
              style: JcfText.meta.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: JcfColors.ink900,
              ),
            ),
          ),
        SizedBox(
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: fill,
              decoration: BoxDecoration(
                color: bar.minutes == 0
                    ? JcfColors.sky100
                    : current
                    ? JcfColors.blue600
                    : JcfColors.sky300,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1, color: JcfColors.line),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            axis,
            maxLines: 1,
            style: JcfText.meta.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _MostPractised extends StatelessWidget {
  const _MostPractised({required this.rows});

  final List<PracticeTopRow> rows;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final most = rows.fold<int>(1, (m, r) => r.count > m ? r.count : m);
    return JcfCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              t.practiceStatsMostPractised,
              style: JcfText.h3.copyWith(fontSize: 15),
            ),
          ),
          for (final row in rows) ...[
            const SizedBox(height: 10),
            Semantics(
              container: true,
              label: t.practiceStatsTopSemantics(
                practiceTopTitle(t, row),
                row.count,
              ),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          practiceTopTitle(t, row),
                          style: JcfText.title.copyWith(fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        t.practiceStatsTimes(row.count),
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  JcfProgressBar(value: row.count / most, height: 6),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String practiceTimeOfDayLabel(AppLocalizations t, PracticeTimeOfDay bucket) =>
    switch (bucket) {
      PracticeTimeOfDay.earlyMorning => t.practiceTimeEarlyMorning,
      PracticeTimeOfDay.morning => t.practiceTimeMorning,
      PracticeTimeOfDay.afternoon => t.practiceTimeAfternoon,
      PracticeTimeOfDay.evening => t.practiceTimeEvening,
      PracticeTimeOfDay.night => t.practiceTimeNight,
    };

String _peakSentence(AppLocalizations t, PracticeTimeOfDay peak) =>
    switch (peak) {
      PracticeTimeOfDay.earlyMorning => t.practiceStatsPeakEarlyMorning,
      PracticeTimeOfDay.morning => t.practiceStatsPeakMorning,
      PracticeTimeOfDay.afternoon => t.practiceStatsPeakAfternoon,
      PracticeTimeOfDay.evening => t.practiceStatsPeakEvening,
      PracticeTimeOfDay.night => t.practiceStatsPeakNight,
    };

/// "When you practise": the five parts of the day, and the most usual.
class _TimeOfDay extends StatelessWidget {
  const _TimeOfDay({required this.data});

  final PracticeStats data;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final split = data.timeOfDay;
    final total = split.values.fold<int>(0, (s, v) => s + v);
    final peak = data.peak;
    return JcfCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              t.practiceStatsWhen,
              style: JcfText.h3.copyWith(fontSize: 15),
            ),
          ),
          if (peak != null) ...[
            const SizedBox(height: 4),
            Text(_peakSentence(t, peak), style: JcfText.small),
          ],
          for (final bucket in PracticeTimeOfDay.values) ...[
            const SizedBox(height: 10),
            Semantics(
              container: true,
              label: t.practiceStatsTimeSemantics(
                practiceTimeOfDayLabel(t, bucket),
                split[bucket] ?? 0,
              ),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          practiceTimeOfDayLabel(t, bucket),
                          style: JcfText.small.copyWith(
                            color: JcfColors.ink900,
                            fontWeight: bucket == peak
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${split[bucket] ?? 0}', style: JcfText.meta),
                    ],
                  ),
                  const SizedBox(height: 4),
                  JcfProgressBar(
                    value: total == 0 ? 0 : (split[bucket] ?? 0) / total,
                    height: 6,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
