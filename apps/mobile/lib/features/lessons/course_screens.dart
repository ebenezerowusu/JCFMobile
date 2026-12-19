import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../core/relative_time.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../certificates/certificate_models.dart' show certificateRoute;
import '../downloads/download_controller.dart';
import '../downloads/download_widgets.dart';
import '../music/music_widgets.dart' show sizeLabel;
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show TileGrid, cosmicGradient, textScaleOf;
import '../learning/learning_widgets.dart'
    show LearningPlaceholder, learningAsset, lessonTypeLabel;
import 'course_models.dart';
import 'courses_view.dart';
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'prerequisite_sheet.dart';
import 'teaching_models.dart';

/// The course page (5.10) and the member's progress in it (5.12).

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/lessons');

/// Opens a lesson from its course. A lesson waiting on another opens the
/// "Finish this first" sheet (5.14); a students-only lesson opens its
/// locked preview (5.13); anything else opens with the course bar (5.11).
void openCourseLesson(
  BuildContext context,
  CourseLesson lesson,
  String courseSlug,
) {
  switch (lesson.state) {
    case CourseLessonState.locked:
      final pre = lesson.lesson.prerequisite;
      final slug = pre.prerequisiteLessonSlug;
      showPrerequisiteSheet(
        context,
        lessonTitle: lesson.title,
        prerequisite: PrerequisiteInfo(
          title: pre.prerequisiteTitle,
          slug: slug,
        ),
        onOpen: slug == null
            ? null
            : () => context.push(courseLessonRoute(slug, courseSlug)),
      );
    case CourseLessonState.premiumLocked:
      // Its locked preview, still inside the course: JIVA lessons are
      // only found through their course.
      context.push(courseLessonRoute(lesson.slug, courseSlug));
    default:
      context.push(courseLessonRoute(lesson.slug, courseSlug));
  }
}

/// The primary action's words.
String coursePrimaryLabel(
  AppLocalizations t,
  CoursePrimaryAction action,
  CourseLesson lesson,
) => switch (action) {
  CoursePrimaryAction.start => t.courseStart,
  CoursePrimaryAction.resume => t.courseContinueLesson(lesson.index),
  CoursePrimaryAction.review => t.courseReview,
};

// ---------------------------------------------------------------------------
// 5.10 Series detail
// ---------------------------------------------------------------------------

class SeriesDetailScreen extends ConsumerWidget {
  const SeriesDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(seriesDetailProvider(slug));
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => _back(context),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.wifi_off_rounded,
                      title: t.learnErrorTitle,
                      body: t.learnErrorBody,
                      actionLabel: t.learnRetryLoad,
                      onAction: () =>
                          ref.invalidate(seriesDetailProvider(slug)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(seriesDetailProvider(slug)),
          child: _SeriesDetailBody(detail: data),
        ),
      ),
    );
  }
}

class _SeriesDetailBody extends ConsumerWidget {
  const _SeriesDetailBody({required this.detail});

  static const heroHeight = 190.0;

  final SeriesDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final series = detail.summary;
    final signedIn = ref.watch(isLoggedInProvider);
    final top = MediaQuery.paddingOf(context).top;
    final progress = series.progress;
    final started = progress != null && progress.status != 'not_started';
    final meta = [
      if (series.moduleCount > 0) t.courseModulesCount(series.moduleCount),
      t.learnLessonsOnly(series.teachingCount),
      if (series.totalDurationSeconds > 0)
        courseDuration(t, series.totalDurationSeconds),
      if (series.facilitator.isNotEmpty)
        t.courseWithFacilitator(series.facilitator),
    ].join(' · ');
    final action = detail.primaryAction;
    final resume = detail.resumeLesson;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: heroHeight + top,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RemoteImage(
                url: series.coverUrl,
                asset: learningAsset(series.category),
                width: double.infinity,
                height: heroHeight + top,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x59060E4A), JcfColors.sky25],
                  ),
                ),
              ),
              PositionedDirectional(
                top: top + 8,
                start: 12,
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => _back(context),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            JcfSpacing.gutter,
            0,
            JcfSpacing.gutter,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                // A JIVA course has no category (D-346): just "Course".
                (series.category == 'other'
                        ? t.courseEyebrowPlain
                        : t.courseEyebrow(
                            courseCategoryLabel(t, series.category),
                          ))
                    .toUpperCase(),
                style: JcfText.eyebrow,
              ),
              const SizedBox(height: 6),
              Semantics(
                header: true,
                child: Text(
                  series.title,
                  style: JcfText.h2.copyWith(fontSize: 23),
                ),
              ),
              const SizedBox(height: 6),
              Text(meta, style: JcfText.small),
              if (series.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  series.description,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
              ],
              if (started) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: JcfProgressBar(value: progress.percent / 100),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      t.courseCountOf(
                        progress.lessonsDone,
                        progress.lessonsTotal,
                      ),
                      style: JcfText.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900,
                      ),
                    ),
                  ],
                ),
              ],
              if (action != null && resume != null) ...[
                const SizedBox(height: 14),
                JcfButton(
                  key: const ValueKey('course-primary'),
                  label: coursePrimaryLabel(t, action, resume),
                  icon: Icons.play_arrow_rounded,
                  onPressed: () =>
                      openCourseLesson(context, resume, series.slug),
                ),
              ],
              const SizedBox(height: 10),
              AdaptiveButtonRow(
                children: [
                  if (signedIn)
                    JcfButton(
                      key: const ValueKey('course-progress'),
                      label: t.courseYourProgress,
                      icon: Icons.insights_rounded,
                      variant: JcfButtonVariant.soft,
                      onPressed: () =>
                          context.push(courseProgressRoute(series.slug)),
                    ),
                  CourseDownloadButton(course: detail),
                ],
              ),
              if (detail.lessons.isEmpty) ...[
                const SizedBox(height: 20),
                LearningPlaceholder(
                  compact: true,
                  icon: Icons.school_outlined,
                  title: t.courseNoLessons,
                  body: '',
                ),
              ],
              for (final module in detail.modules) ...[
                const SizedBox(height: 18),
                if (module.index != null) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      (module.title.isEmpty
                              ? t.courseModuleNumber(module.index!)
                              : t.courseModuleHeader(
                                  module.index!,
                                  module.title,
                                ))
                          .toUpperCase(),
                      style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final lesson in module.lessons) ...[
                  CourseLessonRow(
                    key: ValueKey('course-lesson-${lesson.lesson.lessonId}'),
                    lesson: lesson,
                    onTap: () => openCourseLesson(context, lesson, series.slug),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One lesson on the course page, in one of the five states (and the
/// students-only lock). Icon and words, never colour alone.
class CourseLessonRow extends StatelessWidget {
  const CourseLessonRow({super.key, required this.lesson, required this.onTap});

  final CourseLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = lesson.state;
    final summary = lesson.lesson;
    final type = lessonTypeLabel(t, summary.type);
    final minutes = minutesOf(summary.durationSeconds);
    final length = minutes == null ? null : t.minutesShort(minutes);
    final prerequisite = summary.prerequisite.prerequisiteTitle;
    final lockLine = lesson.pathName.isEmpty
        ? t.learnStatusLocked
        : t.learnLockedPath(lesson.pathName);

    final meta = switch (state) {
      CourseLessonState.locked => t.courseLessonFinishFirst(prerequisite),
      CourseLessonState.premiumLocked => lockLine,
      _ => [
        type,
        ?length,
        switch (state) {
          CourseLessonState.completed => t.courseLessonDone,
          CourseLessonState.inProgress => t.courseLessonPercent(
            summary.progressPercentage,
          ),
          CourseLessonState.next => t.learnUpNext,
          _ => t.learnStatusNotStarted,
        },
      ].join(' · '),
    };
    final spoken = switch (state) {
      CourseLessonState.completed => t.learnStatusCompleted,
      CourseLessonState.inProgress => t.courseStateInProgressPercent(
        summary.progressPercentage,
      ),
      CourseLessonState.next => t.learnUpNext,
      CourseLessonState.notStarted => t.learnStatusNotStarted,
      CourseLessonState.locked =>
        '${t.learnStatusLocked}. ${t.courseLessonFinishFirst(prerequisite)}',
      CourseLessonState.premiumLocked => '${t.learnStatusLocked}. $lockLine',
    };
    final locked =
        state == CourseLessonState.locked ||
        state == CourseLessonState.premiumLocked;
    final current =
        state == CourseLessonState.inProgress ||
        state == CourseLessonState.next;

    final (IconData icon, Color iconBg, Color iconFg) = switch (state) {
      CourseLessonState.completed => (
        Icons.check_rounded,
        JcfColors.green,
        Colors.white,
      ),
      CourseLessonState.inProgress || CourseLessonState.next => (
        Icons.play_arrow_rounded,
        JcfColors.blue600,
        Colors.white,
      ),
      CourseLessonState.notStarted => (
        Icons.circle,
        JcfColors.sky100,
        JcfColors.ink400,
      ),
      CourseLessonState.locked => (
        Icons.lock_clock_rounded,
        const Color(0xFFEEF1F7),
        JcfColors.ink400,
      ),
      CourseLessonState.premiumLocked => (
        Icons.lock_rounded,
        const Color(0xFFEEF1F7),
        JcfColors.ink400,
      ),
    };

    return Semantics(
      button: true,
      label: t.courseLessonSemantics(
        lesson.index,
        lesson.title,
        [if (!locked) type, if (!locked) ?length, spoken].join(', '),
      ),
      excludeSemantics: true,
      child: Material(
        color: locked
            ? const Color(0xFFF7F9FC)
            : current
            ? JcfColors.sky100
            : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: current
                ? JcfColors.blue600
                : locked
                ? const Color(0xFFCFD8E8)
                : JcfColors.sky100,
            width: current ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: icon == Icons.circle ? 6 : 16,
                      color: iconFg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.courseNumbered(lesson.index, lesson.title),
                          style: JcfText.body.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: locked ? JcfColors.ink500 : JcfColors.ink900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(meta, style: JcfText.meta),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5.12 Course progress
// ---------------------------------------------------------------------------

class CourseProgressScreen extends ConsumerWidget {
  const CourseProgressScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    final progress = ref.watch(courseProgressProvider(slug));

    Widget body;
    if (!signedIn) {
      // Progress belongs to an account (D-124).
      body = ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.insights_rounded,
            title: t.courseProgressSignInTitle,
            body: t.courseProgressSignInBody,
            actionLabel: t.signIn,
            onAction: () => context.push('/login'),
          ),
        ],
      );
    } else {
      body = progress.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.learnErrorTitle,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(courseProgressProvider(slug)),
            ),
          ],
        ),
        data: (data) => data == null
            ? const SizedBox.shrink()
            : RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(courseProgressProvider(slug)),
                child: _ProgressBody(progress: data, slug: slug),
              ),
      );
    }

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.courseYourProgress,
              onBack: () => _back(context),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody({required this.progress, required this.slug});

  final CourseProgress progress;
  final String slug;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final modulesDone = progress.modules
        .where((m) => m.status == 'completed')
        .length;
    final next = progress.nextLesson;
    final last = progress.lastActivityAt;
    final stats = <(String, String)>[
      (courseDuration(t, progress.timeSpentSeconds), t.courseTimeSpent),
      ('${progress.streakDays}', t.courseDayStreak),
      if (progress.modules.any((m) => m.index != null))
        (
          t.courseCountOf(modulesDone, progress.modules.length),
          t.courseModulesDone,
        ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        JcfSpacing.gutter,
        6,
        JcfSpacing.gutter,
        32,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: cosmicGradient,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              _Ring(percent: progress.percent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      progress.title.toUpperCase(),
                      style: JcfText.eyebrow.copyWith(
                        fontSize: 10.5,
                        color: JcfColors.sky200,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.learnLessonsOfTotal(
                        progress.lessonsDone,
                        progress.lessonsTotal,
                      ),
                      style: JcfText.title.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    if (progress.timeLeftSeconds > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        t.courseTimeToGo(
                          courseDuration(t, progress.timeLeftSeconds),
                        ),
                        style: JcfText.small.copyWith(
                          color: const Color(0xFFDCE6FF),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final room = constraints.maxWidth / textScaleOf(context);
            final columns = room < 240
                ? 1
                : room < 330
                ? 2
                : stats.length;
            return TileGrid(
              columns: columns,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label) in stats)
                  _Stat(value: value, label: label),
              ],
            );
          },
        ),
        if (last != null) ...[
          const SizedBox(height: 8),
          Text(
            t.courseLastActivity(relativeTime(t, locale, last)),
            style: JcfText.meta,
          ),
        ],
        if (next != null) ...[
          const SizedBox(height: 14),
          JcfButton(
            key: const ValueKey('course-progress-next'),
            label: progress.status == 'not_started'
                ? t.courseStart
                : t.courseContinueLesson(next.index),
            icon: Icons.play_arrow_rounded,
            onPressed: () => openCourseLesson(context, next, slug),
          ),
        ],
        if (progress.modules.isNotEmpty) ...[
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: Text(
              t.courseByModule.toUpperCase(),
              style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
            ),
          ),
          const SizedBox(height: 8),
          for (final module in progress.modules) ...[
            _ModuleRow(module: module, courseTitle: progress.title),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 8),
        // The course certificate (D-168) once issued; before that, what
        // earns it.
        JcfNote(
          key: const ValueKey('course-certificate'),
          tone: progress.certificateRevoked ? JcfTone.rose : JcfTone.gold,
          icon: Icons.workspace_premium_rounded,
          child: Text(
            progress.certificateCode != null
                ? (progress.certificateRevoked
                      ? t.courseCertificateRevoked
                      : t.courseCertificateReady)
                : progress.isComplete
                ? t.courseCertificateDone
                : t.courseCertificateNote(progress.lessonsTotal),
          ),
        ),
        if (progress.certificateCode != null) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('course-certificate-view'),
            label: t.certViewCertificate,
            icon: Icons.workspace_premium_rounded,
            variant: JcfButtonVariant.soft,
            onPressed: () =>
                context.push(certificateRoute(progress.certificateCode!)),
          ),
        ],
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.percent});

  static const size = 92.0;

  final int percent;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      label: t.courseRingSemantics(percent),
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _RingPainter(percent / 100)),
            Center(
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    t.courseLessonPercent(percent),
                    style: JcfText.h2.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2 + 1);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    final clamped = value.clamp(0.0, 1.0);
    if (clamped <= 0) return;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF8FE3FF);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * clamped, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: JcfCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: JcfText.h3.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(label, style: JcfText.meta),
          ],
        ),
      ),
    ),
  );
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.module, required this.courseTitle});

  final ModuleProgress module;
  final String courseTitle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final title = module.title.isEmpty ? courseTitle : module.title;
    final (badge, tone) = switch (module.status) {
      'completed' => (t.learnStatusCompleted, JcfTone.green),
      'in_progress' => (
        t.courseCountOf(module.lessonsDone, module.lessonsTotal),
        JcfTone.blue,
      ),
      'locked' => (t.learnStatusLocked, JcfTone.gold),
      _ => (t.learnStatusNotStarted, JcfTone.orange),
    };
    final heading = module.index == null
        ? title
        : t.courseNumbered(module.index!, title);
    return Semantics(
      label: '$heading. $badge. ${t.courseProgressPercent(module.percent)}',
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(heading, style: JcfText.title.copyWith(fontSize: 14.5)),
                JcfBadge(label: badge, tone: tone),
              ],
            ),
            const SizedBox(height: 8),
            JcfProgressBar(value: module.percent / 100, height: 6),
          ],
        ),
      ),
    );
  }
}

/// "Download all" (designs 5.10, 5.20): every open lesson the reader may
/// take offline, with the course's size. Signed-in only (D-124).
class CourseDownloadButton extends ConsumerStatefulWidget {
  const CourseDownloadButton({super.key, required this.course});

  final SeriesDetail course;

  @override
  ConsumerState<CourseDownloadButton> createState() =>
      _CourseDownloadButtonState();
}

class _CourseDownloadButtonState extends ConsumerState<CourseDownloadButton> {
  bool _busy = false;

  Future<void> _download() async {
    setState(() => _busy = true);
    final outcome = await ref
        .read(downloadControllerProvider.notifier)
        .downloadCourse(widget.course);
    if (!mounted) return;
    setState(() => _busy = false);
    showDownloadOutcome(
      context,
      outcome,
      count: widget.course.downloadableCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final slug = widget.course.summary.slug;
    final records = [
      for (final r in ref.watch(downloadControllerProvider).records.values)
        if (r.courseSlug == slug) r,
    ];
    final done = records.where((r) => r.isDone).length;
    final active = records.length - done;
    final total = widget.course.downloadTotalBytes;
    final String label;
    if (active > 0) {
      label = t.downloadDownloading;
    } else if (done > 0 && done >= widget.course.downloadableCount) {
      label = t.learnDownloaded;
    } else if (total > 0) {
      label = t.playlistDownloadAll(sizeLabel(context, total));
    } else {
      label = t.courseDownloadAll;
    }
    return JcfButton(
      key: const ValueKey('course-download-all'),
      label: label,
      icon: done > 0 && active == 0
          ? Icons.download_done_rounded
          : Icons.download_rounded,
      variant: JcfButtonVariant.soft,
      loading: _busy,
      onPressed: _busy
          ? null
          : active > 0
          ? () => context.push(downloadManagerRoute)
          : _download,
    );
  }
}
