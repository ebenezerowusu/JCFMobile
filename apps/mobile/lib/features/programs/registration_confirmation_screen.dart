import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_services.dart';
import 'registration_widgets.dart';

/// Registration confirmation (design 7.22): the place is the member's.
/// The programme, its dates and venue, how many are coming, what to know
/// before going, the QR cards, the calendar and the full registration.
class RegistrationConfirmationScreen extends ConsumerWidget {
  const RegistrationConfirmationScreen({super.key, required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(registrationDetailProvider(reference));
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    key: const ValueKey('confirmation-close'),
                    icon: Icons.close_rounded,
                    tooltip: t.payClose,
                    onPressed: () => context.go(registrationRoute(reference)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 32),
                children: [
                  PracticeAsync<RegistrationDetail>(
                    value: detail,
                    onRetry: () =>
                        ref.invalidate(registrationDetailProvider(reference)),
                    builder: (d) => _Body(detail: d),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.detail});

  final RegistrationDetail detail;

  Future<void> _addToCalendar(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final p = detail.program;
    final start = p.startsOn;
    if (start == null) return;
    final added = await ref
        .read(calendarAdderProvider)
        .add(
          CalendarEntry(
            title: p.title,
            start: start,
            end: p.endsOn ?? start,
            location: [
              p.venueName,
              p.venueAddress,
            ].where((s) => s.isNotEmpty).join(', '),
            notes: [
              t.regReceiptRegistration(detail.reference),
              if (p.beforeYouGo.isNotEmpty) p.beforeYouGo,
            ].join('\n\n'),
          ),
        );
    if (!added && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.regCalendarFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final d = detail;
    final p = d.program;
    if (!d.isConfirmed) {
      // Not (or no longer) confirmed: the registration says why.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JcfNote(
            icon: Icons.info_outline_rounded,
            tone: JcfTone.orange,
            child: Text(t.regNotConfirmedYet),
          ),
          const SizedBox(height: 12),
          JcfButton(
            label: t.regRegistrationDetails,
            onPressed: () => context.go(registrationRoute(d.reference)),
          ),
        ],
      );
    }
    final facts = [
      if (p.startsOn != null) programDates(context, p),
      if (p.venueName.isNotEmpty)
        p.venueName
      else if (p.place.isNotEmpty)
        p.place,
      t.regPeople(d.quantity),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: JcfBadge(label: t.regStatusConfirmed, tone: JcfTone.green),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            t.regYoureRegistered(p.title),
            key: const ValueKey('confirmation-title'),
            style: JcfText.h1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          facts.join(' · '),
          key: const ValueKey('confirmation-facts'),
          style: JcfText.body,
        ),
        const SizedBox(height: 16),
        if (d.participants.isNotEmpty) ...[
          JcfCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final person in d.participants)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: JcfSpacing.minTap,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          ParticipantAvatar(participant: person),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              person.fullName,
                              style: JcfText.body.copyWith(
                                fontWeight: FontWeight.w600,
                                color: JcfColors.ink900,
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
          const SizedBox(height: 12),
        ],
        if (p.beforeYouGo.isNotEmpty) ...[
          JcfCard(
            key: const ValueKey('before-you-go'),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    t.regBeforeYouGo.toUpperCase(),
                    style: JcfText.eyebrow,
                  ),
                ),
                const SizedBox(height: 6),
                Text(p.beforeYouGo, style: JcfText.body),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        JcfButton(
          key: const ValueKey('confirmation-open-cards'),
          label: t.regOpenQrCards,
          icon: Icons.qr_code_2_rounded,
          onPressed: () => context.push(registrationCardsRoute(d.reference)),
        ),
        if (p.startsOn != null) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('confirmation-calendar'),
            label: t.regAddToCalendar,
            icon: Icons.event_available_rounded,
            variant: JcfButtonVariant.outline,
            onPressed: () => _addToCalendar(context, ref),
          ),
        ],
        const SizedBox(height: 8),
        JcfButton(
          key: const ValueKey('confirmation-details'),
          label: t.regRegistrationDetails,
          variant: JcfButtonVariant.ghost,
          onPressed: () => context.go(registrationRoute(d.reference)),
        ),
      ],
    );
  }
}
