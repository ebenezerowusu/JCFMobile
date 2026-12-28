import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import '../events/event_services.dart';
import 'consultation_booking_screen.dart' show SlotPicker;
import 'consultation_detail_screen.dart' show callOffice, refreshConsultation;
import 'consultation_models.dart';
import 'consultation_reminders.dart';
import 'consultation_widgets.dart';

// ---------------------------------------------------------------------------
// 11.13 Reschedule consultation
// ---------------------------------------------------------------------------

/// Picks a new day and time. A confirmed time is kept until the office
/// confirms the new one, so the member never ends up with no booking. The
/// same screen answers an office suggestion with "Pick another time".
class ConsultationRescheduleScreen extends ConsumerStatefulWidget {
  const ConsultationRescheduleScreen({super.key, required this.consultationId});

  final String consultationId;

  @override
  ConsumerState<ConsultationRescheduleScreen> createState() =>
      _ConsultationRescheduleScreenState();
}

class _ConsultationRescheduleScreenState
    extends ConsumerState<ConsultationRescheduleScreen> {
  DateTime? _day;
  DateTime? _slot;
  bool _sending = false;

  String get _id => widget.consultationId;

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final updated = await ref
          .read(consultationsRepositoryProvider)
          .reschedule(_id, _slot!);
      await ref.read(consultationReminderSyncProvider)(t, [updated]);
      refreshConsultation(ref, _id);
      messenger.showSnackBar(SnackBar(content: Text(t.consultRescheduleSent)));
      if (mounted) context.pop();
    } on ConsultationRejected catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        if (e.code == 'slot_taken') _slot = null;
      });
      ref.invalidate(consultationSlotsProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.code) {
            'slot_taken' || 'not_a_slot' => t.consultSlotGone,
            'too_late' => t.consultTooLate,
            _ => t.consultSendError,
          }),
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
    final async = ref.watch(consultationDetailProvider(_id));
    final c = async.asData?.value;
    if (c == null) {
      return SessionScaffold(
        title: t.consultRescheduleTitle,
        body: async.hasError
            ? SessionMessage(
                icon: Icons.wifi_off_rounded,
                title: t.consultLoadError,
                actionLabel: t.learnRetryLoad,
                onAction: () => ref.invalidate(consultationDetailProvider(_id)),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final now = ref.watch(eventClockProvider)();
    final allowed = c.canChangeAt(now);
    final centreId = c.remote ? null : c.centre?.id;
    // The next few months' free days, as chips (11.13).
    final months = [
      for (var i = 0; i < 3; i++) DateTime(now.year, now.month + i),
    ];
    final days = <DayAvailability>[];
    var loading = false;
    for (final m in months) {
      final a = ref.watch(
        consultationMonthProvider((
          mode: c.mode,
          centre: centreId,
          month: m,
          excluding: c.id,
        )),
      );
      loading = loading || a.isLoading;
      days.addAll(a.asData?.value ?? const []);
    }
    DateTime only(DateTime d) => DateTime(d.year, d.month, d.day);
    final current = c.startsAt == null ? null : only(c.startsAt!);
    final choices = [
      for (final d in days)
        if (d.state == DayState.free || only(d.date) == current) d,
    ];
    final where = c.remote ? t.consultVideoCall : (c.centre?.name ?? '');
    return SessionScaffold(
      title: t.consultRescheduleTitle,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('reschedule-send'),
          label: _slot == null
              ? t.consultPickTime
              : t.consultAskFor(consultShortWhen(locale, _slot!)),
          loading: _sending,
          onPressed: allowed && _slot != null && !_sending ? _send : null,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (c.startsAt != null)
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.consultNow.toUpperCase(), style: JcfText.eyebrow),
                  const SizedBox(height: 4),
                  Text(
                    [
                      consultShortWhen(locale, c.startsAt!),
                      where,
                    ].where((p) => p.isNotEmpty).join(' · '),
                    style: JcfText.title.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
          if (!allowed) ...[
            const SizedBox(height: 12),
            JcfNote(
              icon: Icons.phone_rounded,
              tone: JcfTone.orange,
              child: Text(t.consultTooLate, style: JcfText.small),
            ),
          ],
          const SizedBox(height: 16),
          Text(t.consultPickDay, style: JcfText.title),
          const SizedBox(height: 8),
          if (choices.isEmpty)
            loading
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : JcfNote(
                    icon: Icons.event_busy_rounded,
                    child: Text(t.consultNoDays, style: JcfText.small),
                  )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in choices)
                  _DayChip(
                    day: d.date,
                    current:
                        only(d.date) == current && d.state != DayState.free,
                    selected: _day != null && only(_day!) == only(d.date),
                    onTap: () => setState(() {
                      _day = d.date;
                      _slot = null;
                    }),
                  ),
              ],
            ),
          if (_day != null) ...[
            const SizedBox(height: 18),
            Text(t.consultPickTime, style: JcfText.title),
            const SizedBox(height: 8),
            SlotPicker(
              query: (
                mode: c.mode,
                centre: centreId,
                day: _day!,
                excluding: c.id,
              ),
              selected: _slot,
              current: c.startsAt,
              onPick: (s) => setState(() => _slot = s),
            ),
          ],
          const SizedBox(height: 8),
          if (c.confirmed)
            JcfNote(
              icon: Icons.info_outline_rounded,
              child: Text(t.consultKeptNote, style: JcfText.small),
            ),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.current,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool current;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final name = DateFormat.MMMEd(locale).format(day);
    return Semantics(
      label: current ? t.consultCurrentDay(name) : name,
      button: !current,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: selected ? JcfColors.blue600 : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          side: BorderSide(
            color: selected ? JcfColors.blue600 : JcfColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('rday-${day.month}-${day.day}'),
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          onTap: current ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat.E(locale).format(day),
                    style: JcfText.meta.copyWith(
                      color: selected
                          ? Colors.white
                          : current
                          ? const Color(0xFFA9B6D3)
                          : JcfColors.ink400,
                    ),
                  ),
                  Text(
                    '${day.day}',
                    style: JcfText.title.copyWith(
                      color: selected
                          ? Colors.white
                          : current
                          ? const Color(0xFFA9B6D3)
                          : JcfColors.ink900,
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
// 11.15 Join remote consultation
// ---------------------------------------------------------------------------

/// A calm screen with a countdown, what to have ready, the join button and
/// a phone number as a fallback. The link comes only from `join/`, inside
/// its window (D-261).
class ConsultationJoinScreen extends ConsumerStatefulWidget {
  const ConsultationJoinScreen({super.key, required this.consultationId});

  final String consultationId;

  @override
  ConsumerState<ConsultationJoinScreen> createState() =>
      _ConsultationJoinScreenState();
}

class _ConsultationJoinScreenState
    extends ConsumerState<ConsultationJoinScreen> {
  Timer? _tick;
  bool _opening = false;
  String _refused = '';

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _join() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _opening = true);
    try {
      final ticket = await ref
          .read(consultationsRepositoryProvider)
          .join(widget.consultationId);
      final ok = await ref.read(eventLinkOpenerProvider).open(ticket.url);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(t.consultJoinError)));
      }
      if (mounted) setState(() => _refused = '');
    } on ConsultationRejected catch (e) {
      if (mounted) setState(() => _refused = e.code);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.consultJoinError)));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  String _countdown(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final id = widget.consultationId;
    final async = ref.watch(consultationDetailProvider(id));
    final c = async.asData?.value;
    if (c == null || c.startsAt == null) {
      return SessionScaffold(
        title: t.consultJoinTitle,
        body: async.hasError
            ? SessionMessage(
                icon: Icons.wifi_off_rounded,
                title: t.consultLoadError,
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final now = ref.watch(eventClockProvider)();
    final start = c.startsAt!;
    final left = start.difference(now);
    final ended = c.endsAt != null && !now.isBefore(c.endsAt!);
    final open = c.join?.openAt(now) ?? false;
    final refusal = switch (_refused) {
      'not_open_yet' => t.consultJoinNotOpen,
      'ended' => t.consultJoinEnded,
      'no_link' => t.consultJoinNoLink,
      '' => '',
      _ => t.consultJoinNotOpen,
    };
    final phone = c.officePhone;
    return SessionScaffold(
      title: t.consultJoinTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
            child: Column(
              children: [
                Text(
                  left.isNegative ? t.consultStarted : t.consultStartsIn,
                  style: JcfText.body.copyWith(color: const Color(0xFFDCE6FF)),
                  textAlign: TextAlign.center,
                ),
                if (!left.isNegative)
                  Semantics(
                    label: t.consultCountdown(_countdown(left)),
                    excludeSemantics: true,
                    child: Text(
                      _countdown(left),
                      textAlign: TextAlign.center,
                      style: JcfText.display.copyWith(color: Colors.white),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  '${DateFormat.MMMEd(locale).format(start)} · '
                  '${consultRange(locale, start, c.endsAt!)} · ${t.consultVideoCall}',
                  textAlign: TextAlign.center,
                  style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          JcfCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.consultBeforeJoin, style: JcfText.title),
                const SizedBox(height: 8),
                for (final (icon, tip) in [
                  (Icons.door_front_door_rounded, t.consultJoinTip1),
                  (Icons.headphones_rounded, t.consultJoinTip2),
                  (
                    Icons.how_to_reg_rounded,
                    t.consultJoinTip3(DateFormat.jm(locale).format(start)),
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Icon(icon, size: 20, color: JcfColors.blue600),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(tip, style: JcfText.body)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (refusal.isNotEmpty) ...[
            JcfNote(
              icon: Icons.info_outline_rounded,
              tone: JcfTone.orange,
              child: Text(refusal, style: JcfText.small),
            ),
            const SizedBox(height: 10),
          ] else if (ended || !open) ...[
            JcfNote(
              icon: Icons.info_outline_rounded,
              child: Text(
                ended ? t.consultJoinEnded : t.consultJoinNotOpen,
                style: JcfText.small,
              ),
            ),
            const SizedBox(height: 10),
          ],
          JcfButton(
            key: const ValueKey('join-open'),
            label: t.consultJoin,
            icon: Icons.videocam_rounded,
            loading: _opening,
            onPressed: open && !_opening ? _join : null,
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('join-call'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => callOffice(ref, phone),
              child: Text(t.consultCantConnect, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }
}
