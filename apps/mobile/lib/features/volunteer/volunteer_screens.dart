import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import '../groups/group_models.dart' show communityMemberProvider;
import 'volunteer_models.dart';
import 'volunteer_reminders.dart';
import 'volunteer_widgets.dart';

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

// ---------------------------------------------------------------------------
// 16.1 Volunteering home
// ---------------------------------------------------------------------------

class VolunteerHomeScreen extends ConsumerWidget {
  const VolunteerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return VolSignIn(title: t.volTitle);
    final locale = localeOf(context);
    final async = ref.watch(volunteerHomeProvider);
    final home = async.asData?.value;
    final next = home?.nextShift;
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(volunteerHomeProvider),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [JcfColors.cosmic900, JcfColors.cosmic600],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onDark: true,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/home'),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                t.volTitle,
                                style: JcfText.h1.copyWith(
                                  color: JcfColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.volIntro,
                              style: JcfText.small.copyWith(
                                color: JcfColors.sky200,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _HeroStat(
                                  key: const ValueKey('vol-year-hours'),
                                  label: t.volThisYear,
                                  value: home == null
                                      ? '–'
                                      : t.volHoursLong(
                                          volNumber(locale, home.yearHours),
                                        ),
                                  onTap: () => context.push('/volunteer/hours'),
                                ),
                                _HeroStat(
                                  label: t.volNextShift,
                                  value: next == null
                                      ? t.volNone
                                      : volDay(locale, next.shift.startsAt),
                                  onTap: next == null
                                      ? null
                                      : () => context.push(
                                          '/volunteer/shifts/${next.id}',
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (home == null)
                    volLoadingOrError(
                      t,
                      async,
                      () => ref.invalidate(volunteerHomeProvider),
                    )
                  else ...[
                    if (next != null) ...[
                      VolSignupCard(signup: next),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.volNeedsHelpSoon.toUpperCase(),
                            style: JcfText.eyebrow,
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('vol-all'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () =>
                              context.push('/volunteer/opportunities'),
                          child: Text('${t.volAll} ›'),
                        ),
                      ],
                    ),
                    if (home.soon.isEmpty)
                      SessionMessage(
                        icon: Icons.volunteer_activism_outlined,
                        title: t.volNothingSoon,
                        actionLabel: t.volSeeAllRoles,
                        onAction: () =>
                            context.push('/volunteer/opportunities'),
                      )
                    else
                      for (final o in home.soon) ...[
                        VolOpportunityCard(opportunity: o),
                        const SizedBox(height: 10),
                      ],
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      JcfButton(
                        key: const ValueKey('vol-my-activities'),
                        label: t.volMyActivities,
                        variant: JcfButtonVariant.soft,
                        expand: false,
                        onPressed: () => context.push('/volunteer/shifts'),
                      ),
                      JcfButton(
                        key: const ValueKey('vol-log-hours'),
                        label: t.volLogHours,
                        variant: JcfButtonVariant.soft,
                        expand: false,
                        onPressed: () => context.push('/volunteer/hours/log'),
                      ),
                    ],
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      container: true,
      child: Material(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(JcfRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(JcfRadii.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 120),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: JcfText.meta.copyWith(color: JcfColors.sky200),
                  ),
                  Text(
                    value,
                    style: JcfText.title.copyWith(
                      color: JcfColors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16.2 Opportunities list
// ---------------------------------------------------------------------------

class VolOpportunitiesScreen extends ConsumerStatefulWidget {
  const VolOpportunitiesScreen({super.key});

  @override
  ConsumerState<VolOpportunitiesScreen> createState() =>
      _VolOpportunitiesScreenState();
}

class _VolOpportunitiesScreenState
    extends ConsumerState<VolOpportunitiesScreen> {
  VolCategory? _category;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volOpportunities);
    }
    final async = ref.watch(volOpportunitiesProvider(_category));
    final rows = async.asData?.value;
    return SessionScaffold(
      title: t.volOpportunities,
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(volOpportunitiesProvider(_category)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                JcfChip(
                  key: const ValueKey('cat-all'),
                  label: t.volAll,
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final c in VolCategory.values)
                  JcfChip(
                    key: ValueKey('cat-${c.name}'),
                    label: volCategoryLabel(t, c),
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (rows == null)
              volLoadingOrError(
                t,
                async,
                () => ref.invalidate(volOpportunitiesProvider(_category)),
              )
            else if (rows.isEmpty)
              SessionMessage(
                icon: Icons.volunteer_activism_outlined,
                title: t.volNoRoles,
              )
            else
              for (final o in rows) ...[
                VolOpportunityCard(opportunity: o),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16.3 Opportunity detail
// ---------------------------------------------------------------------------

class VolOpportunityScreen extends ConsumerWidget {
  const VolOpportunityScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volOpportunities);
    }
    final async = ref.watch(volOpportunityProvider(opportunityId));
    final o = async.asData?.value;
    if (o == null) {
      return SessionScaffold(
        title: t.volOpportunities,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            volLoadingOrError(
              t,
              async,
              () => ref.invalidate(volOpportunityProvider(opportunityId)),
            ),
          ],
        ),
      );
    }
    final canChoose = o.shifts.any((s) => !s.isFull && !s.mine);
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: BottomAction(
        child: JcfButton(
          key: const ValueKey('vol-choose'),
          label: canChoose ? t.volChooseDay : t.volNoDaysOpen,
          onPressed: o.shifts.isEmpty
              ? null
              : () => context.push('/volunteer/opportunities/${o.id}/signup'),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RemoteImage(
                  url: o.image,
                  asset: volFallbackImage,
                  width: double.infinity,
                  height: 200,
                ),
                SafeArea(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onDark: true,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/volunteer'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JcfBadge(
                  label: volCategoryLabel(t, o.category),
                  tone: JcfTone.green,
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(o.title, style: JcfText.h2),
                ),
                const SizedBox(height: 8),
                Text(
                  o.description,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
                const SizedBox(height: 14),
                JcfCard(
                  flat: true,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (o.commitment.isNotEmpty)
                        JcfListRow(
                          leading: const Icon(Icons.schedule_rounded),
                          title: o.commitment,
                        ),
                      JcfListRow(
                        leading: const Icon(Icons.location_on_outlined),
                        title: [
                          if (o.location.isNotEmpty) o.location,
                          if (o.offersTransport) t.volTransportOffered,
                        ].join(' · '),
                      ),
                      JcfListRow(
                        leading: const Icon(Icons.people_outline_rounded),
                        title: o.minAge == null
                            ? t.volGoodForAnyone
                            : t.volGoodForAge(o.minAge!),
                      ),
                    ],
                  ),
                ),
                if (o.needsApproval) ...[
                  const SizedBox(height: 12),
                  JcfNote(
                    icon: Icons.verified_user_outlined,
                    child: Text(t.volApprovalNote, style: JcfText.small),
                  ),
                ],
                if (o.coordinatorName.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  JcfCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: JcfColors.green50,
                          child: Text(
                            _initials(o.coordinatorName),
                            style: JcfText.title.copyWith(
                              fontSize: 14,
                              color: JcfColors.greenInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.coordinatorName,
                                style: JcfText.title.copyWith(fontSize: 15),
                              ),
                              if (o.coordinatorRole.isNotEmpty)
                                Text(o.coordinatorRole, style: JcfText.meta),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  final last = parts.length > 1 ? parts.last : '';
  return (parts.first[0] + (last.isEmpty ? '' : last[0])).toUpperCase();
}

// ---------------------------------------------------------------------------
// 16.4 Volunteer sign-up
// ---------------------------------------------------------------------------

class VolSignUpScreen extends ConsumerStatefulWidget {
  const VolSignUpScreen({super.key, required this.opportunityId});

  final String opportunityId;

  @override
  ConsumerState<VolSignUpScreen> createState() => _VolSignUpScreenState();
}

class _VolSignUpScreenState extends ConsumerState<VolSignUpScreen> {
  final _chosen = <String>{};
  bool _transport = false;
  bool _sending = false;

  Future<void> _send(VolOpportunity o) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _sending = true);
    try {
      final created = await ref
          .read(volunteerRepositoryProvider)
          .signUp(
            o.id,
            _chosen.toList(),
            needsTransport: _transport && _offersTransport(o),
          );
      // The sign-up is the reader's explicit tap: it may ask once for
      // notifications (the primer's rule).
      await ref
          .read(volunteerReminderSyncProvider)
          .call(created, askPermission: true);
      ref.invalidate(volOpportunityProvider(o.id));
      ref.invalidate(volunteerHomeProvider);
      ref.invalidate(volShiftsProvider(ShiftsWhen.upcoming));
      if (!mounted) return;
      context.pushReplacement(
        '/volunteer/opportunities/${o.id}/thanks',
        extra: created,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ref.invalidate(volOpportunityProvider(o.id));
      _snack(context, volRefusal(t, e));
    }
  }

  bool _offersTransport(VolOpportunity o) =>
      o.shifts.any((s) => _chosen.contains(s.id) && s.transportNote.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volOpportunities);
    }
    final locale = localeOf(context);
    final async = ref.watch(volOpportunityProvider(widget.opportunityId));
    final o = async.asData?.value;
    if (o == null) {
      return SessionScaffold(
        title: t.volOpportunities,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            volLoadingOrError(
              t,
              async,
              () =>
                  ref.invalidate(volOpportunityProvider(widget.opportunityId)),
            ),
          ],
        ),
      );
    }
    final transportShift = o.shifts
        .where((s) => _chosen.contains(s.id) && s.transportNote.isNotEmpty)
        .firstOrNull;
    return SessionScaffold(
      title: o.title,
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('vol-signup'),
          label: _chosen.isEmpty
              ? t.volChooseDays
              : t.volSignUpFor(_chosen.length),
          loading: _sending,
          onPressed: _chosen.isEmpty || _sending ? null : () => _send(o),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Semantics(
            header: true,
            child: Text(t.volWhichDays, style: JcfText.h2),
          ),
          const SizedBox(height: 4),
          Text(t.volChooseOneOrMore, style: JcfText.small),
          if (o.needsApproval) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.verified_user_outlined,
              child: Text(t.volApprovalNote, style: JcfText.small),
            ),
          ],
          const SizedBox(height: 12),
          if (o.shifts.isEmpty)
            SessionMessage(
              icon: Icons.event_busy_rounded,
              title: t.volNoDaysOpen,
            )
          else
            for (final s in o.shifts) ...[
              _ShiftChoice(
                shift: s,
                selected: s.mine || _chosen.contains(s.id),
                status: s.mine
                    ? (s.myStatus == SignupStatus.pending
                          ? t.volYoureWaiting
                          : t.volYoureGoing)
                    : s.isFull
                    ? t.volFull
                    : s.placesLeft == null
                    ? t.volOpen
                    : t.volPlaces(s.placesLeft!),
                when:
                    '${volDay(locale, s.startsAt)}\n${volRange(locale, s.startsAt, s.endsAt)}',
                onTap: s.mine || s.isFull
                    ? null
                    : () => setState(
                        () => _chosen.contains(s.id)
                            ? _chosen.remove(s.id)
                            : _chosen.add(s.id),
                      ),
              ),
              const SizedBox(height: 8),
            ],
          if (transportShift != null) ...[
            const SizedBox(height: 6),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: MergeSemantics(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.volNeedTransport,
                            style: JcfText.title.copyWith(fontSize: 15),
                          ),
                          Text(
                            transportShift.transportNote,
                            style: JcfText.meta,
                          ),
                        ],
                      ),
                    ),
                    JcfSwitch(
                      key: const ValueKey('vol-transport'),
                      value: _transport,
                      semanticsLabel: t.volNeedTransport,
                      onChanged: (v) => setState(() => _transport = v),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A shift as a checkbox row (16.4): chosen, yours already, full, open.
class _ShiftChoice extends StatelessWidget {
  const _ShiftChoice({
    required this.shift,
    required this.selected,
    required this.status,
    required this.when,
    required this.onTap,
  });

  final VolShift shift;
  final bool selected;
  final String status;
  final String when;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final lines = when.split('\n');
    return Semantics(
      checked: selected,
      enabled: !disabled,
      button: true,
      excludeSemantics: true,
      label: '${lines.join(', ')}, $status',
      child: Opacity(
        opacity: shift.isFull && !shift.mine ? 0.5 : 1,
        child: JcfCard(
          key: ValueKey('shift-${shift.id}'),
          padding: const EdgeInsets.all(14),
          borderColor: selected ? JcfColors.blue600 : null,
          color: selected ? JcfColors.sky50 : JcfColors.white,
          onTap: onTap,
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                color: selected ? JcfColors.blue600 : JcfColors.ink400,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lines.first,
                      style: JcfText.title.copyWith(fontSize: 15),
                    ),
                    if (lines.length > 1) Text(lines[1], style: JcfText.meta),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  status,
                  textAlign: TextAlign.end,
                  style: JcfText.small.copyWith(
                    color: shift.isFull && !shift.mine
                        ? JcfColors.ink400
                        : JcfColors.greenInk,
                    fontWeight: FontWeight.w600,
                  ),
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
// 16.5 Sign-up confirmation
// ---------------------------------------------------------------------------

class VolThanksScreen extends ConsumerWidget {
  const VolThanksScreen({super.key, required this.signups});

  final List<VolSignup> signups;

  Future<void> _addAll(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final adder = ref.read(calendarAdderProvider);
    var ok = true;
    for (final s in signups) {
      ok =
          await adder.add(
            CalendarEntry(
              title: s.opportunity.title,
              start: s.shift.startsAt,
              end: s.shift.endsAt,
              allDay: false,
              location: s.shift.meetingPoint.isNotEmpty
                  ? s.shift.meetingPoint
                  : s.opportunity.location,
              notes: s.shift.transportNote,
            ),
          ) &&
          ok;
    }
    if (!ok && context.mounted) _snack(context, t.volCalendarFailed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final first = (ref.watch(communityMemberProvider)?.fullName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .first;
    final confirmed = signups
        .where((s) => s.status == SignupStatus.confirmed)
        .toList();
    final waiting = signups.length - confirmed.length;
    final coordinator = signups.isEmpty
        ? ''
        : signups.first.opportunity.coordinatorName;
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (signups.isNotEmpty) ...[
              JcfButton(
                key: const ValueKey('vol-thanks-calendar'),
                label: t.volAddToCalendar(signups.length),
                icon: Icons.event_available_rounded,
                onPressed: () => _addAll(context, ref),
              ),
              const SizedBox(height: 6),
            ],
            JcfButton(
              key: const ValueKey('vol-thanks-done'),
              label: t.volDone,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.go('/volunteer/shifts'),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
          children: [
            const Center(
              child: JcfIconTile(
                icon: Icons.favorite_rounded,
                tone: JcfTone.green,
                size: 72,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                first.isEmpty ? t.volThanks : t.volThanksName(first),
                style: JcfText.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              [
                if (confirmed.isNotEmpty) t.volDownFor(confirmed.length),
                if (confirmed.isNotEmpty && coordinator.isNotEmpty)
                  t.volSeeYouThere(coordinator),
                if (waiting > 0) t.volWaitingConfirm(waiting),
              ].join(' '),
              style: JcfText.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            for (final s in signups) ...[
              VolSignupCard(signup: s, showStatus: waiting > 0),
              const SizedBox(height: 8),
            ],
            if (confirmed.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                t.volRemindDayBefore,
                style: JcfText.meta,
                textAlign: TextAlign.center,
              ),
            ],
            if (signups.isEmpty)
              Text(
                t.volSeeActivities,
                style: JcfText.meta,
                textAlign: TextAlign.center,
              ),
            // Times are shown in the phone's time zone (D-270).
            const SizedBox(height: 4),
            Text(
              t.volPhoneTime,
              style: JcfText.meta,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
