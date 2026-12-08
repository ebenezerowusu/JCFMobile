import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show TileGrid, textScaleOf;
import 'learning_models.dart';

/// Pieces of Continue learning (design 4.8), built on the Design
/// Foundations components.

/// Packaged artwork, chosen by the course's category.
///
/// The server sends a category rather than a bundled path, so a new
/// category can be styled without shipping an app update, and one that
/// this build has never heard of falls back to the neutral card instead
/// of a broken image.
String learningAsset(String category) {
  const byCategory = {
    'awareness': 'awareness_course',
    'practice': 'mindful_practice_course',
    'communication': 'communication_course',
  };
  final name = byCategory[category] ?? 'recommended_course';
  return 'assets/images/continue_learning/continue_learning_$name.webp';
}

const resumeBannerAsset =
    'assets/images/continue_learning/continue_learning_resume_course_banner.webp';

String lessonTypeLabel(AppLocalizations t, LessonType type) => switch (type) {
  LessonType.video => t.learnTypeVideo,
  LessonType.audio => t.learnTypeAudio,
  LessonType.written => t.learnTypeWritten,
  LessonType.reflection => t.learnTypeReflection,
  LessonType.practice => t.learnTypePractice,
  LessonType.quiz => t.learnTypeQuiz,
  LessonType.live => t.learnTypeLive,
  LessonType.resource => t.learnTypeResource,
};

IconData lessonTypeIcon(LessonType type) => switch (type) {
  LessonType.video => Icons.play_circle_outline_rounded,
  LessonType.audio => Icons.headphones_rounded,
  LessonType.written => Icons.menu_book_rounded,
  LessonType.reflection => Icons.self_improvement_rounded,
  LessonType.practice => Icons.spa_rounded,
  LessonType.quiz => Icons.quiz_rounded,
  LessonType.live => Icons.sensors_rounded,
  LessonType.resource => Icons.description_rounded,
};

String downloadLabel(AppLocalizations t, DownloadState state) =>
    switch (state) {
      DownloadState.downloaded => t.learnDownloadDownloaded,
      DownloadState.downloading => t.learnDownloadDownloading,
      DownloadState.queued => t.learnDownloadQueued,
      DownloadState.paused => t.learnDownloadPaused,
      DownloadState.failed => t.learnDownloadFailed,
      DownloadState.expired => t.learnDownloadExpired,
      DownloadState.updateRequired => t.learnDownloadUpdate,
      _ => '',
    };

/// A lesson's state in words, for the up-next meta line.
String lessonStatusLabel(AppLocalizations t, LessonSummary lesson) {
  if (lesson.access.isExpired) return t.learnStatusExpired;
  return switch (lesson.status) {
    LessonStatus.completed => t.learnStatusCompleted,
    LessonStatus.inProgress => t.learnStatusInProgress,
    LessonStatus.locked => t.learnStatusLocked,
    _ => t.learnStatusNotStarted,
  };
}

/// The button on the resume card. Derived from the server's status, never
/// from a guess about what the member probably wants.
String resumeCtaLabel(AppLocalizations t, LessonSummary lesson) {
  if (!lesson.access.allowed) return t.learnViewAccess;
  if (lesson.download.state == DownloadState.failed) {
    return t.learnRetryDownload;
  }
  if (lesson.type == LessonType.live) return t.learnJoinLive;
  return switch (lesson.status) {
    LessonStatus.completed => t.learnReviewLesson,
    LessonStatus.inProgress => t.learnContinue,
    _ => t.learnStartLesson,
  };
}

/// How tall a horizontal card rail must be.
///
/// The artwork is a fixed height but everything under it is text, so the
/// rail grows with the reader's type size. A fixed number fits exactly one
/// text scale and clips at every larger one.
double cardRailHeight(
  BuildContext context, {
  required double image,
  required double text,
}) {
  final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
  return image + text * scale;
}

/// Whole minutes, rounded up so "0 min left" never shows for a few seconds.
int? _minutes(int? seconds) =>
    seconds == null || seconds <= 0 ? null : (seconds / 60).ceil();

/// Hours of study, as the summary prints them: one decimal under ten
/// hours, whole hours above, in the reader's number format.
String learningHoursValue(BuildContext context, int seconds) {
  final hours = seconds / 3600;
  final format = NumberFormat.decimalPattern(
    Localizations.localeOf(context).toString(),
  )..maximumFractionDigits = hours < 10 ? 1 : 0;
  return format.format(hours);
}

// ---------------------------------------------------------------------------
// Resume card
// ---------------------------------------------------------------------------

/// The top card (4.8): artwork with a "Video · 12 min left" badge over a
/// white body — eyebrow, lesson, course and module, progress and the
/// primary action.
class ResumeLearningHero extends StatelessWidget {
  const ResumeLearningHero({
    super.key,
    required this.lesson,
    required this.onContinue,
  });

  final LessonSummary lesson;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final minutes = _minutes(lesson.remainingSeconds);
    final type = lessonTypeLabel(t, lesson.type);
    final badge = minutes == null ? type : t.learnHeroBadge(type, minutes);
    final percent = clampPercent(lesson.progressPercentage);

    return Semantics(
      container: true,
      label: t.learnSemanticCourse(
        lesson.courseTitle.isEmpty ? lesson.title : lesson.courseTitle,
        percent,
        lesson.title,
      ),
      child: JcfCard(
        padding: EdgeInsets.zero,
        onTap: onContinue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 128,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RemoteImage(
                    url: lesson.courseImageUrl.isNotEmpty
                        ? lesson.courseImageUrl
                        : lesson.imageUrl,
                    asset: resumeBannerAsset,
                    width: double.infinity,
                    height: 128,
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    end: 12,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: JcfBadge(label: badge, tone: JcfTone.dark),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.learnResumeLabel.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.h3,
                  ),
                  if (lesson.contextLine.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      lesson.contextLine,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.meta,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: JcfProgressBar(
                          value: percent / 100,
                          semanticsLabel: lesson.title,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ExcludeSemantics(
                        child: Text(
                          t.learnPercent(percent),
                          style: JcfText.meta.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JcfColors.ink900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  JcfButton(
                    label: resumeCtaLabel(t, lesson),
                    icon: Icons.play_arrow_rounded,
                    onPressed: onContinue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------

/// Four small stat cards. Deliberately not a leaderboard: no ranks, no
/// comparison, and a zero streak carries no admonishment.
///
/// The design's fourth stat is "Downloaded", but the app has no downloads
/// yet and the server always reports zero, so hours of study take its
/// place rather than a number that can never change.
class LearningSummaryCard extends StatelessWidget {
  const LearningSummaryCard({super.key, required this.summary});

  final LearningSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final stats = <(String, String)>[
      ('${summary.completedLessons}', t.learnSummaryLessons),
      ('${summary.currentStreakDays}', t.learnSummaryStreak),
      ('${summary.completedCourses}', t.learnSummaryCourses),
      (
        learningHoursValue(context, summary.totalLearningSeconds),
        t.learnSummaryHours,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // Four across on a phone; two across when large text would break
        // the labels a letter at a time.
        final columns = constraints.maxWidth / textScaleOf(context) < 300
            ? 2
            : 4;
        return TileGrid(
          columns: columns,
          runSpacing: 8,
          children: [
            for (final (value, label) in stats)
              _StatTile(value: value, label: label),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value $label',
    excludeSemantics: true,
    child: JcfCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      radius: JcfRadii.md,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              style: JcfText.h2.copyWith(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: JcfText.meta.copyWith(fontSize: 11, height: 1.25),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Active courses
// ---------------------------------------------------------------------------

/// A course in the "Your active courses" rail: artwork, title, progress
/// and "6 of 10 lessons". Expired, paused and completed courses carry a
/// badge on the artwork, in words as well as colour.
class ActiveCourseCard extends StatelessWidget {
  const ActiveCourseCard({
    super.key,
    required this.course,
    required this.onOpen,
  });

  static const width = 210.0;
  static const imageHeight = 84.0;

  final ActiveCourse course;
  final VoidCallback onOpen;

  (String, JcfTone)? _status(AppLocalizations t) => switch (course.status) {
    CourseProgressStatus.expired => (t.learnStatusExpired, JcfTone.rose),
    CourseProgressStatus.paused => (t.learnStatusPaused, JcfTone.orange),
    CourseProgressStatus.completed => (t.learnStatusCompleted, JcfTone.green),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final counts = t.learnLessonsOfTotal(
      course.completedLessons,
      course.totalLessons,
    );
    final status = _status(t);

    return Semantics(
      button: true,
      label: [
        t.learnSemanticCourse(course.title, course.progressPercentage, counts),
        if (status != null) status.$1,
      ].join(' '),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: JcfCard(
          padding: EdgeInsets.zero,
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: imageHeight,
                width: width,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: course.imageUrl,
                      asset: learningAsset(course.category),
                      width: width,
                      height: imageHeight,
                    ),
                    if (status != null)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        end: 8,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: JcfBadge(label: status.$1, tone: status.$2),
                        ),
                      ),
                  ],
                ),
              ),
              // Expanded, so the text takes exactly what the artwork leaves
              // and a long title or large type never overflows the rail.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.title.copyWith(fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 6),
                      JcfProgressBar(
                        value: course.progressPercentage / 100,
                        height: 6,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        counts,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Up next
// ---------------------------------------------------------------------------

/// One "Up next" row: a tinted type tile, the title, and
/// "Audio · 14 min · Not started". Every state carries an icon and words,
/// never colour alone.
class UpNextLessonTile extends StatelessWidget {
  const UpNextLessonTile({
    super.key,
    required this.lesson,
    required this.onOpen,
  });

  final LessonSummary lesson;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locked = lesson.isLocked;
    final minutes = _minutes(lesson.durationSeconds);
    final type = lessonTypeLabel(t, lesson.type);
    final status = lessonStatusLabel(t, lesson);
    final meta = minutes == null
        ? t.learnUpNextMetaNoDuration(type, status)
        : t.learnUpNextMeta(type, minutes, status);
    final download = downloadLabel(t, lesson.download.state);

    final (icon, tone) = locked
        ? (Icons.lock_rounded, JcfTone.gold)
        : lesson.isCompleted
        ? (Icons.check_circle_rounded, JcfTone.green)
        : (lessonTypeIcon(lesson.type), JcfTone.blue);

    return Semantics(
      button: true,
      enabled: !locked,
      label: [
        lesson.title,
        meta,
        if (lesson.contextLine.isNotEmpty) lesson.contextLine,
        if (download.isNotEmpty) download,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Row(
            children: [
              JcfIconTile(icon: icon, tone: tone, size: 40, rounded: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.title.copyWith(
                        fontSize: 14.5,
                        color: locked ? JcfColors.ink500 : JcfColors.ink900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(meta, style: JcfText.meta),
                    if (download.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        download,
                        style: JcfText.meta.copyWith(
                          fontWeight: FontWeight.w600,
                          color: lesson.download.state == DownloadState.failed
                              ? JcfColors.rose
                              : JcfColors.ink400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recommendations
// ---------------------------------------------------------------------------

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.recommendation,
    required this.onOpen,
  });

  static const width = 210.0;
  static const imageHeight = 84.0;

  final CourseRecommendation recommendation;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final counts = recommendation.moduleCount > 0
        ? t.learnLessonCount(
            recommendation.moduleCount,
            recommendation.lessonCount,
          )
        : t.learnLessonsOnly(recommendation.lessonCount);

    return Semantics(
      button: true,
      label: [
        recommendation.title,
        counts,
        if (recommendation.recommendationReason.isNotEmpty)
          recommendation.recommendationReason,
      ].join('. '),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: JcfCard(
          padding: EdgeInsets.zero,
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RemoteImage(
                url: recommendation.imageUrl,
                asset: learningAsset(recommendation.category),
                width: width,
                height: imageHeight,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          recommendation.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.title.copyWith(fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        counts,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.meta,
                      ),
                      if (recommendation.recommendationReason.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Flexible(
                          child: JcfBadge(
                            label: recommendation.recommendationReason,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading, empty and failed states
// ---------------------------------------------------------------------------

class LearningSkeleton extends StatelessWidget {
  const LearningSkeleton({super.key});

  static Widget block(double width, double height, {double radius = 8}) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(radius),
        ),
      );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        block(double.infinity, 300, radius: JcfRadii.lg),
        const SizedBox(height: 16),
        block(double.infinity, 64, radius: JcfRadii.md),
        const SizedBox(height: 24),
        block(150, 18),
        const SizedBox(height: 12),
        Row(
          children: [
            block(ActiveCourseCard.width, 180, radius: JcfRadii.lg),
            const SizedBox(width: 10),
            Expanded(child: block(double.infinity, 180, radius: JcfRadii.lg)),
          ],
        ),
        const SizedBox(height: 24),
        block(110, 18),
        const SizedBox(height: 12),
        for (var i = 0; i < 3; i++) ...[
          block(double.infinity, 64, radius: JcfRadii.lg),
          const SizedBox(height: 10),
        ],
      ],
    ),
  );
}

/// An empty or failed state, with one thing to do about it.
class LearningPlaceholder extends StatelessWidget {
  const LearningPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        JcfIconTile(icon: icon, size: compact ? 48 : 64),
        SizedBox(height: compact ? 10 : 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: compact ? JcfText.title : JcfText.h3,
        ),
        const SizedBox(height: 6),
        Text(body, textAlign: TextAlign.center, style: JcfText.small),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 14),
          JcfButton(
            label: actionLabel!,
            onPressed: onAction,
            size: JcfButtonSize.small,
            expand: false,
          ),
        ],
      ],
    );
    if (!compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: content,
      );
    }
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: SizedBox(width: double.infinity, child: content),
    );
  }
}
