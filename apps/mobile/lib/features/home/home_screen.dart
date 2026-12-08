import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/home_feed.dart';
import '../auth/auth_controller.dart';
import '../engagement/engagement_repository.dart';
import '../inspiration/inspiration_repository.dart';
import '../lessons/lessons_repository.dart';
import '../practice/practice_repository.dart';
import '../programs/programs_repository.dart';
import 'home_widgets.dart';
import 'member_home_screen.dart';
import 'student_home_repository.dart';
import 'student_home_screen.dart';

/// Which home a person gets (design 4.1–4.3).
enum HomeTier { guest, member, student }

/// Mirrors JCFAdmin's mobile_api/tiers.py: not signed in is a guest; a
/// student (`is_student`, checked on its own — nothing enforces that a
/// student also carries `is_member`) gets the student home; anyone else
/// signed in gets the member home.
///
/// This only picks a layout. What each home may show is still decided by
/// the server.
HomeTier homeTierOf(Member? member) {
  if (member == null) return HomeTier.guest;
  if (member.canOpenPrivate) return HomeTier.student;
  return HomeTier.member;
}

/// Home: guest (4.1), member (4.2) or student (4.3).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(authControllerProvider).asData?.value;
    final tier = homeTierOf(member);
    final Widget body = switch (tier) {
      HomeTier.guest => const GuestHome(),
      HomeTier.member => const MemberHomeBody(),
      HomeTier.student => const StudentHomeBody(),
    };
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      // The guest's sign-in bar floats just above the tab bar.
      bottomNavigationBar: tier == HomeTier.guest
          ? const Column(
              // Sized to the bar, not to the space a bottom bar may take.
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: GuestSignInBar(),
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(announcementsProvider);
            ref.invalidate(lessonsListProvider);
            ref.invalidate(programsListProvider);
            ref.invalidate(inspirationTodayProvider);
            ref.invalidate(inspirationRecentProvider);
            ref.invalidate(upcomingActivitiesProvider);
            ref.invalidate(continueLearningProvider);
            ref.invalidate(practiceSummaryProvider);
            ref.invalidate(unreadNotificationCountProvider);
            if (tier == HomeTier.student) ref.invalidate(studentHomeProvider);
          },
          child: body,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Guest (4.1)
// ---------------------------------------------------------------------------

class GuestHome extends ConsumerWidget {
  const GuestHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final lessons = ref.watch(lessonsListProvider);
    final inspirations =
        ref.watch(inspirationRecentProvider).asData?.value ?? const [];
    final activities =
        ref.watch(upcomingActivitiesProvider).asData?.value ?? const [];

    final publicTeaching = lessons.asData?.value.results
        .where((l) => !l.isLocked)
        .cast<Teaching?>()
        .firstWhere((_) => true, orElse: () => null);
    // Lead with an imminent live session when there is one.
    final nextActivity = activities.isEmpty
        ? null
        : activities.firstWhere(
            (a) => a.liveSoon,
            orElse: () => activities.first,
          );
    final gutter = homeGutter(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
      children: [
        HomeHeader(
          showWordmark: true,
          bellLabel: t.guestNotificationsLabel,
          onSearch: () => context.push('/search'),
          // Notifications are personal: a guest is asked to sign in.
          onBell: () => showGuestSignInSheet(context),
        ),
        const SizedBox(height: 20),
        GuestInspirationHero(
          inspiration: inspirations.isEmpty ? null : inspirations.first,
        ),
        const SizedBox(height: 20),
        SectionTitle(
          title: t.beginYourJourney,
          onSeeAll: () => context.go('/more'),
        ),
        const SizedBox(height: 12),
        const _JourneyRow(),
        if (nextActivity != null) ...[
          const SizedBox(height: 20),
          SectionTitle(
            title: t.liveUpcoming,
            onSeeAll: () => context.push('/activities'),
          ),
          const SizedBox(height: 12),
          LiveUpcomingCard(item: nextActivity),
        ],
        if (publicTeaching != null) ...[
          const SizedBox(height: 20),
          SectionTitle(
            title: t.latestPublicTeachings,
            onSeeAll: () => context.go('/lessons'),
          ),
          const SizedBox(height: 12),
          TeachingCard(teaching: publicTeaching),
        ],
      ],
    );
  }
}

/// "Begin your journey": three picture cards in a horizontal row, each
/// about 44% of the width so the next one peeks in as a scroll hint.
class _JourneyRow extends StatelessWidget {
  const _JourneyRow();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scale = textScaleOf(context);
    return SizedBox(
      height: 168 * scale.clamp(1.0, 1.4),
      child: LayoutBuilder(builder: (context, constraints) {
        final cardWidth = constraints.maxWidth * 0.44;
        final titleSize = journeyTitleSize(
            [t.watchATeaching, t.tryAPractice, t.findAProgramme],
            cardWidth - 20);
        final cards = [
          (
            'assets/images/guest_watch_teaching.webp',
            t.watchATeaching,
            t.watchTeachingSub,
            '/lessons',
          ),
          (
            'assets/images/guest_try_practice.webp',
            t.tryAPractice,
            t.tryPracticeSub,
            '/practice',
          ),
          (
            'assets/images/guest_find_programme.webp',
            t.findAProgramme,
            t.findProgrammeSub,
            '/programs',
          ),
        ];
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) => SizedBox(
            width: cardWidth,
            child: JourneyCard(
              image: cards[i].$1,
              title: cards[i].$2,
              titleSize: titleSize,
              sub: cards[i].$3,
              onTap: () => context.go(cards[i].$4),
            ),
          ),
        );
      }),
    );
  }
}
