import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_widgets.dart';

enum RegistrationsTab { upcoming, past }

/// My registrations (designs 7.25–7.27): an unfinished payment first with
/// the time it is held until, the next programme with its QR cards one
/// tap away, then Upcoming and Past.
class MyRegistrationsScreen extends ConsumerStatefulWidget {
  const MyRegistrationsScreen({
    super.key,
    this.initialTab = RegistrationsTab.upcoming,
  });

  final RegistrationsTab initialTab;

  @override
  ConsumerState<MyRegistrationsScreen> createState() =>
      _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends ConsumerState<MyRegistrationsScreen> {
  late RegistrationsTab _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    if (!signedIn) {
      return RegistrationPage(
        title: t.myRegistrations,
        body: ListView(
          padding: registrationPagePadding(context),
          children: [
            LearningPlaceholder(
              icon: Icons.description_rounded,
              title: t.regSignInTitle,
              body: t.regSignInBody,
              actionLabel: t.regSignInAction,
              onAction: () => context.push('/login'),
            ),
          ],
        ),
      );
    }

    final upcoming = ref.watch(myRegistrationsProvider('upcoming'));
    final past = ref.watch(myRegistrationsProvider('past'));
    final counts = upcoming.asData?.value ?? past.asData?.value;
    final now = DateTime.now();

    return RegistrationPage(
      title: t.myRegistrations,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myRegistrationsProvider),
        child: ListView(
          padding: registrationPagePadding(context),
          children: [
            // 7.25: what needs doing, and what is next.
            if (upcoming.asData?.value case final page?) ...[
              for (final r in page.results.where((r) => r.holdActive(now)))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PendingCard(registration: r),
                ),
              if (page.results.where((r) => r.isConfirmed).firstOrNull
                  case final next?) ...[
                _NextUpCard(registration: next),
                const SizedBox(height: 16),
              ],
            ],
            JcfSegmented<RegistrationsTab>(
              segments: [
                (
                  RegistrationsTab.upcoming,
                  counts == null
                      ? t.regUpcoming
                      : t.regUpcomingCount(counts.upcomingCount),
                ),
                (
                  RegistrationsTab.past,
                  counts == null ? t.regPast : t.regPastCount(counts.pastCount),
                ),
              ],
              selected: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
            const SizedBox(height: 14),
            if (_tab == RegistrationsTab.upcoming)
              PracticeAsync<MyRegistrationsPage>(
                value: upcoming,
                onRetry: () =>
                    ref.invalidate(myRegistrationsProvider('upcoming')),
                builder: (page) => page.results.isEmpty
                    ? LearningPlaceholder(
                        compact: true,
                        icon: Icons.event_available_rounded,
                        title: t.regUpcomingEmptyTitle,
                        body: t.regUpcomingEmptyBody,
                        actionLabel: t.regBrowsePrograms,
                        onAction: () => context.go('/programs'),
                      )
                    : Column(
                        children: [
                          for (final r in page.results) ...[
                            UpcomingRegistrationRow(registration: r),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
              )
            else
              PracticeAsync<MyRegistrationsPage>(
                value: past,
                onRetry: () => ref.invalidate(myRegistrationsProvider('past')),
                builder: (page) => page.results.isEmpty
                    ? LearningPlaceholder(
                        compact: true,
                        icon: Icons.history_rounded,
                        title: t.regPastEmptyTitle,
                        body: t.regPastEmptyBody,
                      )
                    : Column(
                        children: [
                          for (final r in page.results) ...[
                            PastRegistrationRow(registration: r),
                            const SizedBox(height: 10),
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

/// "Payment not finished" — held until when, and Finish paying.
class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.registration});

  final RegistrationSummary registration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = registration;
    final amount = formatMoney(context, r.currency, r.amount);
    final held = r.expiresAt == null
        ? amount
        : t.regAmountHeldUntil(amount, dayAndTime(context, r.expiresAt!));
    return Container(
      key: ValueKey('pending-${r.reference}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: JcfColors.orange50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3C58F), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 18,
                color: JcfColors.warnInk,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.regPaymentNotFinished,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7A3B00),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(r.program.title, style: JcfText.title.copyWith(fontSize: 15)),
          const SizedBox(height: 4),
          Text(
            held,
            style: JcfText.small.copyWith(color: const Color(0xFF7A3B00)),
          ),
          const SizedBox(height: 10),
          JcfButton(
            label: t.regFinishPaying,
            size: JcfButtonSize.small,
            expand: false,
            onPressed: () => context.push(registrationRoute(r.reference)),
          ),
        ],
      ),
    );
  }
}

/// "Next up · in 3 days": the next confirmed programme, QR cards first.
class _NextUpCard extends StatelessWidget {
  const _NextUpCard({required this.registration});

  final RegistrationSummary registration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = registration;
    final days = daysUntil(r.program);
    final meta = [
      if (r.program.startsOn != null) shortDay(context, r.program.startsOn!),
      if (r.program.place.isNotEmpty) r.program.place,
      t.regPeople(r.quantity),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          days != null && days >= 0
              ? t.regNextUpIn(t.regStartsIn(days))
              : t.regNextUp,
          style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
        ),
        const SizedBox(height: 8),
        Container(
          key: const ValueKey('next-up'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [JcfColors.cosmic900, JcfColors.cosmic600],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.program.title,
                style: JcfText.h3.copyWith(color: Colors.white, fontSize: 19),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  JcfButton(
                    label: t.regQrCards,
                    icon: Icons.qr_code_2_rounded,
                    variant: JcfButtonVariant.white,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: () =>
                        context.push(registrationCardsRoute(r.reference)),
                  ),
                  JcfButton(
                    label: t.regDetails,
                    variant: JcfButtonVariant.soft,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: () =>
                        context.push(registrationRoute(r.reference)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 7.26: the date tile, title, place and people, status, and a quick
/// action (QR cards, or finish paying).
class UpcomingRegistrationRow extends StatelessWidget {
  const UpcomingRegistrationRow({super.key, required this.registration});

  final RegistrationSummary registration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = registration;
    final locale = Localizations.localeOf(context).toString();
    final start = r.program.startsOn;
    final (status, tone) = statusBadge(t, r);
    final meta = [
      if (r.program.place.isNotEmpty) r.program.place,
      t.regPeople(r.quantity),
      if (r.tierName.isNotEmpty) r.tierName,
    ].join(' · ');
    final confirmed = r.isConfirmed;
    return JcfCard(
      key: ValueKey('upcoming-${r.reference}'),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
      onTap: () => context.push(registrationRoute(r.reference)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: JcfColors.sky100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    start == null
                        ? '—'
                        : DateFormat.MMM(locale).format(start).toUpperCase(),
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: JcfColors.blue700,
                    ),
                    textScaler: TextScaler.noScaling,
                  ),
                  if (start != null)
                    Text(
                      DateFormat.d(locale).format(start),
                      style: JcfText.h2.copyWith(fontSize: 22),
                      textScaler: TextScaler.noScaling,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              label: start == null ? null : fullDay(context, start),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.program.title,
                    style: JcfText.title.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(meta, style: JcfText.meta),
                  const SizedBox(height: 6),
                  JcfBadge(label: status, tone: tone),
                ],
              ),
            ),
          ),
          JcfIconButton(
            key: ValueKey('quick-${r.reference}'),
            icon: confirmed ? Icons.qr_code_2_rounded : Icons.schedule_rounded,
            tooltip: confirmed ? t.regOpenQrCards : t.regFinishPaying,
            flat: true,
            onPressed: () => context.push(
              confirmed
                  ? registrationCardsRoute(r.reference)
                  : registrationRoute(r.reference),
            ),
          ),
        ],
      ),
    );
  }
}

/// 7.27: the programme's picture, title, date and place, and how it ended.
class PastRegistrationRow extends StatelessWidget {
  const PastRegistrationRow({super.key, required this.registration});

  final RegistrationSummary registration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final r = registration;
    final (status, tone) = statusBadge(t, r, past: true);
    final faded =
        r.status == RegistrationStatus.cancelled ||
        r.status == RegistrationStatus.expired;
    final meta = [
      if (r.program.startsOn != null) fullDay(context, r.program.startsOn!),
      if (r.program.place.isNotEmpty) r.program.place,
    ].join(' · ');
    return JcfCard(
      key: ValueKey('past-${r.reference}'),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push(registrationRoute(r.reference)),
      child: Row(
        children: [
          Opacity(
            opacity: faded ? 0.6 : 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: RemoteImage(
                url: r.program.imageUrl,
                asset: 'assets/images/guest_find_programme.webp',
                width: 56,
                height: 56,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.program.title,
                  style: JcfText.title.copyWith(fontSize: 14.5),
                ),
                if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                const SizedBox(height: 6),
                JcfBadge(label: status, tone: tone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
