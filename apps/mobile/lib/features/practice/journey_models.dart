import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../home/student_home_repository.dart' show StudentMentor;
import '../lessons/course_models.dart';
import 'practice_api.dart';
import 'practice_repository.dart';

/// The InnerSpace journey (designs 6.11–6.15, 6.18). A level is a module
/// of the student's enrolment course (D-06 proposal, D-102); the server
/// decides each level's state, its requirements and when it was completed
/// (D-07 working rule, D-187). These models only read it.

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

String? _id(Object? value) => value == null || value == '' ? null : '$value';

int _percent(Object? value) => value is num ? value.round().clamp(0, 100) : 0;

/// Where a level stands. Always drawn with an icon and words, never colour
/// alone.
enum JourneyLevelState {
  done,
  current,

  /// Open ahead of the current level: a course can be open throughout
  /// (D-142, D-188).
  open,
  locked;

  static JourneyLevelState parse(Object? value) => switch (value) {
    'done' => done,
    'current' => current,
    'open' => open,
    _ => locked,
  };
}

/// One level on the journey map (6.11).
@immutable
class JourneyLevel {
  const JourneyLevel({
    required this.id,
    required this.number,
    required this.title,
    this.summary = '',
    this.icon = '',
    this.state = JourneyLevelState.locked,
    this.percent = 0,
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
    this.startedAt,
    this.completedAt,
    this.notify = false,
  });

  /// JIVA's id: the level's course.
  final String id;
  final int number;
  final String title;
  final String summary;

  /// The badge staff picked (seed, lotus, mountain…); '' for the star.
  final String icon;
  final JourneyLevelState state;
  final int percent;
  final int lessonsDone;
  final int lessonsTotal;
  final DateTime? startedAt;
  final DateTime? completedAt;

  /// "Notify me when it opens" is on (6.14).
  final bool notify;

  factory JourneyLevel.fromJson(Map<String, dynamic> json) => JourneyLevel(
    id: _id(json['id']) ?? '',
    number: json['number'] as int? ?? 1,
    title: json['title'] as String? ?? '',
    summary: json['summary'] as String? ?? '',
    icon: json['icon'] as String? ?? '',
    state: JourneyLevelState.parse(json['state']),
    percent: _percent(json['percent']),
    lessonsDone: json['lessons_done'] as int? ?? 0,
    lessonsTotal: json['lessons_total'] as int? ?? 0,
    startedAt: _date(json['started_at']),
    completedAt: _date(json['completed_at']),
    notify: json['notify'] as bool? ?? false,
  );
}

/// The journey map (6.11). [hasJourney] is false for someone with no
/// enrolment, no course or a course without levels; [reason] says which.
@immutable
class Journey {
  const Journey({
    this.hasJourney = false,
    this.reason = '',
    this.seriesSlug,
    this.seriesTitle = '',
    this.programTitle = '',
    this.levelNumber,
    this.levelCount = 0,
    this.currentLevelId,
    this.percent = 0,
    this.levels = const [],
  });

  final bool hasJourney;

  /// no_enrolment | no_curriculum | no_levels
  final String reason;
  final String? seriesSlug;
  final String seriesTitle;
  final String programTitle;
  final int? levelNumber;
  final int levelCount;
  final String? currentLevelId;

  /// Lessons done across the whole course.
  final int percent;
  final List<JourneyLevel> levels;

  factory Journey.fromJson(Map<String, dynamic> json) => Journey(
    hasJourney: json['has_journey'] as bool? ?? false,
    reason: json['reason'] as String? ?? '',
    seriesSlug: json['series_slug'] as String?,
    seriesTitle: json['series_title'] as String? ?? '',
    programTitle: json['program_title'] as String? ?? '',
    levelNumber: json['level_number'] as int?,
    levelCount: json['level_count'] as int? ?? 0,
    currentLevelId: _id(json['current_level_id']),
    percent: _percent(json['percent']),
    levels: [
      for (final row in (json['levels'] as List? ?? const []))
        JourneyLevel.fromJson(row as Map<String, dynamic>),
    ],
  );
}

enum LevelRequirementKind {
  lessons,
  practiceDays,
  reflection,
  other;

  static LevelRequirementKind parse(Object? value) => switch (value) {
    'lessons' => lessons,
    'practice_days' => practiceDays,
    'reflection' => reflection,
    _ => other,
  };
}

/// One line of "To complete this level" (6.12).
@immutable
class LevelRequirement {
  const LevelRequirement({
    required this.kind,
    this.done = 0,
    this.required = 0,
    this.met = false,
    this.title = '',
    this.lessonSlug,
  });

  final LevelRequirementKind kind;
  final int done;
  final int required;
  final bool met;

  /// The reflection lesson's title, for a reflection.
  final String title;
  final String? lessonSlug;

  double get fraction =>
      required <= 0 ? (met ? 1 : 0) : (done / required).clamp(0.0, 1.0);

  factory LevelRequirement.fromJson(Map<String, dynamic> json) =>
      LevelRequirement(
        kind: LevelRequirementKind.parse(json['kind']),
        done: json['done'] as int? ?? 0,
        required: json['required'] as int? ?? 0,
        met: json['met'] as bool? ?? false,
        title: json['title'] as String? ?? '',
        lessonSlug: json['lesson_slug'] as String?,
      );
}

/// What is left before a locked level opens (6.14): the level its first
/// lesson waits on, and that level's remaining requirements.
@immutable
class LevelUnlock {
  const LevelUnlock({
    this.afterLevel,
    this.afterTitle = '',
    this.afterLevelId,
    this.prerequisiteTitle = '',
    this.prerequisiteSlug,
    this.lessonsLeft = 0,
    this.practiceDaysLeft = 0,
    this.reflectionTitle,
    this.reflectionDone = false,
  });

  final int? afterLevel;
  final String afterTitle;
  final String? afterLevelId;
  final String prerequisiteTitle;
  final String? prerequisiteSlug;
  final int lessonsLeft;
  final int practiceDaysLeft;

  /// Set when the level before has a reflection requirement.
  final String? reflectionTitle;
  final bool reflectionDone;

  factory LevelUnlock.fromJson(Map<String, dynamic> json) {
    final reflection = json['reflection'] as Map<String, dynamic>?;
    return LevelUnlock(
      afterLevel: json['after_level'] as int?,
      afterTitle: json['after_title'] as String? ?? '',
      afterLevelId: _id(json['after_level_id']),
      prerequisiteTitle: json['prerequisite_title'] as String? ?? '',
      prerequisiteSlug: json['prerequisite_slug'] as String?,
      lessonsLeft: json['lessons_left'] as int? ?? 0,
      practiceDaysLeft: json['practice_days_left'] as int? ?? 0,
      reflectionTitle: reflection?['title'] as String?,
      reflectionDone: reflection?['done'] as bool? ?? false,
    );
  }
}

/// One level's page (6.12), its lessons (6.13) and, when locked, what is
/// left to open it (6.14).
@immutable
class LevelDetail {
  const LevelDetail({
    required this.level,
    this.description = '',
    this.seriesSlug = '',
    this.seriesTitle = '',
    this.levelCount = 0,
    this.requirements = const [],
    this.lessons = const [],
    this.practices = const [],
    this.unlock,
    this.nextLesson,
    this.primaryAction,
    this.completionId,
  });

  final JourneyLevel level;
  final String description;
  final String seriesSlug;
  final String seriesTitle;
  final int levelCount;
  final List<LevelRequirement> requirements;

  /// The course page's lesson rows for this module, same six states.
  final List<CourseLesson> lessons;
  final List<Practice> practices;
  final LevelUnlock? unlock;
  final CourseLesson? nextLesson;
  final CoursePrimaryAction? primaryAction;

  /// The completion record certificates key on (D-168); null until done.
  final int? completionId;

  String get summary =>
      level.summary.isNotEmpty ? level.summary : description.trim();

  factory LevelDetail.fromJson(Map<String, dynamic> json) {
    final next = json['next_lesson'] as Map<String, dynamic>?;
    final unlock = json['unlock'] as Map<String, dynamic>?;
    return LevelDetail(
      level: JourneyLevel.fromJson(json),
      description: json['description'] as String? ?? '',
      seriesSlug: json['series_slug'] as String? ?? '',
      seriesTitle: json['series_title'] as String? ?? '',
      levelCount: json['level_count'] as int? ?? 0,
      requirements: [
        for (final row in (json['requirements'] as List? ?? const []))
          LevelRequirement.fromJson(row as Map<String, dynamic>),
      ],
      lessons: [
        for (final row in (json['lessons'] as List? ?? const []))
          CourseLesson.fromJson(row as Map<String, dynamic>),
      ],
      practices: [
        for (final row in (json['practices'] as List? ?? const []))
          Practice.fromJson(row as Map<String, dynamic>),
      ],
      unlock: unlock == null ? null : LevelUnlock.fromJson(unlock),
      nextLesson: next == null ? null : CourseLesson.fromJson(next),
      primaryAction: switch (json['primary_action']) {
        'start' => CoursePrimaryAction.start,
        'continue' => CoursePrimaryAction.resume,
        'review' => CoursePrimaryAction.review,
        _ => null,
      },
      completionId: json['completion_id'] as int?,
    );
  }
}

/// A completed level (6.15, 6.18), with the counts recorded when it was
/// completed.
@immutable
class CompletedLevel {
  const CompletedLevel({
    required this.id,
    required this.number,
    required this.title,
    this.summary = '',
    this.icon = '',
    this.completionId,
    this.startedAt,
    this.completedAt,
    this.daysTaken,
    this.lessonsDone = 0,
    this.practiceDays = 0,
    this.reflectionsDone = 0,
    this.certificateCode,
    this.certificateRevoked = false,
  });

  final String id;
  final int number;
  final String title;
  final String summary;
  final String icon;
  final int? completionId;

  /// The level's certificate (D-168), once the server has issued it.
  final String? certificateCode;
  final bool certificateRevoked;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? daysTaken;
  final int lessonsDone;
  final int practiceDays;
  final int reflectionsDone;

  factory CompletedLevel.fromJson(Map<String, dynamic> json) => CompletedLevel(
    id: _id(json['id']) ?? '',
    number: json['number'] as int? ?? 1,
    title: json['title'] as String? ?? '',
    summary: json['summary'] as String? ?? '',
    icon: json['icon'] as String? ?? '',
    completionId: json['completion_id'] as int?,
    startedAt: _date(json['started_at']),
    completedAt: _date(json['completed_at']),
    daysTaken: json['days_taken'] as int?,
    lessonsDone: json['lessons_done'] as int? ?? 0,
    practiceDays: json['practice_days'] as int? ?? 0,
    reflectionsDone: json['reflections_done'] as int? ?? 0,
    certificateCode: json['certificate_code'] as String?,
    certificateRevoked: json['certificate_status'] == 'revoked',
  );
}

/// The level after the completed ones ("Level 2 is next").
@immutable
class NextLevel {
  const NextLevel({
    required this.id,
    required this.number,
    this.title = '',
    this.percent = 0,
  });

  final String id;
  final int number;
  final String title;
  final int percent;

  static NextLevel? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return NextLevel(
      id: _id(json['id']) ?? '',
      number: json['number'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      percent: _percent(json['percent']),
    );
  }
}

/// Completed levels (6.18).
@immutable
class CompletedLevels {
  const CompletedLevels({
    this.hasJourney = false,
    this.results = const [],
    this.next,
  });

  final bool hasJourney;
  final List<CompletedLevel> results;
  final NextLevel? next;

  factory CompletedLevels.fromJson(Map<String, dynamic> json) =>
      CompletedLevels(
        hasJourney: json['has_journey'] as bool? ?? false,
        results: [
          for (final row in (json['results'] as List? ?? const []))
            CompletedLevel.fromJson(row as Map<String, dynamic>),
        ],
        next: NextLevel.fromJson(json['next']),
      );
}

/// The student's enrolment as the progress page shows it (6.15).
@immutable
class ProgressEnrolment {
  const ProgressEnrolment({
    required this.programTitle,
    this.seriesTitle = '',
    this.seriesSlug,
    this.cohort = '',
    this.status = 'active',
    this.enrolledAt,
  });

  final String programTitle;
  final String seriesTitle;
  final String? seriesSlug;
  final String cohort;

  /// active | paused | completed | expired | suspended
  final String status;
  final DateTime? enrolledAt;

  factory ProgressEnrolment.fromJson(Map<String, dynamic> json) =>
      ProgressEnrolment(
        programTitle: json['program_title'] as String? ?? '',
        seriesTitle: json['series_title'] as String? ?? '',
        seriesSlug: json['series_slug'] as String?,
        cohort: json['cohort'] as String? ?? '',
        status: json['status'] as String? ?? 'active',
        enrolledAt: _date(json['enrolled_at']),
      );
}

/// Student progress (6.15): one place for the enrolment, level, lessons,
/// practice, assignments, completed levels and mentor.
@immutable
class StudentProgress {
  const StudentProgress({
    this.enrolment,
    this.hasJourney = false,
    this.levelNumber,
    this.levelTitle = '',
    this.levelId,
    this.levelPercent = 0,
    this.levelCount = 0,
    this.percent = 0,
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
    this.practiceDays = 0,
    this.streakDays = 0,
    this.assignmentsDone = 0,
    this.assignmentsRequired = 0,
    this.completedLevels = const [],
    this.mentor,
  });

  /// Null for someone with no enrolment: the page shows its empty state.
  final ProgressEnrolment? enrolment;
  final bool hasJourney;
  final int? levelNumber;
  final String levelTitle;
  final String? levelId;
  final int levelPercent;
  final int levelCount;
  final int percent;
  final int lessonsDone;
  final int lessonsTotal;
  final int practiceDays;
  final int streakDays;
  final int assignmentsDone;
  final int assignmentsRequired;
  final List<CompletedLevel> completedLevels;
  final StudentMentor? mentor;

  bool get hasEnrolment => enrolment != null;

  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    final enrolment = json['enrolment'] as Map<String, dynamic>?;
    final mentor = json['mentor'] as Map<String, dynamic>?;
    return StudentProgress(
      enrolment: enrolment == null
          ? null
          : ProgressEnrolment.fromJson(enrolment),
      hasJourney: json['has_journey'] as bool? ?? false,
      levelNumber: json['level_number'] as int?,
      levelTitle: json['level_title'] as String? ?? '',
      levelId: _id(json['level_id']),
      levelPercent: _percent(json['level_percent']),
      levelCount: json['level_count'] as int? ?? 0,
      percent: _percent(json['percent']),
      lessonsDone: json['lessons_done'] as int? ?? 0,
      lessonsTotal: json['lessons_total'] as int? ?? 0,
      practiceDays: json['practice_days'] as int? ?? 0,
      streakDays: json['streak_days'] as int? ?? 0,
      assignmentsDone: json['assignments_done'] as int? ?? 0,
      assignmentsRequired: json['assignments_required'] as int? ?? 0,
      completedLevels: [
        for (final row in (json['completed_levels'] as List? ?? const []))
          CompletedLevel.fromJson(row as Map<String, dynamic>),
      ],
      mentor: mentor == null ? null : StudentMentor.fromJson(mentor),
    );
  }
}

// ---------------------------------------------------------------------------
// Repository & providers
// ---------------------------------------------------------------------------

/// The journey on JIVA (`/v1/journey…`), mapped in practice_api.dart.
class JourneyRepository {
  JourneyRepository(this._dio);

  final Dio _dio;

  /// Whether "Notify me when it opens" can be saved. JIVA has no level
  /// notifications yet (D-351), so the switch is hidden.
  bool get canNotify => false;

  Future<Journey> journey() async {
    final res = await _dio.get<Map<String, dynamic>>('journey');
    return journeyFromJiva(res.data ?? const {});
  }

  Future<LevelDetail> level(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('journey/levels/$id');
    return levelDetailFromJiva(res.data!);
  }

  Future<CompletedLevels> completed() async {
    final res = await _dio.get<Map<String, dynamic>>('journey/completed');
    return completedLevelsFromJiva(res.data ?? const {});
  }

  /// "Notify me when it opens" (6.14, D-171). Not on JIVA yet (D-351):
  /// nothing is sent and the switch stays off.
  Future<bool> setNotify(String id, {required bool enabled}) async => false;

  Future<StudentProgress> progress() async {
    final res = await _dio.get<Map<String, dynamic>>('journey/progress');
    return studentProgressFromJiva(res.data ?? const {});
  }
}

final journeyRepositoryProvider = Provider<JourneyRepository>(
  (ref) => JourneyRepository(ref.watch(dioProvider)),
);

final journeyProvider = FutureProvider.autoDispose<Journey>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(journeyRepositoryProvider).journey();
});

final levelDetailProvider = FutureProvider.autoDispose
    .family<LevelDetail, String>((ref, id) {
      ref.watch(authControllerProvider);
      return ref.watch(journeyRepositoryProvider).level(id);
    });

final completedLevelsProvider = FutureProvider.autoDispose<CompletedLevels>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(journeyRepositoryProvider).completed();
});

final studentProgressProvider = FutureProvider.autoDispose<StudentProgress>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(journeyRepositoryProvider).progress();
});

/// Everything that shows journey numbers, after a lesson or a notify
/// change.
void refreshJourney(WidgetRef ref) {
  ref.invalidate(journeyProvider);
  ref.invalidate(levelDetailProvider);
  ref.invalidate(completedLevelsProvider);
  ref.invalidate(studentProgressProvider);
}

/// Routes (under the Practice tab).
const journeyRoute = '/practice/journey';
const completedLevelsRoute = '/practice/journey/completed';
const studentProgressRoute = '/practice/progress';

/// A JIVA level id (a UUID).
bool isLevelId(String id) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
).hasMatch(id);
String levelRoute(String id) => '/practice/journey/levels/$id';
String levelLessonsRoute(String id) => '/practice/journey/levels/$id/lessons';
