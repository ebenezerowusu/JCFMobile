import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'practice_api.dart';

/// The design's four practice categories (D-162). [other] is anything the
/// app does not know yet, shown without a category label.
enum PracticeCategory {
  meditation,
  breath,
  body,
  sleep,
  other;

  /// The server's value; the pre-D-162 values still read sensibly
  /// (breathing is breath, the rest meditation).
  static PracticeCategory parse(String? value) =>
      switch (value?.toLowerCase()) {
        'meditation' || 'morning' || 'reflection' || 'general' => meditation,
        'breath' || 'breathing' => breath,
        'body' => body,
        'sleep' => sleep,
        _ => other,
      };
}

/// The library's length chips (D-162): up to 10, 10–20 and over 20
/// minutes.
enum PracticeLength {
  any,
  short,
  medium,
  long;

  bool matches(int minutes) => switch (this) {
    any => true,
    short => minutes <= 10,
    medium => minutes > 10 && minutes <= 20,
    long => minutes > 20,
  };
}

/// One step of "How it unfolds" (design 6.3). [startSeconds] is where it
/// begins in the guided audio, so the session can follow along.
class PracticeStep {
  const PracticeStep({
    required this.title,
    this.detail = '',
    this.startSeconds,
  });

  final String title;
  final String detail;
  final int? startSeconds;

  factory PracticeStep.fromJson(Map<String, dynamic> json) => PracticeStep(
    title: json['title'] as String? ?? '',
    detail: json['detail'] as String? ?? '',
    startSeconds: json['start_seconds'] as int?,
  );
}

/// The journey level a practice belongs to ("Level 2").
class PracticeLevel {
  const PracticeLevel({
    required this.number,
    this.title = '',
    this.seriesSlug = '',
  });

  final int number;
  final String title;
  final String seriesSlug;

  static PracticeLevel? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final number = json['number'];
    if (number is! int) return null;
    return PracticeLevel(
      number: number,
      title: json['title'] as String? ?? '',
      seriesSlug: json['series_slug'] as String? ?? '',
    );
  }
}

class Practice {
  const Practice({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.minutes,
    this.slug = '',
    this.audioUrl = '',
    this.audience = 'members',
    this.isFree = false,
    this.imageUrl = '',
    this.guide = '',
    this.languages = const [],
    this.steps = const [],
    this.level,
    this.locked = false,
  });

  /// JIVA's UUID.
  final String id;
  final String slug;
  final String title;
  final String description;
  final String category;
  final int minutes;
  final String audioUrl;

  /// public | members | students — who may open it.
  final String audience;

  /// A free intro practice (the server derives it from a public audience).
  final bool isFree;
  final String imageUrl;

  /// Who guides it ("Dr. Baffour Jan").
  final String guide;

  /// Language codes of the guidance ("english", "twi").
  final List<String> languages;
  final List<PracticeStep> steps;
  final PracticeLevel? level;

  /// A students-only practice waiting for a later level (D-167). The
  /// server sends no audio for it.
  final bool locked;

  PracticeCategory get kind => PracticeCategory.parse(category);

  /// Which access badge the library shows (design 4.9).
  PracticeAccess get access => isFree || audience == 'public'
      ? PracticeAccess.free
      : audience == 'students'
      ? PracticeAccess.student
      : audience == 'signed_in'
      ? PracticeAccess.signedIn
      : PracticeAccess.members;

  bool get hasAudio => audioUrl.isNotEmpty && !locked;

  /// The route of its detail page (design 6.3); the id when an older
  /// server sends no slug.
  String get route => '/practice/${slug.isEmpty ? id : slug}';

  /// Minutes each step lasts, from one start to the next and the last to
  /// the end; null where a start is missing.
  List<int?> get stepMinutes => [
    for (var i = 0; i < steps.length; i++)
      _stepMinutes(
        steps[i].startSeconds,
        i + 1 < steps.length ? steps[i + 1].startSeconds : minutes * 60,
      ),
  ];

  static int? _stepMinutes(int? start, int? end) {
    if (start == null || end == null || end <= start) return null;
    final value = ((end - start) / 60).round();
    return value < 1 ? 1 : value;
  }

  /// The step playing at [position], or -1 before the first timed step
  /// (or when no step has a start time).
  int stepAt(Duration position) {
    var index = -1;
    for (var i = 0; i < steps.length; i++) {
      final start = steps[i].startSeconds;
      if (start != null && position.inSeconds >= start) index = i;
    }
    return index;
  }

  bool get followsSteps => steps.any((s) => s.startSeconds != null);

  factory Practice.fromJson(Map<String, dynamic> json) {
    final audience = json['audience'] as String? ?? 'members';
    return Practice(
      id: '${json['id'] ?? ''}',
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: (json['category'] as String? ?? 'meditation').toLowerCase(),
      minutes: json['minutes'] as int? ?? 10,
      audioUrl: json['audio_url'] as String? ?? '',
      audience: audience,
      isFree: json['is_free'] as bool? ?? audience == 'public',
      imageUrl: json['image_url'] as String? ?? '',
      guide: json['guide'] as String? ?? '',
      languages: [
        for (final code in (json['languages'] as List? ?? []))
          if (code is String) code,
      ],
      steps: [
        for (final step in (json['steps'] as List? ?? []))
          if (step is Map<String, dynamic>) PracticeStep.fromJson(step),
      ],
      level: PracticeLevel.fromJson(json['level']),
      locked: json['locked'] as bool? ?? false,
    );
  }
}

/// The library's access badges: Free, Signed in (anyone with an account),
/// Members (of a programme) and Student.
enum PracticeAccess { free, signedIn, members, student }

class WeekDay {
  const WeekDay({required this.date, required this.count, required this.done});

  final DateTime date;
  final int count;
  final bool done;

  factory WeekDay.fromJson(Map<String, dynamic> json) => WeekDay(
    date: DateTime.parse(json['date'] as String),
    count: json['count'] as int? ?? 0,
    done: json['done'] as bool? ?? false,
  );
}

/// The design-27 summary.
class PracticeSummary {
  const PracticeSummary({
    required this.streakDays,
    required this.week,
    required this.weekTotal,
    required this.weekDaysDone,
    required this.weeklyGoal,
    required this.goalPercent,
    required this.doneToday,
    required this.todaysPractice,
    required this.practices,
  });

  final int streakDays;
  final List<WeekDay> week;
  final int weekTotal;
  final int weekDaysDone;
  final int weeklyGoal;
  final int goalPercent;
  final bool doneToday;
  final Practice? todaysPractice;
  final List<Practice> practices;

  factory PracticeSummary.fromJson(Map<String, dynamic> json) =>
      PracticeSummary(
        streakDays: json['streak_days'] as int? ?? 0,
        week: [
          for (final day in (json['week'] as List? ?? []))
            WeekDay.fromJson(day as Map<String, dynamic>),
        ],
        weekTotal: json['week_total'] as int? ?? 0,
        weekDaysDone: json['week_days_done'] as int? ?? 0,
        weeklyGoal: json['weekly_goal'] as int? ?? 7,
        goalPercent: json['goal_percent'] as int? ?? 0,
        doneToday: json['done_today'] as bool? ?? false,
        todaysPractice: json['todays_practice'] == null
            ? null
            : Practice.fromJson(
                json['todays_practice'] as Map<String, dynamic>,
              ),
        practices: [
          for (final practice in (json['practices'] as List? ?? []))
            Practice.fromJson(practice as Map<String, dynamic>),
        ],
      );
}

/// How a session came to be logged (D-163).
enum PracticeLogKind { guided, timer, logged }

/// The five moods of "How do you feel?" (design 6.6; D-163).
enum PracticeMood { restless, tired, steady, calm, clear }

/// What the server said about a new log.
class PracticeLogResult {
  const PracticeLogResult({required this.id, required this.streakDays});

  final String id;
  final int streakDays;
}

class PracticeRepository {
  PracticeRepository(this._dio);

  final Dio _dio;

  /// The library (`/v1/practice/practices`), mapped in practice_api.dart.
  Future<List<Practice>> list() async {
    final res = await _dio.get<List<dynamic>>('practice/practices');
    return [
      for (final row in (res.data ?? const []))
        practiceFromJiva(row as Map<String, dynamic>),
    ];
  }

  Future<Practice> detail(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'practice/practices/$slug',
    );
    return practiceFromJiva(res.data!);
  }

  Future<PracticeSummary> summary() async {
    final res = await _dio.get<Map<String, dynamic>>('practice/summary');
    return summaryFromJiva(res.data!);
  }

  /// Records a session. A guided session needs [practiceId]; a timer or
  /// hand log may have none.
  Future<PracticeLogResult> log({
    required PracticeLogKind kind,
    String? practiceId,
    int? minutes,
    DateTime? startedAt,
    PracticeMood? mood,
    String note = '',
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'practice/logs',
      data: {
        'kind': kind.name.toUpperCase(),
        'practice_id': ?practiceId,
        'minutes': ?minutes,
        if (startedAt != null)
          'started_at': startedAt.toUtc().toIso8601String(),
        if (mood != null) 'mood': mood.name.toUpperCase(),
        if (note.isNotEmpty) 'note': note,
      },
    );
    final data = res.data ?? const {};
    return PracticeLogResult(
      id: '${data['id'] ?? ''}',
      streakDays: data['streak_days'] as int? ?? 0,
    );
  }

  /// Adds the mood and note after the session; an empty note clears it.
  Future<void> updateLog(String id, {PracticeMood? mood, String? note}) async {
    await _dio.patch<Object?>(
      'practice/logs/$id',
      data: {'mood': mood?.name.toUpperCase() ?? '', 'note': ?note},
    );
  }

  Future<void> deleteLog(String id) async {
    await _dio.delete<Object?>('practice/logs/$id');
  }
}

final practiceRepositoryProvider = Provider<PracticeRepository>(
  (ref) => PracticeRepository(ref.watch(dioProvider)),
);

/// Guest-visible practice library.
final practiceListProvider = FutureProvider.autoDispose<List<Practice>>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(practiceRepositoryProvider).list();
});

/// One practice (design 6.3), by slug.
final practiceDetailProvider = FutureProvider.autoDispose
    .family<Practice, String>((ref, slug) {
      ref.watch(authControllerProvider);
      return ref.watch(practiceRepositoryProvider).detail(slug);
    });

/// Member practice dashboard (null for guests).
final practiceSummaryProvider = FutureProvider.autoDispose<PracticeSummary?>((
  ref,
) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(practiceRepositoryProvider).summary();
});
