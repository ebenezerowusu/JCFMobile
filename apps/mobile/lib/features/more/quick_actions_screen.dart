import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/coming_soon_screen.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart'
    show ShortcutTile, SignInBanner, TextWithAction, TileGrid, homeGutter;

/// The "More" tab (design 3 / 4.11): the profile at the top, then the
/// app's shortcuts in three groups — Me, Connect, Give & shop.
///
/// A shortcut whose screen is not built yet opens the shared Coming soon
/// page rather than being hidden, so the menu matches the design.
class QuickActionsScreen extends ConsumerWidget {
  const QuickActionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final member = ref.watch(authControllerProvider).asData?.value;
    void soon(String title, IconData icon) =>
        Navigator.of(context).push(ComingSoonScreen.route(title, icon: icon));

    final groups = <(String, List<_Item>)>[
      (
        t.moreGroupMe,
        [
          // The digital membership card (design 20.9); a guest is asked
          // to sign in there.
          _Item(
            Icons.badge_rounded,
            JcfTone.gold,
            t.membershipCardTitle,
            () => context.push('/profile/card'),
          ),
          // My activity (design 20.12): what you have done, from your
          // records (replaces D-105's stand-in).
          _Item(
            Icons.show_chart_rounded,
            JcfTone.blue,
            t.myActivity,
            () => context.push('/profile/activity'),
          ),
          // Live streams, upcoming streams and replays (design 9).
          _Item(
            Icons.sensors_rounded,
            JcfTone.rose,
            t.liveQuickAction,
            () => context.push('/live'),
          ),
          // Online Q&A & meetings (design 10).
          _Item(
            Icons.forum_rounded,
            JcfTone.purple,
            t.qaSessionsTitle,
            () => context.push('/sessions'),
          ),
          // Student progress (design 6.15); an empty state without an
          // enrolment. Signed-in only.
          if (member != null)
            _Item(
              Icons.insights_rounded,
              JcfTone.green,
              t.progressTitle,
              () => context.push('/practice/progress'),
            ),
          // Certificates (design 6.19): levels and courses. Signed-in only.
          if (member != null)
            _Item(
              Icons.workspace_premium_rounded,
              JcfTone.gold,
              t.certTitle,
              () => context.push('/practice/certificates'),
            ),
          // Notification settings live inside Settings.
          _Item(
            Icons.tune_rounded,
            JcfTone.teal,
            t.settingsTitle,
            () => context.push('/settings'),
          ),
          // Saved (design 5.22): everything kept, in one place.
          _Item(
            Icons.bookmark_rounded,
            JcfTone.blue,
            t.savedScreenTitle,
            () => context.push('/lessons/saved'),
          ),
          // My registrations (designs 7.25–7.28); a guest is asked to
          // sign in there.
          _Item(
            Icons.description_rounded,
            JcfTone.blue,
            t.myRegistrations,
            () => context.push('/programs/registrations'),
          ),
          // Downloads (design 5.20); a guest is asked to sign in there.
          _Item(
            Icons.download_rounded,
            JcfTone.purple,
            t.downloadsTitle,
            () => context.push('/lessons/downloads'),
          ),
          // The wake-up chant (design 5.19).
          _Item(
            Icons.alarm_rounded,
            JcfTone.orange,
            t.alarmTitle,
            () => context.push('/alarm'),
          ),
          // Wallpapers & media kit (design 5.25).
          _Item(
            Icons.wallpaper_rounded,
            JcfTone.teal,
            t.wallpapersTitle,
            () => context.push('/lessons/wallpapers'),
          ),
        ],
      ),
      (
        t.moreGroupConnect,
        [
          _Item(
            Icons.calendar_month_rounded,
            JcfTone.orange,
            t.consultationsLabel,
            () => context.push('/consultations'),
          ),
          _Item(
            Icons.explore_rounded,
            JcfTone.blue,
            t.guidanceRequest,
            () => context.push('/guidance'),
          ),
          _Item(
            Icons.location_on_rounded,
            JcfTone.teal,
            t.findCentre,
            () => soon(t.findCentre, Icons.location_on_rounded),
          ),
          _Item(
            Icons.groups_rounded,
            JcfTone.purple,
            t.myGroups,
            () => context.push('/groups/mine'),
          ),
          _Item(
            Icons.volunteer_activism_rounded,
            JcfTone.green,
            t.volunteerLabel,
            () => context.push('/volunteer'),
          ),
          _Item(
            Icons.format_quote_rounded,
            JcfTone.purple,
            t.testimoniesLabel,
            () => context.push('/testimonies'),
          ),
        ],
      ),
      (
        t.moreGroupGiveShop,
        [
          _Item(
            Icons.favorite_rounded,
            JcfTone.rose,
            t.giveAction,
            () => context.push('/give'),
          ),
          _Item(
            Icons.autorenew_rounded,
            JcfTone.rose,
            t.monthlyPartner,
            () => context.push('/give/monthly'),
          ),
          _Item(
            Icons.shopping_cart_rounded,
            JcfTone.green,
            t.jcfOrganic,
            () => context.push('/shop'),
          ),
        ],
      ),
    ];

    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
          children: [
            Semantics(header: true, child: Text(t.tabMore, style: JcfText.h1)),
            const SizedBox(height: 4),
            Text(t.quickActionsSub, style: JcfText.body),
            const SizedBox(height: 16),
            if (member != null)
              ProfileCard(member: member)
            else
              SignInBanner(
                title: t.alreadyPartOfJcf,
                sub: t.signInBannerSub,
                cta: t.signIn,
              ),
            for (final (name, items) in groups) ...[
              const SizedBox(height: 16),
              _Group(name: name, items: items),
            ],
          ],
        ),
      ),
    );
  }
}

class _Item {
  const _Item(this.icon, this.tone, this.label, this.onTap);
  final IconData icon;
  final JcfTone tone;
  final String label;
  final VoidCallback onTap;
}

/// A group heading and its white card of tiles, three to a row.
class _Group extends StatelessWidget {
  const _Group({required this.name, required this.items});

  final String name;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            name.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
        ),
        const SizedBox(height: 8),
        JcfCard(
          padding: const EdgeInsets.all(6),
          child: TileGrid(
            columns: 3,
            spacing: 0,
            children: [
              for (final item in items)
                ShortcutTile(
                  icon: item.icon,
                  tone: item.tone,
                  label: item.label,
                  size: 46,
                  onTap: item.onTap,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The signed-in person at the top of More: initials, name, tier, centre
/// and a link to the profile.
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.member});

  final Member member;

  String get _initials {
    final parts = member.fullName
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
    // Student is the higher tier, so it is the one named.
    final student = member.canOpenPrivate;
    final tier = student ? t.studentChip : t.memberChip;
    final centre = member.centre;
    return Semantics(
      button: true,
      label: [
        member.fullName,
        tier,
        if (centre != null && centre.isNotEmpty) centre,
        t.profileTitle,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: () => context.push('/profile'),
        child: TextWithAction(
          breakpoint: 320,
          leading: Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [JcfColors.blue500, JcfColors.purple],
              ),
            ),
            child: _initials.isEmpty
                ? const Icon(Icons.person_rounded, color: JcfColors.white)
                : Text(
                    _initials,
                    textScaler: TextScaler.noScaling,
                    style: JcfText.h2.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: JcfColors.white,
                    ),
                  ),
          ),
          text: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, style: JcfText.h3),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  JcfBadge(
                    label: tier,
                    tone: student ? JcfTone.blue : JcfTone.purple,
                  ),
                  if (centre != null && centre.isNotEmpty)
                    Text(centre, style: JcfText.meta),
                ],
              ),
            ],
          ),
          action: Text(
            t.profileTitle,
            style: JcfText.link.copyWith(fontSize: 14),
          ),
        ),
      ),
    );
  }
}
