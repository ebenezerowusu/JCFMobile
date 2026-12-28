import 'package:jcf_models/jcf_models.dart';

import '../learning/learning_models.dart';
import 'course_models.dart';
import 'teaching_api.dart' show readMinutesFor;
import 'teaching_models.dart';

/// The JIVA API's courses (`/v1/learning/courses…`) as the course screens'
/// models (designs 5.9–5.12).
///
/// What JIVA has: courses with their lessons in order, which are locked,
/// the reader's place in each lesson and whether it is finished, free
/// preview lessons, and each lesson's video or audio (one per language)
/// and notes. What it has not (yet): modules, course categories, a
/// facilitator, a course's total length, lessons waiting on another,
/// downloads, certificates, a "Start here" course and course resources.
/// Those parts of the screens stay hidden (D-346).

/// A course card (`CourseOut`).
SeriesSummary seriesFromCourse(Map<String, dynamic> json) {
  final total = json['lesson_count'] as int? ?? 0;
  final done = json['completed_count'] as int? ?? 0;
  final subtitle = json['subtitle'] as String? ?? '';
  final description = json['description'] as String? ?? '';
  return SeriesSummary(
    id: '${json['id'] ?? ''}',
    slug: json['slug'] as String? ?? '',
    title: json['title'] as String? ?? '',
    description: description.isNotEmpty ? description : subtitle,
    coverUrl: json['cover_image'] as String? ?? '',
    teachingCount: total,
    // Every JIVA course needs a membership of its program; only preview
    // lessons are free.
    isFree: false,
    audience: json['program'] == 'INNER_SPACE' ? 'students' : 'members',
    progress: courseProgressSummary(done, total),
  );
}

CourseProgressSummary courseProgressSummary(int done, int total) =>
    CourseProgressSummary(
      percent: total == 0 ? 0 : (done * 100 ~/ total).clamp(0, 100),
      status: done == 0
          ? 'not_started'
          : done >= total
          ? 'completed'
          : 'in_progress',
      lessonsDone: done,
      lessonsTotal: total,
    );

/// The course page (`CourseDetailOut`): one group of lessons with no
/// module, the lesson the course picks up at, and the primary action.
SeriesDetail seriesDetailFromCourse(Map<String, dynamic> json) {
  final rows = [
    for (final row in (json['lessons'] as List? ?? const []))
      row as Map<String, dynamic>,
  ];
  // The first open lesson not yet finished: where Start / Continue goes.
  final nextIndex = rows.indexWhere(
    (r) =>
        !(r['locked'] as bool? ?? false) && !(r['completed'] as bool? ?? false),
  );
  final lessons = [
    for (final (i, row) in rows.indexed)
      courseLessonFromRow(row, index: i + 1, isNext: i == nextIndex),
  ];
  final done = lessons.where((l) => l.lesson.isCompleted).length;
  final open = lessons.where((l) => !l.lesson.isLocked).toList();
  final allOpenDone =
      open.isNotEmpty && open.every((l) => l.lesson.isCompleted);

  final CourseLesson? resume;
  final CoursePrimaryAction? action;
  if (nextIndex >= 0) {
    resume = lessons[nextIndex];
    action = done == 0 && resume.lesson.status == LessonStatus.notStarted
        ? CoursePrimaryAction.start
        : CoursePrimaryAction.resume;
  } else if (allOpenDone) {
    resume = open.first;
    action = CoursePrimaryAction.review;
  } else {
    resume = null;
    action = null;
  }

  final summary = seriesFromCourse(json);
  return SeriesDetail(
    summary: SeriesSummary(
      id: summary.id,
      slug: summary.slug,
      title: summary.title,
      description: summary.description,
      coverUrl: summary.coverUrl,
      teachingCount: lessons.length,
      totalDurationSeconds: lessons.fold(
        0,
        (sum, l) => sum + (l.lesson.durationSeconds ?? 0),
      ),
      isFree: false,
      firstLessonSlug: lessons.isEmpty ? null : lessons.first.slug,
      audience: summary.audience,
      progress: courseProgressSummary(done, lessons.length),
    ),
    modules: [CourseModule(lessons: lessons)],
    resumeLesson: resume,
    primaryAction: action,
  );
}

/// One lesson in a course outline (`LessonRowOut`). JIVA's ids are UUIDs;
/// the row's number in the course stands in for the old numeric id.
CourseLesson courseLessonFromRow(
  Map<String, dynamic> row, {
  required int index,
  bool isNext = false,
}) {
  final locked = row['locked'] as bool? ?? false;
  final completed = row['completed'] as bool? ?? false;
  final position = row['position_sec'] as int? ?? 0;
  final duration = row['duration_sec'] as int?;
  final kind = _kind(row['kind'] as String?);
  final slug = row['slug'] as String? ?? '';
  return CourseLesson(
    slug: slug,
    index: index,
    isNext: isNext,
    lockedReason: locked ? 'tier' : '',
    lesson: LessonSummary(
      lessonId: '$index',
      title: row['title'] as String? ?? '',
      type: lessonTypeFrom(kind),
      kind: kind,
      status: locked
          ? LessonStatus.locked
          : completed
          ? LessonStatus.completed
          : position > 0
          ? LessonStatus.inProgress
          : LessonStatus.notStarted,
      access: ContentAccess(
        allowed: !locked,
        restrictionReason: locked ? 'tier' : '',
      ),
      prerequisite: const LessonPrerequisite(required_: false, satisfied: true),
      download: const LearningDownload(
        downloadable: false,
        state: DownloadState.notDownloaded,
      ),
      destination: LearningDestination(type: kind, id: '$index', slug: slug),
      imageUrl: row['thumbnail'] as String? ?? '',
      durationSeconds: duration,
      positionSeconds: position,
      progressPercentage: completed
          ? 100
          : duration == null || duration <= 0
          ? 0
          : (position * 100 ~/ duration).clamp(0, 100),
    ),
  );
}

/// The member's progress page (design 5.12), worked out from the course
/// page: JIVA keeps no time spent, streak or certificate for a course.
CourseProgress courseProgressFromDetail(SeriesDetail detail) {
  final lessons = detail.lessons;
  final done = lessons.where((l) => l.lesson.isCompleted).length;
  final summary = courseProgressSummary(done, lessons.length);
  var spent = 0;
  var left = 0;
  for (final l in lessons) {
    final length = l.lesson.durationSeconds ?? 0;
    final watched = l.lesson.isCompleted
        ? length
        : (l.lesson.positionSeconds ?? 0).clamp(0, length);
    spent += watched;
    left += length - watched;
  }
  return CourseProgress(
    slug: detail.summary.slug,
    title: detail.summary.title,
    percent: summary.percent,
    status: summary.status,
    lessonsDone: done,
    lessonsTotal: lessons.length,
    timeSpentSeconds: spent,
    timeLeftSeconds: left,
    nextLesson: detail.primaryAction == CoursePrimaryAction.review
        ? null
        : detail.resumeLesson,
  );
}

/// A lesson to watch (`LessonDetailOut`) as the teaching page, inside its
/// course ([course], the course page). [language] picks the video when
/// the lesson has more than one.
TeachingDetail teachingDetailFromLesson(
  Map<String, dynamic> json,
  SeriesDetail course, {
  String language = 'en',
}) {
  final media = [
    for (final row in (json['media'] as List? ?? const []))
      row as Map<String, dynamic>,
  ];
  final chosen =
      media.where((m) => m['language'] == language).firstOrNull ??
      media.where((m) => m['language'] == 'en').firstOrNull ??
      media.firstOrNull;
  final notes = json['notes'] as String? ?? '';
  final slug = json['slug'] as String? ?? '';
  final progress = json['progress'] as Map<String, dynamic>?;
  final position = progress?['position_sec'] as int? ?? 0;
  final completed = progress?['completed_at'] != null;
  final duration = chosen?['duration_sec'] as int?;
  final row = course.lessons.where((l) => l.slug == slug).firstOrNull;

  return TeachingDetail(
    lessonId: '${json['id'] ?? ''}',
    teaching: _teaching(
      slug: slug,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      language: chosen?['language'] as String? ?? language,
      kind: _kind(chosen?['kind'] as String?),
      duration: duration,
      thumbnail: chosen?['thumbnail'] as String? ?? row?.lesson.imageUrl ?? '',
      youtubeUrl: _externalUrl(chosen),
      mediaUrl: chosen?['url'] as String? ?? '',
      courseSlug: course.summary.slug,
      free: json['is_preview'] == true,
    ),
    body: notes,
    readMinutes: notes.trim().isEmpty ? null : readMinutesFor(notes),
    progress: position > 0 || completed
        ? SavedProgress(
            percent: completed
                ? 100
                : duration == null || duration <= 0
                ? 0
                : (position * 100 ~/ duration).clamp(0, 100),
            positionSeconds: position,
            completed: completed,
          )
        : null,
    seriesPosition: _position(course, slug),
  );
}

/// A lesson the reader may not watch yet (the API answered 403): its
/// locked preview, from the course outline.
TeachingDetail lockedLessonFromOutline(
  SeriesDetail course,
  String slug, {
  required bool signedIn,
}) {
  final row = course.lessons.where((l) => l.slug == slug).firstOrNull;
  return TeachingDetail(
    locked: true,
    access: LockedAccess(reason: signedIn ? 'tier' : 'sign_in'),
    teaching: _teaching(
      slug: slug,
      title: row?.title ?? '',
      summary: '',
      language: 'en',
      kind: row?.lesson.mediaKind ?? 'video',
      duration: row?.lesson.durationSeconds,
      thumbnail: row?.lesson.imageUrl ?? '',
      locked: true,
      courseSlug: course.summary.slug,
    ),
    seriesPosition: _position(course, slug),
  );
}

Teaching _teaching({
  required String slug,
  required String title,
  required String summary,
  required String language,
  required String kind,
  required int? duration,
  required String thumbnail,
  required String courseSlug,
  String youtubeUrl = '',
  String mediaUrl = '',
  bool locked = false,
  bool free = false,
}) => Teaching(
  id: 0,
  slug: slug,
  topic: title,
  format: '',
  language: language,
  // Only preview lessons are free; the rest need the course's access.
  tier: free ? 'general' : 'premium',
  mediaKind: kind == 'audio' ? 'audio' : 'video',
  kind: kind == 'written' ? 'written' : '',
  isLocked: locked,
  durationSeconds: duration,
  thumbnailUrl: thumbnail,
  description: summary,
  youtubeUrl: youtubeUrl,
  mediaUrl: mediaUrl,
  seriesSlug: courseSlug,
);

/// Where the lesson sits in its course: "3 of 6", the neighbours and the
/// queue.
SeriesPosition _position(SeriesDetail course, String slug) {
  final lessons = course.lessons;
  final i = lessons.indexWhere((l) => l.slug == slug);
  CourseNeighbour? neighbour(int at) => at < 0 || at >= lessons.length
      ? null
      : CourseNeighbour(
          slug: lessons[at].slug,
          title: lessons[at].title,
          index: at + 1,
          locked: lessons[at].lesson.isLocked,
        );
  return SeriesPosition(
    seriesTitle: course.summary.title,
    seriesSlug: course.summary.slug,
    index: i < 0 ? 1 : i + 1,
    total: lessons.isEmpty ? 1 : lessons.length,
    previousLesson: i < 0 ? null : neighbour(i - 1),
    nextLesson: i < 0 ? null : neighbour(i + 1),
    items: [
      for (final l in lessons)
        SeriesItem(
          id: l.index,
          slug: l.slug,
          topic: l.title,
          kind: l.lesson.mediaKind,
          durationSeconds: l.lesson.durationSeconds,
          thumbnailUrl: l.lesson.imageUrl,
          locked: l.lesson.isLocked,
          courseSlug: course.summary.slug,
        ),
    ],
  );
}

/// video | audio | written, from JIVA's VIDEO / AUDIO (None: read only).
String _kind(String? raw) => switch (raw) {
  'AUDIO' => 'audio',
  'VIDEO' => 'video',
  _ => 'written',
};

/// A YouTube or Vimeo video's page, opened outside the app (D-121).
String _externalUrl(Map<String, dynamic>? media) {
  final id = media?['provider_id'] as String? ?? '';
  if (id.isEmpty) return '';
  return switch (media?['provider']) {
    'YOUTUBE' => 'https://www.youtube.com/watch?v=$id',
    'VIMEO' => 'https://vimeo.com/$id',
    _ => '',
  };
}
