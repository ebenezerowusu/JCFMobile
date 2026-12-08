import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/home_feed.dart';
import '../practice/practice_repository.dart';
import 'home_widgets.dart';
import 'student_home_repository.dart';
import 'student_home_widgets.dart';

const _assetRoot = 'assets/images/student_home';

/// Authenticated student home. One aggregate call drives every section;
/// restricted enrolments explain themselves rather than erroring.
class StudentHomeBody extends ConsumerWidget {
  const StudentHomeBody({super.key});

  /// Server destination identifiers → known routes. A raw route string from
  /// the API is never navigated to.
  void _go(BuildContext context, StudentDestination destination, {String? id}) {
    switch (destination) {
      case StudentDestination.lesson:
        id == null ? context.go('/lessons') : context.push('/lessons/$id');
      case StudentDestination.practice:
        context.go('/practice');
      case StudentDestination.program:
        context.push('/learning');
      case StudentDestination.liveClass:
        context.push('/activities');
      case StudentDestination.milestone:
        context.push('/learning');
      case StudentDestination.mentor:
        context.push('/consultations');
      case StudentDestination.announcement:
        context.push('/announcements');
      case StudentDestination.unknown:
        context.go('/more');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final home = ref.watch(studentHomeProvider);
    final payload = home.asData?.value;

    if (payload == null) {
      if (home.hasError) {
        return HomeLoadError(
          onRetry: () => ref.invalidate(studentHomeProvider),
        );
      }
      return const StudentHomeSkeleton();
    }

    final horizontal = homeGutter(context);
    final enrolment = payload.primaryEnrolment;
    final restriction = payload.restriction;
    final course = payload.continueCourse;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 24),
          sliver: SliverList.list(
            children: [
              HomeHeader(
                badge: TierBadge(
                  label: t.studentChipLabel,
                  tone: JcfTone.blue,
                  icon: Icons.school_rounded,
                ),
                unreadCount: payload.unreadNotificationCount,
                onSearch: () => context.push('/search'),
                onBell: () => context.push('/notifications'),
              ),
              const SizedBox(height: 16),
              StudentWelcome(name: payload.summary.displayName),

              // A paused, expired or finished enrolment is explained, not hidden.
              if (restriction != null) ...[
                const SizedBox(height: 16),
                StudentRestrictionCard(restriction: restriction),
              ],

              // --- The design's three blocks: hero, today's practice, next step.
              if (enrolment != null) ...[
                const SizedBox(height: 16),
                StudentProgramHero(
                  enrolment: enrolment,
                  course: course,
                  showAllPrograms: payload.activeEnrolments.length > 1,
                  onContinue: () => course == null
                      ? _go(context, StudentDestination.program)
                      : course.accessGranted
                      ? _go(context, course.destination, id: course.lessonId)
                      : _go(context, StudentDestination.program),
                  onViewAll: () => context.go('/programs'),
                  onOpenJourney: () => context.push('/practice/journey'),
                ),
              ],
              const _TodaysPractice(),
              if (payload.nextStep case final step?) ...[
                const SizedBox(height: 16),
                StudentNextStepCard(step: step),
              ],

              // --- Below the design: what the student home already offered.

              // Assigned practices: the student's own, with due dates. The
              // course card that used to sit beside them is the hero now.
              if (payload.assignedPractices.isNotEmpty) ...[
                const SizedBox(height: 26),
                SectionTitle(title: t.assignmentsLabel),
                const SizedBox(height: 10),
                _AssignmentRow(payload: payload, onOpen: _go),
              ],

              // --- Next live class ---
              if (payload.nextLiveClass case final liveClass?) ...[
                const SizedBox(height: 26),
                SectionTitle(
                  title: t.nextLiveClass,
                  onSeeAll: () => context.push('/activities'),
                ),
                const SizedBox(height: 10),
                StudentLiveClassCard(
                  liveClass: liveClass,
                  onTap: () => _go(context, liveClass.destination),
                  onReminder: () => _toggleReminder(context, ref, liveClass),
                ),
              ],

              // --- Progress ---
              // Lessons, practices and streak: more than the hero's one bar.
              // Only with a course; a 0% bar for someone who never enrolled
              // reads as a broken screen, not as an empty one.
              if (enrolment != null) ...[
                const SizedBox(height: 26),
                SectionTitle(
                  title: t.yourProgressTitle,
                  onSeeAll: () => context.push('/learning'),
                ),
                const SizedBox(height: 10),
                StudentProgressSummary(progress: payload.progress),
              ],

              // --- Milestone ---
              if (payload.nextMilestone case final milestone?) ...[
                const SizedBox(height: 26),
                StudentMilestoneCard(
                  milestone: milestone,
                  onTap: () => _go(context, milestone.destination),
                ),
              ],

              // --- Mentor ---
              // Keyed on the enrolment, not on the mentor: a student on a
              // course with nobody assigned yet is told so. Someone with no
              // course has no mentorship to report on at all.
              if (enrolment != null) ...[
                const SizedBox(height: 26),
                SectionTitle(title: t.mentorSupport),
                const SizedBox(height: 10),
                StudentMentorCard(
                  mentor: payload.mentor,
                  onMessage: () => context.push('/consultations'),
                  onView: () => context.push('/consultations'),
                ),
              ],

              // --- Updates ---
              if (payload.updates.isNotEmpty) ...[
                const SizedBox(height: 26),
                SectionTitle(
                  title: t.importantUpdates,
                  onSeeAll: () => context.push('/announcements'),
                ),
                const SizedBox(height: 10),
                for (final update in payload.updates) ...[
                  StudentUpdateTile(
                    update: update,
                    onTap: () => _go(context, update.destination),
                  ),
                  const SizedBox(height: 10),
                ],
              ],

              // --- Quick actions ---
              if (payload.quickActions.isNotEmpty) ...[
                const SizedBox(height: 16),
                StudentQuickActions(actions: payload.quickActions),
              ],

              // --- Daily inspiration ---
              // For a student with no course it is often the one section with
              // anything in it.
              if (payload.inspirations.isNotEmpty) ...[
                const SizedBox(height: 26),
                LightInspirationCard(inspiration: payload.inspirations.first),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _toggleReminder(
    BuildContext context,
    WidgetRef ref,
    LiveClass liveClass,
  ) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final on = await ref
          .read(activitiesRepositoryProvider)
          .toggleReminder(
            // A student's live class is always an Activity — `session_id`
            // is that activity's id, never a programme slug.
            activityId: liveClass.sessionId,
          );
      ref.invalidate(studentHomeProvider);
      ref.invalidate(upcomingActivitiesProvider);
      messenger.showSnackBar(
        SnackBar(content: Text(on ? t.reminderOnSnack : t.reminderOffSnack)),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }
}

/// Today's practice from practice/summary — its own call, so it loads and
/// fails on its own and never holds up the rest of the home.
class _TodaysPractice extends ConsumerWidget {
  const _TodaysPractice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(practiceSummaryProvider).asData?.value;
    final practice = summary?.todaysPractice;
    if (summary == null || practice == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: StudentTodaysPracticeCard(
        title: practice.title,
        minutes: practice.minutes,
        streakDays: summary.streakDays,
        onStart: () => context.go('/practice'),
      ),
    );
  }
}

class _AssignmentRow extends StatelessWidget {
  const _AssignmentRow({required this.payload, required this.onOpen});

  final StudentHomePayload payload;
  final void Function(BuildContext, StudentDestination, {String? id}) onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final cards = <Widget>[];

    for (final assignment in payload.assignedPractices) {
      final (
        statusLabel,
        statusColor,
        statusIcon,
      ) = switch (assignment.status) {
        'overdue' => (
          t.statusOverdue,
          JcfColors.rose,
          Icons.priority_high_rounded,
        ),
        'due_soon' => (
          t.statusDueSoon,
          JcfColors.orange,
          Icons.schedule_rounded,
        ),
        'in_progress' => (
          t.statusInProgress,
          JcfColors.blue600,
          Icons.play_arrow_rounded,
        ),
        'completed' => (
          t.statusCompleted,
          JcfColors.green,
          Icons.check_rounded,
        ),
        'excused' => (t.statusExcused, JcfColors.ink500, Icons.remove_rounded),
        _ => (t.statusNotStarted, JcfColors.ink500, Icons.circle_outlined),
      };
      final cta = switch (assignment.status) {
        'in_progress' => t.continuePracticeCta,
        'completed' => t.reviewPractice,
        'overdue' => t.completeNow,
        _ => t.beginPractice,
      };
      final due = assignment.dueAt;
      cards.add(
        StudentTaskCard(
          imageUrl: assignment.imageUrl,
          asset: '$_assetRoot/student_home_assigned_practice.webp',
          eyebrow: t.tabPractice,
          title: assignment.title,
          subtitle: assignment.durationSeconds == null
              ? assignment.practiceType
              : t.minutesShort(assignment.durationSeconds! ~/ 60),
          cta: cta,
          tint: JcfColors.green,
          statusLabel: statusLabel,
          statusColor: statusColor,
          statusIcon: statusIcon,
          meta: due == null
              ? null
              : t.dueLabel(DateFormat('d MMM', locale).format(due)),
          onTap: () => onOpen(
            context,
            assignment.destination,
            id: assignment.practiceId,
          ),
        ),
      );
    }

    if (cards.isEmpty) return _EmptyNote(text: t.allCaughtUp);
    if (cards.length == 1) return cards.first;

    final width = MediaQuery.sizeOf(context).width;
    if (width >= 400) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cards.length && i < 2; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }
    final scale = textScaleOf(context);
    return SizedBox(
      height: 290 + (scale - 1) * 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) =>
            SizedBox(width: width * 0.62, child: cards[i]),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: JcfText.body.copyWith(fontSize: 14),
        ),
      ),
    );
  }
}

/// The whole home failed to load: say so and offer a retry. Shared with
/// the member home.
class HomeLoadError extends StatelessWidget {
  const HomeLoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        JcfSpacing.gutter,
        80,
        JcfSpacing.gutter,
        24,
      ),
      children: [
        const Center(
          child: JcfIconTile(icon: Icons.cloud_off_rounded, size: 80),
        ),
        const SizedBox(height: 16),
        Text(t.genericError, textAlign: TextAlign.center, style: JcfText.body),
        const SizedBox(height: 16),
        Center(
          child: JcfButton(
            label: t.retryLabel,
            onPressed: onRetry,
            expand: false,
          ),
        ),
      ],
    );
  }
}
