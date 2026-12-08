import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/launch.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_models.dart';
import '../learning/learning_widgets.dart'
    show LearningPlaceholder, learningAsset;
import 'learn_home_screen.dart' show learnProgressProvider;
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'teaching_models.dart';

/// Series & courses (design 5.9): category chips and course cards. It is
/// the Learn home's Courses tab.

/// The course page.
String courseRoute(String slug) => '/lessons/series/$slug';

/// The member's progress in a course.
String courseProgressRoute(String slug) => '/lessons/series/$slug/progress';

/// A lesson opened from its course: the teaching page with the course
/// bar, previous / next and resources (design 5.11).
String courseLessonRoute(String lessonSlug, String courseSlug) => Uri(
  path: '/lessons/$lessonSlug',
  queryParameters: {'course': courseSlug},
).toString();

void openCourse(BuildContext context, String slug) =>
    context.push(courseRoute(slug));

/// How resources open outside the app; a seam for tests.
final externalUrlOpenerProvider = Provider<Future<bool> Function(String)>(
  (ref) => openExternalUrl,
);

/// The order of the category chips. A category the server adds later
/// still shows, after these, under "Other"'s label.
const courseCategories = ['awareness', 'practice', 'communication', 'other'];

String courseCategoryLabel(AppLocalizations t, String category) =>
    switch (category) {
      'awareness' => t.courseCategoryAwareness,
      'practice' => t.courseCategoryPractice,
      'communication' => t.courseCategoryCommunication,
      _ => t.courseCategoryOther,
    };

/// The audience badge (D-141).
(String, JcfTone) courseAudienceBadge(AppLocalizations t, String audience) =>
    switch (audience) {
      'students' => (t.courseAudienceStudents, JcfTone.purple),
      'members' => (t.courseAudienceMembers, JcfTone.blue),
      'mixed' => (t.courseAudienceMixed, JcfTone.teal),
      _ => (t.learnFree, JcfTone.green),
    };

/// "1 h 20 min", "2 h" or "20 min".
String courseDuration(AppLocalizations t, int seconds) {
  final minutes = (seconds / 60).ceil();
  if (minutes < 60) return t.minutesShort(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? t.courseHours(hours) : t.courseHoursMinutes(hours, rest);
}

/// "10 lessons · 2 h 40 min".
String courseCardMeta(AppLocalizations t, SeriesSummary series) => [
  t.learnLessonsOnly(series.teachingCount),
  if (series.totalDurationSeconds > 0)
    courseDuration(t, series.totalDurationSeconds),
].join(' · ');

/// The catalogue: chips over cards. Courses come in one request and the
/// chips filter them in place, so switching category is instant.
class CourseCatalogue extends ConsumerStatefulWidget {
  const CourseCatalogue({super.key});

  @override
  ConsumerState<CourseCatalogue> createState() => _CourseCatalogueState();
}

class _CourseCatalogueState extends ConsumerState<CourseCatalogue> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final series = ref.watch(seriesListProvider);
    // An older server sends no progress on the cards; Continue learning's
    // active courses fill in.
    final active = ref.watch(learnProgressProvider).asData?.value;
    final byId = {
      for (final course in active?.activeCourses.results ?? <ActiveCourse>[])
        course.courseId: course,
    };

    return series.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.learnErrorTitle,
            body: t.learnErrorBody,
            actionLabel: t.learnRetryLoad,
            onAction: () => ref.invalidate(seriesListProvider),
          ),
        ],
      ),
      data: (items) {
        if (items.isEmpty) {
          return ListView(
            children: [
              LearningPlaceholder(
                icon: Icons.school_outlined,
                title: t.learnCoursesEmptyTitle,
                body: t.learnCoursesEmptyBody,
              ),
            ],
          );
        }
        final present = {for (final s in items) s.category};
        final categories = [
          for (final c in courseCategories)
            if (present.contains(c)) c,
          for (final c in present)
            if (!courseCategories.contains(c)) c,
        ];
        final selected = categories.contains(_category) ? _category : null;
        final shown = selected == null
            ? items
            : items.where((s) => s.category == selected).toList();

        return RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(seriesListProvider)
              ..invalidate(learnProgressProvider);
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 28),
            children: [
              if (categories.length > 1) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      JcfChip(
                        key: const ValueKey('course-chip-all'),
                        label: t.filterAll,
                        selected: selected == null,
                        onTap: () => setState(() => _category = null),
                      ),
                      for (final c in categories) ...[
                        const SizedBox(width: 8),
                        JcfChip(
                          key: ValueKey('course-chip-$c'),
                          label: courseCategoryLabel(t, c),
                          selected: selected == c,
                          onTap: () => setState(() => _category = c),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (shown.isEmpty)
                LearningPlaceholder(
                  compact: true,
                  icon: Icons.school_outlined,
                  title: t.courseCategoryEmpty,
                  body: '',
                )
              else
                for (final course in shown) ...[
                  CourseCard(
                    key: ValueKey('course-${course.id}'),
                    series: course,
                    progress: course.progress ?? _fromActive(byId[course.id]),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }

  CourseProgressSummary? _fromActive(ActiveCourse? course) => course == null
      ? null
      : CourseProgressSummary(
          percent: course.progressPercentage,
          status: switch (course.status) {
            CourseProgressStatus.completed => 'completed',
            CourseProgressStatus.notStarted => 'not_started',
            _ => 'in_progress',
          },
          lessonsDone: course.completedLessons,
          lessonsTotal: course.totalLessons,
        );
}

/// A course card (design 5.9): cover with a badge, title, lessons and
/// length, and the member's progress once they have started.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.series, this.progress});

  static const coverHeight = 104.0;

  final SeriesSummary series;
  final CourseProgressSummary? progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = courseCardMeta(t, series);
    final course = progress;
    final started = course != null && course.status != 'not_started';
    final (badge, tone) = !started
        ? courseAudienceBadge(t, series.audience)
        : course.status == 'completed'
        ? (t.learnStatusCompleted, JcfTone.green)
        : (t.learnStatusInProgress, JcfTone.blue);

    return Semantics(
      button: true,
      label: [
        series.title,
        meta,
        badge,
        if (started) t.courseProgressPercent(course.percent),
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: EdgeInsets.zero,
        onTap: () => openCourse(context, series.slug),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: coverHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: series.coverUrl,
                      asset: learningAsset(series.category),
                      width: double.infinity,
                      height: coverHeight,
                    ),
                    PositionedDirectional(
                      top: 10,
                      start: 10,
                      end: 10,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: JcfBadge(label: badge, tone: tone),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      series.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(meta, style: JcfText.meta),
                    if (started) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: JcfProgressBar(
                              value: course.percent / 100,
                              height: 6,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t.courseLessonPercent(course.percent),
                            style: JcfText.meta.copyWith(
                              fontWeight: FontWeight.w700,
                              color: JcfColors.ink900,
                            ),
                          ),
                        ],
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

/// "19 min", or '' for a lesson without a length.
String lessonMinutes(AppLocalizations t, int? seconds) {
  final minutes = minutesOf(seconds);
  return minutes == null ? '' : t.minutesShort(minutes);
}
