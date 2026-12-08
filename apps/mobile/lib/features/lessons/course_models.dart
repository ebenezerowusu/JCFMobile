import 'package:flutter/foundation.dart';

import '../learning/learning_models.dart';
import 'teaching_models.dart';

/// Courses (designs 5.9–5.12). A course is a series broken into modules
/// and lessons. The server decides every lesson's state and which lesson
/// comes next; these models only read it.

/// How a lesson row looks on the course page. Always an icon and a word,
/// never colour alone.
enum CourseLessonState {
  completed,
  inProgress,

  /// Not started, and the lesson the course picks up at.
  next,
  notStarted,

  /// Waiting on another lesson (design 5.14).
  locked,

  /// Students only (design 5.13).
  premiumLocked,
}

/// One lesson in a course: the Continue learning lesson row plus its
/// place in the course.
@immutable
class CourseLesson {
  const CourseLesson({
    required this.lesson,
    required this.slug,
    required this.index,
    this.moduleLessonIndex,
    this.isNext = false,
    this.lockedReason = '',
    this.pathName = '',
  });

  final LessonSummary lesson;
  final String slug;

  /// 1-based, across the course.
  final int index;
  final int? moduleLessonIndex;
  final bool isNext;

  /// prerequisite | tier | expired | '' (open).
  final String lockedReason;

  /// What opens a tier-locked lesson ("InnerSpace path").
  final String pathName;

  String get title => lesson.title;

  CourseLessonState get state {
    final status = lesson.status;
    if (status == LessonStatus.completed) return CourseLessonState.completed;
    if (status == LessonStatus.locked || status == LessonStatus.unavailable) {
      final waiting =
          lockedReason == 'prerequisite' ||
          (lockedReason.isEmpty && lesson.prerequisite.blocks);
      return waiting
          ? CourseLessonState.locked
          : CourseLessonState.premiumLocked;
    }
    if (status == LessonStatus.inProgress) return CourseLessonState.inProgress;
    return isNext ? CourseLessonState.next : CourseLessonState.notStarted;
  }

  factory CourseLesson.fromJson(Map<String, dynamic> json) => CourseLesson(
    lesson: LessonSummary.fromJson(json),
    slug:
        json['slug'] as String? ??
        (json['destination'] as Map<String, dynamic>?)?['slug'] as String? ??
        '',
    index: json['index'] as int? ?? 1,
    moduleLessonIndex: json['module_lesson_index'] as int?,
    isNext: json['is_next'] as bool? ?? false,
    lockedReason: json['locked_reason'] as String? ?? '',
    pathName: json['path_name'] as String? ?? '',
  );
}

/// A module and its lessons. A course without modules has one group
/// with no [index] and no title.
@immutable
class CourseModule {
  const CourseModule({
    this.id,
    this.index,
    this.title = '',
    this.description = '',
    this.lessons = const [],
  });

  final int? id;
  final int? index;
  final String title;
  final String description;
  final List<CourseLesson> lessons;

  factory CourseModule.fromJson(Map<String, dynamic> json) => CourseModule(
    id: json['id'] as int?,
    index: json['index'] as int?,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    lessons: [
      for (final row in (json['lessons'] as List? ?? const []))
        CourseLesson.fromJson(row as Map<String, dynamic>),
    ],
  );
}

enum CoursePrimaryAction { start, resume, review }

/// The course page (design 5.10).
@immutable
class SeriesDetail {
  const SeriesDetail({
    required this.summary,
    this.modules = const [],
    this.resumeLesson,
    this.primaryAction,
    this.downloadTotalBytes = 0,
    this.downloadableCount = 0,
  });

  final SeriesSummary summary;

  /// What "Download all" would take, for the lessons this reader may
  /// download (D-123); 0 for a guest.
  final int downloadTotalBytes;
  final int downloadableCount;
  final List<CourseModule> modules;

  /// Where the primary action goes; null when nothing is open.
  final CourseLesson? resumeLesson;
  final CoursePrimaryAction? primaryAction;

  List<CourseLesson> get lessons => [
    for (final module in modules) ...module.lessons,
  ];

  factory SeriesDetail.fromJson(Map<String, dynamic> json) {
    final resume = json['resume_lesson'] as Map<String, dynamic>?;
    return SeriesDetail(
      summary: SeriesSummary.fromJson(json),
      modules: [
        for (final row in (json['modules'] as List? ?? const []))
          CourseModule.fromJson(row as Map<String, dynamic>),
      ],
      resumeLesson: resume == null ? null : CourseLesson.fromJson(resume),
      primaryAction: switch (json['primary_action']) {
        'start' => CoursePrimaryAction.start,
        'continue' => CoursePrimaryAction.resume,
        'review' => CoursePrimaryAction.review,
        _ => null,
      },
      downloadTotalBytes: json['download_total_bytes'] as int? ?? 0,
      downloadableCount: json['downloadable_count'] as int? ?? 0,
    );
  }
}

/// One module's row on the progress page.
@immutable
class ModuleProgress {
  const ModuleProgress({
    this.index,
    this.title = '',
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
    this.percent = 0,
    this.status = 'not_started',
  });

  final int? index;
  final String title;
  final int lessonsDone;
  final int lessonsTotal;
  final int percent;

  /// completed | in_progress | not_started | locked
  final String status;

  factory ModuleProgress.fromJson(Map<String, dynamic> json) => ModuleProgress(
    index: json['index'] as int?,
    title: json['title'] as String? ?? '',
    lessonsDone: json['lessons_done'] as int? ?? 0,
    lessonsTotal: json['lessons_total'] as int? ?? 0,
    percent: clampPercent(json['percent']),
    status: json['status'] as String? ?? 'not_started',
  );
}

/// The member's progress in one course (design 5.12).
@immutable
class CourseProgress {
  const CourseProgress({
    required this.slug,
    required this.title,
    this.category = 'other',
    this.percent = 0,
    this.status = 'not_started',
    this.lessonsDone = 0,
    this.lessonsTotal = 0,
    this.timeSpentSeconds = 0,
    this.timeLeftSeconds = 0,
    this.streakDays = 0,
    this.lastActivityAt,
    this.modules = const [],
    this.nextLesson,
    this.certificateEligible = false,
    this.certificateCode,
    this.certificateRevoked = false,
  });

  final String slug;
  final String title;
  final String category;
  final int percent;
  final String status;
  final int lessonsDone;
  final int lessonsTotal;

  /// Content time, not wall-clock time (D-143).
  final int timeSpentSeconds;
  final int timeLeftSeconds;
  final int streakDays;
  final DateTime? lastActivityAt;
  final List<ModuleProgress> modules;
  final CourseLesson? nextLesson;

  /// Every lesson done.
  final bool certificateEligible;

  /// The course certificate (D-168), once the server has issued it.
  final String? certificateCode;
  final bool certificateRevoked;

  bool get isComplete => status == 'completed';

  factory CourseProgress.fromJson(Map<String, dynamic> json) {
    final series = json['series'] as Map<String, dynamic>? ?? const {};
    final next = json['next_lesson'] as Map<String, dynamic>?;
    final last = json['last_activity_at'] as String?;
    final certificate = json['certificate'] as Map<String, dynamic>?;
    return CourseProgress(
      slug: series['slug'] as String? ?? '',
      title: series['title'] as String? ?? '',
      category: series['category'] as String? ?? 'other',
      percent: clampPercent(json['percent']),
      status: json['status'] as String? ?? 'not_started',
      lessonsDone: json['lessons_done'] as int? ?? 0,
      lessonsTotal: json['lessons_total'] as int? ?? 0,
      timeSpentSeconds: json['time_spent_seconds'] as int? ?? 0,
      timeLeftSeconds: json['time_left_seconds'] as int? ?? 0,
      streakDays: json['streak_days'] as int? ?? 0,
      lastActivityAt: last == null ? null : DateTime.tryParse(last)?.toLocal(),
      modules: [
        for (final row in (json['modules'] as List? ?? const []))
          ModuleProgress.fromJson(row as Map<String, dynamic>),
      ],
      nextLesson: next == null ? null : CourseLesson.fromJson(next),
      certificateEligible: certificate?['eligible'] as bool? ?? false,
      certificateCode: certificate?['code'] as String?,
      certificateRevoked: certificate?['status'] == 'revoked',
    );
  }
}
