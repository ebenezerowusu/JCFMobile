import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/home_feed.dart';
import '../auth/auth_controller.dart';
import '../engagement/engagement_repository.dart';
import '../inspiration/inspiration_repository.dart';
import '../lessons/lessons_repository.dart';
import 'home_widgets.dart';

/// The member home (design 4.2): for a signed-in person who is not a
/// student. Greeting, the day's inspiration, what they are learning and
/// what is coming up, four shortcuts and the latest announcement.
///
/// Each section reads its own provider and copes with being empty on its
/// own, so one slow or failed call never blanks the screen.
class MemberHomeBody extends ConsumerWidget {
  const MemberHomeBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final member = ref.watch(authControllerProvider).asData?.value;
    final unread =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;
    final inspirations =
        ref.watch(inspirationRecentProvider).asData?.value ?? const [];
    final announcements =
        ref.watch(announcementsProvider).asData?.value.results ?? const [];
    final announcement = announcements.isEmpty
        ? null
        : announcements.firstWhere(
            (a) => a.pinned,
            orElse: () => announcements.first,
          );
    final gutter = homeGutter(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
      children: [
        HomeHeader(
          badge: TierBadge(label: t.memberChip, tone: JcfTone.purple),
          unreadCount: unread,
          onSearch: () => context.push('/search'),
          onBell: () => context.push('/notifications'),
        ),
        const SizedBox(height: 18),
        _Greeting(fullName: member?.fullName ?? ''),
        const SizedBox(height: 18),
        LightInspirationCard(
          inspiration: inspirations.isEmpty ? null : inspirations.first,
        ),
        const SizedBox(height: 18),
        const _LearningAndUpcoming(),
        const SizedBox(height: 18),
        const _Shortcuts(),
        if (announcement != null) ...[
          const SizedBox(height: 18),
          AnnouncementCard(announcement: announcement),
        ],
      ],
    );
  }
}

/// "Good morning, Ama" and the member tagline.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.fullName});

  final String fullName;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final name = fullName.trim().split(RegExp(r'\s+')).first;
    final hour = DateTime.now().hour;
    final greeting = name.isEmpty
        ? t.welcomeBackGeneric
        : hour < 12
        ? t.greetingMorning(name)
        : hour < 18
        ? t.greetingAfternoon(name)
        : t.greetingEvening(name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(greeting, style: JcfText.h1)),
        const SizedBox(height: 4),
        Text(t.memberHomeTagline, style: JcfText.body),
      ],
    );
  }
}

/// "Continue learning" and "Upcoming", side by side — or stacked when the
/// screen is narrow or the text large.
class _LearningAndUpcoming extends StatelessWidget {
  const _LearningAndUpcoming();

  @override
  Widget build(BuildContext context) {
    final scale = textScaleOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = (constraints.maxWidth - 10) / 2 < 130 * scale;
        if (stacked) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ContinueLearningCard(fill: false),
              SizedBox(height: 10),
              _UpcomingCard(fill: false),
            ],
          );
        }
        return const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _ContinueLearningCard()),
              SizedBox(width: 10),
              Expanded(child: _UpcomingCard()),
            ],
          ),
        );
      },
    );
  }
}

/// The shared shape of the two half cards: eyebrow, title, a middle, and a
/// soft button at the foot.
class _HalfCard extends StatelessWidget {
  const _HalfCard({
    required this.eyebrow,
    required this.title,
    required this.action,
    required this.onTap,
    required this.fill,
    this.middle,
    this.muted = false,
  });

  /// Push the button to the foot of a card stretched to its neighbour's
  /// height. Only when the height is bounded — stacked cards size to fit.
  final bool fill;

  final String eyebrow;
  final String title;
  final String action;
  final VoidCallback onTap;
  final Widget? middle;

  /// An empty state: the title is set as supporting text.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: JcfText.eyebrow.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: muted ? JcfText.small : JcfText.h3.copyWith(fontSize: 15),
          ),
          if (middle != null) ...[const SizedBox(height: 8), middle!],
          if (fill) const Spacer(),
          const SizedBox(height: 10),
          JcfButton(
            label: action,
            onPressed: onTap,
            variant: JcfButtonVariant.soft,
            size: JcfButtonSize.small,
          ),
        ],
      ),
    );
  }
}

class _ContinueLearningCard extends ConsumerWidget {
  const _ContinueLearningCard({this.fill = true});

  final bool fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final summary = ref.watch(continueLearningProvider);
    final all = summary.asData?.value?.series ?? const [];
    final inProgress = all.where((s) => s.percent < 100).toList();
    final series = inProgress.isNotEmpty
        ? inProgress.first
        : (all.isEmpty ? null : all.first);

    if (series == null) {
      // Nothing started (or the summary is still on its way): offer the
      // library rather than a 0% bar.
      return _HalfCard(
        fill: fill,
        eyebrow: t.continueLearningTitle,
        title: summary.isLoading ? '' : t.memberNoCourse,
        muted: true,
        action: t.browseCourses,
        onTap: () => context.go('/lessons'),
      );
    }
    final percent = series.percent.clamp(0, 100);
    void resume() => series.resumeSlug != null
        ? context.push('/lessons/${series.resumeSlug}')
        : context.push('/learning');
    return _HalfCard(
      fill: fill,
      eyebrow: t.continueLearningTitle,
      title: series.title,
      action: t.resume,
      onTap: resume,
      middle: Row(
        children: [
          Expanded(
            child: JcfProgressBar(
              value: percent / 100,
              semanticsLabel: series.title,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '$percent%',
              style: JcfText.meta.copyWith(
                fontWeight: FontWeight.w700,
                color: JcfColors.ink900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingCard extends ConsumerWidget {
  const _UpcomingCard({this.fill = true});

  final bool fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final activities = ref.watch(upcomingActivitiesProvider);
    final items = activities.asData?.value ?? const <ActivityItem>[];
    if (items.isEmpty) {
      return _HalfCard(
        fill: fill,
        eyebrow: t.statusUpcoming,
        title: activities.isLoading ? '' : t.memberNoUpcoming,
        muted: true,
        action: t.browseActivities,
        onTap: () => context.push('/activities'),
      );
    }
    // Lead with an imminent live session when there is one.
    final item = items.firstWhere((a) => a.liveSoon, orElse: () => items.first);
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat.E(locale).format(item.startsAt);
    final when = item.allDay
        ? DateFormat('EEE, d MMM', locale).format(item.startsAt)
        : '$day · ${DateFormat.jm(locale).format(item.startsAt)}';
    final where = item.venue.isEmpty ? t.onlineLabel : item.venue;
    final audience = switch (item.audience) {
      'members' => t.chipMembers,
      'students' => t.audienceStudents,
      _ => t.audiencePublic,
    };
    return _HalfCard(
      fill: fill,
      eyebrow: t.statusUpcoming,
      title: item.title,
      action: t.viewDetails,
      onTap: () => context.push(homeItemRoute(item)),
      middle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(when, style: JcfText.meta),
          Text('$where · $audience', style: JcfText.meta),
        ],
      ),
    );
  }
}

/// My Card, Consultation, Give and My groups (4.2). Four across, or two
/// when the labels would not fit.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tiles = [
      ShortcutTile(
        icon: Icons.badge_rounded,
        tone: JcfTone.gold,
        label: t.myCard,
        // The digital membership card (design 20.9).
        onTap: () => context.push('/profile/card'),
      ),
      ShortcutTile(
        icon: Icons.calendar_month_rounded,
        tone: JcfTone.orange,
        label: t.consultationAction,
        onTap: () => context.push('/consultations'),
      ),
      ShortcutTile(
        icon: Icons.favorite_rounded,
        tone: JcfTone.rose,
        label: t.giveAction,
        onTap: () => context.push('/give'),
      ),
      ShortcutTile(
        icon: Icons.groups_rounded,
        tone: JcfTone.purple,
        label: t.myGroups,
        onTap: () => context.push('/groups/mine'),
      ),
    ];
    final scale = textScaleOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth / 4 >= 80 * scale ? 4 : 2;
        return TileGrid(columns: columns, children: tiles);
      },
    );
  }
}
