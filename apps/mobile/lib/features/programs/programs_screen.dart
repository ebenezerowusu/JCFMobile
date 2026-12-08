import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import 'program_discover_models.dart';
import 'program_widgets.dart';
import 'programs_repository.dart';
import 'registration_widgets.dart' show myRegistrationsRoute;

/// Programs home (design 7.1): the featured programme, the type chips,
/// the reader's registrations one tap away, what is open for registration
/// now, and what is coming up.
class ProgramsScreen extends ConsumerWidget {
  const ProgramsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final programs = ref.watch(programsListProvider);
    final featured = ref.watch(featuredProgramProvider).asData?.value;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(programsListProvider);
            ref.invalidate(featuredProgramProvider);
            ref.invalidate(myRegistrationsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  gutter,
                  0,
                  gutter - 8,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(t.tabPrograms, style: JcfText.h1),
                      ),
                    ),
                    JcfIconButton(
                      key: const ValueKey('programs-finder'),
                      icon: Icons.tune_rounded,
                      tooltip: t.progFinderTooltip,
                      onPressed: () => context.push(programFinderRoute),
                    ),
                    const SizedBox(width: 6),
                    JcfIconButton(
                      key: const ValueKey('programs-search'),
                      icon: Icons.search_rounded,
                      tooltip: t.progSearchTooltip,
                      onPressed: () => context.push(programSearchRoute),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PracticeAsync<Paginated<Program>>(
                value: programs,
                onRetry: () => ref.invalidate(programsListProvider),
                builder: (page) {
                  final hero =
                      featured ??
                      page.results
                          .where((p) => programStateOf(p) == ProgramState.open)
                          .firstOrNull;
                  final open = page.results
                      .where(
                        (p) =>
                            p.slug != hero?.slug &&
                            programStateOf(p) == ProgramState.open,
                      )
                      .toList();
                  final later = page.results
                      .where(
                        (p) =>
                            p.slug != hero?.slug &&
                            programStateOf(p) != ProgramState.open,
                      )
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hero != null)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: gutter),
                          child: _FeaturedHero(program: hero),
                        ),
                      const SizedBox(height: 14),
                      _TypeChips(gutter: gutter),
                      const SizedBox(height: 14),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: gutter),
                        child: const _MyRegistrationsStrip(),
                      ),
                      if (page.results.isEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 0),
                          child: LearningPlaceholder(
                            icon: Icons.layers_rounded,
                            title: t.progEmptyTitle,
                            body: t.progEmptyBody,
                          ),
                        ),
                      if (open.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionHead(
                          gutter: gutter,
                          title: t.progOpenForRegistration,
                          onSeeAll: () =>
                              context.push(const ProgramQuery().route),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: gutter),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final p in open) ...[
                                _OpenCard(program: p),
                                const SizedBox(width: 10),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (later.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionHead(
                          gutter: gutter,
                          title: t.progComingUp,
                          onSeeAll: open.isEmpty
                              ? () => context.push(const ProgramQuery().route)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        for (final p in later)
                          Padding(
                            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 10),
                            child: ProgramRow(program: p),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The cosmic hero: cover, the state (or when registration opens), title,
/// and "dates · place · audience".
class _FeaturedHero extends StatelessWidget {
  const _FeaturedHero({required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final (audience, _) = audienceBadge(t, p.audience);
    final opensAt = p.registrationOpensAt;
    final state = programStateOf(p);
    final meta = [
      programMeta(context, p),
      if (p.audience != 'public') audience,
    ].join(' · ');
    final (
      badgeLabel,
      badgeTone,
    ) = state == ProgramState.openingSoon && opensAt != null
        ? (t.progHeroOpens(dayMonth(context, opensAt)), JcfTone.gold)
        : programStateBadge(context, p);
    return Semantics(
      button: true,
      label: '${p.title}. $meta. $badgeLabel',
      excludeSemantics: true,
      child: Material(
        color: JcfColors.cosmic900,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('programs-hero'),
          onTap: () => context.push(programRoute(p.slug)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 176),
            child: Stack(
              children: [
                Positioned.fill(
                  child: RemoteImage(
                    url: p.imageUrl,
                    asset: programFallbackImage,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        stops: [0, 0.75],
                        colors: [Color(0xE6060E4A), Color(0x00060E4A)],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 48, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JcfBadge(label: badgeLabel, tone: badgeTone),
                      const SizedBox(height: 8),
                      Text(
                        p.title,
                        style: JcfText.h3.copyWith(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meta,
                        style: JcfText.small.copyWith(
                          color: const Color(0xFFDCE6FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// All, Retreats, Courses, Workshops, Gatherings, Online: each opens the
/// list (7.5).
class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.gutter});

  final double gutter;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final chips = <(String, String, ProgramQuery?)>[
      ('all', t.progAll, null),
      for (final type in programTypes)
        (type, programTypePlural(t, type), ProgramQuery(types: {type})),
      ('online', t.progOnline, const ProgramQuery(onlineOnly: true)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Row(
        children: [
          for (final (key, label, query) in chips) ...[
            JcfChip(
              key: ValueKey('programs-chip-$key'),
              label: label,
              selected: query == null,
              onTap: () => context.push((query ?? const ProgramQuery()).route),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// "My registrations · 1 upcoming · Harmattan Silent Retreat".
class _MyRegistrationsStrip extends ConsumerWidget {
  const _MyRegistrationsStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    String meta = t.progMyRegsGuest;
    if (signedIn) {
      final page = ref.watch(myRegistrationsProvider('upcoming')).asData?.value;
      if (page == null) {
        meta = '';
      } else {
        final next = page.results.firstOrNull;
        meta = [
          t.progMyRegsUpcoming(page.upcomingCount),
          if (next != null) next.program.title,
        ].join(' · ');
      }
    }
    return Semantics(
      button: true,
      label: [t.myRegistrations, if (meta.isNotEmpty) meta].join('. '),
      excludeSemantics: true,
      child: Material(
        color: const Color(0xFFE4EEFD),
        borderRadius: BorderRadius.circular(JcfRadii.lg),
        child: InkWell(
          key: const ValueKey('programs-my-registrations'),
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          onTap: () => context.push(myRegistrationsRoute),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.qr_code_2_rounded,
                  tone: JcfTone.gold,
                  solid: true,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.myRegistrations,
                        style: JcfText.title.copyWith(fontSize: 14.5),
                      ),
                      if (meta.isNotEmpty)
                        Text(
                          meta,
                          style: JcfText.meta,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: JcfColors.blue700,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({
    required this.gutter,
    required this.title,
    required this.onSeeAll,
  });

  final double gutter;
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(gutter, 0, gutter - 6, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: JcfText.h3.copyWith(fontSize: 18)),
            ),
          ),
          if (onSeeAll != null)
            ProgramTextLink(label: t.progSeeAll, onTap: onSeeAll),
        ],
      ),
    );
  }
}

/// A 200-wide card in "Open for registration".
class _OpenCard extends StatelessWidget {
  const _OpenCard({required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final meta = programMeta(context, p);
    final price = programPrice(context, p);
    final free = price == t.progFree;
    return SizedBox(
      width: 200,
      child: Semantics(
        button: true,
        label: [p.title, meta, if (price.isNotEmpty) price].join('. '),
        excludeSemantics: true,
        child: JcfCard(
          key: ValueKey('program-open-${p.slug}'),
          padding: EdgeInsets.zero,
          onTap: () => context.push(programRoute(p.slug)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(JcfRadii.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProgramCover(program: p, height: 96),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.title,
                        style: JcfText.title.copyWith(fontSize: 14),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(meta, style: JcfText.meta),
                      if (price.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          price,
                          style: JcfText.small.copyWith(
                            fontWeight: FontWeight.w700,
                            color: free ? JcfColors.greenInk : JcfColors.ink900,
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
    );
  }
}
