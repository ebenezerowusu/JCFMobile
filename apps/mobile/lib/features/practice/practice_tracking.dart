import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'practice_repository.dart';

/// Practice tracking (designs 6.7–6.10, 6.17): today, the month calendar,
/// the streak, statistics, history and the member's weekly goal (D-164).
/// Signed-in only; every number is worked out by the server so all
/// screens agree (D-08). JIVA's `/v1/practice/...` answers use the field
/// names these models read; ids are UUIDs and kinds and moods come in upper
/// case, and both are read here.

/// The weekly goal's bounds and default (D-164).
const weeklyGoalMin = 1;
const weeklyGoalMax = 7;
const weeklyGoalDefault = 5;

/// Streak milestones (D-166): shown as reached or not, no badges.
const streakMilestones = [7, 21, 40, 108];

DateTime _day(String value) {
  final parsed = DateTime.parse(value);
  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime? _dayOrNull(Object? value) =>
    value is String && value.isNotEmpty ? _day(value) : null;

DateTime? _timeOrNull(Object? value) => value is String && value.isNotEmpty
    ? DateTime.parse(value).toLocal()
    : null;

int _int(Object? value) => value is num ? value.toInt() : 0;

// JIVA sends kinds and moods in upper case (GUIDED, CALM); the old API
// sent lower case. Both read the same.
String? _lower(Object? value) => value is String ? value.toLowerCase() : null;

String? _idOrNull(Object? value) =>
    value == null || value == '' ? null : '$value';

PracticeLogKind _kind(Object? value) => switch (_lower(value)) {
  'guided' => PracticeLogKind.guided,
  'timer' => PracticeLogKind.timer,
  _ => PracticeLogKind.logged,
};

PracticeMood? _mood(Object? value) {
  for (final mood in PracticeMood.values) {
    if (mood.name == _lower(value)) return mood;
  }
  return null;
}

/// One logged session, as history and the tracker show it.
@immutable
class PracticeLogEntry {
  const PracticeLogEntry({
    required this.id,
    required this.kind,
    required this.date,
    required this.minutes,
    this.practiceId,
    this.practiceTitle = '',
    this.practiceCategory = '',
    this.startedAt,
    this.createdAt,
    this.mood,
    this.note = '',
  });

  final String id;
  final PracticeLogKind kind;

  /// The calendar day it counts for.
  final DateTime date;
  final int minutes;
  final String? practiceId;
  final String practiceTitle;
  final String practiceCategory;
  final DateTime? startedAt;
  final DateTime? createdAt;
  final PracticeMood? mood;

  /// Private to the member (D-163).
  final String note;

  /// When it happened: its start, else when it was logged.
  DateTime get time => startedAt ?? createdAt ?? date;

  /// Whether a clock time is known (a start or a logging time).
  bool get hasTime => startedAt != null || createdAt != null;

  PracticeLogEntry copyWith({PracticeMood? mood, String? note}) =>
      PracticeLogEntry(
        id: id,
        kind: kind,
        date: date,
        minutes: minutes,
        practiceId: practiceId,
        practiceTitle: practiceTitle,
        practiceCategory: practiceCategory,
        startedAt: startedAt,
        createdAt: createdAt,
        mood: mood,
        note: note ?? this.note,
      );

  factory PracticeLogEntry.fromJson(Map<String, dynamic> json) =>
      PracticeLogEntry(
        id: '${json['id'] ?? ''}',
        kind: _kind(json['kind']),
        date: _day(json['date'] as String),
        minutes: _int(json['minutes']),
        practiceId: _idOrNull(json['practice_id']),
        practiceTitle: json['practice_title'] as String? ?? '',
        practiceCategory: _lower(json['practice_category']) ?? '',
        startedAt: _timeOrNull(json['started_at']),
        createdAt: _timeOrNull(json['created_at']),
        mood: _mood(json['mood']),
        note: json['note'] as String? ?? '',
      );
}

/// One day's minutes and sessions (week strip, calendar).
@immutable
class PracticeDayTotal {
  const PracticeDayTotal({
    required this.date,
    this.minutes = 0,
    this.count = 0,
  });

  final DateTime date;
  final int minutes;
  final int count;

  bool get done => count > 0;

  factory PracticeDayTotal.fromJson(Map<String, dynamic> json) =>
      PracticeDayTotal(
        date: _day(json['date'] as String),
        minutes: _int(json['minutes']),
        count: _int(json['count']),
      );
}

/// The daily tracker (design 6.7).
@immutable
class PracticeToday {
  const PracticeToday({
    required this.date,
    required this.minutes,
    required this.sessions,
    required this.streakDays,
    required this.week,
    required this.weekDaysDone,
    required this.weeklyGoal,
  });

  final DateTime date;
  final int minutes;
  final List<PracticeLogEntry> sessions;
  final int streakDays;
  final List<PracticeDayTotal> week;
  final int weekDaysDone;
  final int weeklyGoal;

  bool get goalMet => weekDaysDone >= weeklyGoal;

  factory PracticeToday.fromJson(Map<String, dynamic> json) => PracticeToday(
    date: _day(json['date'] as String),
    minutes: _int(json['minutes']),
    sessions: [
      for (final row in (json['sessions'] as List? ?? const []))
        PracticeLogEntry.fromJson(row as Map<String, dynamic>),
    ],
    streakDays: _int(json['streak_days']),
    week: [
      for (final row in (json['week'] as List? ?? const []))
        PracticeDayTotal.fromJson(row as Map<String, dynamic>),
    ],
    weekDaysDone: _int(json['week_days_done']),
    weeklyGoal: _int(json['weekly_goal']).clamp(weeklyGoalMin, weeklyGoalMax),
  );
}

/// A month of the calendar heatmap (design 6.8).
@immutable
class PracticeCalendarMonth {
  const PracticeCalendarMonth({
    required this.month,
    required this.days,
    this.daysPractised = 0,
    this.totalMinutes = 0,
    this.sessions = 0,
  });

  /// The first of the month.
  final DateTime month;

  /// Practised days only, by date.
  final Map<DateTime, PracticeDayTotal> days;
  final int daysPractised;
  final int totalMinutes;
  final int sessions;

  factory PracticeCalendarMonth.fromJson(
    DateTime month,
    Map<String, dynamic> json,
  ) {
    final days = {
      for (final row in (json['days'] as List? ?? const []))
        if (row is Map<String, dynamic>)
          _day(row['date'] as String): PracticeDayTotal.fromJson(row),
    };
    return PracticeCalendarMonth(
      month: month,
      days: days,
      daysPractised: _int(json['days_practised']),
      totalMinutes: _int(json['total_minutes']),
      sessions: _int(json['sessions']),
    );
  }
}

/// The heatmap's four shades: none, then up to 14, up to 29, and 30+
/// minutes in a day.
int heatLevel(int minutes) {
  if (minutes <= 0) return 0;
  if (minutes < 15) return 1;
  if (minutes < 30) return 2;
  return 3;
}

@immutable
class StreakMilestone {
  const StreakMilestone({
    required this.days,
    required this.reached,
    this.reachedOn,
    this.toGo = 0,
  });

  final int days;
  final bool reached;
  final DateTime? reachedOn;
  final int toGo;

  factory StreakMilestone.fromJson(Map<String, dynamic> json) =>
      StreakMilestone(
        days: _int(json['days']),
        reached: json['reached'] as bool? ?? false,
        reachedOn: _dayOrNull(json['reached_on']),
        toGo: _int(json['to_go']),
      );
}

/// Streak details (design 6.9).
@immutable
class PracticeStreak {
  const PracticeStreak({
    required this.current,
    required this.longest,
    required this.totalDays,
    required this.milestones,
    this.doneToday = false,
    this.lastPractised,
  });

  final int current;
  final int longest;
  final int totalDays;
  final bool doneToday;
  final DateTime? lastPractised;
  final List<StreakMilestone> milestones;

  /// Practised before, but the streak has lapsed.
  bool get broken => current == 0 && totalDays > 0;

  factory PracticeStreak.fromJson(Map<String, dynamic> json) {
    final current = _int(json['current']);
    final given = {
      for (final row in (json['milestones'] as List? ?? const []))
        if (row is Map<String, dynamic>)
          _int(row['days']): StreakMilestone.fromJson(row),
    };
    return PracticeStreak(
      current: current,
      longest: _int(json['longest']),
      totalDays: _int(json['total_days']),
      doneToday: json['done_today'] as bool? ?? false,
      lastPractised: _dayOrNull(json['last_practised']),
      // Always the four milestones, in order, even from an older server.
      milestones: [
        for (final days in streakMilestones)
          given[days] ??
              StreakMilestone(
                days: days,
                reached: false,
                toGo: (days - current).clamp(0, days),
              ),
      ],
    );
  }
}

enum PracticeStatsRange { week, month, year }

/// When in the day a session started (design 6.10).
enum PracticeTimeOfDay {
  earlyMorning('early_morning'),
  morning('morning'),
  afternoon('afternoon'),
  evening('evening'),
  night('night');

  const PracticeTimeOfDay(this.key);

  /// The server's name.
  final String key;

  static PracticeTimeOfDay? parse(Object? value) {
    for (final bucket in values) {
      if (bucket.key == value) return bucket;
    }
    return null;
  }
}

/// One bar of the statistics chart: a day, a week or a month.
@immutable
class PracticeStatsBar {
  const PracticeStatsBar({
    required this.start,
    required this.end,
    required this.minutes,
    this.sessions = 0,
  });

  final DateTime start;
  final DateTime end;
  final int minutes;
  final int sessions;

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);

  factory PracticeStatsBar.fromJson(Map<String, dynamic> json) =>
      PracticeStatsBar(
        start: _day(json['start'] as String),
        end: _day(json['end'] as String),
        minutes: _int(json['minutes']),
        sessions: _int(json['sessions']),
      );
}

/// A most-practised row: a practice, or timer / hand logs with none.
@immutable
class PracticeTopRow {
  const PracticeTopRow({
    required this.kind,
    required this.count,
    this.practiceId,
    this.title = '',
    this.minutes = 0,
  });

  final String? practiceId;
  final String title;
  final PracticeLogKind kind;
  final int count;
  final int minutes;

  factory PracticeTopRow.fromJson(Map<String, dynamic> json) => PracticeTopRow(
    practiceId: _idOrNull(json['practice_id']),
    title: json['title'] as String? ?? '',
    kind: _kind(json['kind']),
    count: _int(json['count']),
    minutes: _int(json['minutes']),
  );
}

/// Statistics for this week, month or year (design 6.10).
@immutable
class PracticeStats {
  const PracticeStats({
    required this.range,
    required this.start,
    required this.end,
    required this.totalMinutes,
    required this.sessions,
    required this.days,
    required this.averageMinutes,
    required this.mostPractised,
    required this.timeOfDay,
    required this.series,
    this.peak,
  });

  final PracticeStatsRange range;
  final DateTime start;
  final DateTime end;
  final int totalMinutes;
  final int sessions;
  final int days;
  final int averageMinutes;
  final List<PracticeTopRow> mostPractised;
  final Map<PracticeTimeOfDay, int> timeOfDay;
  final PracticeTimeOfDay? peak;
  final List<PracticeStatsBar> series;

  factory PracticeStats.fromJson(
    PracticeStatsRange range,
    Map<String, dynamic> json,
  ) {
    final split = json['time_of_day'] as Map<String, dynamic>? ?? const {};
    return PracticeStats(
      range: range,
      start: _day(json['start'] as String),
      end: _day(json['end'] as String),
      totalMinutes: _int(json['total_minutes']),
      sessions: _int(json['sessions']),
      days: _int(json['days']),
      averageMinutes: _int(json['average_minutes']),
      mostPractised: [
        for (final row in (json['most_practised'] as List? ?? const []))
          PracticeTopRow.fromJson(row as Map<String, dynamic>),
      ],
      timeOfDay: {
        for (final bucket in PracticeTimeOfDay.values)
          bucket: _int(split[bucket.key]),
      },
      peak: PracticeTimeOfDay.parse(json['peak_time_of_day']),
      series: [
        for (final row in (json['series'] as List? ?? const []))
          PracticeStatsBar.fromJson(row as Map<String, dynamic>),
      ],
    );
  }
}

/// A month heading's totals in history ("3 days · 1 h 15 min").
@immutable
class PracticeMonthTotals {
  const PracticeMonthTotals({
    this.days = 0,
    this.minutes = 0,
    this.sessions = 0,
  });

  final int days;
  final int minutes;
  final int sessions;

  factory PracticeMonthTotals.fromJson(Map<String, dynamic> json) =>
      PracticeMonthTotals(
        days: _int(json['days']),
        minutes: _int(json['minutes']),
        sessions: _int(json['sessions']),
      );
}

/// One page of history (design 6.17), newest first.
@immutable
class PracticeHistoryPage {
  const PracticeHistoryPage({
    required this.results,
    this.page = 1,
    this.hasNext = false,
    this.months = const {},
  });

  final List<PracticeLogEntry> results;
  final int page;
  final bool hasNext;

  /// By `YYYY-MM`.
  final Map<String, PracticeMonthTotals> months;

  factory PracticeHistoryPage.fromJson(Map<String, dynamic> json) =>
      PracticeHistoryPage(
        results: [
          for (final row in (json['results'] as List? ?? const []))
            PracticeLogEntry.fromJson(row as Map<String, dynamic>),
        ],
        page: _int(json['page']).clamp(1, 1 << 30),
        hasNext: json['has_next'] as bool? ?? false,
        months: {
          for (final entry
              in (json['months'] as Map<String, dynamic>? ?? const {}).entries)
            if (entry.value is Map<String, dynamic>)
              entry.key: PracticeMonthTotals.fromJson(
                entry.value as Map<String, dynamic>,
              ),
        },
      );
}

/// `YYYY-MM` for a month.
String monthKey(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-'
    '${month.month.toString().padLeft(2, '0')}';

String _dateKey(DateTime day) =>
    '${monthKey(day)}-${day.day.toString().padLeft(2, '0')}';

class PracticeTrackingRepository {
  PracticeTrackingRepository(this._dio);

  final Dio _dio;

  Future<PracticeToday> today() async {
    final res = await _dio.get<Map<String, dynamic>>('practice/today');
    return PracticeToday.fromJson(res.data!);
  }

  Future<PracticeCalendarMonth> calendar(DateTime month) async {
    final first = DateTime(month.year, month.month);
    final res = await _dio.get<Map<String, dynamic>>(
      'practice/calendar',
      queryParameters: {'month': monthKey(first)},
    );
    return PracticeCalendarMonth.fromJson(first, res.data!);
  }

  Future<PracticeStreak> streak() async {
    final res = await _dio.get<Map<String, dynamic>>('practice/streak');
    return PracticeStreak.fromJson(res.data!);
  }

  Future<PracticeStats> stats(PracticeStatsRange range) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'practice/stats',
      queryParameters: {'range': range.name},
    );
    return PracticeStats.fromJson(range, res.data!);
  }

  /// History, newest first; [kind] null is every kind, [date] one day.
  Future<PracticeHistoryPage> history({
    PracticeLogKind? kind,
    int page = 1,
    DateTime? date,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'practice/history',
      queryParameters: {
        'page': page,
        'kind': ?kind?.name.toUpperCase(),
        if (date != null) 'date': _dateKey(date),
      },
    );
    return PracticeHistoryPage.fromJson(res.data!);
  }

  Future<int> weeklyGoal() async {
    final res = await _dio.get<Map<String, dynamic>>('practice/preferences');
    return _goal(res.data);
  }

  Future<int> setWeeklyGoal(int days) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      'practice/preferences',
      data: {'weekly_goal': days.clamp(weeklyGoalMin, weeklyGoalMax)},
    );
    return _goal(res.data);
  }

  static int _goal(Map<String, dynamic>? data) {
    final value = data?['weekly_goal'];
    return value is int
        ? value.clamp(weeklyGoalMin, weeklyGoalMax)
        : weeklyGoalDefault;
  }
}

final practiceTrackingRepositoryProvider = Provider<PracticeTrackingRepository>(
  (ref) => PracticeTrackingRepository(ref.watch(dioProvider)),
);

/// Today's tracker (6.7); null for a guest.
final practiceTodayProvider = FutureProvider.autoDispose<PracticeToday?>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(practiceTrackingRepositoryProvider).today();
});

/// One month of the calendar (6.8), keyed by its first day.
final practiceCalendarProvider = FutureProvider.autoDispose
    .family<PracticeCalendarMonth, DateTime>(
      (ref, month) =>
          ref.watch(practiceTrackingRepositoryProvider).calendar(month),
    );

/// One day's sessions (the calendar's day sheet).
final practiceDayLogsProvider = FutureProvider.autoDispose
    .family<List<PracticeLogEntry>, DateTime>((ref, day) async {
      final page = await ref
          .watch(practiceTrackingRepositoryProvider)
          .history(date: day);
      return page.results;
    });

final practiceStreakProvider = FutureProvider.autoDispose<PracticeStreak>(
  (ref) => ref.watch(practiceTrackingRepositoryProvider).streak(),
);

final practiceStatsProvider = FutureProvider.autoDispose
    .family<PracticeStats, PracticeStatsRange>(
      (ref, range) =>
          ref.watch(practiceTrackingRepositoryProvider).stats(range),
    );

/// Everything that shows practice numbers, refreshed after a change (a
/// log edited or deleted, the goal changed).
void refreshPracticeNumbers(WidgetRef ref) {
  ref.invalidate(practiceSummaryProvider);
  ref.invalidate(practiceTodayProvider);
  ref.invalidate(practiceCalendarProvider);
  ref.invalidate(practiceDayLogsProvider);
  ref.invalidate(practiceStreakProvider);
  ref.invalidate(practiceStatsProvider);
}
