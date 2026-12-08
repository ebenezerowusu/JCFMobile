import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../certificates/certificate_models.dart' show certificatesRoute;
import '../home/student_home_repository.dart' show StudentMentor;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'journey_models.dart';
import 'journey_screens.dart' show journeyDate, levelIcon;
import 'practice_tracking_widgets.dart';

/// Student progress (design 6.15): the enrolment, "Level n of N", lessons,
/// days practised, streak and assignments, the completed levels and the
/// mentor — what the student home shows in pieces, in one place. Someone
/// with no enrolment is told what will appear here.
class StudentProgressScreen extends ConsumerWidget {
  const StudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final progress = ref.watch(studentProgressProvider);
    return PracticePage(
      title: t.progressTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(studentProgressProvider),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<StudentProgress>(
              value: progress,
              onRetry: () => ref.invalidate(studentProgressProvider),
              builder: (data) => data.hasEnrolment
                  ? _ProgressBody(progress: data)
                  : _EmptyProgress(progress: data),
            ),
          ],
        ),
      ),
    );
  }
}

String enrolmentStatusLabel(AppLocalizations t, String status) =>
    switch (status) {
      'paused' => t.progressStatusPaused,
      'completed' => t.progressStatusCompleted,
      'expired' => t.progressStatusExpired,
      'suspended' => t.progressStatusSuspended,
      _ => t.progressStatusActive,
    };

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.progress});

  final StudentProgress progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LearningPlaceholder(
          compact: true,
          icon: Icons.school_outlined,
          title: t.progressEmptyTitle,
          body: t.progressEmptyBody,
        ),
        // Practice is open to members too: what they have done still
        // counts.
        if (progress.practiceDays > 0) ...[
          const SizedBox(height: 16),
          PracticeStatRow(
            children: [
              PracticeStatTile(
                value: '${progress.practiceDays}',
                label: t.progressDaysPractised,
              ),
              PracticeStatTile(
                value: '${progress.streakDays}',
                label: t.progressStreak,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody({required this.progress});

  final StudentProgress progress;

  static const _completedPreview = 3;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = progress;
    final enrolment = p.enrolment!;
    final meta = [
      if (enrolment.enrolledAt != null)
        t.progressEnrolled(journeyDate(context, enrolment.enrolledAt!)),
      if (enrolment.cohort.isNotEmpty) enrolment.cohort,
      enrolmentStatusLabel(t, enrolment.status),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: '${enrolment.programTitle}. $meta',
          excludeSemantics: true,
          child: JcfCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.school_rounded,
                  solid: true,
                  rounded: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(enrolment.programTitle, style: JcfText.title),
                      const SizedBox(height: 2),
                      Text(meta, style: JcfText.meta),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PracticeStatRow(
          children: [
            if (p.levelNumber != null)
              PracticeStatTile(
                key: const ValueKey('progress-level'),
                value: t.levelLabel(p.levelNumber!),
                label: t.progressLevelMeta(p.levelCount, p.levelPercent),
                onTap: () => context.push(journeyRoute),
              ),
            PracticeStatTile(
              value: '${p.lessonsDone}',
              label: t.progressLessonsDone,
            ),
          ],
        ),
        const SizedBox(height: 10),
        PracticeStatRow(
          children: [
            PracticeStatTile(
              value: '${p.practiceDays}',
              label: t.progressDaysPractised,
            ),
            PracticeStatTile(value: '${p.streakDays}', label: t.progressStreak),
          ],
        ),
        if (p.assignmentsRequired > 0) ...[
          const SizedBox(height: 10),
          PracticeStatRow(
            children: [
              PracticeStatTile(
                value: t.journeyFraction(
                  p.assignmentsDone,
                  p.assignmentsRequired,
                ),
                label: t.progressAssignments,
              ),
            ],
          ),
        ],
        if (p.hasJourney) ...[
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('progress-journey'),
            label: t.progressViewJourney,
            icon: Icons.route_rounded,
            variant: JcfButtonVariant.soft,
            onPressed: () => context.push(journeyRoute),
          ),
        ],
        const SizedBox(height: 16),
        MentorProgressCard(mentor: p.mentor),
        const SizedBox(height: 20),
        PracticeEyebrow(t.journeyCompletedLevels),
        const SizedBox(height: 10),
        if (p.completedLevels.isEmpty)
          Text(
            t.progressNoCompleted,
            style: JcfText.small.copyWith(color: JcfColors.ink500),
          )
        else ...[
          for (final level in p.completedLevels.take(_completedPreview)) ...[
            _CompletedRow(level: level),
            const SizedBox(height: 8),
          ],
          JcfButton(
            key: const ValueKey('progress-completed'),
            label: t.progressSeeAllCompleted,
            variant: JcfButtonVariant.ghost,
            onPressed: () => context.push(completedLevelsRoute),
          ),
        ],
        // Certificates (6.19): levels and courses.
        const SizedBox(height: 8),
        JcfButton(
          key: const ValueKey('progress-certificates'),
          label: t.certSeeAll,
          icon: Icons.workspace_premium_rounded,
          variant: JcfButtonVariant.soft,
          onPressed: () => context.push(certificatesRoute),
        ),
      ],
    );
  }
}

/// The mentor on the progress page. Messaging is not in the app yet
/// (D-189): when the mentorship has it enabled, "Message" shows disabled
/// with "Messaging is coming soon".
class MentorProgressCard extends StatelessWidget {
  const MentorProgressCard({super.key, required this.mentor});

  final StudentMentor? mentor;

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final m = mentor;
    if (m == null) {
      return JcfCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const JcfIconTile(icon: Icons.support_agent_rounded),
            const SizedBox(width: 12),
            Expanded(child: Text(t.noMentorAssigned, style: JcfText.small)),
          ],
        ),
      );
    }
    return JcfCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [JcfColors.green, JcfColors.teal],
                ),
              ),
              child: Text(
                initials(m.displayName),
                style: JcfText.title.copyWith(
                  color: JcfColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.progressYourMentor, style: JcfText.meta),
                Text(m.displayName, style: JcfText.title),
                if (m.role.isNotEmpty) Text(m.role, style: JcfText.meta),
                if (m.messagingEnabled) ...[
                  const SizedBox(height: 8),
                  JcfButton(
                    key: const ValueKey('mentor-message'),
                    label: t.progressMessage,
                    icon: Icons.chat_bubble_outline_rounded,
                    variant: JcfButtonVariant.soft,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: null,
                  ),
                  const SizedBox(height: 4),
                  Text(t.progressMessageSoon, style: JcfText.meta),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedRow extends StatelessWidget {
  const _CompletedRow({required this.level});

  final CompletedLevel level;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final completed = level.completedAt;
    final when = completed == null
        ? t.journeyCompleted
        : t.levelCompletedOn(journeyDate(context, completed));
    return Semantics(
      button: true,
      label: t.journeyLevelSemantics(level.number, level.title, when),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push(levelRoute(level.id)),
        child: Row(
          children: [
            JcfIconTile(
              icon: levelIcon(level.icon) == Icons.star_rounded
                  ? Icons.check_rounded
                  : levelIcon(level.icon),
              tone: JcfTone.green,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${t.levelLabel(level.number)} · ${level.title}',
                    style: JcfText.title.copyWith(fontSize: 14.5),
                  ),
                  Text(when, style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
