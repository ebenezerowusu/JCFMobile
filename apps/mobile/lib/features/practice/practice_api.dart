import '../lessons/course_api.dart' show courseLessonFromRow;
import '../lessons/course_models.dart';
import 'journey_models.dart';
import 'practice_repository.dart';

/// The JIVA API's practice library and journey (`/v1/practice/…`,
/// `/v1/journey/…`) as the practice screens' models.
///
/// The tracking answers (today, calendar, streak, stats, history) use the
/// field names those models already read, so practice_tracking.dart reads
/// them directly; what differs is mapped here.
///
/// The journey is JIVA's Inner Space main courses, one level per course,
/// in course order: a level's id is its course's id and its lessons open
/// in that course. What JIVA has not (yet): "Notify me when it opens",
/// practice-day and reflection requirements, assignments, a mentor, level
/// badges, completion records and level certificates. Those parts stay
/// hidden or empty (D-351, D-352).

/// ISO 639-1 codes to the names the practice screens translate.
const _languageNames = {
  'en': 'english',
  'tw': 'twi',
  'fr': 'french',
  'es': 'spanish',
  'de': 'german',
  'pt': 'portuguese',
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

String? _id(Object? value) => value == null || value == '' ? null : '$value';

int _int(Object? value) => value is num ? value.toInt() : 0;

/// public | signed_in | members | students, from JIVA's audience and
/// program. "Anyone signed in" is its own tier, not "members".
String _audience(Map<String, dynamic> json) => switch (json['audience']) {
  'PUBLIC' => 'public',
  'SIGNED_IN' => 'signed_in',
  'PROGRAM_MEMBERS' when json['program'] == 'INNER_SPACE' => 'students',
  _ => 'members',
};

/// A practice (`PracticeOut`). A locked one comes without audio.
Practice practiceFromJiva(Map<String, dynamic> json) {
  final summary = json['summary'] as String? ?? '';
  final level = json['level'];
  final audience = _audience(json);
  return Practice(
    id: _id(json['id']) ?? '',
    slug: json['slug'] as String? ?? '',
    title: json['title'] as String? ?? '',
    description: summary.isNotEmpty
        ? summary
        : (json['instructions'] as String? ?? '').trim(),
    category: (json['category'] as String? ?? 'meditation').toLowerCase(),
    minutes: json['minutes'] as int? ?? 10,
    audioUrl: json['audio_url'] as String? ?? '',
    audience: audience,
    isFree: json['is_free'] as bool? ?? audience == 'public',
    imageUrl: json['image'] as String? ?? '',
    guide: json['guide'] as String? ?? '',
    languages: [
      for (final code in (json['languages'] as List? ?? const []))
        if (code is String) _languageNames[code] ?? code,
    ],
    steps: [
      for (final step in (json['steps'] as List? ?? const []))
        if (step is Map<String, dynamic>) PracticeStep.fromJson(step),
    ],
    level: level is Map<String, dynamic> && level['number'] is int
        ? PracticeLevel(
            number: level['number'] as int,
            title: level['title'] as String? ?? '',
            seriesSlug: level['course'] as String? ?? '',
          )
        : null,
    locked: json['locked'] as bool? ?? false,
  );
}

/// The practice home (`SummaryOut`).
PracticeSummary summaryFromJiva(Map<String, dynamic> json) => PracticeSummary(
  streakDays: _int(json['streak_days']),
  week: [
    for (final day in (json['week'] as List? ?? const []))
      WeekDay.fromJson(day as Map<String, dynamic>),
  ],
  weekTotal: _int(json['week_total']),
  weekDaysDone: _int(json['week_days_done']),
  weeklyGoal: json['weekly_goal'] as int? ?? 5,
  goalPercent: _int(json['goal_percent']),
  doneToday: json['done_today'] as bool? ?? false,
  todaysPractice: json['todays_practice'] is Map<String, dynamic>
      ? practiceFromJiva(json['todays_practice'] as Map<String, dynamic>)
      : null,
  practices: [
    for (final row in (json['practices'] as List? ?? const []))
      practiceFromJiva(row as Map<String, dynamic>),
  ],
);

// ---------------------------------------------------------------------------
// The journey
// ---------------------------------------------------------------------------

JourneyLevel _level(Map<String, dynamic> json) => JourneyLevel(
  id: _id(json['id']) ?? '',
  number: json['number'] as int? ?? 1,
  title: json['title'] as String? ?? '',
  summary: json['summary'] as String? ?? '',
  icon: json['icon'] as String? ?? '',
  state: JourneyLevelState.parse(json['state']),
  percent: _int(json['percent']).clamp(0, 100),
  lessonsDone: _int(json['lessons_done']),
  lessonsTotal: _int(json['lessons_total']),
  startedAt: _date(json['started_at']),
  completedAt: _date(json['completed_at']),
);

/// The journey map (`JourneyOut`).
Journey journeyFromJiva(Map<String, dynamic> json) => Journey(
  hasJourney: json['has_journey'] as bool? ?? false,
  reason: json['reason'] as String? ?? '',
  programTitle: json['program_title'] as String? ?? '',
  levelNumber: json['level_number'] as int?,
  levelCount: _int(json['level_count']),
  currentLevelId: _id(json['current_level_id']),
  percent: _int(json['percent']).clamp(0, 100),
  levels: [
    for (final row in (json['levels'] as List? ?? const []))
      _level(row as Map<String, dynamic>),
  ],
);

/// One level (`LevelDetailOut`): its lessons are its course's outline rows.
LevelDetail levelDetailFromJiva(Map<String, dynamic> json) {
  final next = json['next_lesson'] as Map<String, dynamic>?;
  final nextSlug = next?['slug'] as String?;
  final lessons = [
    for (final (i, row) in (json['lessons'] as List? ?? const []).indexed)
      courseLessonFromRow(
        row as Map<String, dynamic>,
        index: i + 1,
        isNext:
            nextSlug != null &&
            json['primary_action'] != 'review' &&
            row['slug'] == nextSlug,
      ),
  ];
  final unlock = json['unlock'] as Map<String, dynamic>?;
  return LevelDetail(
    level: _level(json),
    description: json['description'] as String? ?? '',
    seriesSlug: json['course'] as String? ?? '',
    seriesTitle: json['course_title'] as String? ?? '',
    levelCount: _int(json['level_count']),
    requirements: [
      for (final row in (json['requirements'] as List? ?? const []))
        LevelRequirement.fromJson(row as Map<String, dynamic>),
    ],
    lessons: lessons,
    practices: [
      for (final row in (json['practices'] as List? ?? const []))
        practiceFromJiva(row as Map<String, dynamic>),
    ],
    unlock: unlock == null
        ? null
        : LevelUnlock(
            afterLevel: unlock['after_level'] as int?,
            afterTitle: unlock['after_title'] as String? ?? '',
            afterLevelId: _id(unlock['after_level_id']),
            prerequisiteTitle: unlock['prerequisite_title'] as String? ?? '',
            prerequisiteSlug: unlock['prerequisite_slug'] as String?,
            lessonsLeft: _int(unlock['lessons_left']),
            practiceDaysLeft: _int(unlock['practice_days_left']),
          ),
    nextLesson: nextSlug == null
        ? null
        : lessons.where((l) => l.slug == nextSlug).firstOrNull,
    primaryAction: switch (json['primary_action']) {
      'start' => CoursePrimaryAction.start,
      'continue' => CoursePrimaryAction.resume,
      'review' => CoursePrimaryAction.review,
      _ => null,
    },
  );
}

CompletedLevel _completed(Map<String, dynamic> json) => CompletedLevel(
  id: _id(json['id']) ?? '',
  number: json['number'] as int? ?? 1,
  title: json['title'] as String? ?? '',
  summary: json['summary'] as String? ?? '',
  icon: json['icon'] as String? ?? '',
  startedAt: _date(json['started_at']),
  completedAt: _date(json['completed_at']),
  daysTaken: json['days_taken'] as int?,
  lessonsDone: _int(json['lessons_done']),
  practiceDays: _int(json['practice_days']),
);

/// Completed levels (`CompletedLevelsOut`).
CompletedLevels completedLevelsFromJiva(Map<String, dynamic> json) {
  final next = json['next'] as Map<String, dynamic>?;
  return CompletedLevels(
    hasJourney: json['has_journey'] as bool? ?? false,
    results: [
      for (final row in (json['results'] as List? ?? const []))
        _completed(row as Map<String, dynamic>),
    ],
    next: next == null
        ? null
        : NextLevel(
            id: _id(next['id']) ?? '',
            number: next['number'] as int? ?? 1,
            title: next['title'] as String? ?? '',
            percent: _int(next['percent']).clamp(0, 100),
          ),
  );
}

/// The progress page (`ProgressOut`). The enrolment is the Inner Space
/// membership; an ended one reads as expired.
StudentProgress studentProgressFromJiva(Map<String, dynamic> json) {
  final enrolment = json['enrolment'] as Map<String, dynamic>?;
  return StudentProgress(
    enrolment: enrolment == null
        ? null
        : ProgressEnrolment(
            programTitle: enrolment['program_title'] as String? ?? '',
            status: switch (enrolment['status']) {
              'active' => 'active',
              'paused' => 'paused',
              _ => 'expired',
            },
            enrolledAt: _date(enrolment['enrolled_at']),
          ),
    hasJourney: json['has_journey'] as bool? ?? false,
    levelNumber: json['level_number'] as int?,
    levelTitle: json['level_title'] as String? ?? '',
    levelId: _id(json['level_id']),
    levelPercent: _int(json['level_percent']).clamp(0, 100),
    levelCount: _int(json['level_count']),
    percent: _int(json['percent']).clamp(0, 100),
    lessonsDone: _int(json['lessons_done']),
    lessonsTotal: _int(json['lessons_total']),
    practiceDays: _int(json['practice_days']),
    streakDays: _int(json['streak_days']),
    completedLevels: [
      for (final row in (json['completed_levels'] as List? ?? const []))
        _completed(row as Map<String, dynamic>),
    ],
  );
}
