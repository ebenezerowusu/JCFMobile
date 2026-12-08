import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'courses_view.dart';
import 'teaching_models.dart';

/// A lesson opened from its course (design 5.11): the course bar above
/// the teaching page — course title and "Module 2 · Lesson 3 of 6" —
/// and previous / next lesson buttons below it.
class CourseLessonLayout extends ConsumerWidget {
  const CourseLessonLayout({
    super.key,
    required this.detail,
    required this.courseSlug,
    required this.child,
  });

  final TeachingDetail detail;
  final String courseSlug;
  final Widget child;

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(courseRoute(courseSlug));

  /// Moving along the course replaces this page, so back still returns
  /// to the course rather than walking every lesson visited.
  void _goTo(BuildContext context, CourseNeighbour lesson) =>
      context.pushReplacement(courseLessonRoute(lesson.slug, courseSlug));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final position = detail.seriesPosition!;
    final module = position.moduleIndex;
    final where = module == null
        ? t.courseContextPositionNoModule(position.index, position.total)
        : t.courseContextPosition(module, position.index, position.total);
    final previous = position.previousLesson;
    final next = position.nextLesson;
    final signedIn = ref.watch(isLoggedInProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
            child: Row(
              children: [
                JcfIconButton(
                  icon: Icons.close_rounded,
                  tooltip: t.courseBackToCourse,
                  onPressed: () => _close(context),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    key: const ValueKey('course-context-bar'),
                    label: '${position.seriesTitle}. $where',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          position.seriesTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.meta.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          where,
                          style: JcfText.small.copyWith(
                            fontWeight: FontWeight.w700,
                            color: JcfColors.ink900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (signedIn)
                  JcfIconButton(
                    icon: Icons.insights_rounded,
                    tooltip: t.courseYourProgress,
                    onPressed: () =>
                        context.push(courseProgressRoute(courseSlug)),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
        if (previous != null || next != null)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: JcfColors.white,
              border: Border(top: BorderSide(color: JcfColors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  JcfSpacing.gutter,
                  10,
                  JcfSpacing.gutter,
                  10,
                ),
                child: AdaptiveButtonRow(
                  breakpoint: 120,
                  children: [
                    if (previous != null)
                      Semantics(
                        button: true,
                        label: t.coursePreviousSemantics(previous.title),
                        excludeSemantics: true,
                        onTap: () => _goTo(context, previous),
                        child: JcfButton(
                          key: const ValueKey('course-previous'),
                          label: t.courseLessonNumber(previous.index),
                          icon: Icons.arrow_back_rounded,
                          variant: JcfButtonVariant.soft,
                          onPressed: () => _goTo(context, previous),
                        ),
                      ),
                    if (next != null)
                      Semantics(
                        button: true,
                        label: t.courseNextSemantics(next.title),
                        excludeSemantics: true,
                        onTap: () => _goTo(context, next),
                        child: JcfButton(
                          key: const ValueKey('course-next'),
                          label: t.courseLessonNumber(next.index),
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: () => _goTo(context, next),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
