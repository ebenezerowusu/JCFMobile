import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/launch.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'program_discover_models.dart';
import 'program_widgets.dart';
import 'programs_repository.dart';
import 'program_schedule_screen.dart';
import 'registration_wizard_screen.dart';
import 'registration_services.dart';
import 'registration_widgets.dart';

/// Program detail (design 7.6): when, where, who it is for and how much
/// above the fold; the summary, what is included, where people stay and
/// what it costs; and the price with Register pinned at the bottom.
///
/// The bottom bar follows the caller's state: Register (signed out →
/// sign in), "Registered — view", not for this reader's group, closed,
/// full, or opening on a day. Register opens the registration wizard
/// (7.8–7.16). With a schedule, its first sessions show with a link to the
/// full schedule (7.7).
class ProgramDetailScreen extends ConsumerWidget {
  const ProgramDetailScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final program = ref.watch(programDetailProvider(slug));
    return program.when(
      loading: () => const RegistrationPage(
        title: '',
        background: JcfColors.white,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) {
        final forbidden = e is DioException && e.response?.statusCode == 403;
        final signedIn = ref.watch(isLoggedInProvider);
        return RegistrationPage(
          title: '',
          background: JcfColors.white,
          body: ListView(
            padding: registrationPagePadding(context),
            children: [
              if (forbidden)
                LearningPlaceholder(
                  key: const ValueKey('program-members-only'),
                  icon: Icons.lock_rounded,
                  title: t.progMembersOnlyTitle,
                  body: t.progMembersOnlyBody,
                  actionLabel: signedIn ? null : t.regSignInAction,
                  onAction: signedIn ? null : () => context.push('/login'),
                )
              else
                LearningPlaceholder(
                  icon: Icons.wifi_off_rounded,
                  title: t.progLoadError,
                  body: t.learnErrorBody,
                  actionLabel: t.learnRetryLoad,
                  onAction: () => ref.invalidate(programDetailProvider(slug)),
                ),
            ],
          ),
        );
      },
      data: (p) => _Detail(program: p),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.program});
  final Program program;

  Future<void> _directions(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final opened = await ref
        .read(directionsLauncherProvider)
        .open(
          latitude: p.latitude,
          longitude: p.longitude,
          query: [
            p.venue,
            p.venueAddress,
          ].where((s) => s.isNotEmpty).join(', '),
        );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.regDirectionsFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final gutter = homeGutter(context);
    final top = MediaQuery.paddingOf(context).top;
    final (_, typeTone) = programTypeLook(p.type);
    final (audience, audienceTone) = audienceBadge(t, p.audience);
    final hasVenue =
        p.venue.isNotEmpty ||
        p.venueAddress.isNotEmpty ||
        (p.latitude != null && p.longitude != null);

    final facts = <(String, String)>[
      (t.progFactWhen, programDateRange(context, p)),
      (
        t.progFactWhere,
        p.venue.isNotEmpty
            ? p.venue
            : p.isOnline
            ? t.progOnline
            : p.place,
      ),
      (
        t.progFactWho,
        switch (p.audience) {
          'members' => t.progWhoMembers,
          'students' => t.progWhoStudents,
          _ => t.progWhoEveryone,
        },
      ),
      (
        t.progFactPlaces,
        p.placesLeft == null
            ? t.progPlacesNoLimit
            : p.capacity == null
            ? t.progStatePlacesLeft(p.placesLeft!)
            : t.progPlacesOf(p.placesLeft!, p.capacity!),
      ),
    ];

    return Scaffold(
      backgroundColor: JcfColors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: 236 + top,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProgramCover(program: p, height: 236 + top),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, 0.45],
                            colors: [Color(0x66060E4A), Color(0x00060E4A)],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: top + 8,
                        start: 12,
                        child: JcfIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: t.back,
                          onDark: true,
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/programs'),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          JcfBadge(
                            label: programTypeLabel(t, p.type),
                            tone: typeTone,
                          ),
                          JcfBadge(label: audience, tone: audienceTone),
                          if (p.isOnline)
                            JcfBadge(label: t.progOnline, tone: JcfTone.teal),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Semantics(
                        header: true,
                        child: Text(
                          p.title,
                          style: JcfText.h2.copyWith(fontSize: 23),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FactsGrid(facts: facts),
                      if (!p.eligible) ...[
                        const SizedBox(height: 12),
                        JcfNote(
                          key: const ValueKey('program-not-eligible'),
                          icon: Icons.lock_rounded,
                          tone: JcfTone.purple,
                          child: Text(t.progNotEligibleStudents),
                        ),
                      ],
                      if (p.summary.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          p.summary,
                          style: JcfText.body.copyWith(
                            color: const Color(0xFF2A3A66),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (p.description.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          p.description,
                          style: JcfText.body.copyWith(
                            color: const Color(0xFF2A3A66),
                          ),
                        ),
                      ],
                      if (hasVenue) ...[
                        const SizedBox(height: 18),
                        _VenueCard(
                          program: p,
                          onDirections: () => _directions(context, ref),
                        ),
                      ],
                      if (p.isOnline) ...[
                        const SizedBox(height: 12),
                        if (p.onlineLink.isNotEmpty)
                          JcfButton(
                            key: const ValueKey('program-join-online'),
                            label: t.progJoinOnline,
                            icon: Icons.videocam_rounded,
                            variant: JcfButtonVariant.soft,
                            onPressed: () => openExternalUrl(p.onlineLink),
                          )
                        else
                          JcfNote(
                            icon: Icons.videocam_rounded,
                            tone: JcfTone.teal,
                            child: Text(t.progOnlineNote),
                          ),
                      ],
                      if (p.sessionCount > 0)
                        ProgramSchedulePreview(slug: p.slug),
                      if (p.whatsIncluded.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(t.progWhatsIncluded),
                        for (final item in p.whatsIncluded)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: JcfColors.green,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: JcfText.body.copyWith(
                                      color: JcfColors.ink900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      if (p.tiers.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(t.progStayTitle),
                        for (final tier in p.tiers) ...[
                          _TierRow(program: p, tier: tier),
                          const SizedBox(height: 8),
                        ],
                      ],
                      if (p.costLineItems.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(t.progCostsTitle),
                        for (final item in p.costLineItems)
                          LabelValueRow(
                            label: item.label,
                            value: item.unit == 'per_person'
                                ? t.progPerPerson(
                                    formatMoney(
                                      context,
                                      p.currency,
                                      item.amount,
                                    ),
                                  )
                                : formatMoney(context, p.currency, item.amount),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          ProgramBottomBar(program: p),
        ],
      ),
    );
  }
}

/// The pinned bar: the price from, and the action for the caller's state.
class ProgramBottomBar extends ConsumerWidget {
  const ProgramBottomBar({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    final loggedIn = ref.watch(isLoggedInProvider);
    final state = programStateOf(p);

    final price = p.fromPrice;
    final String priceText;
    if (price == null) {
      priceText = p.requiresPayment ? '' : t.progFree;
    } else {
      priceText = price == 0
          ? t.progFree
          : formatMoney(context, p.currency, price);
    }
    final priceLabel = p.priceVaries ? t.progFrom : t.progPrice;

    final Widget action;
    if (state == ProgramState.registered) {
      final reference = p.myRegistrationReference;
      action = JcfButton(
        key: const ValueKey('program-my-registration'),
        label: t.progRegisteredView,
        icon: Icons.check_circle_rounded,
        variant: JcfButtonVariant.outline,
        onPressed: () => context.push(
          reference == null
              ? myRegistrationsRoute
              : registrationRoute(reference),
        ),
      );
    } else if (!p.eligible) {
      action = JcfButton(
        key: const ValueKey('program-register'),
        label: p.audience == 'students'
            ? t.progStudentsOnlyButton
            : t.progAudienceMembers,
        icon: Icons.lock_rounded,
        onPressed: null,
      );
    } else {
      final String label;
      VoidCallback? onPressed;
      switch (state) {
        case ProgramState.closed:
          label = t.progRegistrationClosed;
        case ProgramState.full:
          label = t.regProgramFull;
        case ProgramState.openingSoon:
          label = p.registrationOpensAt == null
              ? t.progStateOpeningSoon
              : t.progStateOpensOn(dayMonth(context, p.registrationOpensAt!));
        case ProgramState.open:
        case ProgramState.registered:
          label = t.progRegister;
          onPressed = () {
            if (!loggedIn) {
              context.push('/login');
              return;
            }
            context.push(registrationWizardRoute(p.slug));
          };
      }
      action = JcfButton(
        key: const ValueKey('program-register'),
        label: label,
        onPressed: onPressed,
      );
    }

    final priceBlock = priceText.isEmpty
        ? null
        : Semantics(
            label: '$priceLabel $priceText',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(priceLabel, style: JcfText.meta),
                Text(
                  priceText,
                  key: const ValueKey('program-bar-price'),
                  style: JcfText.h3.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          );

    final scale = MediaQuery.textScalerOf(context).scale(1);
    final stacked =
        scale > 1.3 || MediaQuery.sizeOf(context).width < 340 * scale;

    return Container(
      decoration: const BoxDecoration(
        color: JcfColors.white,
        border: Border(top: BorderSide(color: JcfColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            homeGutter(context),
            10,
            homeGutter(context),
            12,
          ),
          child: stacked || priceBlock == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (priceBlock != null) ...[
                      priceBlock,
                      const SizedBox(height: 8),
                    ],
                    action,
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 10, child: priceBlock),
                    const SizedBox(width: 12),
                    Expanded(flex: 14, child: action),
                  ],
                ),
        ),
      ),
    );
  }
}

class _FactsGrid extends StatelessWidget {
  const _FactsGrid({required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final two = constraints.maxWidth >= 280 * (scale > 1.3 ? 1.6 : 1);
      final width = two ? (constraints.maxWidth - 8) / 2 : constraints.maxWidth;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, value) in facts)
            Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: JcfColors.sky50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Semantics(
                label: '$label: $value',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: JcfText.meta.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: JcfText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.program, required this.onDirections});

  final Program program;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = program;
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const JcfIconTile(
                icon: Icons.place_rounded,
                tone: JcfTone.teal,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.venue.isNotEmpty)
                      Text(
                        p.venue,
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                    if (p.venueAddress.isNotEmpty)
                      Text(p.venueAddress, style: JcfText.meta),
                    if (p.centre != null)
                      Text(p.centre!.name, style: JcfText.meta),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          JcfButton(
            key: const ValueKey('program-directions'),
            label: t.regDirections,
            icon: Icons.directions_rounded,
            variant: JcfButtonVariant.soft,
            size: JcfButtonSize.small,
            onPressed: onDirections,
          ),
        ],
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({required this.program, required this.tier});

  final Program program;
  final ProgramTier tier;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final price = t.progPerPerson(
      formatMoney(context, program.currency, tier.pricePerPerson),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JcfColors.sky50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const JcfIconTile(icon: Icons.bed_rounded, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tier.name, style: JcfText.title.copyWith(fontSize: 14.5)),
                Text(
                  [
                    t.progBedsPerRoom(tier.bedsPerRoom),
                    if (tier.description.isNotEmpty) tier.description,
                  ].join(' · '),
                  style: JcfText.meta,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      price,
                      style: JcfText.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900,
                      ),
                    ),
                    if (tier.isSoldOut)
                      JcfBadge(label: t.progSoldOut, tone: JcfTone.rose),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(header: true, child: Text(text, style: JcfText.h3)),
  );
}
