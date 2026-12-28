import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import '../events/event_services.dart';
import '../programs/registration_services.dart' show directionsLauncherProvider;
import 'consultation_models.dart';
import 'consultation_reminders.dart';
import 'consultation_widgets.dart';
import 'my_consultations_screen.dart' show consultStepDate;

/// Reloads a consultation everywhere it is shown, after a change.
void refreshConsultation(WidgetRef ref, String id) {
  ref.invalidate(consultationDetailProvider(id));
  ref.invalidate(consultationListProvider);
}

/// Opens `tel:` for [phone]; false when there is nothing to call.
Future<bool> callOffice(WidgetRef ref, String phone) async {
  final digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
  if (digits.isEmpty) return false;
  return ref.read(eventLinkOpenerProvider).open('tel:$digits');
}

// ---------------------------------------------------------------------------
// 11.10 Upcoming consultation detail · 11.12 Consultation status
// ---------------------------------------------------------------------------

class ConsultationDetailScreen extends ConsumerStatefulWidget {
  const ConsultationDetailScreen({super.key, required this.consultationId});

  final String consultationId;

  @override
  ConsumerState<ConsultationDetailScreen> createState() =>
      _ConsultationDetailScreenState();
}

class _ConsultationDetailScreenState
    extends ConsumerState<ConsultationDetailScreen> {
  bool _accepting = false;

  String get _id => widget.consultationId;

  Future<void> _accept(Consultation c) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _accepting = true);
    try {
      final updated = await ref
          .read(consultationsRepositoryProvider)
          .accept(_id);
      await ref.read(consultationReminderSyncProvider)(t, [updated]);
      refreshConsultation(ref, _id);
      messenger.showSnackBar(SnackBar(content: Text(t.consultAccepted)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.consultSendError)));
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  Future<void> _addToCalendar(Consultation c) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(calendarAdderProvider)
        .add(
          CalendarEntry(
            title: t.consultCalendarTitle,
            start: c.startsAt!,
            end: c.endsAt!,
            allDay: false,
            location: c.remote
                ? t.consultVideoCall
                : [
                    c.centre?.name ?? '',
                    c.centre?.address ?? '',
                  ].where((p) => p.isNotEmpty).join(', '),
            alert: const Duration(hours: 1),
          ),
        );
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? t.consultCalendarAdded : t.consultCalendarFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.consultDetailTitle,
        message: t.consultSignInTitle,
        body: t.consultSignInBody,
      );
    }
    final async = ref.watch(consultationDetailProvider(_id));
    ref.listen(consultationDetailProvider(_id), (_, next) {
      // A refresh carries the old value while loading: wait for the new.
      if (next.isLoading) return;
      final c = next.asData?.value;
      if (c != null) ref.read(consultationReminderSyncProvider)(t, [c]);
    });
    final c = async.asData?.value;
    if (c == null) {
      return SessionScaffold(
        title: t.consultDetailTitle,
        body: async.hasError
            ? SessionMessage(
                icon: async.error is ConsultationNotFound
                    ? Icons.search_off_rounded
                    : Icons.wifi_off_rounded,
                title: async.error is ConsultationNotFound
                    ? t.consultNotFound
                    : t.consultLoadError,
                actionLabel: async.error is ConsultationNotFound
                    ? null
                    : t.learnRetryLoad,
                onAction: () => ref.invalidate(consultationDetailProvider(_id)),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final now = ref.watch(eventClockProvider)();
    final locale = localeOf(context);
    final (status, tone) = consultStatusBadge(t, c);
    final when = c.startsAt;
    final canChange = c.canChangeAt(now);
    final active = c.status.active;

    return SessionScaffold(
      title: t.consultDetailTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(consultationDetailProvider(_id)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfBadge(label: status, tone: tone),
            ),
            const SizedBox(height: 10),
            if (c.state == ConsultationState.answerNeeded &&
                c.proposal != null) ...[
              _ProposalCard(
                consultation: c,
                accepting: _accepting,
                onAccept: () => _accept(c),
              ),
              const SizedBox(height: 14),
            ],
            Semantics(
              header: true,
              child: Text(
                DateFormat.MMMMEEEEd(locale).format(when ?? c.date),
                style: JcfText.h2,
              ),
            ),
            if (when != null)
              Text(
                consultRange(locale, when, c.endsAt!),
                style: JcfText.title.copyWith(color: JcfColors.ink700),
              ),
            const SizedBox(height: 2),
            Text(
              [
                if (c.upcoming && when != null) consultInDays(t, when, now),
                c.remote ? t.consultRemote : t.consultOnsite,
              ].join(' · '),
              style: JcfText.meta,
            ),
            const SizedBox(height: 12),
            if (c.state == ConsultationState.waiting)
              _note(
                Icons.hourglass_top_rounded,
                t.consultSentBody(
                  ref
                          .watch(consultationOptionsProvider)
                          .asData
                          ?.value
                          .confirmDays ??
                      2,
                ),
              ),
            if (c.state == ConsultationState.changeRequested)
              _note(
                Icons.swap_horiz_rounded,
                t.consultPendingMove(consultShortWhen(locale, c.pendingStart!)),
                tone: JcfTone.orange,
              ),
            if (c.state == ConsultationState.cancelled)
              _note(
                Icons.event_busy_rounded,
                c.cancelReason == 'released'
                    ? t.consultReleasedNote
                    : c.cancelledBy == 'member'
                    ? t.consultCancelledByYouNote
                    : t.consultCancelledByOfficeNote,
                tone: JcfTone.rose,
              ),
            if (active) ...[
              if (c.remote)
                _JoinCard(consultation: c, now: now)
              else if (c.centre != null)
                _PlaceCard(consultation: c),
              const SizedBox(height: 14),
              _Prepare(remote: c.remote),
              const SizedBox(height: 14),
            ],
            Text(t.consultStatusHeading.toUpperCase(), style: JcfText.eyebrow),
            const SizedBox(height: 8),
            StatusSteps(steps: consultSteps(t, locale, c)),
            if (c.topic.isNotEmpty || c.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(t.consultYourNote.toUpperCase(), style: JcfText.eyebrow),
              const SizedBox(height: 8),
              JcfCard(
                flat: true,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (c.topic.isNotEmpty)
                      Text(
                        consultTopicLabel(t, c.topic),
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                    if (c.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(c.note, style: JcfText.body),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (c.hasConfirmedTimeAfter(now)) ...[
              Row(
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                      color: JcfColors.ink400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t.consultRemindersLine, style: JcfText.meta),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              JcfButton(
                key: const ValueKey('consult-calendar'),
                label: t.consultAddCalendar,
                icon: Icons.event_rounded,
                variant: JcfButtonVariant.soft,
                onPressed: () => _addToCalendar(c),
              ),
              const SizedBox(height: 10),
            ],
            if (active &&
                canChange &&
                c.state != ConsultationState.answerNeeded) ...[
              JcfButton(
                key: const ValueKey('consult-reschedule'),
                label: t.consultReschedule,
                variant: JcfButtonVariant.outline,
                onPressed: () => context.push('/consultations/$_id/reschedule'),
              ),
              const SizedBox(height: 10),
              JcfButton(
                key: const ValueKey('consult-cancel'),
                label: t.consultCancel,
                variant: JcfButtonVariant.danger,
                onPressed: () => context.push('/consultations/$_id/cancel'),
              ),
            ] else if (active && !canChange) ...[
              _note(Icons.phone_rounded, t.consultTooLate),
              if (c.officePhone.isNotEmpty)
                JcfButton(
                  key: const ValueKey('consult-call'),
                  label: t.consultCall,
                  icon: Icons.phone_rounded,
                  variant: JcfButtonVariant.soft,
                  onPressed: () => callOffice(ref, c.officePhone),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _note(IconData icon, String text, {JcfTone tone = JcfTone.blue}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: JcfNote(
          icon: icon,
          tone: tone,
          child: Text(text, style: JcfText.small),
        ),
      );
}

/// The steps under "Status" (11.12): one plain path, the current step
/// ringed.
List<(String, String, bool, bool)> consultSteps(
  AppLocalizations t,
  String locale,
  Consultation c,
) {
  DateTime? at(String kind) =>
      c.history.where((h) => h.kind == kind).lastOrNull?.at;
  String stamp(DateTime? d) => d == null ? '' : consultStepDate(locale, d);
  final sent = (
    t.consultStepSent,
    stamp(at('requested') ?? c.createdAt),
    true,
    false,
  );
  final day = c.startsAt == null
      ? ''
      : DateFormat.MMMEd(locale).format(c.startsAt!);
  final confirmedAt = at('accepted') ?? at('rescheduled') ?? at('confirmed');
  return switch (c.state) {
    ConsultationState.waiting => [
      sent,
      (t.consultStepConfirmed, t.consultStepAfterOffice, false, true),
      (t.consultStepCompleted, day, false, false),
    ],
    ConsultationState.answerNeeded => [
      sent,
      (
        t.consultStepSuggested,
        t.consultStepWaitingYou(stamp(at('proposed'))),
        false,
        true,
      ),
      (t.consultStepConfirmed, t.consultStepAfterAccept, false, false),
      (
        t.consultStepCompleted,
        DateFormat.MMMEd(locale).format(c.proposal!.startsAt),
        false,
        false,
      ),
    ],
    ConsultationState.confirmed => [
      sent,
      (t.consultStepConfirmed, stamp(confirmedAt), true, false),
      (t.consultStepCompleted, day, false, true),
    ],
    ConsultationState.changeRequested => [
      sent,
      (t.consultStepConfirmed, stamp(confirmedAt), true, false),
      (t.consultStepMoveAsked, t.consultStepAfterOffice, false, true),
      (t.consultStepCompleted, day, false, false),
    ],
    ConsultationState.completed => [
      sent,
      (t.consultStepConfirmed, stamp(confirmedAt), true, false),
      (t.consultStepCompleted, day, true, false),
    ],
    ConsultationState.cancelled => [
      sent,
      (
        t.consultStepCancelled,
        stamp(at('cancelled') ?? at('released')),
        true,
        false,
      ),
    ],
  };
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({
    required this.consultation,
    required this.accepting,
    required this.onAccept,
  });

  final Consultation consultation;
  final bool accepting;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final c = consultation;
    final p = c.proposal!;
    return JcfCard(
      key: const ValueKey('consult-proposal'),
      borderColor: JcfColors.orange,
      color: JcfColors.orange50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.consultOfficeSuggested, style: JcfText.title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (c.startsAt != null)
                Text(
                  consultShortWhen(locale, c.startsAt!),
                  style: JcfText.small.copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (c.startsAt != null)
                ExcludeSemantics(
                  child: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    size: 16,
                    color: JcfColors.warnInk,
                  ),
                ),
              Text(
                consultShortWhen(locale, p.startsAt),
                style: JcfText.title.copyWith(fontSize: 15),
              ),
            ],
          ),
          if (p.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('“${p.note}”', style: JcfText.small),
          ],
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('consult-accept'),
            label: t.consultAccept(DateFormat.jm(locale).format(p.startsAt)),
            loading: accepting,
            onPressed: accepting ? null : onAccept,
          ),
          const SizedBox(height: 6),
          JcfButton(
            key: const ValueKey('consult-pick-another'),
            label: t.consultPickAnother,
            variant: JcfButtonVariant.ghost,
            onPressed: () => context.push('/consultations/${c.id}/reschedule'),
          ),
          if (p.answerBy != null) ...[
            const SizedBox(height: 4),
            Text(
              t.consultAnswerBy(DateFormat.MMMEd(locale).format(p.answerBy!)),
              style: JcfText.meta,
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceCard extends ConsumerWidget {
  const _PlaceCard({required this.consultation});

  final Consultation consultation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final c = consultation;
    final centre = c.centre!;
    final phone = centre.phone.isNotEmpty ? centre.phone : c.officePhone;
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const JcfIconTile(icon: Icons.place_rounded, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      centre.name,
                      style: JcfText.title.copyWith(fontSize: 15),
                    ),
                    Text(
                      [
                        centre.address,
                        c.locationNote,
                      ].where((p) => p.isNotEmpty).join(' · '),
                      style: JcfText.meta,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              JcfButton(
                key: const ValueKey('consult-directions'),
                label: t.consultDirections,
                icon: Icons.directions_rounded,
                variant: JcfButtonVariant.soft,
                size: JcfButtonSize.small,
                expand: false,
                onPressed: () => ref
                    .read(directionsLauncherProvider)
                    .open(
                      latitude: centre.latitude,
                      longitude: centre.longitude,
                      query: '${centre.name} ${centre.address}',
                    ),
              ),
              if (phone.isNotEmpty)
                Semantics(
                  label: '${t.consultCentreOffice}, ${t.consultCall}',
                  button: true,
                  excludeSemantics: true,
                  child: JcfButton(
                    key: const ValueKey('consult-office-call'),
                    label: t.consultCall,
                    icon: Icons.phone_rounded,
                    variant: JcfButtonVariant.soft,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: () => callOffice(ref, phone),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.consultation, required this.now});

  final Consultation consultation;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = consultation;
    final open =
        c.status == ConsultationStatus.confirmed &&
        (c.join?.openAt(now) ?? false);
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const JcfIconTile(icon: Icons.videocam_rounded, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  open ? t.consultJoinOpen : t.consultLinkOnTheDay,
                  style: JcfText.small,
                ),
              ),
            ],
          ),
          if (open) ...[
            const SizedBox(height: 10),
            JcfButton(
              key: const ValueKey('consult-join'),
              label: t.consultJoin,
              icon: Icons.videocam_rounded,
              onPressed: () => context.push('/consultations/${c.id}/join'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Prepare extends StatelessWidget {
  const _Prepare({required this.remote});

  final bool remote;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tips = remote
        ? [t.consultJoinTip1, t.consultJoinTip2]
        : [t.consultPrepArrive, t.consultPrepBring];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.consultPrepare.toUpperCase(), style: JcfText.eyebrow),
        const SizedBox(height: 6),
        for (final tip in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(child: Text('•  ')),
                Expanded(child: Text(tip, style: JcfText.body)),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 11.14 Cancel consultation
// ---------------------------------------------------------------------------

/// Asks once, with an optional reason, and offers Reschedule instead.
class ConsultationCancelScreen extends ConsumerStatefulWidget {
  const ConsultationCancelScreen({super.key, required this.consultationId});

  final String consultationId;

  @override
  ConsumerState<ConsultationCancelScreen> createState() =>
      _ConsultationCancelScreenState();
}

class _ConsultationCancelScreenState
    extends ConsumerState<ConsultationCancelScreen> {
  String _reason = '';
  bool _sending = false;

  Future<void> _cancel() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final id = widget.consultationId;
    setState(() => _sending = true);
    try {
      final updated = await ref
          .read(consultationsRepositoryProvider)
          .cancel(id, reason: _reason);
      await ref.read(consultationReminderSyncProvider)(t, [updated]);
      refreshConsultation(ref, id);
      messenger.showSnackBar(SnackBar(content: Text(t.consultCancelled)));
      if (mounted) context.pop();
    } on ConsultationRejected catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'too_late' ? t.consultTooLate : t.consultSendError,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(t.consultSendError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final id = widget.consultationId;
    final c = ref.watch(consultationDetailProvider(id)).asData?.value;
    final now = ref.watch(eventClockProvider)();
    final allowed = c != null && c.canChangeAt(now);
    final where = c == null
        ? ''
        : c.remote
        ? t.consultVideoCall
        : (c.centre?.name ?? '');
    final when = c?.startsAt == null
        ? ''
        : [
            consultShortWhen(locale, c!.startsAt!),
            where,
          ].where((p) => p.isNotEmpty).join(' · ');
    return SessionScaffold(
      title: t.consultCancelTitle,
      close: true,
      bottom: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JcfButton(
              key: const ValueKey('cancel-confirm'),
              label: t.consultCancelConfirm,
              variant: JcfButtonVariant.danger,
              loading: _sending,
              onPressed: allowed && !_sending ? _cancel : null,
            ),
            const SizedBox(height: 4),
            JcfButton(
              key: const ValueKey('cancel-keep'),
              label: t.consultKeep,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (when.isNotEmpty)
            Text(t.consultCancelBody(when), style: JcfText.body),
          if (c != null && !allowed) ...[
            const SizedBox(height: 10),
            JcfNote(
              icon: Icons.phone_rounded,
              tone: JcfTone.orange,
              child: Text(t.consultTooLate, style: JcfText.small),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            '${t.consultCancelWhy} (${t.consultOptional})',
            style: JcfText.title.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          for (final reason in consultationCancelReasons) ...[
            ChoiceCard(
              key: ValueKey('reason-$reason'),
              title: consultReasonLabel(t, reason),
              selected: _reason == reason,
              onTap: () => setState(() => _reason = reason),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          if (allowed)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.consultRescheduleInstead, style: JcfText.small),
                TextButton(
                  key: const ValueKey('cancel-reschedule-instead'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () =>
                      context.pushReplacement('/consultations/$id/reschedule'),
                  child: Text(t.consultRescheduleInsteadAction),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
