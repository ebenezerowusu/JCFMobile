import 'learning_models.dart';

/// The JIVA API's "my learning" (`GET /v1/me/learning`, `/history`) as the
/// app's Continue Learning models.
///
/// JIVA lists teachings (`kind: ITEM`) and course lessons (`kind: LESSON`)
/// in one shape: no modules, enrolments, prerequisites or per-lesson
/// download state, so those read as absent (D-390). A lesson keeps its
/// course's slug in [LearningDestination.courseSlug] so it opens inside
/// its course.

/// The query parameters JIVA filters by. A content type JIVA has no
/// kind for (practice, quiz, …) is filtered in the app instead.
Map<String, String> hubParams(LearningFilter filter) {
  final params = <String, String>{};
  final status = filter.status;
  if (status != null && _statuses.contains(status)) {
    params['status'] = status.toUpperCase();
  }
  final kind = filter.contentType;
  if (kind != null && _kinds.contains(kind)) {
    params['kind'] = kind.toUpperCase();
  }
  return params;
}

const _kinds = {'video', 'audio', 'written'};

/// The course states JIVA knows; any other (paused, expired) finds none.
const _statuses = {'not_started', 'in_progress', 'completed'};

ContinueLearningPayload learningHubFromJiva(
  Map<String, dynamic> json, {
  LearningFilter filter = const LearningFilter(),
}) {
  final resume = json['resume'] as Map<String, dynamic>?;
  final kind = filter.contentType;
  final upNext =
      [
        for (final row in _rows(json['up_next'])) lessonSummaryFromEntry(row),
      ].where((l) {
        if (filter.downloadedOnly && !l.download.isAvailableOffline) {
          return false;
        }
        // JIVA's lessons are video, audio or written; any other type has none.
        return kind == null || _kinds.contains(kind);
      }).toList();
  final status = filter.status;
  final courses = [
    for (final row in _rows(json['courses'])) activeCourseFrom(row),
  ].where((c) => status == null || _statuses.contains(status)).toList();
  return ContinueLearningPayload(
    summary: learningSummaryFromJiva(
      json['summary'] as Map<String, dynamic>? ?? const {},
    ),
    activeCourses: LearningPage(results: courses),
    upNextLessons: LearningPage(results: upNext),
    fetchedAt: DateTime.now(),
    resumeItem: resume == null ? null : lessonSummaryFromEntry(resume),
    recommendations: [
      for (final row in _rows(json['recommended'])) recommendationFrom(row),
    ],
    inProgress: [
      for (final row in _rows(json['in_progress'])) lessonSummaryFromEntry(row),
    ],
  );
}

LearningSummary learningSummaryFromJiva(Map<String, dynamic> json) =>
    LearningSummary(
      completedLessons:
          (json['completed_lessons'] as int? ?? 0) +
          (json['completed_items'] as int? ?? 0),
      completedCourses: json['completed_courses'] as int? ?? 0,
      currentStreakDays: json['streak_days'] as int? ?? 0,
      totalLearningSeconds: json['total_seconds'] as int? ?? 0,
    );

/// A JIVA row (`EntryOut`): a teaching or a course lesson.
LessonSummary lessonSummaryFromEntry(Map<String, dynamic> json) {
  final id = '${json['id'] ?? ''}';
  final locked = json['locked'] as bool? ?? false;
  final completed = json['completed'] as bool? ?? false;
  final position = json['position_sec'] as int? ?? 0;
  final duration = json['duration_sec'] as int?;
  final kind = _kind(json['media_kind']);
  final course = json['course'] as Map<String, dynamic>?;
  final courseSlug = course?['slug'] as String?;
  return LessonSummary(
    lessonId: id,
    title: json['title'] as String? ?? '',
    type: lessonTypeFrom(kind),
    status: locked
        ? LessonStatus.locked
        : completed
        ? LessonStatus.completed
        : position > 0
        ? LessonStatus.inProgress
        : LessonStatus.notStarted,
    access: ContentAccess(
      allowed: !locked,
      requiredTier: locked ? 'premium' : 'general',
      restrictionReason: locked ? 'tier' : '',
    ),
    prerequisite: const LessonPrerequisite(required_: false, satisfied: true),
    download: const LearningDownload(
      downloadable: false,
      state: DownloadState.unavailable,
    ),
    destination: LearningDestination(
      type: kind,
      id: id,
      slug: _nonEmpty(json['slug'] as String?),
      courseSlug: _nonEmpty(courseSlug),
    ),
    courseTitle: course?['title'] as String? ?? '',
    imageUrl: json['thumbnail'] as String? ?? '',
    durationSeconds: duration,
    positionSeconds: position,
    progressPercentage: _percent(completed, position, duration),
    remainingSeconds: duration == null || duration <= 0
        ? null
        : (duration - position).clamp(0, duration),
    lastAccessedAt: _date(json['last_viewed_at']),
    kind: kind,
  );
}

ActiveCourse activeCourseFrom(Map<String, dynamic> json) {
  final id = '${json['id'] ?? ''}';
  final total = json['lesson_count'] as int? ?? 0;
  final done = json['completed_count'] as int? ?? 0;
  final locked = json['locked'] as bool? ?? false;
  final current = json['current_lesson'] as Map<String, dynamic>?;
  return ActiveCourse(
    courseId: id,
    title: json['title'] as String? ?? '',
    status: courseStatusFrom((json['status'] as String? ?? '').toLowerCase()),
    access: ContentAccess(
      allowed: !locked,
      requiredTier: locked ? 'premium' : 'general',
      restrictionReason: locked ? 'tier' : '',
    ),
    destination: LearningDestination(
      type: 'course',
      id: id,
      slug: _nonEmpty(json['slug'] as String?),
    ),
    description: json['subtitle'] as String? ?? '',
    imageUrl: json['cover_image'] as String? ?? '',
    totalLessons: total,
    completedLessons: done,
    progressPercentage: total == 0 ? 0 : clampPercent(done * 100 / total),
    currentLessonId: current == null ? null : '${current['id']}',
    lastAccessedAt: _date(json['last_viewed_at']),
  );
}

CourseRecommendation recommendationFrom(Map<String, dynamic> json) {
  final id = '${json['id'] ?? ''}';
  return CourseRecommendation(
    courseId: id,
    title: json['title'] as String? ?? '',
    destination: LearningDestination(
      type: 'course',
      id: id,
      slug: _nonEmpty(json['slug'] as String?),
    ),
    imageUrl: json['cover_image'] as String? ?? '',
    lessonCount: json['lesson_count'] as int? ?? 0,
    accessLevel: (json['locked'] as bool? ?? false) ? 'premium' : 'general',
    recommendationReason: json['subtitle'] as String? ?? '',
  );
}

/// One page of `GET /v1/me/learning/history`.
HistoryPage historyFromJiva(Map<String, dynamic> json) => HistoryPage(
  results: [for (final row in _rows(json['items'])) historyEntryFrom(row)],
  nextOffset: json['next_offset'] as int?,
);

HistoryEntry historyEntryFrom(Map<String, dynamic> json) {
  final completed = json['completed'] as bool? ?? false;
  final position = json['position_sec'] as int? ?? 0;
  final duration = json['duration_sec'] as int?;
  final course = json['course'] as Map<String, dynamic>?;
  return HistoryEntry(
    lessonId: '${json['id'] ?? ''}',
    slug: json['slug'] as String? ?? '',
    courseSlug: _nonEmpty(course?['slug'] as String?),
    title: json['title'] as String? ?? '',
    kind: _kind(json['media_kind']),
    lastViewedAt: _date(json['last_viewed_at']) ?? DateTime.now(),
    imageUrl: json['thumbnail'] as String? ?? '',
    durationSeconds: duration,
    progressPercentage: _percent(completed, position, duration),
    completed: completed,
  );
}

Iterable<Map<String, dynamic>> _rows(Object? raw) =>
    (raw as List? ?? const []).cast<Map<String, dynamic>>();

/// VIDEO / AUDIO → video / audio; nothing to play → written.
String _kind(Object? mediaKind) => switch (mediaKind) {
  'VIDEO' => 'video',
  'AUDIO' => 'audio',
  _ => 'written',
};

int _percent(bool completed, int position, int? duration) {
  if (completed) return 100;
  if (duration == null || duration <= 0) return 0;
  return clampPercent(position * 100 / duration);
}

String? _nonEmpty(String? value) =>
    (value == null || value.isEmpty) ? null : value;

DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;
