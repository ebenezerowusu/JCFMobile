import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SectionTitle, homeGutter;
import '../lessons/courses_view.dart' show courseRoute;
import '../lessons/prerequisite_sheet.dart';
import '../lessons/teaching_models.dart' show PrerequisiteInfo;
import 'learning_controller.dart';
import 'learning_models.dart';
import 'learning_widgets.dart';

/// Continue learning (owner spec + design 4.8).
///
/// A personalised, authenticated hub. Every number on it — progress,
/// streak, completion, what to resume — is the server's; this screen
/// renders and never recomputes.
class ContinueLearningScreen extends ConsumerStatefulWidget {
  const ContinueLearningScreen({super.key});

  @override
  ConsumerState<ContinueLearningScreen> createState() =>
      _ContinueLearningScreenState();
}

class _ContinueLearningScreenState
    extends ConsumerState<ContinueLearningScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 500) {
      ref.read(learningHubProvider.notifier).loadMoreLessons();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    // Everything here is private progress, so a guest is sent to sign in
    // before anything is fetched rather than shown an empty shell.
    if (!ref.watch(isLoggedInProvider)) {
      return Scaffold(
        backgroundColor: JcfColors.sky25,
        body: SafeArea(
          child: Column(
            children: [
              _header(t),
              Expanded(
                child: ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.lock_outline_rounded,
                      title: t.signInToSave,
                      body: t.learnEmptyResumeBody,
                      actionLabel: t.signIn,
                      onAction: () => context.push('/login'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final state = ref.watch(learningHubProvider);

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(t),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(learningHubProvider.notifier).load(refresh: true),
                child: _body(t, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Back, the h2 title and search (design 4.8). The old overflow menu
  /// held only "Help", which More already offers, so it is gone.
  Widget _header(AppLocalizations t) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
    child: Row(
      children: [
        JcfIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: t.back,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(t.learnHubTitle, style: JcfText.h2),
          ),
        ),
        JcfIconButton(
          icon: Icons.search_rounded,
          tooltip: t.searchTitle,
          onPressed: () => context.push('/search'),
        ),
      ],
    ),
  );

  Widget _body(AppLocalizations t, ContinueLearningState state) {
    final gutter = homeGutter(context) - 4;
    if (state.loading && !state.hasContent) {
      return ListView(
        padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
        children: const [LearningSkeleton()],
      );
    }
    if (state.isFatalError) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.learnErrorTitle,
            body: t.learnErrorBody,
            actionLabel: t.learnRetry,
            onAction: () => ref.read(learningHubProvider.notifier).load(),
          ),
        ],
      );
    }

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
          sliver: SliverList.list(children: _sections(t, state)),
        ),
      ],
    );
  }

  List<Widget> _sections(AppLocalizations t, ContinueLearningState state) {
    final sections = <Widget>[];

    if (state.fromCache) {
      sections
        ..add(_offlineNotice(t, state))
        ..add(const SizedBox(height: 16));
    }

    // --- resume hero ---
    final resume = state.resumeItem;
    if (resume != null) {
      sections.add(
        ResumeLearningHero(
          lesson: resume,
          onContinue: () => _openLesson(resume),
        ),
      );
    } else {
      sections.add(
        LearningPlaceholder(
          compact: true,
          icon: Icons.play_circle_outline_rounded,
          title: t.learnEmptyResumeTitle,
          body: t.learnEmptyResumeBody,
          actionLabel: t.learnEmptyResumeAction,
          onAction: () => context.go('/lessons'),
        ),
      );
    }

    // --- summary ---
    sections
      ..add(const SizedBox(height: 16))
      ..add(LearningSummaryCard(summary: state.summary));

    // --- active courses ---
    sections
      ..add(const SizedBox(height: 20))
      ..add(
        SectionTitle(
          title: t.learnActiveCourses,
          onSeeAll: state.activeCourses.isEmpty
              ? null
              : () => context.go('/lessons'),
        ),
      )
      ..add(const SizedBox(height: 8));

    if (state.activeCourses.isEmpty) {
      sections.add(
        LearningPlaceholder(
          compact: true,
          icon: Icons.school_outlined,
          title: t.learnEmptyCoursesTitle,
          body: t.learnEmptyCoursesBody,
          actionLabel: t.learnEmptyCoursesAction,
          onAction: () => context.go('/lessons'),
        ),
      );
    } else {
      sections.add(
        SizedBox(
          height: cardRailHeight(
            context,
            image: ActiveCourseCard.imageHeight,
            text: 100,
          ),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              final metrics = notification.metrics;
              if (metrics.axis == Axis.horizontal &&
                  metrics.pixels >= metrics.maxScrollExtent - 200) {
                ref.read(learningHubProvider.notifier).loadMoreCourses();
              }
              return false;
            },
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              // Lazy, so a long course list does not build off-screen cards.
              itemCount:
                  state.activeCourses.length + (state.hasMoreCourses ? 1 : 0),
              // Room for the cards' shadow, which a rail would clip.
              clipBehavior: Clip.none,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (index >= state.activeCourses.length) {
                  return const SizedBox(
                    width: 60,
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    ),
                  );
                }
                final course = state.activeCourses[index];
                return ActiveCourseCard(
                  key: ValueKey('course-${course.courseId}'),
                  course: course,
                  onOpen: () => _openCourse(course),
                );
              },
            ),
          ),
        ),
      );
    }

    // --- up next ---
    // The screen has no filter controls, so there is no "Clear all" here.
    sections
      ..add(const SizedBox(height: 24))
      ..add(SectionTitle(title: t.learnUpNext))
      ..add(const SizedBox(height: 8));

    if (state.upNextLessons.isEmpty) {
      sections.add(
        LearningPlaceholder(
          compact: true,
          icon: Icons.task_alt_rounded,
          title: t.learnEmptyUpNextTitle,
          body: t.learnEmptyUpNextBody,
        ),
      );
    } else {
      for (final lesson in state.upNextLessons) {
        sections
          ..add(
            UpNextLessonTile(
              key: ValueKey('lesson-${lesson.lessonId}'),
              lesson: lesson,
              onOpen: () => _openLesson(lesson),
            ),
          )
          ..add(const SizedBox(height: 8));
      }
      if (state.loadingMoreLessons) {
        sections.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          ),
        );
      }
    }

    // --- recommendations ---
    // Hidden entirely when empty: an empty rail with a heading is noise.
    if (state.recommendations.isNotEmpty) {
      sections
        ..add(const SizedBox(height: 24))
        ..add(SectionTitle(title: t.learnRecommended))
        ..add(const SizedBox(height: 8))
        ..add(
          SizedBox(
            height: cardRailHeight(
              context,
              image: RecommendationCard.imageHeight,
              text: 120,
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: state.recommendations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final row = state.recommendations[index];
                return RecommendationCard(
                  key: ValueKey('recommendation-${row.courseId}'),
                  recommendation: row,
                  onOpen: () => _openCourseSlug(row.destination.slug),
                );
              },
            ),
          ),
        );
    }

    return sections;
  }

  Widget _offlineNotice(AppLocalizations t, ContinueLearningState state) {
    final locale = Localizations.localeOf(context).toString();
    final saved = state.cachedAt ?? DateTime.now();
    final now = DateTime.now();
    final sameDay =
        saved.year == now.year &&
        saved.month == now.month &&
        saved.day == now.day;
    final when = sameDay
        ? DateFormat.jm(locale).format(saved)
        : DateFormat('d MMM', locale).add_jm().format(saved);
    return JcfNote(
      tone: JcfTone.orange,
      icon: Icons.cloud_off_rounded,
      child: Text(t.learnOfflineNotice(when)),
    );
  }

  // --- navigation -----------------------------------------------------

  void _openLesson(LessonSummary lesson) {
    final t = AppLocalizations.of(context)!;

    if (lesson.prerequisite.blocks) {
      _showPrerequisite(t, lesson);
      return;
    }
    if (!lesson.access.allowed) {
      _snack(
        lesson.access.isExpired ? t.learnStatusExpired : t.premiumTeachingSub,
      );
      return;
    }

    // The server names a destination; this maps it to a route the app
    // already owns. A route string from the server is never executed.
    switch (lesson.destination.type) {
      case 'practice':
        context.go('/practice');
      default:
        // Every other type — live included, since a live lesson is a
        // teaching, not an event — opens the lesson screen, which is
        // addressed by slug and picks its own player from the type.
        final slug = lesson.destination.slug;
        if (slug == null) {
          _snack(t.learnLessonUnavailable);
          return;
        }
        context.push('/lessons/$slug');
    }
  }

  void _openCourse(ActiveCourse course) {
    final t = AppLocalizations.of(context)!;
    if (!course.access.allowed) {
      _snack(t.learnStatusExpired);
      return;
    }
    _openCourseSlug(course.destination.slug);
  }

  /// The course page (design 5.10); Learn home for an older server that
  /// sends no slug.
  void _openCourseSlug(String? slug) =>
      slug == null ? context.go('/lessons') : context.push(courseRoute(slug));

  /// The shared "Finish this first" sheet (design 5.14).
  void _showPrerequisite(AppLocalizations t, LessonSummary lesson) {
    final pre = lesson.prerequisite;
    showPrerequisiteSheet(
      context,
      lessonTitle: lesson.title,
      prerequisite: PrerequisiteInfo(
        title: pre.prerequisiteTitle,
        slug: pre.prerequisiteLessonSlug,
      ),
    );
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}
