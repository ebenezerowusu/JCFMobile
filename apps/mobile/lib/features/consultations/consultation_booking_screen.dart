import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'consultation_models.dart';
import 'consultation_widgets.dart';

/// Booking a consultation (design 11.3–11.7): how to meet, a day with free
/// times, a time, a little about it, then a review. Progress is always
/// visible; only days with free times can be picked, and taken times stay
/// on screen crossed out. A follow-up ([followUp]) keeps the type and
/// centre and starts at the day.
class ConsultationBookingScreen extends ConsumerStatefulWidget {
  const ConsultationBookingScreen({super.key, this.followUp});

  final Consultation? followUp;

  @override
  ConsumerState<ConsultationBookingScreen> createState() =>
      _ConsultationBookingScreenState();
}

const _type = 0, _day = 1, _time = 2, _details = 3, _review = 4;

class _ConsultationBookingScreenState
    extends ConsumerState<ConsultationBookingScreen> {
  int _step = _type;
  ConsultationMode? _mode;
  ConsultationCentre? _centre;
  String? _centreId;
  DateTime? _month;
  DateTime? _dayPicked;
  DateTime? _slot;
  String _topic = '';
  bool? _firstTime;
  bool _editPhone = false;
  bool _sending = false;
  final _note = TextEditingController();
  final _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    final f = widget.followUp;
    if (f != null) {
      _mode = f.mode;
      _centre = f.centre;
      _centreId = f.centre?.id;
      _topic = f.topic;
      _firstTime = false;
      _step = _day;
    }
  }

  @override
  void dispose() {
    _note.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _go(int step) => setState(() => _step = step);

  void _back() {
    if (_step == _type || (widget.followUp != null && _step == _day)) {
      context.canPop() ? context.pop() : context.go('/consultations');
    } else {
      _go(_step - 1);
    }
  }

  ConsultationDraft get _draft => ConsultationDraft(
    mode: _mode,
    centre: _mode == ConsultationMode.onsite ? _centre : null,
    day: _dayPicked,
    slot: _slot,
    topic: _topic,
    note: _note.text.trim(),
    firstTime: _firstTime,
    contactPhone: _editPhone ? _phone.text.trim() : '',
    followUpOf: widget.followUp?.id,
  );

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final booked = await ref
          .read(consultationsRepositoryProvider)
          .book(_draft);
      ref.invalidate(consultationListProvider(false));
      if (!mounted) return;
      context.pushReplacement(
        '/consultations/${booked.id}/sent',
        extra: booked,
      );
    } on ConsultationRejected catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      if (e.code == 'slot_taken' || e.code == 'not_a_slot') {
        ref.invalidate(consultationSlotsProvider);
        ref.invalidate(consultationMonthProvider);
        setState(() {
          _slot = null;
          _step = _time;
        });
        messenger.showSnackBar(SnackBar(content: Text(t.consultSlotGone)));
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'too_many' ? t.consultTooMany : t.consultSendError,
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(t.consultSendError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return ConsultSignInFirst(
        title: t.consultBookTitle,
        message: t.consultSignInTitle,
        body: t.consultSignInBody,
      );
    }
    final async = ref.watch(consultationOptionsProvider);
    final options = async.asData?.value;
    if (options == null) {
      return SessionScaffold(
        title: t.consultBookTitle,
        body: async.hasError
            ? SessionMessage(
                icon: Icons.wifi_off_rounded,
                title: t.consultLoadError,
                actionLabel: t.learnRetryLoad,
                onAction: () => ref.invalidate(consultationOptionsProvider),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    // The preferred centre is chosen for the reader (11.3).
    if (_centre == null && options.centres.isNotEmpty) {
      _centre =
          options.centres
              .where((c) => c.id == (_centreId ?? options.preferredCentreId))
              .firstOrNull ??
          options.centres.first;
    } else if (_centre != null) {
      // The options carry the weekdays; prefer their copy.
      _centre =
          options.centres.where((c) => c.id == _centre!.id).firstOrNull ??
          _centre;
    }

    final (body, action) = switch (_step) {
      _type => _typeStep(t, options),
      _day => _dayStep(t, options),
      _time => _timeStep(t),
      _details => _detailsStep(t, options),
      _ => _reviewStep(t, options),
    };
    final title = _step == _review ? t.consultReviewTitle : t.consultBookTitle;
    return PopScope(
      canPop: _step == _type || (widget.followUp != null && _step == _day),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: JcfColors.sky25,
        bottomNavigationBar: BottomAction(child: action),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: t.back,
                      onPressed: _back,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JcfText.appBar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  // A new step starts at its top.
                  key: ValueKey('step-$_step'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (_step < _review) ...[
                      WizardProgress(
                        label: t.consultStepOf(_step + 1, 4),
                        value: (_step + 1) / 4,
                      ),
                      const SizedBox(height: 16),
                    ],
                    ...body,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 11.3 type --------------------------------------------------------

  (List<Widget>, Widget) _typeStep(AppLocalizations t, ConsultationOptions o) {
    final onsiteOk = o.centres.isNotEmpty;
    final ready =
        (_mode == ConsultationMode.remote && o.remoteAvailable) ||
        (_mode == ConsultationMode.onsite && onsiteOk && _centre != null);
    return (
      [
        Text(t.consultTypeQuestion, style: JcfText.h2),
        const SizedBox(height: 14),
        ChoiceCard(
          key: const ValueKey('mode-remote'),
          icon: Icons.videocam_rounded,
          title: t.consultRemote,
          body: o.remoteAvailable ? t.consultRemoteBody : t.consultRemoteClosed,
          selected: _mode == ConsultationMode.remote,
          onTap: () => setState(() {
            _mode = ConsultationMode.remote;
            _dayPicked = null;
            _slot = null;
          }),
        ),
        const SizedBox(height: 10),
        ChoiceCard(
          key: const ValueKey('mode-onsite'),
          icon: Icons.meeting_room_rounded,
          title: t.consultOnsite,
          body: onsiteOk ? t.consultOnsiteBody : t.consultNoCentres,
          selected: _mode == ConsultationMode.onsite,
          onTap: () => setState(() {
            _mode = ConsultationMode.onsite;
            _dayPicked = null;
            _slot = null;
          }),
        ),
        if (_mode == ConsultationMode.onsite && onsiteOk) ...[
          const SizedBox(height: 18),
          Text(t.consultCentre.toUpperCase(), style: JcfText.eyebrow),
          const SizedBox(height: 8),
          for (final c in o.centres) ...[
            ChoiceCard(
              key: ValueKey('centre-${c.id}'),
              title: c.name,
              body: c.area,
              selected: _centre?.id == c.id,
              onTap: () => setState(() {
                _centre = c;
                _centreId = c.id;
                _dayPicked = null;
                _slot = null;
              }),
            ),
            const SizedBox(height: 8),
          ],
          Text(t.consultCentreHint, style: JcfText.meta),
        ],
      ],
      JcfButton(
        key: const ValueKey('consult-continue'),
        label: t.continueLabel,
        onPressed: ready ? () => _go(_day) : null,
      ),
    );
  }

  // --- 11.4 day ---------------------------------------------------------

  String _weekdayNames(String locale, List<int> weekdays) {
    // 0 = Monday … 6 = Sunday; 7 Dec 2026 is a Monday.
    final names = [
      for (final d in weekdays)
        DateFormat.EEEE(locale).format(DateTime(2026, 12, 7 + d)),
    ];
    if (names.length <= 1) return names.join();
    return '${names.sublist(0, names.length - 1).join(', ')} & ${names.last}';
  }

  (List<Widget>, Widget) _dayStep(AppLocalizations t, ConsultationOptions o) {
    final locale = localeOf(context);
    final now = ref.watch(eventClockProvider)();
    final month = _month ?? DateTime(now.year, now.month);
    final remote = _mode == ConsultationMode.remote;
    final weekdays = remote
        ? o.remoteWeekdays
        : (_centre?.weekdays ?? const []);
    final days = weekdays.isEmpty ? '' : _weekdayNames(locale, weekdays);
    final picked = _dayPicked;
    return (
      [
        Text(t.consultDayQuestion, style: JcfText.h2),
        const SizedBox(height: 12),
        MonthCalendar(
          month: month,
          firstMonth: DateTime(now.year, now.month),
          lastMonth: DateTime(now.year, now.month + 2),
          selected: picked,
          query: (m) => (
            mode: _mode!,
            centre: remote ? null : _centre?.id,
            month: m,
            excluding: null,
          ),
          onMonth: (m) => setState(() => _month = m),
          onPick: (d) => setState(() {
            _dayPicked = d;
            _slot = null;
          }),
        ),
        const SizedBox(height: 10),
        const CalendarLegend(),
        if (days.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            remote
                ? t.consultRemoteDays(days)
                : t.consultCentreDays(_centre?.name ?? '', days),
            style: JcfText.meta,
          ),
        ],
        const SizedBox(height: 4),
        Text(t.consultTimesLocal, style: JcfText.meta),
      ],
      JcfButton(
        key: const ValueKey('consult-continue'),
        label: picked == null
            ? t.continueLabel
            : t.consultContinueDay(DateFormat.MMMEd(locale).format(picked)),
        onPressed: picked == null ? null : () => _go(_time),
      ),
    );
  }

  // --- 11.5 time --------------------------------------------------------

  (List<Widget>, Widget) _timeStep(AppLocalizations t) {
    final locale = localeOf(context);
    final day = _dayPicked!;
    final remote = _mode == ConsultationMode.remote;
    return (
      [
        Text(t.consultTimeQuestion, style: JcfText.h2),
        const SizedBox(height: 4),
        Text(
          [
            DateFormat.MMMMEEEEd(locale).format(day),
            remote ? t.consultVideoCall : (_centre?.name ?? ''),
            t.qaMinutes(30),
          ].where((p) => p.isNotEmpty).join(' · '),
          style: JcfText.meta,
        ),
        const SizedBox(height: 14),
        SlotPicker(
          query: (
            mode: _mode!,
            centre: remote ? null : _centre?.id,
            day: day,
            excluding: null,
          ),
          selected: _slot,
          onPick: (s) => setState(() => _slot = s),
        ),
        const SizedBox(height: 12),
        Text(
          '${t.consultTimesLocal} ${t.consultSlotsNote}',
          style: JcfText.meta,
        ),
      ],
      JcfButton(
        key: const ValueKey('consult-continue'),
        label: _slot == null
            ? t.continueLabel
            : t.consultContinueTime(DateFormat.jm(locale).format(_slot!)),
        onPressed: _slot == null ? null : () => _go(_details),
      ),
    );
  }

  // --- 11.6 details -----------------------------------------------------

  (List<Widget>, Widget) _detailsStep(
    AppLocalizations t,
    ConsultationOptions o,
  ) {
    final tooLong = _note.text.length > consultationNoteMaxLength;
    return (
      [
        Text(t.consultDetailsQuestion, style: JcfText.h2),
        const SizedBox(height: 14),
        Text(
          t.consultTopicQuestion,
          style: JcfText.title.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final topic in consultationTopics)
              JcfChip(
                key: ValueKey('topic-$topic'),
                label: consultTopicLabel(t, topic),
                selected: _topic == topic,
                onTap: () => setState(() => _topic = topic),
              ),
          ],
        ),
        const SizedBox(height: 18),
        JcfTextField(
          key: const ValueKey('consult-note'),
          label: '${t.consultNoteLabel} (${t.consultOptional})',
          controller: _note,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          errorText: tooLong ? t.consultNoteTooLong : null,
        ),
        const SizedBox(height: 18),
        Text(
          t.consultFirstQuestion,
          style: JcfText.title.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            JcfChip(
              key: const ValueKey('first-yes'),
              label: t.consultYes,
              selected: _firstTime == true,
              onTap: () => setState(() => _firstTime = true),
            ),
            JcfChip(
              key: const ValueKey('first-no'),
              label: t.consultNo,
              selected: _firstTime == false,
              onTap: () => setState(() => _firstTime = false),
            ),
          ],
        ),
        const SizedBox(height: 18),
        JcfCard(
          flat: true,
          padding: const EdgeInsets.all(14),
          child: _editPhone
              ? JcfTextField(
                  key: const ValueKey('consult-phone'),
                  label: t.consultPhoneLabel,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onChanged: (_) => setState(() {}),
                )
              : Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(t.consultContactOn, style: JcfText.small),
                    Text(
                      o.contactPhone.isEmpty
                          ? t.consultNoPhone
                          : o.contactPhone,
                      style: JcfText.title.copyWith(fontSize: 15),
                    ),
                    JcfButton(
                      key: const ValueKey('consult-change-phone'),
                      label: t.consultChange,
                      variant: JcfButtonVariant.ghost,
                      size: JcfButtonSize.small,
                      expand: false,
                      onPressed: () => setState(() => _editPhone = true),
                    ),
                  ],
                ),
        ),
      ],
      JcfButton(
        key: const ValueKey('consult-continue'),
        label: t.consultReview,
        onPressed: _topic.isEmpty || tooLong ? null : () => _go(_review),
      ),
    );
  }

  // --- 11.7 review ------------------------------------------------------

  (List<Widget>, Widget) _reviewStep(
    AppLocalizations t,
    ConsultationOptions o,
  ) {
    final locale = localeOf(context);
    final slot = _slot!;
    final end = slot.add(Duration(minutes: o.slotMinutes));
    final how = _mode == ConsultationMode.remote
        ? '${t.consultRemote} · ${t.consultVideoCall}'
        : '${t.consultOnsite} · ${_centre?.name ?? ''}'
              '${(_centre?.area ?? '').isEmpty ? '' : ', ${_centre!.area}'}';
    final about = [
      consultTopicLabel(t, _topic),
      if (_firstTime == true) t.consultFirstSuffix,
    ].join(' · ');
    final note = _note.text.trim();
    final phone = _editPhone && _phone.text.trim().isNotEmpty
        ? _phone.text.trim()
        : (o.contactPhone.isEmpty ? t.consultNoPhone : o.contactPhone);
    final rows = [
      (t.consultReviewHow, how, _type),
      (
        t.consultReviewWhen,
        '${DateFormat.MMMMEEEEd(locale).format(slot)} · ${consultRange(locale, slot, end)}',
        _day,
      ),
      (t.consultReviewAbout, about, _details),
      if (note.isNotEmpty) (t.consultReviewNote, note, _details),
      (t.consultReviewContact, phone, _details),
    ];
    return (
      [
        JcfCard(
          flat: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: JcfColors.line),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rows[i].$1, style: JcfText.meta),
                            Text(
                              rows[i].$2,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.body,
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                        label: t.consultEditLabel(rows[i].$1),
                        button: true,
                        excludeSemantics: true,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => _go(rows[i].$3),
                          child: Text(t.consultEdit),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        JcfNote(
          icon: Icons.info_outline_rounded,
          child: Text(
            t.consultReviewRule(o.changeCutoffHours),
            style: JcfText.small,
          ),
        ),
        const SizedBox(height: 10),
        JcfNote(
          icon: Icons.lock_outline_rounded,
          child: Text(t.consultPrivacyNote, style: JcfText.small),
        ),
      ],
      JcfButton(
        key: const ValueKey('consult-send'),
        label: t.consultSend,
        loading: _sending,
        onPressed: _sending ? null : _send,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pickers shared with Reschedule (11.13)
// ---------------------------------------------------------------------------

/// A month of days (11.4): days with free times are bold with a green dot,
/// full days crossed out, closed days greyed. Only free days can be picked.
class MonthCalendar extends ConsumerWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.firstMonth,
    required this.lastMonth,
    required this.selected,
    required this.query,
    required this.onMonth,
    required this.onPick,
  });

  final DateTime month;
  final DateTime firstMonth;
  final DateTime lastMonth;
  final DateTime? selected;
  final MonthKey Function(DateTime month) query;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final async = ref.watch(consultationMonthProvider(query(month)));
    final states = {
      for (final d in async.asData?.value ?? const <DayAvailability>[])
        DateTime(d.date.year, d.date.month, d.date.day): d.state,
    };
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final lead = first.weekday - 1; // Monday first, as the design.
    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++)
        _DayCell(
          day: DateTime(month.year, month.month, d),
          state:
              states[DateTime(month.year, month.month, d)] ?? DayState.closed,
          selected:
              selected != null &&
              selected!.year == month.year &&
              selected!.month == month.month &&
              selected!.day == d,
          onPick: onPick,
        ),
    ];
    final canBack = month.isAfter(firstMonth);
    final canForward = month.isBefore(lastMonth);
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
      child: Column(
        children: [
          Row(
            children: [
              JcfIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                tooltip: t.consultPrevMonth,
                onPressed: canBack
                    ? () => onMonth(DateTime(month.year, month.month - 1))
                    : null,
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(month),
                  textAlign: TextAlign.center,
                  style: JcfText.title,
                ),
              ),
              JcfIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                tooltip: t.consultNextMonth,
                onPressed: canForward
                    ? () => onMonth(DateTime(month.year, month.month + 1))
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 4),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Text(
                      DateFormat.E(locale)
                          .format(DateTime(2026, 12, 7 + d))
                          .characters
                          .take(2)
                          .toString(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: JcfText.meta.copyWith(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          if (async.isLoading && states.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )
          else
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: cells,
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.state,
    required this.selected,
    required this.onPick,
  });

  final DateTime day;
  final DayState state;
  final bool selected;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final free = state == DayState.free;
    final name = DateFormat.MMMMd(locale).format(day);
    final label = selected
        ? t.consultDaySelected(name)
        : switch (state) {
            DayState.free => t.consultDayFree(name),
            DayState.full => t.consultDayFull(name),
            DayState.closed => t.consultDayClosed(name),
          };
    return Semantics(
      label: label,
      button: free,
      selected: selected,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('day-${day.day}'),
        customBorder: const CircleBorder(),
        onTap: free ? () => onPick(day) : null,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? JcfColors.blue600 : Colors.transparent,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${day.day}',
                    style: JcfText.body.copyWith(
                      fontWeight: free ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : free
                          ? JcfColors.ink900
                          : const Color(0xFFA9B6D3),
                      decoration: state == DayState.full
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? Colors.white
                          : free
                          ? JcfColors.green
                          : Colors.transparent,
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

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 8, color: JcfColors.green),
            const SizedBox(width: 6),
            Text(t.consultTimesFree, style: JcfText.meta),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 8, color: Color(0xFFA9B6D3)),
            const SizedBox(width: 6),
            Text(t.consultFullOrClosed, style: JcfText.meta),
          ],
        ),
      ],
    );
  }
}

/// The times of a day (11.5, 11.13), grouped morning / afternoon /
/// evening. Taken times stay listed, crossed out, so the day reads
/// honestly.
class SlotPicker extends ConsumerWidget {
  const SlotPicker({
    super.key,
    required this.query,
    required this.selected,
    required this.onPick,
    this.current,
  });

  final DayKey query;
  final DateTime? selected;
  final ValueChanged<DateTime> onPick;

  /// The member's own time, shown but not pickable (reschedule).
  final DateTime? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final async = ref.watch(consultationSlotsProvider(query));
    final slots = async.asData?.value;
    if (slots == null) {
      return async.hasError
          ? SessionMessage(
              icon: Icons.wifi_off_rounded,
              title: t.consultLoadError,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(consultationSlotsProvider(query)),
            )
          : const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
    }
    if (slots.every((s) => s.taken)) {
      return JcfNote(
        icon: Icons.event_busy_rounded,
        child: Text(t.consultNoSlots, style: JcfText.small),
      );
    }
    final parts = <(String, List<ConsultationSlot>)>[
      (
        t.consultMorning,
        [
          for (final s in slots)
            if (s.startsAt.hour < 12) s,
        ],
      ),
      (
        t.consultAfternoon,
        [
          for (final s in slots)
            if (s.startsAt.hour >= 12 && s.startsAt.hour < 17) s,
        ],
      ),
      (
        t.consultEvening,
        [
          for (final s in slots)
            if (s.startsAt.hour >= 17) s,
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (heading, list) in parts)
          if (list.isNotEmpty) ...[
            Text(heading.toUpperCase(), style: JcfText.eyebrow),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in list)
                  _SlotChip(
                    slot: s,
                    label: DateFormat.jm(locale).format(s.startsAt),
                    selected: selected == s.startsAt,
                    taken: s.taken || current == s.startsAt,
                    onPick: onPick,
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.slot,
    required this.label,
    required this.selected,
    required this.taken,
    required this.onPick,
  });

  final ConsultationSlot slot;
  final String label;
  final bool selected;
  final bool taken;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      label: taken ? t.consultSlotTaken(label) : label,
      button: !taken,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? JcfColors.blue600
            : taken
            ? const Color(0xFFF4F7FC)
            : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          side: BorderSide(
            color: selected ? JcfColors.blue600 : JcfColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('slot-${slot.startsAt.hour}-${slot.startsAt.minute}'),
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          onTap: taken ? null : () => onPick(slot.startsAt),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 84, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: JcfText.title.copyWith(
                    fontSize: 15,
                    color: selected
                        ? Colors.white
                        : taken
                        ? const Color(0xFFA9B6D3)
                        : JcfColors.ink900,
                    decoration: taken ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
