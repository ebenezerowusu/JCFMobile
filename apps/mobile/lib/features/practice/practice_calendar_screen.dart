import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'practice_services.dart' show practiceClockProvider;
import 'practice_tracking.dart';
import 'practice_tracking_widgets.dart';

/// The heatmap's shades, none to most (design 6.8).
const practiceHeatColors = [
  Color(0xFFF2F5FA),
  JcfColors.green50,
  Color(0xFF8FD5A8),
  JcfColors.green,
];

/// The practice calendar (design 6.8): a month heatmap shaded by
/// minutes, with a legend, month navigation (never past this month) and
/// a day's sessions on tap.
class PracticeCalendarScreen extends ConsumerStatefulWidget {
  const PracticeCalendarScreen({super.key});

  @override
  ConsumerState<PracticeCalendarScreen> createState() =>
      _PracticeCalendarScreenState();
}

class _PracticeCalendarScreenState
    extends ConsumerState<PracticeCalendarScreen> {
  DateTime? _month;

  DateTime _thisMonth() {
    final now = ref.read(practiceClockProvider)();
    return DateTime(now.year, now.month);
  }

  void _shift(int months) {
    final current = _month ?? _thisMonth();
    setState(() => _month = DateTime(current.year, current.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final thisMonth = _thisMonth();
    final month = _month ?? thisMonth;
    final data = ref.watch(practiceCalendarProvider(month));
    final today = DateUtils.dateOnly(ref.watch(practiceClockProvider)());
    final locale = Localizations.localeOf(context).toString();
    final canNext = month.isBefore(thisMonth);

    return PracticePage(
      title: t.practiceCalendarTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(practiceCalendarProvider(month)),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            JcfCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      JcfIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: t.practiceCalendarPrevious,
                        flat: true,
                        onPressed: () => _shift(-1),
                      ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            DateFormat.yMMMM(locale).format(month),
                            textAlign: TextAlign.center,
                            style: JcfText.h3,
                          ),
                        ),
                      ),
                      JcfIconButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: t.practiceCalendarNext,
                        flat: true,
                        onPressed: canNext ? () => _shift(1) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PracticeAsync<PracticeCalendarMonth>(
                    value: data,
                    onRetry: () =>
                        ref.invalidate(practiceCalendarProvider(month)),
                    builder: (value) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PracticeHeatmap(
                          month: value,
                          today: today,
                          onDay: (day) => showPracticeDaySheet(context, day),
                        ),
                        const SizedBox(height: 10),
                        const _Legend(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (data.asData?.value case final value?)
              JcfNote(
                icon: Icons.insights_rounded,
                child: Text(
                  value.daysPractised == 0
                      ? t.practiceCalendarMonthEmpty
                      : t.practiceCalendarMonthSummary(
                          value.daysPractised,
                          practiceDuration(t, value.totalMinutes),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The month grid, Monday first. Each day reads out its minutes ("3
/// December, 25 minutes"); days up to today open their sessions.
class PracticeHeatmap extends StatelessWidget {
  const PracticeHeatmap({
    super.key,
    required this.month,
    required this.today,
    required this.onDay,
  });

  final PracticeCalendarMonth month;
  final DateTime today;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final letter = DateFormat('ccccc', locale);
    final dayName = DateFormat.MMMMd(locale);
    final first = month.month;
    final daysInMonth = DateUtils.getDaysInMonth(first.year, first.month);
    final lead = first.weekday - 1;
    final monday = DateTime(2024, 1, 1); // a Monday

    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++)
        _DayCell(
          day: DateTime(first.year, first.month, d),
          total: month.days[DateTime(first.year, first.month, d)],
          isToday: DateUtils.isSameDay(
            DateTime(first.year, first.month, d),
            today,
          ),
          future: DateTime(first.year, first.month, d).isAfter(today),
          label: (minutes) => minutes == 0
              ? t.practiceCalendarDayNone(
                  dayName.format(DateTime(first.year, first.month, d)),
                )
              : t.practiceDayMinutesSemantics(
                  dayName.format(DateTime(first.year, first.month, d)),
                  minutes,
                ),
          onTap: onDay,
        ),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    letter.format(monday.add(Duration(days: i))),
                    textAlign: TextAlign.center,
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < cells.length ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: cells[row * 7 + col],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.total,
    required this.isToday,
    required this.future,
    required this.label,
    required this.onTap,
  });

  final DateTime day;
  final PracticeDayTotal? total;
  final bool isToday;
  final bool future;
  final String Function(int minutes) label;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final minutes = total?.minutes ?? 0;
    final level = heatLevel(minutes);
    return Semantics(
      button: !future,
      label: label(minutes),
      excludeSemantics: true,
      child: Material(
        color: future ? Colors.transparent : practiceHeatColors[level],
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: future ? null : () => onTap(day),
          child: Container(
            height: JcfSpacing.minTap,
            alignment: Alignment.center,
            decoration: isToday
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: JcfColors.blue600, width: 2),
                  )
                : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${day.day}',
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: future
                      ? JcfColors.ink400
                      : level == 3
                      ? JcfColors.white
                      : JcfColors.ink900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final style = JcfText.meta.copyWith(fontSize: 11.5);
    return Semantics(
      container: true,
      label: t.practiceCalendarLegendSemantics,
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          Text(t.practiceCalendarLess, style: style),
          for (final color in practiceHeatColors.skip(1))
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          Text(t.practiceCalendarMore, style: style),
        ],
      ),
    );
  }
}

/// A day's sessions (design 6.8): "Tuesday 18 November", then "2
/// practices · 40 min" and each session.
Future<void> showPracticeDaySheet(BuildContext context, DateTime day) =>
    showJcfSheet<void>(
      context: context,
      builder: (_) => _DaySheet(day: day),
    );

class _DaySheet extends ConsumerWidget {
  const _DaySheet({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final logs = ref.watch(practiceDayLogsProvider(day));
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              DateFormat.MMMMEEEEd(locale).format(day),
              style: JcfText.h3,
            ),
          ),
          const SizedBox(height: 6),
          PracticeAsync<List<PracticeLogEntry>>(
            value: logs,
            onRetry: () => ref.invalidate(practiceDayLogsProvider(day)),
            builder: (rows) {
              if (rows.isEmpty) {
                return Text(t.practiceCalendarDayEmpty, style: JcfText.small);
              }
              final minutes = rows.fold<int>(0, (s, e) => s + e.minutes);
              final sorted = [...rows]
                ..sort((a, b) => a.time.compareTo(b.time));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t.practiceCalendarDaySummary(
                      rows.length,
                      practiceDuration(t, minutes),
                    ),
                    style: JcfText.small,
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < sorted.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    PracticeSessionRow(entry: sorted[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
