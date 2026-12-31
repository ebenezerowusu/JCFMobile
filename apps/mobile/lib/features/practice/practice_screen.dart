import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart'
    show
        IconBadge,
        SectionTitle,
        SignInBanner,
        TileGrid,
        cosmicGradient,
        homeGutter,
        textScaleOf;
import '../home/student_home_repository.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'journey_models.dart' show journeyRoute;
import 'practice_repository.dart';

/// Packaged artwork for a practice that has no image of its own.
const practiceFallbackAsset =
    'assets/images/member_home/member_home_continue_practice.webp';

/// How many practices the home's "For you" row offers.
const practiceForYouCount = 6;

// ---------------------------------------------------------------------------
// Shared labels
// ---------------------------------------------------------------------------

/// A category's name (D-162); null for one the app does not know.
String? practiceCategoryLabel(AppLocalizations t, PracticeCategory category) =>
    switch (category) {
      PracticeCategory.meditation => t.practiceCategoryMeditation,
      PracticeCategory.breath => t.practiceCategoryBreath,
      PracticeCategory.body => t.practiceCategoryBody,
      PracticeCategory.sleep => t.practiceCategorySleep,
      PracticeCategory.other => null,
    };

/// A guidance language's name; the code itself for one the app does not
/// know.
String practiceLanguageLabel(AppLocalizations t, String code) => switch (code) {
  'english' => t.languageEnglish,
  'twi' => t.learnLanguageTwi,
  'french' => t.languageFrench,
  'spanish' => t.languageSpanish,
  'german' => t.languageGerman,
  'portuguese' => t.languagePortuguese,
  _ => code.isEmpty ? code : code[0].toUpperCase() + code.substring(1),
};

/// "Meditation · 10 min" for a library row (design 6.2).
String practiceMeta(AppLocalizations t, Practice practice) => [
  ?practiceCategoryLabel(t, practice.kind),
  t.minutesShort(practice.minutes),
].join(' · ');

/// "20 min · Breath · Level 2" for today's practice (design 6.1).
String practiceHeroMeta(AppLocalizations t, Practice practice) => [
  t.minutesShort(practice.minutes),
  ?practiceCategoryLabel(t, practice.kind),
  if (practice.level != null) t.levelLabel(practice.level!.number),
].join(' · ');

/// The badge of a practice (designs 4.9, 6.2): "Opens at Level 3" when
/// locked, its level, else Free, Signed in, Members or Student.
(String, JcfTone) practiceBadge(AppLocalizations t, Practice practice) {
  final level = practice.level;
  if (practice.locked && level != null) {
    return (t.practiceOpensAtLevel(level.number), JcfTone.orange);
  }
  if (level != null && practice.access != PracticeAccess.free) {
    return (t.levelLabel(level.number), JcfTone.blue);
  }
  return switch (practice.access) {
    PracticeAccess.free => (t.activitiesFree, JcfTone.green),
    PracticeAccess.signedIn => (t.practiceSignedIn, JcfTone.purple),
    PracticeAccess.members => (t.chipMembers, JcfTone.purple),
    PracticeAccess.student => (t.studentChip, JcfTone.blue),
  };
}

/// Opens a practice's page (design 6.3).
void openPractice(BuildContext context, Practice practice) =>
    context.push(practice.route, extra: practice);

/// Begins a practice: its guided session (6.4), or the timer when it has
/// no audio yet (6.5). A locked one opens its page, which says why.
void beginPractice(BuildContext context, Practice practice) {
  if (practice.locked) {
    openPractice(context, practice);
  } else if (practice.hasAudio) {
    context.push(
      '/practice-session/${practice.slug.isEmpty ? practice.id : practice.slug}',
      extra: practice,
    );
  } else {
    context.push('/practice-timer', extra: practice);
  }
}

/// Small helper used by the student home to jump here.
void goToPractice(BuildContext context) => context.go('/practice');

// ---------------------------------------------------------------------------
// Practice tab (6.1)
// ---------------------------------------------------------------------------

/// The Practice tab (designs 4.9, 6.1): today's practice, the timer / log /
/// reminders tiles, the InnerSpace journey for a student, this week's
/// progress and practices for you. A guest sees the free library and a
/// sign-in call instead.
class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(isLoggedInProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: loggedIn ? const _MemberPractice() : const _GuestPractice(),
      ),
    );
  }
}

/// The page title and tagline.
class _PracticeHeading extends StatelessWidget {
  const _PracticeHeading();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(t.tabPractice, style: JcfText.h1)),
        const SizedBox(height: 4),
        Text(t.practiceTagline, style: JcfText.body),
      ],
    );
  }
}

class _GuestPractice extends ConsumerWidget {
  const _GuestPractice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final practices = ref.watch(practiceListProvider);
    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
      children: [
        const _PracticeHeading(),
        const SizedBox(height: 20),
        SectionTitle(title: t.practiceLibrary),
        const SizedBox(height: 8),
        practices.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => LearningPlaceholder(
            compact: true,
            icon: Icons.wifi_off_rounded,
            title: t.practiceErrorTitle,
            body: t.learnErrorBody,
            actionLabel: t.learnRetry,
            onAction: () => ref.invalidate(practiceListProvider),
          ),
          data: (rows) => PracticeList(practices: rows),
        ),
        const SizedBox(height: 18),
        SignInBanner(
          title: t.signInBanner,
          sub: t.signInBannerSub,
          cta: t.signIn,
        ),
      ],
    );
  }
}

class _MemberPractice extends ConsumerWidget {
  const _MemberPractice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final summary = ref.watch(practiceSummaryProvider);
    final gutter = homeGutter(context);
    final student =
        ref.watch(authControllerProvider).asData?.value?.canOpenPrivate ??
        false;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(practiceSummaryProvider);
        if (student) ref.invalidate(studentHomeProvider);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
        children: [
          const _PracticeHeading(),
          const SizedBox(height: 16),
          ...summary.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (_, _) => [
              LearningPlaceholder(
                compact: true,
                icon: Icons.wifi_off_rounded,
                title: t.practiceErrorTitle,
                body: t.learnErrorBody,
                actionLabel: t.learnRetry,
                onAction: () => ref.invalidate(practiceSummaryProvider),
              ),
            ],
            data: (data) {
              if (data == null) return const <Widget>[];
              final today = data.todaysPractice;
              final forYou = data.practices
                  .where((p) => !p.locked && p.id != today?.id)
                  .take(practiceForYouCount)
                  .toList();
              return [
                if (today != null) ...[
                  TodaysPracticeCard(
                    practice: today,
                    doneToday: data.doneToday,
                  ),
                  const SizedBox(height: 14),
                ],
                const PracticeQuickTiles(),
                if (student) const PracticeJourneyCard(),
                const SizedBox(height: 16),
                PracticeProgressCard(summary: data),
                const SizedBox(height: 22),
                SectionTitle(
                  title: t.practiceForYou,
                  onSeeAll: () => context.push('/practice/library'),
                ),
                const SizedBox(height: 8),
                if (forYou.isEmpty)
                  JcfNote(
                    icon: Icons.spa_rounded,
                    child: Text(t.practiceLibraryEmpty),
                  )
                else
                  PracticeForYouRow(practices: forYou),
              ];
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick tiles
// ---------------------------------------------------------------------------

/// Timer, Log practice and Reminders (design 6.1). Reminders opens the
/// reminder setup (design 6.16), replacing D-172's "later update".
class PracticeQuickTiles extends StatelessWidget {
  const PracticeQuickTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return TileGrid(
      columns: 3,
      spacing: 10,
      children: [
        _QuickTile(
          icon: Icons.timer_outlined,
          tone: JcfTone.blue,
          label: t.practiceQuickTimer,
          onTap: () => context.push('/practice-timer'),
        ),
        _QuickTile(
          icon: Icons.add_rounded,
          tone: JcfTone.green,
          label: t.practiceQuickLog,
          onTap: () => context.push('/practice-log'),
        ),
        _QuickTile(
          icon: Icons.notifications_none_rounded,
          tone: JcfTone.orange,
          label: t.practiceQuickReminders,
          onTap: () => context.push('/practice/reminders'),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.tone,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final JcfTone tone;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: JcfCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 44, rounded: true),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: JcfText.meta.copyWith(
                fontSize: 12.5,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: JcfColors.ink900,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// InnerSpace journey
// ---------------------------------------------------------------------------

/// "InnerSpace journey · Level 2 · Awareness & Balance" with the course's
/// progress (design 6.1), for a student. Opens the journey map (6.11).
/// Nothing when there is no course to continue.
class PracticeJourneyCard extends ConsumerWidget {
  const PracticeJourneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final course = ref.watch(studentHomeProvider).asData?.value.continueCourse;
    if (course == null || course.courseId.isEmpty) {
      return const SizedBox.shrink();
    }
    final level = course.levelNumber;
    final line = level != null
        ? [
            t.levelLabel(level),
            if (course.levelTitle.isNotEmpty) course.levelTitle,
          ].join(' · ')
        : course.courseTitle;
    final percent = course.clampedPercent;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Semantics(
        button: true,
        label: t.practiceJourneySemantics(line, percent),
        excludeSemantics: true,
        child: JcfCard(
          padding: const EdgeInsets.all(14),
          onTap: () => context.push(journeyRoute),
          child: Row(
            children: [
              const JcfIconTile(
                icon: Icons.account_balance_outlined,
                tone: JcfTone.blue,
                size: 48,
                rounded: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.practiceJourneyEyebrow.toUpperCase(),
                      style: JcfText.eyebrow.copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 2),
                    Text(line, style: JcfText.title),
                    const SizedBox(height: 6),
                    JcfProgressBar(value: percent / 100, height: 6),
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
// Progress
// ---------------------------------------------------------------------------

/// One card for the week (4.9): a ring with "3/5 this week" against the
/// member's own goal (D-164), the streak badge and the seven days, ticked
/// when practised. It stays on the home as the summary and opens the
/// daily tracker (design 6.7) with the calendar, streak, statistics and
/// history behind it (D-180).
class PracticeProgressCard extends StatelessWidget {
  const PracticeProgressCard({super.key, required this.summary});

  final PracticeSummary summary;

  static const _ring = 96.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final done = summary.weekDaysDone;
    final goal = summary.weeklyGoal <= 0 ? 7 : summary.weeklyGoal;

    final ring = Semantics(
      container: true,
      label: t.practiceWeekSemantics(done, goal),
      excludeSemantics: true,
      child: SizedBox(
        width: _ring,
        height: _ring,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(5),
              child: CircularProgressIndicator(
                value: (done / goal).clamp(0.0, 1.0),
                strokeWidth: 10,
                strokeCap: StrokeCap.round,
                backgroundColor: JcfColors.sky100,
                color: JcfColors.green,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.practiceWeekRatio(done, goal),
                      style: JcfText.h2.copyWith(
                        fontSize: 22,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      t.thisWeekShort,
                      style: JcfText.meta.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconBadge(
          label: t.dayStreak(summary.streakDays),
          icon: Icons.local_fire_department_rounded,
          tone: JcfTone.orange,
        ),
        const SizedBox(height: 10),
        _WeekDots(week: summary.week),
      ],
    );

    final open = Semantics(
      button: true,
      label: t.practiceOpenTracker,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            Expanded(
              child: Text(
                t.practiceOpenTracker,
                style: JcfText.link.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: JcfColors.blue700),
          ],
        ),
      ),
    );

    return JcfCard(
      onTap: () => context.push('/practice/tracker'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              // Ring beside the week on a phone; above it when seven days
              // would not fit next to the ring at the reader's text size.
              final side = constraints.maxWidth - _ring - 16;
              if (side >= 7 * 26 * textScaleOf(context).clamp(1.0, 1.3)) {
                return Row(
                  children: [
                    ring,
                    const SizedBox(width: 16),
                    Expanded(child: details),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: ring),
                  const SizedBox(height: 14),
                  details,
                ],
              );
            },
          ),
          const SizedBox(height: 6),
          open,
        ],
      ),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.week});

  final List<WeekDay> week;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final letter = DateFormat('ccccc', locale);
    final name = DateFormat.EEEE(locale);
    final today = DateUtils.dateOnly(DateTime.now());
    return Row(
      children: [
        for (var i = 0; i < week.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              container: true,
              label: week[i].done
                  ? t.practiceDayDone(name.format(week[i].date))
                  : t.practiceDayOpen(name.format(week[i].date)),
              excludeSemantics: true,
              child: Column(
                children: [
                  _Dot(
                    done: week[i].done,
                    today: DateUtils.isSameDay(week[i].date, today),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    letter.format(week[i].date),
                    maxLines: 1,
                    style: JcfText.meta.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.done, required this.today});

  final bool done;
  final bool today;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: done ? JcfColors.green : JcfColors.white,
      border: done
          ? null
          : Border.all(
              color: today ? JcfColors.green : JcfColors.line,
              width: today ? 2 : 1.5,
            ),
    ),
    child: done
        ? const Icon(Icons.check_rounded, size: 14, color: JcfColors.white)
        : null,
  );
}

// ---------------------------------------------------------------------------
// Today's practice
// ---------------------------------------------------------------------------

/// The dark "Today's practice" hero (design 6.1): artwork behind, eyebrow,
/// title, "20 min · Breath · Level 2" and a white Begin — or "Done for
/// today" once it is logged. The card itself opens the practice's page.
class TodaysPracticeCard extends StatelessWidget {
  const TodaysPracticeCard({
    super.key,
    required this.practice,
    required this.doneToday,
  });

  final Practice practice;
  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final action = doneToday
        ? IconBadge(
            label: t.doneToday,
            icon: Icons.check_circle_rounded,
            tone: JcfTone.green,
          )
        : Semantics(
            container: true,
            button: true,
            label: t.practiceBeginNamed(practice.title),
            excludeSemantics: true,
            child: JcfButton(
              label: t.begin,
              icon: Icons.play_arrow_rounded,
              variant: JcfButtonVariant.white,
              onPressed: () => beginPractice(context, practice),
            ),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: cosmicGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.45,
                child: RemoteImage(
                  url: practice.imageUrl,
                  asset: practiceFallbackAsset,
                  width: MediaQuery.sizeOf(context).width,
                  height: 220,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => openPractice(context, practice),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t.todaysPracticeEyebrow.toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          fontSize: 10.5,
                          color: JcfColors.sky300,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        practice.title,
                        style: JcfText.h2.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: JcfColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        practiceHeroMeta(t, practice),
                        style: JcfText.small.copyWith(
                          color: const Color(0xFFDCE6FF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (doneToday)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: action,
                        )
                      else
                        action,
                    ],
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

// ---------------------------------------------------------------------------
// For you
// ---------------------------------------------------------------------------

/// A sideways row of practice cards (design 6.1): artwork, title, minutes.
class PracticeForYouRow extends StatelessWidget {
  const PracticeForYouRow({super.key, required this.practices});

  final List<Practice> practices;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < practices.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            SizedBox(
              width: 160,
              child: Semantics(
                button: true,
                label:
                    '${practices[i].title}. ${practiceMeta(t, practices[i])}',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => openPractice(context, practices[i]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: RemoteImage(
                          url: practices[i].imageUrl,
                          asset: practiceFallbackAsset,
                          width: 160,
                          height: 92,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        practices[i].title,
                        style: JcfText.title.copyWith(fontSize: 14),
                      ),
                      Text(
                        t.minutesShort(practices[i].minutes),
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Library (6.2)
// ---------------------------------------------------------------------------

/// Library rows, or a quiet note when there are none.
class PracticeList extends StatelessWidget {
  const PracticeList({super.key, required this.practices, this.empty});

  final List<Practice> practices;

  /// What to say when there are none (filters may have hidden them).
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (practices.isEmpty) {
      return empty ??
          JcfNote(icon: Icons.spa_rounded, child: Text(t.practiceLibraryEmpty));
    }
    return Column(
      children: [
        for (var i = 0; i < practices.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          PracticeRow(practice: practices[i]),
        ],
      ],
    );
  }
}

/// One library row (design 6.2): artwork, title, "Meditation · 10 min"
/// and its badge — Free, Members, Level 2, or "Opens at Level 3" dimmed
/// with a lock (D-167). Opens the practice's page.
class PracticeRow extends StatelessWidget {
  const PracticeRow({super.key, required this.practice});

  final Practice practice;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (badge, tone) = practiceBadge(t, practice);
    final meta = practiceMeta(t, practice);

    return Semantics(
      button: true,
      label: '${practice.title}. $meta. $badge',
      excludeSemantics: true,
      child: Opacity(
        opacity: practice.locked ? 0.6 : 1,
        child: JcfCard(
          padding: const EdgeInsets.all(10),
          onTap: () => openPractice(context, practice),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: RemoteImage(
                  url: practice.imageUrl,
                  asset: practiceFallbackAsset,
                  width: 64,
                  height: 64,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      practice.title,
                      style: JcfText.title.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(meta, style: JcfText.meta),
                    const SizedBox(height: 4),
                    practice.locked
                        ? IconBadge(
                            label: badge,
                            icon: Icons.lock_rounded,
                            tone: tone,
                          )
                        : JcfBadge(label: badge, tone: tone),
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

/// The full practice library (design 6.2): category chips, length filter
/// and every practice for the caller's audience.
class PracticeLibraryScreen extends ConsumerStatefulWidget {
  const PracticeLibraryScreen({super.key});

  @override
  ConsumerState<PracticeLibraryScreen> createState() =>
      _PracticeLibraryScreenState();
}

class _PracticeLibraryScreenState extends ConsumerState<PracticeLibraryScreen> {
  PracticeCategory? _category;
  PracticeLength _length = PracticeLength.any;

  static const _categories = [
    PracticeCategory.meditation,
    PracticeCategory.breath,
    PracticeCategory.body,
    PracticeCategory.sleep,
  ];

  bool _matches(Practice p) =>
      (_category == null || p.kind == _category) && _length.matches(p.minutes);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final practices = ref.watch(practiceListProvider);
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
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
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/practice'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.practiceLibraryTitle, style: JcfText.h2),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => ref.invalidate(practiceListProvider),
                child: ListView(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  children: [
                    Semantics(
                      container: true,
                      label: t.practiceCategoryFilter,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: gutter),
                        child: Row(
                          children: [
                            JcfChip(
                              label: t.practiceCategoryAll,
                              selected: _category == null,
                              onTap: () => setState(() => _category = null),
                            ),
                            for (final category in _categories) ...[
                              const SizedBox(width: 8),
                              JcfChip(
                                label: practiceCategoryLabel(t, category)!,
                                selected: _category == category,
                                onTap: () =>
                                    setState(() => _category = category),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 12),
                      child: Semantics(
                        container: true,
                        label: t.practiceLengthFilter,
                        child: JcfSegmented<PracticeLength>(
                          segments: [
                            (PracticeLength.any, t.practiceLengthAny),
                            (PracticeLength.short, t.practiceLengthShort),
                            (PracticeLength.medium, t.practiceLengthMedium),
                            (PracticeLength.long, t.practiceLengthLong),
                          ],
                          selected: _length,
                          onChanged: (value) => setState(() => _length = value),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: gutter),
                      child: practices.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, _) => LearningPlaceholder(
                          compact: true,
                          icon: Icons.wifi_off_rounded,
                          title: t.practiceErrorTitle,
                          body: t.learnErrorBody,
                          actionLabel: t.learnRetry,
                          onAction: () => ref.invalidate(practiceListProvider),
                        ),
                        data: (rows) => PracticeList(
                          practices: rows.where(_matches).toList(),
                          empty: rows.isEmpty
                              ? null
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    JcfNote(
                                      icon: Icons.filter_alt_off_rounded,
                                      child: Text(t.practiceLibraryNoMatch),
                                    ),
                                    const SizedBox(height: 8),
                                    JcfButton(
                                      label: t.practiceLibraryClearFilters,
                                      variant: JcfButtonVariant.ghost,
                                      onPressed: () => setState(() {
                                        _category = null;
                                        _length = PracticeLength.any;
                                      }),
                                    ),
                                  ],
                                ),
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
    );
  }
}
