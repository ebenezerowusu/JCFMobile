import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../consultations/consultation_widgets.dart';
import 'volunteer_models.dart';

/// Shared pieces of the volunteering screens (design 16). Warm, no
/// leaderboards: service is offered, not demanded.

const volFallbackImage = 'assets/images/onboard_serve.jpg';

String volCategoryLabel(AppLocalizations t, VolCategory c) => switch (c) {
  VolCategory.retreat => t.volCatRetreat,
  VolCategory.farm => t.volCatFarm,
  VolCategory.centre => t.volCatCentre,
  VolCategory.online => t.volCatOnline,
};

/// "2.5", "5", "2,5" — as the locale writes numbers.
String volNumber(String locale, double hours) =>
    NumberFormat('#,##0.#', locale).format(hours);

/// "2.5 h".
String volHours(AppLocalizations t, String locale, double hours) =>
    t.volHoursShort(volNumber(locale, hours));

/// "7:00 AM – 12:00 PM".
String volRange(String locale, DateTime start, DateTime end) =>
    '${DateFormat.jm(locale).format(start)} – ${DateFormat.jm(locale).format(end)}';

/// "Sat 5 Dec".
String volDay(String locale, DateTime d) => DateFormat.MMMEd(locale).format(d);

(String, JcfTone) volSignupBadge(AppLocalizations t, VolSignup s) =>
    switch (s.status) {
      SignupStatus.confirmed => (t.volStatusConfirmed, JcfTone.green),
      SignupStatus.pending => (t.volStatusWaiting, JcfTone.orange),
      SignupStatus.declined => (t.volStatusDeclined, JcfTone.dark),
      SignupStatus.cancelled => (t.volStatusCancelled, JcfTone.dark),
    };

/// "6 needed", "5 days open" or "Check needed".
(String, JcfTone) volNeedBadge(AppLocalizations t, VolOpportunity o) {
  if (o.needsApproval) return (t.volCheckNeeded, JcfTone.dark);
  if (o.placesNeeded > 0 && o.placesNeeded <= 9) {
    return (t.volPeopleNeeded(o.placesNeeded), JcfTone.orange);
  }
  if (o.openShifts > 0) return (t.volDaysOpen(o.openShifts), JcfTone.green);
  return (t.volNoDays, JcfTone.dark);
}

/// The guest's page (D-55: signed-in only; the website form stays for
/// newcomers).
class VolSignIn extends StatelessWidget {
  const VolSignIn({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ConsultSignInFirst(
      title: title,
      message: t.volSignInTitle,
      body: t.volSignInBody,
    );
  }
}

Widget volLoadingOrError(
  AppLocalizations t,
  AsyncValue<Object?> async,
  VoidCallback retry,
) {
  if (!async.hasError) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
  final missing = async.error is VolunteerNotFound;
  return SessionMessage(
    icon: missing ? Icons.search_off_rounded : Icons.wifi_off_rounded,
    title: missing ? t.volNotFound : t.volLoadError,
    actionLabel: missing ? null : t.learnRetryLoad,
    onAction: missing ? null : retry,
  );
}

String volRefusal(AppLocalizations t, Object error) => switch (error) {
  VolunteerRejected(code: 'full') => t.volErrorFull,
  VolunteerRejected(code: 'too_young') => t.volErrorTooYoung,
  VolunteerRejected(code: 'already') => t.volErrorAlready,
  VolunteerRejected(code: 'closed') => t.volErrorClosed,
  VolunteerRejected(code: 'started') => t.volErrorStarted,
  VolunteerRejected(code: 'bad_hours') => t.volErrorHours,
  VolunteerRejected(code: 'bad_date') => t.volErrorDate,
  VolunteerNotFound() => t.volNotFound,
  _ => t.volErrorGeneric,
};

/// A role in a list (16.1, 16.2).
class VolOpportunityCard extends StatelessWidget {
  const VolOpportunityCard({super.key, required this.opportunity});

  final VolOpportunity opportunity;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = opportunity;
    final (need, tone) = volNeedBadge(t, o);
    return JcfCard(
      key: ValueKey('opp-${o.id}'),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/volunteer/opportunities/${o.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(JcfRadii.sm),
            child: RemoteImage(
              url: o.image,
              asset: volFallbackImage,
              width: 64,
              height: 64,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.title, style: JcfText.title.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  [
                    if (o.centreName.isNotEmpty) o.centreName else o.location,
                    o.commitment,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  style: JcfText.meta,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    JcfBadge(
                      label: volCategoryLabel(t, o.category),
                      tone: JcfTone.blue,
                    ),
                    JcfBadge(label: need, tone: tone),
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

/// One of my shifts (16.5, 16.6): date tile, title, time, status.
class VolSignupCard extends StatelessWidget {
  const VolSignupCard({
    super.key,
    required this.signup,
    this.showStatus = true,
  });

  final VolSignup signup;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final s = signup;
    final (status, tone) = volSignupBadge(t, s);
    return JcfCard(
      key: ValueKey('signup-${s.id}'),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/volunteer/shifts/${s.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionDateTile(when: s.shift.startsAt),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.opportunity.title,
                  style: JcfText.title.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    volDay(locale, s.shift.startsAt),
                    volRange(locale, s.shift.startsAt, s.shift.endsAt),
                  ].join(' · '),
                  style: JcfText.meta,
                ),
                if (showStatus) ...[
                  const SizedBox(height: 6),
                  JcfBadge(label: status, tone: tone),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
