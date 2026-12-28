import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../centres/centre_services.dart' show MapApp, centreLauncherProvider;
import '../consultations/consultation_widgets.dart';
import 'volunteer_models.dart';
import 'volunteer_reminders.dart';
import 'volunteer_widgets.dart';

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

// ---------------------------------------------------------------------------
// 16.6 My volunteer activities
// ---------------------------------------------------------------------------

class VolMyShiftsScreen extends ConsumerStatefulWidget {
  const VolMyShiftsScreen({super.key});

  @override
  ConsumerState<VolMyShiftsScreen> createState() => _VolMyShiftsScreenState();
}

class _VolMyShiftsScreenState extends ConsumerState<VolMyShiftsScreen> {
  ShiftsWhen _when = ShiftsWhen.upcoming;
  bool _synced = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return VolSignIn(title: t.volMyActivities);
    }
    final upcoming = ref.watch(volShiftsProvider(ShiftsWhen.upcoming));
    final async = ref.watch(volShiftsProvider(_when));
    final rows = async.asData?.value;
    // Keep reminders in step with the server (a coordinator may have
    // confirmed, moved or called off a shift).
    final up = upcoming.asData?.value;
    if (up != null && !_synced) {
      _synced = true;
      Future.microtask(() => ref.read(volunteerReminderSyncProvider).call(up));
    }
    return SessionScaffold(
      title: t.volMyActivities,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('vol-find-more'),
          label: t.volFindMore,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.push('/volunteer/opportunities'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _synced = false;
          ref.invalidate(volShiftsProvider(ShiftsWhen.upcoming));
          ref.invalidate(volShiftsProvider(ShiftsWhen.past));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            JcfSegmented<ShiftsWhen>(
              segments: [
                (
                  ShiftsWhen.upcoming,
                  up == null ? t.volComingUp : t.volComingUpCount(up.length),
                ),
                (ShiftsWhen.past, t.volDoneTab),
              ],
              selected: _when,
              onChanged: (w) => setState(() => _when = w),
            ),
            const SizedBox(height: 12),
            if (rows == null)
              volLoadingOrError(
                t,
                async,
                () => ref.invalidate(volShiftsProvider(_when)),
              )
            else if (rows.isEmpty)
              SessionMessage(
                icon: Icons.event_available_outlined,
                title: _when == ShiftsWhen.upcoming
                    ? t.volNoUpcoming
                    : t.volNoPast,
              )
            else
              for (final s in rows) ...[
                VolSignupCard(signup: s),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 16.7 Volunteer task detail
// ---------------------------------------------------------------------------

class VolShiftScreen extends ConsumerStatefulWidget {
  const VolShiftScreen({super.key, required this.signupId});

  final String signupId;

  @override
  ConsumerState<VolShiftScreen> createState() => _VolShiftScreenState();
}

class _VolShiftScreenState extends ConsumerState<VolShiftScreen> {
  bool _busy = false;

  Future<void> _cancel(VolSignup s) async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.volCantComeTitle),
        content: Text(t.volCantComeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.volKeepMyPlace),
          ),
          TextButton(
            key: const ValueKey('vol-cancel-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.volFreePlace),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final updated = await ref.read(volunteerRepositoryProvider).cancel(s.id);
      await ref.read(volunteerReminderSyncProvider).call([updated]);
      ref.invalidate(volShiftProvider(s.id));
      ref.invalidate(volShiftsProvider(ShiftsWhen.upcoming));
      ref.invalidate(volunteerHomeProvider);
      if (mounted) _snack(context, t.volCancelled);
    } catch (e) {
      if (mounted) _snack(context, volRefusal(t, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _calendar(VolSignup s) async {
    final t = AppLocalizations.of(context)!;
    final ok = await ref
        .read(calendarAdderProvider)
        .add(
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
        );
    if (!ok && mounted) _snack(context, t.volCalendarFailed);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return VolSignIn(title: t.volYourShift);
    final locale = localeOf(context);
    final async = ref.watch(volShiftProvider(widget.signupId));
    final s = async.asData?.value;
    if (s == null) {
      return SessionScaffold(
        title: t.volYourShift,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            volLoadingOrError(
              t,
              async,
              () => ref.invalidate(volShiftProvider(widget.signupId)),
            ),
          ],
        ),
      );
    }
    final (status, tone) = volSignupBadge(t, s);
    final launcher = ref.read(centreLauncherProvider);
    final meet = s.shift.meetingPoint.isNotEmpty
        ? s.shift.meetingPoint
        : s.opportunity.location;
    final active = s.status.active && s.upcoming;
    return SessionScaffold(
      title: t.volYourShift,
      background: JcfColors.white,
      bottom: s.canCancel
          ? BottomAction(
              child: JcfButton(
                key: const ValueKey('vol-cant-come'),
                label: t.volCantCome,
                variant: JcfButtonVariant.ghost,
                loading: _busy,
                onPressed: _busy ? null : () => _cancel(s),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JcfBadge(label: status, tone: tone),
          ),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(s.opportunity.title, style: JcfText.h2),
          ),
          const SizedBox(height: 4),
          Text(
            '${volDay(locale, s.shift.startsAt)} · ${volRange(locale, s.shift.startsAt, s.shift.endsAt)}',
            style: JcfText.body.copyWith(color: JcfColors.ink700),
          ),
          if (s.status == SignupStatus.pending) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.hourglass_empty_rounded,
              tone: JcfTone.orange,
              child: Text(t.volPendingNote, style: JcfText.small),
            ),
          ],
          if (s.hours != null) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.check_circle_outline,
              tone: JcfTone.green,
              child: Text(
                t.volHoursRecorded(volNumber(locale, s.hours!)),
                style: JcfText.small,
              ),
            ),
          ],
          if (s.shift.note.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(t.volThisTime.toUpperCase(), style: JcfText.eyebrow),
            const SizedBox(height: 4),
            Text(s.shift.note, style: JcfText.small),
          ],
          if (s.opportunity.bring.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(t.volBring.toUpperCase(), style: JcfText.eyebrow),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in s.opportunity.bring) JcfChip(label: item),
              ],
            ),
          ],
          const SizedBox(height: 16),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (s.shift.transportNote.isNotEmpty && s.needsTransport)
                  JcfListRow(
                    leading: const Icon(Icons.directions_bus_outlined),
                    title: s.shift.transportNote,
                    subtitle: t.volSeatSaved,
                  ),
                if (meet.isNotEmpty)
                  JcfListRow(
                    key: const ValueKey('vol-map'),
                    leading: const Icon(Icons.location_on_outlined),
                    title: meet,
                    trailing: Text(t.volMap, style: JcfText.link),
                    onTap: () =>
                        launcher.directions(MapApp.google, query: meet),
                  ),
                if (s.opportunity.coordinatorName.isNotEmpty)
                  JcfListRow(
                    key: const ValueKey('vol-call'),
                    leading: const Icon(Icons.person_outline_rounded),
                    title: s.opportunity.coordinatorName,
                    subtitle: s.opportunity.coordinatorRole.isEmpty
                        ? null
                        : s.opportunity.coordinatorRole,
                    trailing: s.opportunity.coordinatorPhone.isEmpty
                        ? null
                        : Text(t.volCall, style: JcfText.link),
                    onTap: s.opportunity.coordinatorPhone.isEmpty
                        ? null
                        : () => launcher.call(s.opportunity.coordinatorPhone),
                  ),
              ],
            ),
          ),
          if (active) ...[
            const SizedBox(height: 14),
            JcfButton(
              key: const ValueKey('vol-shift-calendar'),
              label: t.volAddToCalendar(1),
              icon: Icons.event_available_rounded,
              variant: JcfButtonVariant.soft,
              onPressed: () => _calendar(s),
            ),
            if (s.status == SignupStatus.confirmed) ...[
              const SizedBox(height: 8),
              Text(t.volRemindDayBefore, style: JcfText.meta),
            ],
          ],
        ],
      ),
    );
  }
}
