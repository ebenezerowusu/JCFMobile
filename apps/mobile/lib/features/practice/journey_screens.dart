import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../certificates/certificate_models.dart' show certificateRoute;
import '../home/home_widgets.dart' show cosmicGradient, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/course_models.dart';
import '../lessons/course_screens.dart'
    show CourseLessonRow, coursePrimaryLabel, openCourseLesson;
import 'journey_models.dart';
import 'practice_screen.dart' show openPractice, practiceMeta;
import 'practice_tracking_widgets.dart';

/// The InnerSpace journey (designs 6.11–6.14, 6.18): the map of levels,
/// one level's page, the lessons in it, a locked level and the completed
/// levels. Student progress (6.15) is in student_progress_screen.dart.

// ---------------------------------------------------------------------------
// Shared labels
// ---------------------------------------------------------------------------

/// "12 Sep 2026", in the reader's language.
String journeyDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);

/// The badge staff picked for a level (TeachingModule.icon); a star when
/// none.
IconData levelIcon(String icon) => switch (icon) {
  'seed' => Icons.grass_rounded,
  'lotus' => Icons.spa_rounded,
  'mountain' => Icons.terrain_rounded,
  'sun' => Icons.wb_sunny_rounded,
  'moon' => Icons.nightlight_round,
  'heart' => Icons.favorite_rounded,
  'eye' => Icons.visibility_rounded,
  _ => Icons.star_rounded,
};

/// The line under a level's title on the map: "Completed · 12 Sep 2026",
/// "In progress · 68%", "Open · 0%", "Opens after Level 2".
String levelStatusLine(
  BuildContext context,
  AppLocalizations t,
  JourneyLevel level,
) => switch (level.state) {
  JourneyLevelState.done =>
    level.completedAt == null
        ? t.journeyCompleted
        : t.journeyCompletedOn(journeyDate(context, level.completedAt!)),
  JourneyLevelState.current => t.journeyInProgress(level.percent),
  JourneyLevelState.open => t.journeyOpenStatus(level.percent),
  JourneyLevelState.locked =>
    level.number > 1 ? t.journeyOpensAfter(level.number - 1) : t.journeyLocked,
};

/// What a screen reader says of a level: "Level 2, Awareness & Balance,
/// current, 68 percent".
String levelSemantics(AppLocalizations t, JourneyLevel level) {
  final state = switch (level.state) {
    JourneyLevelState.done => t.journeySemanticsDone,
    JourneyLevelState.current => t.journeySemanticsCurrent(level.percent),
    JourneyLevelState.open => t.journeySemanticsOpen(level.percent),
    JourneyLevelState.locked =>
      level.number > 1
          ? t.journeySemanticsLockedAfter(level.number - 1)
          : t.journeySemanticsLocked,
  };
  return t.journeyLevelSemantics(level.number, level.title, state);
}

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/practice');

/// Loading, error (with a way back) and data for a full-screen page that
/// draws its own header.
class _FullPageAsync<T> extends StatelessWidget {
  const _FullPageAsync({
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => SafeArea(
        child: ListView(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => _back(context),
                ),
              ),
            ),
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.practiceTrackingError,
              body: t.learnErrorBody,
              actionLabel: t.learnRetry,
              onAction: onRetry,
            ),
          ],
        ),
      ),
      data: builder,
    );
  }
}

// ---------------------------------------------------------------------------
// 6.11 Journey map
// ---------------------------------------------------------------------------

/// The one deep-cosmic screen in Practice: every level of the student's
/// course as a winding path — done with a tick, the current one glowing
/// with its progress, later ones locked — and "Level n of N".
class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final journey = ref.watch(journeyProvider);
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: cosmicGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: t.back,
                      onDark: true,
                      onPressed: () => _back(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          t.journeyTitle,
                          style: JcfText.h2.copyWith(color: JcfColors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(journeyProvider),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 32),
                    children: [
                      journey.when(
                        skipLoadingOnRefresh: true,
                        loading: () => const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: JcfColors.white,
                            ),
                          ),
                        ),
                        error: (_, _) => _OnDarkPanel(
                          child: LearningPlaceholder(
                            compact: true,
                            icon: Icons.wifi_off_rounded,
                            title: t.practiceTrackingError,
                            body: t.learnErrorBody,
                            actionLabel: t.learnRetry,
                            onAction: () => ref.invalidate(journeyProvider),
                          ),
                        ),
                        data: (data) => data.hasJourney
                            ? _JourneyBody(journey: data)
                            : _OnDarkPanel(
                                child: LearningPlaceholder(
                                  compact: true,
                                  icon: Icons.route_rounded,
                                  title: data.reason == 'no_enrolment'
                                      ? t.journeyEmptyTitle
                                      : t.journeyNoLevelsTitle,
                                  body: data.reason == 'no_enrolment'
                                      ? t.journeyEmptyBody
                                      : t.journeyNoLevelsBody,
                                ),
                              ),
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

/// A light panel for messages on the dark map.
class _OnDarkPanel extends StatelessWidget {
  const _OnDarkPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: JcfCard(padding: const EdgeInsets.all(8), child: child),
  );
}

class _JourneyBody extends StatelessWidget {
  const _JourneyBody({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final levels = journey.levels;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.journeyIntro,
          style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
        ),
        const SizedBox(height: 14),
        if (journey.levelNumber != null)
          Semantics(
            container: true,
            label:
                '${t.journeyLevelOf(journey.levelNumber!, journey.levelCount)}. '
                '${t.journeyOverallPercent(journey.percent)}',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.journeyLevelOf(journey.levelNumber!, journey.levelCount),
                  style: JcfText.h3.copyWith(color: JcfColors.white),
                ),
                const SizedBox(height: 6),
                JcfProgressBar(
                  value: journey.percent / 100,
                  height: 8,
                  onDark: true,
                ),
                const SizedBox(height: 4),
                Text(
                  t.journeyOverallPercent(journey.percent),
                  style: JcfText.meta.copyWith(color: JcfColors.sky300),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        for (var i = 0; i < levels.length; i++) ...[
          _LevelNode(
            key: ValueKey('journey-level-${levels[i].id}'),
            level: levels[i],
            atStart: i.isEven,
          ),
          if (i < levels.length - 1)
            _Connector(
              fromStart: i.isEven,
              solid: levels[i].state == JourneyLevelState.done,
            ),
        ],
        const SizedBox(height: 24),
        JcfButton(
          key: const ValueKey('journey-progress'),
          label: t.journeyMyProgress,
          icon: Icons.insights_rounded,
          variant: JcfButtonVariant.white,
          onPressed: () => context.push(studentProgressRoute),
        ),
        const SizedBox(height: 10),
        JcfButton(
          key: const ValueKey('journey-completed'),
          label: t.journeyCompletedLevels,
          icon: Icons.emoji_events_outlined,
          variant: JcfButtonVariant.soft,
          onPressed: () => context.push(completedLevelsRoute),
        ),
      ],
    );
  }
}

/// The node's slot: the circle is centred in it, so the path can meet it.
const _nodeSlot = 64.0;

/// One stop on the path. Alternate stops sit at the start and the end
/// edge (mirrored right-to-left), the circle on the outside edge.
class _LevelNode extends StatelessWidget {
  const _LevelNode({super.key, required this.level, required this.atStart});

  final JourneyLevel level;
  final bool atStart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = level.state;
    final (
      double size,
      Color bg,
      Color border,
      double borderWidth,
      Color fg,
      IconData icon,
      Color statusColor,
    ) = switch (state) {
      JourneyLevelState.done => (
        52.0,
        JcfColors.green,
        Colors.white.withValues(alpha: 0.6),
        3.0,
        Colors.white,
        Icons.check_rounded,
        const Color(0xFF9BE6A8),
      ),
      JourneyLevelState.current => (
        62.0,
        Colors.white,
        const Color(0xFF8FE3FF),
        4.0,
        JcfColors.blue800,
        levelIcon(level.icon),
        const Color(0xFF8FE3FF),
      ),
      JourneyLevelState.open => (
        52.0,
        Colors.white.withValues(alpha: 0.2),
        const Color(0xFF8FE3FF),
        2.0,
        Colors.white,
        levelIcon(level.icon),
        const Color(0xFF8FE3FF),
      ),
      JourneyLevelState.locked => (
        48.0,
        Colors.white.withValues(alpha: 0.1),
        Colors.white.withValues(alpha: 0.3),
        2.0,
        const Color(0xFFC9D8FF),
        Icons.lock_rounded,
        JcfColors.sky300,
      ),
    };

    final circle = SizedBox(
      width: _nodeSlot,
      height: _nodeSlot,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: borderWidth),
            boxShadow: state == JourneyLevelState.current
                ? const [BoxShadow(color: Color(0xCC8FE3FF), blurRadius: 30)]
                : null,
          ),
          child: Icon(icon, size: 22, color: fg),
        ),
      ),
    );
    final align = atStart ? TextAlign.start : TextAlign.end;
    final cross = atStart ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final text = Expanded(
      child: Column(
        crossAxisAlignment: cross,
        children: [
          Text(
            t.levelLabel(level.number).toUpperCase(),
            textAlign: align,
            style: JcfText.eyebrow.copyWith(
              fontSize: 11,
              color: JcfColors.sky300,
            ),
          ),
          Text(
            level.title,
            textAlign: align,
            style: JcfText.title.copyWith(color: JcfColors.white),
          ),
          Text(
            levelStatusLine(context, t, level),
            textAlign: align,
            style: JcfText.meta.copyWith(color: statusColor),
          ),
        ],
      ),
    );

    return Align(
      alignment: atStart
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: FractionallySizedBox(
        widthFactor: 0.86,
        child: Semantics(
          button: true,
          label: levelSemantics(t, level),
          excludeSemantics: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(JcfRadii.lg),
              onTap: () => context.push(levelRoute(level.id)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _nodeSlot),
                child: Row(
                  children: atStart
                      ? [circle, const SizedBox(width: 8), text]
                      : [text, const SizedBox(width: 8), circle],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The stretch of path between two stops: solid once the level above is
/// done, dotted ahead. Drawn from the start-edge circle to the end-edge
/// one (or back), mirrored right-to-left.
class _Connector extends StatelessWidget {
  const _Connector({required this.fromStart, required this.solid});

  final bool fromStart;
  final bool solid;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 36,
      width: double.infinity,
      child: CustomPaint(
        painter: _PathPainter(
          fromStart: fromStart,
          solid: solid,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    ),
  );
}

class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.fromStart,
    required this.solid,
    required this.rtl,
  });

  final bool fromStart;
  final bool solid;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // The circles' centres: the slot's middle, inside the 86% node.
    const inset = _nodeSlot / 2;
    final startX = inset;
    final endX = size.width - inset;
    var x1 = fromStart ? startX : endX;
    var x2 = fromStart ? endX : startX;
    if (rtl) {
      x1 = size.width - x1;
      x2 = size.width - x2;
    }
    final path = Path()
      ..moveTo(x1, 0)
      ..cubicTo(x1, size.height * 0.8, x2, size.height * 0.2, x2, size.height);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = solid
          ? const Color(0xFF8FE3FF)
          : Colors.white.withValues(alpha: 0.28);
    if (solid) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 2), paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.fromStart != fromStart || old.solid != solid || old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// 6.12 Level detail (and 6.14 when locked)
// ---------------------------------------------------------------------------

/// One level: its summary, the checklist to complete it, the lessons and
/// practices in it, and the way on. A locked level shows what is left to
/// open it instead (6.14).
class LevelDetailScreen extends ConsumerWidget {
  const LevelDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(levelDetailProvider(id));
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: _FullPageAsync<LevelDetail>(
        value: detail,
        onRetry: () => ref.invalidate(levelDetailProvider(id)),
        builder: (data) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(levelDetailProvider(id)),
          child: data.level.state == JourneyLevelState.locked
              ? _LockedLevelBody(detail: data)
              : _LevelBody(detail: data),
        ),
      ),
    );
  }
}

class _LevelBody extends StatelessWidget {
  const _LevelBody({required this.detail});

  final LevelDetail detail;

  static const _preview = 3;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final level = detail.level;
    final gutter = homeGutter(context);
    final eyebrow = switch (level.state) {
      JourneyLevelState.done => t.levelEyebrowDone(level.number),
      JourneyLevelState.open => t.levelEyebrowOpen(level.number),
      _ => t.levelEyebrowCurrent(level.number),
    };
    final action = detail.primaryAction;
    final next = detail.nextLesson;
    final lessons = detail.lessons;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Cosmic header.
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: cosmicGradient),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JcfIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: t.back,
                      onDark: true,
                      onPressed: () => _back(context),
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      container: true,
                      label: levelSemantics(t, level),
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              color: JcfColors.sky200,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            level.title,
                            style: JcfText.display.copyWith(
                              fontSize: 26,
                              color: JcfColors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: JcfProgressBar(
                                  value: level.percent / 100,
                                  height: 10,
                                  onDark: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${level.percent}%',
                                style: JcfText.body.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: JcfColors.white,
                                ),
                              ),
                            ],
                          ),
                          if (level.completedAt != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              t.levelCompletedOn(
                                journeyDate(context, level.completedAt!),
                              ),
                              style: JcfText.small.copyWith(
                                color: const Color(0xFF9BE6A8),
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
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (detail.summary.isNotEmpty) ...[
                Text(
                  detail.summary,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
                const SizedBox(height: 16),
              ],
              PracticeEyebrow(t.levelToComplete),
              const SizedBox(height: 10),
              for (final requirement in detail.requirements) ...[
                LevelRequirementRow(requirement: requirement),
                const SizedBox(height: 8),
              ],
              if (action != null && next != null) ...[
                const SizedBox(height: 6),
                JcfButton(
                  key: const ValueKey('level-primary'),
                  label: switch (action) {
                    CoursePrimaryAction.start => t.levelStart,
                    CoursePrimaryAction.review => t.levelReview,
                    CoursePrimaryAction.resume => coursePrimaryLabel(
                      t,
                      action,
                      next,
                    ),
                  },
                  icon: Icons.play_arrow_rounded,
                  onPressed: () =>
                      openCourseLesson(context, next, detail.seriesSlug),
                ),
              ],
              if (lessons.isNotEmpty) ...[
                const SizedBox(height: 22),
                PracticeEyebrow(t.levelLessonsTitle),
                const SizedBox(height: 10),
                for (final lesson in lessons.take(_preview)) ...[
                  CourseLessonRow(
                    lesson: lesson,
                    onTap: () =>
                        openCourseLesson(context, lesson, detail.seriesSlug),
                  ),
                  const SizedBox(height: 6),
                ],
                JcfButton(
                  key: const ValueKey('level-all-lessons'),
                  label: t.levelSeeAllLessons(lessons.length),
                  variant: JcfButtonVariant.ghost,
                  onPressed: () => context.push(levelLessonsRoute(level.id)),
                ),
              ],
              if (detail.practices.isNotEmpty) ...[
                const SizedBox(height: 18),
                PracticeEyebrow(t.levelPracticesTitle),
                const SizedBox(height: 10),
                for (final practice in detail.practices) ...[
                  JcfCard(
                    padding: EdgeInsets.zero,
                    child: JcfListRow(
                      leading: const JcfIconTile(
                        icon: Icons.spa_rounded,
                        tone: JcfTone.green,
                        size: 40,
                      ),
                      title: practice.title,
                      subtitle: practiceMeta(t, practice),
                      showChevron: true,
                      onTap: () => openPractice(context, practice),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One line of "To complete this level": an icon, the requirement, a bar
/// and "8 / 12" or "Done". Read as "Days of practice: 14 / 20".
class LevelRequirementRow extends StatelessWidget {
  const LevelRequirementRow({super.key, required this.requirement});

  final LevelRequirement requirement;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = requirement;
    final (String title, IconData icon) = switch (r.kind) {
      LevelRequirementKind.lessons => (
        t.levelReqLessons,
        Icons.menu_book_rounded,
      ),
      LevelRequirementKind.practiceDays => (
        t.levelReqPracticeDays,
        Icons.calendar_today_rounded,
      ),
      LevelRequirementKind.reflection => (
        t.levelReqReflection,
        Icons.edit_note_rounded,
      ),
      LevelRequirementKind.other => (r.title, Icons.flag_outlined),
    };
    final value = r.kind == LevelRequirementKind.reflection
        ? (r.met ? t.levelReqDone : t.levelReqToDo)
        : t.journeyFraction(r.done, r.required);
    final spokenValue = r.met && r.kind != LevelRequirementKind.reflection
        ? '$value, ${t.levelReqDone}'
        : value;
    return Semantics(
      container: true,
      label: t.levelReqSemantics(
        r.kind == LevelRequirementKind.reflection && r.title.isNotEmpty
            ? '$title, ${r.title}'
            : title,
        spokenValue,
      ),
      excludeSemantics: true,
      child: JcfCard(
        flat: true,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: r.met ? JcfColors.green : JcfColors.sky100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                r.met ? Icons.check_rounded : icon,
                size: 16,
                color: r.met ? Colors.white : JcfColors.blue700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: JcfText.body.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: JcfColors.ink900,
                    ),
                  ),
                  if (r.kind == LevelRequirementKind.reflection &&
                      r.title.isNotEmpty)
                    Text(r.title, style: JcfText.meta),
                  const SizedBox(height: 5),
                  JcfProgressBar(value: r.fraction, height: 5),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              value,
              style: JcfText.small.copyWith(
                fontWeight: FontWeight.w700,
                color: JcfColors.ink900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6.14 Locked level
// ---------------------------------------------------------------------------

/// A locked level is a promise, not a wall: what is inside, exactly what is
/// left to open it, the way back to the level before and "Notify me when
/// it opens" (D-171).
class _LockedLevelBody extends StatelessWidget {
  const _LockedLevelBody({required this.detail});

  final LevelDetail detail;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final level = detail.level;
    final unlock = detail.unlock;
    final gutter = homeGutter(context);
    final after = unlock?.afterLevel;
    final contents = [
      if (detail.summary.isNotEmpty) detail.summary,
      [
        t.lockedLessonCount(level.lessonsTotal),
        if (detail.practices.isNotEmpty)
          t.lockedPracticeCount(detail.practices.length),
      ].join(' · '),
    ];

    final items = <Widget>[];
    if (unlock != null) {
      if (unlock.lessonsLeft > 0 && after != null) {
        items.add(
          _LeftItem(
            icon: Icons.menu_book_rounded,
            text: t.lockedLessonsLeft(unlock.lessonsLeft, after),
          ),
        );
      }
      if (unlock.practiceDaysLeft > 0) {
        items.add(
          _LeftItem(
            icon: Icons.calendar_today_rounded,
            text: t.lockedDaysLeft(unlock.practiceDaysLeft),
          ),
        );
      }
      if (unlock.reflectionTitle != null && after != null) {
        items.add(
          _LeftItem(
            icon: Icons.edit_note_rounded,
            text: t.lockedReflection(after),
            done: unlock.reflectionDone,
          ),
        );
      }
      final nothingCounted =
          unlock.lessonsLeft == 0 &&
          unlock.practiceDaysLeft == 0 &&
          (unlock.reflectionTitle == null || unlock.reflectionDone);
      if (nothingCounted && unlock.prerequisiteTitle.isNotEmpty) {
        items.add(
          _LeftItem(
            icon: Icons.lock_clock_rounded,
            text: t.lockedFinishFirst(unlock.prerequisiteTitle),
          ),
        );
      }
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 210,
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: cosmicGradient),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00060E4A), JcfColors.sky25],
                    ),
                  ),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
                  child: JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => _back(context),
                  ),
                ),
              ),
              PositionedDirectional(
                start: gutter,
                bottom: 16,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: JcfColors.white,
                    shape: BoxShape.circle,
                    boxShadow: JcfShadows.s1,
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: JcfColors.orange,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfBadge(
                  label: after != null
                      ? t.lockedBadge(level.number, after)
                      : t.lockedBadgePlain(level.number),
                  tone: JcfTone.orange,
                ),
              ),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  level.title,
                  style: JcfText.h2.copyWith(fontSize: 23),
                ),
              ),
              const SizedBox(height: 8),
              for (final line in contents)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    line,
                    style: JcfText.body.copyWith(color: JcfColors.ink700),
                  ),
                ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 10),
                JcfCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          t.lockedLeftTitle,
                          style: JcfText.h3.copyWith(fontSize: 15),
                        ),
                      ),
                      for (final item in items) ...[
                        const SizedBox(height: 10),
                        item,
                      ],
                    ],
                  ),
                ),
              ],
              if (unlock?.afterLevelId != null && after != null) ...[
                const SizedBox(height: 14),
                JcfButton(
                  key: const ValueKey('locked-continue'),
                  label: t.lockedContinue(after),
                  onPressed: () =>
                      context.push(levelRoute(unlock!.afterLevelId!)),
                ),
              ],
              // Hidden until the server can keep it (D-351).
              Consumer(
                builder: (context, ref, _) =>
                    ref.watch(journeyRepositoryProvider).canNotify
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: LevelNotifyToggle(
                          key: const ValueKey('locked-notify'),
                          levelId: level.id,
                          initial: level.notify,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeftItem extends StatelessWidget {
  const _LeftItem({required this.icon, required this.text, this.done = false});

  final IconData icon;
  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: done ? t.lockedDoneSemantics(text) : text,
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : icon,
            size: 18,
            color: done ? JcfColors.green : JcfColors.orange,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: JcfText.body.copyWith(
                fontSize: 14,
                color: done ? JcfColors.ink500 : JcfColors.ink900,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Notify me when it opens" (6.14, D-171): saved on the server, which
/// sends an inbox notification (and a push) when the level opens.
class LevelNotifyToggle extends ConsumerStatefulWidget {
  const LevelNotifyToggle({
    super.key,
    required this.levelId,
    required this.initial,
  });

  final String levelId;
  final bool initial;

  @override
  ConsumerState<LevelNotifyToggle> createState() => _LevelNotifyToggleState();
}

class _LevelNotifyToggleState extends ConsumerState<LevelNotifyToggle> {
  late bool _on = widget.initial;
  bool _saving = false;

  Future<void> _set(bool value) async {
    if (_saving) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final error = AppLocalizations.of(context)!.lockedNotifyError;
    setState(() {
      _on = value;
      _saving = true;
    });
    try {
      final saved = await ref
          .read(journeyRepositoryProvider)
          .setNotify(widget.levelId, enabled: value);
      if (!mounted) return;
      setState(() => _on = saved);
      ref.invalidate(journeyProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _on = !value);
      messenger?.showSnackBar(SnackBar(content: Text(error)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      flat: true,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: _saving ? null : () => _set(!_on),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
          child: Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                size: 20,
                color: JcfColors.blue700,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.lockedNotify,
                        style: JcfText.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: JcfColors.ink900,
                        ),
                      ),
                      Text(t.lockedNotifyBody, style: JcfText.meta),
                    ],
                  ),
                ),
              ),
              JcfSwitch(
                value: _on,
                semanticsLabel: t.lockedNotify,
                onChanged: _saving ? null : _set,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6.13 Lessons in a level
// ---------------------------------------------------------------------------

/// Every lesson in one level, in the course page's rows and six states; a
/// lesson waiting on another opens "Finish this first" (5.14).
class LevelLessonsScreen extends ConsumerWidget {
  const LevelLessonsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(levelDetailProvider(id));
    final title = detail.asData?.value.level.title ?? t.levelLessonsTitle;
    return PracticePage(
      title: title,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(levelDetailProvider(id)),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<LevelDetail>(
              value: detail,
              onRetry: () => ref.invalidate(levelDetailProvider(id)),
              builder: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PracticeEyebrow(
                    t.levelLabel(data.level.number),
                    trailing: t.journeyFraction(
                      data.level.lessonsDone,
                      data.level.lessonsTotal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final lesson in data.lessons) ...[
                    CourseLessonRow(
                      key: ValueKey('level-lesson-${lesson.lesson.lessonId}'),
                      lesson: lesson,
                      onTap: () =>
                          openCourseLesson(context, lesson, data.seriesSlug),
                    ),
                    const SizedBox(height: 6),
                  ],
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
// 6.18 Completed levels
// ---------------------------------------------------------------------------

/// Every completed level, with when it was started and completed and what
/// it took; then the level that comes next. A card opens the level in its
/// done state. Certificates (6.19, 6.20) key on the same completion.
class CompletedLevelsScreen extends ConsumerWidget {
  const CompletedLevelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final completed = ref.watch(completedLevelsProvider);
    return PracticePage(
      title: t.journeyCompletedLevels,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(completedLevelsProvider),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<CompletedLevels>(
              value: completed,
              onRetry: () => ref.invalidate(completedLevelsProvider),
              builder: (data) {
                if (!data.hasJourney) {
                  return LearningPlaceholder(
                    compact: true,
                    icon: Icons.route_rounded,
                    title: t.journeyEmptyTitle,
                    body: t.journeyEmptyBody,
                  );
                }
                final next = data.next;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (data.results.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          t.completedEmpty,
                          style: JcfText.body.copyWith(color: JcfColors.ink500),
                        ),
                      ),
                    for (final level in data.results) ...[
                      CompletedLevelCard(level: level),
                      const SizedBox(height: 12),
                    ],
                    if (next != null) _NextLevelCard(next: next),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// One completed level (6.18).
class CompletedLevelCard extends StatelessWidget {
  const CompletedLevelCard({super.key, required this.level});

  final CompletedLevel level;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final completed = level.completedAt;
    final started = level.startedAt;
    final meta = [
      if (started != null) t.completedStarted(journeyDate(context, started)),
      if (completed != null)
        t.levelCompletedOn(journeyDate(context, completed)),
      if (level.daysTaken != null) t.practiceDaysCount(level.daysTaken!),
    ].join(' · ');
    final label = [
      t.journeyLevelSemantics(
        level.number,
        level.title,
        completed == null
            ? t.journeySemanticsDone
            : t.levelCompletedOn(journeyDate(context, completed)),
      ),
      t.completedStatsSemantics(
        level.lessonsDone,
        level.practiceDays,
        level.reflectionsDone,
      ),
    ].join('. ');
    final code = level.certificateCode;
    final details = Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push(levelRoute(level.id)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, code == null ? 14 : 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: JcfBadge(
                      label: t.completedBadge,
                      tone: JcfTone.green,
                      dot: true,
                    ),
                  ),
                  const Spacer(),
                  Icon(levelIcon(level.icon), color: JcfColors.green, size: 22),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                t.levelLabel(level.number).toUpperCase(),
                style: JcfText.eyebrow.copyWith(fontSize: 10.5),
              ),
              Text(level.title, style: JcfText.h3),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(meta, style: JcfText.meta),
              ],
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CountColumn(
                    value: level.lessonsDone,
                    label: t.completedLessons(level.lessonsDone),
                  ),
                  _CountColumn(
                    value: level.practiceDays,
                    label: t.completedPracticeDays(level.practiceDays),
                  ),
                  _CountColumn(
                    value: level.reflectionsDone,
                    label: t.completedReflections(level.reflectionsDone),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    // "View certificate" sits on the card (design 6.18) as its own
    // button, so a screen reader reaches both.
    return JcfCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          details,
          if (code != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: JcfButton(
                key: ValueKey('level-certificate-${level.id}'),
                label: t.certViewCertificate,
                icon: Icons.workspace_premium_rounded,
                variant: JcfButtonVariant.soft,
                onPressed: () => context.push(certificateRoute(code)),
              ),
            ),
        ],
      ),
    );
  }
}

class _CountColumn extends StatelessWidget {
  const _CountColumn({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          '$value',
          style: JcfText.title.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, textAlign: TextAlign.center, style: JcfText.meta),
      ],
    ),
  );
}

class _NextLevelCard extends StatelessWidget {
  const _NextLevelCard({required this.next});

  final NextLevel next;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label:
          '${t.completedNextTitle(next.number)}. '
          '${t.completedNextBody(next.percent)}',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xFFF7FAFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          side: const BorderSide(color: JcfColors.sky300, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(levelRoute(next.id)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const JcfIconTile(icon: Icons.flag_rounded, size: 48),
                const SizedBox(height: 8),
                Text(
                  t.completedNextTitle(next.number),
                  textAlign: TextAlign.center,
                  style: JcfText.h3.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  t.completedNextBody(next.percent),
                  textAlign: TextAlign.center,
                  style: JcfText.small,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
