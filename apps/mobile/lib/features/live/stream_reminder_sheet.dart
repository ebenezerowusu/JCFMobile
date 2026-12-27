import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import 'live_catalog.dart';
import 'live_models.dart';

/// What a stream reminder is for: a stream's id (its activity's), title
/// and times. Built from the player's payload or a list card.
@immutable
class StreamReminderTarget {
  const StreamReminderTarget({
    required this.eventId,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.summary = '',
    this.link = '',
  });

  final int eventId;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String summary;

  /// The stream's public page, for the calendar entry.
  final String link;

  factory StreamReminderTarget.fromEvent(LiveEventDetail e) =>
      StreamReminderTarget(
        eventId: e.id,
        title: e.title,
        startsAt: e.startsAt,
        endsAt: e.endsAt,
        summary: e.shortDescription,
        link: e.canonicalUrl,
      );

  factory StreamReminderTarget.fromCard(LiveStreamCard c) =>
      StreamReminderTarget(
        eventId: c.id,
        title: c.title,
        startsAt: c.startsAt,
        endsAt: c.endsAt,
      );

  /// A tap on the notification opens the player.
  String get route => '/live/$eventId';
}

/// The lead times a stream offers (design 9.6).
const streamReminderLeads = [
  ReminderLead.atStart,
  ReminderLead.fifteenMinutes,
  ReminderLead.oneHour,
];

/// Turns a stream's reminder on with the default lead (15 minutes before)
/// and confirms it in a sheet (design 9.6): which lead times, exactly when
/// the notification arrives, and "Also add to my calendar". The reminders
/// are scheduled on this phone (D-202), in the events' ids (7400–7799) —
/// the server's old reminder flag is not used.
class StreamReminderSheet extends ConsumerStatefulWidget {
  const StreamReminderSheet({super.key, required this.target});

  final StreamReminderTarget target;

  static Future<void> show(BuildContext context, StreamReminderTarget target) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: JcfColors.white,
        barrierColor: const Color(0x73060E4A),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(JcfRadii.xl),
          ),
        ),
        builder: (_) => StreamReminderSheet(target: target),
      );

  @override
  ConsumerState<StreamReminderSheet> createState() =>
      _StreamReminderSheetState();
}

class _StreamReminderSheetState extends ConsumerState<StreamReminderSheet> {
  bool _saving = false;
  EventReminderOutcome? _outcome;

  StreamReminderTarget get _target => widget.target;

  @override
  void initState() {
    super.initState();
    // "Remind me" is the tap that turns it on; the sheet confirms it.
    WidgetsBinding.instance.addPostFrameCallback((_) => _turnOnIfOff());
  }

  Future<void> _turnOnIfOff() async {
    final controller = ref.read(eventRemindersProvider.notifier);
    await controller.ensureLoaded();
    if (!mounted) return;
    if (ref.read(eventRemindersProvider).isOn('${_target.eventId}')) return;
    final now = ref.read(eventClockProvider)();
    // The default, or the first lead time still ahead.
    final lead = [
      ReminderLead.fifteenMinutes,
      ReminderLead.atStart,
    ].firstWhere((l) => _ahead(l, now), orElse: () => ReminderLead.atStart);
    await _save({lead});
  }

  bool _ahead(ReminderLead lead, DateTime now) =>
      reminderFireTime(_target.startsAt, lead, allDay: false).isAfter(now);

  Future<void> _save(Set<ReminderLead> leads) async {
    setState(() => _saving = true);
    final outcome = await ref
        .read(eventRemindersProvider.notifier)
        .saveFor(
          eventId: '${_target.eventId}',
          title: _target.title,
          startsAt: _target.startsAt,
          allDay: false,
          route: _target.route,
          leads: leads,
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _outcome = outcome;
    });
    if (outcome == EventReminderOutcome.removed) Navigator.of(context).pop();
  }

  Future<void> _addToCalendar() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final added = await ref
        .read(calendarAdderProvider)
        .add(
          CalendarEntry(
            title: _target.title,
            start: _target.startsAt,
            end: _target.endsAt,
            allDay: false,
            location: t.onlineLabel,
            notes: [
              if (_target.summary.isNotEmpty) _target.summary,
              if (_target.link.isNotEmpty) _target.link,
            ].join('\n\n'),
            url: _target.link,
            alert: const Duration(minutes: 15),
          ),
        );
    if (!mounted || added) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.regCalendarFailed)));
  }

  String _leadLabel(AppLocalizations t, ReminderLead lead) => switch (lead) {
    ReminderLead.atStart => t.liveReminderAtStart,
    ReminderLead.fifteenMinutes => t.liveReminder15,
    ReminderLead.oneHour => t.liveReminder1h,
    ReminderLead.oneDay => t.eventReminder1d,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final state = ref.watch(eventRemindersProvider);
    final chosen = state.leadsOf('${_target.eventId}');
    final now = ref.watch(eventClockProvider)();
    final time = DateFormat.jm(locale);
    final start = _target.startsAt;
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(start.year, start.month, start.day);
    final when = switch (day.difference(today).inDays) {
      0 => t.liveReminderWhenToday(time.format(start)),
      1 => t.liveReminderWhenTomorrow(time.format(start)),
      _ => t.liveReminderWhenOn(
        DateFormat('EEE d MMM', locale).format(start),
        time.format(start),
      ),
    };
    final fireTimes = [
      for (final lead in streamReminderLeads)
        if (chosen.contains(lead) && _ahead(lead, now))
          reminderFireTime(start, lead, allDay: false),
    ]..sort();
    final times = fireTimes.map(time.format).join(', ');

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: JcfColors.sky200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: JcfIconTile(
                icon: Icons.notifications_active_rounded,
                size: 56,
                rounded: true,
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                t.liveReminderTitle,
                textAlign: TextAlign.center,
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: Text(
                key: const ValueKey('stream-reminder-body'),
                times.isEmpty
                    ? t.liveReminderStarts(_target.title, when)
                    : t.liveReminderBody(_target.title, when, times),
                textAlign: TextAlign.center,
                style: JcfText.body.copyWith(color: JcfColors.ink700),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final lead in streamReminderLeads)
                  JcfChip(
                    key: ValueKey('stream-reminder-lead-${lead.wire}'),
                    label: _leadLabel(t, lead),
                    selected: chosen.contains(lead),
                    onTap: _saving || !_ahead(lead, now)
                        ? null
                        : () {
                            final next = {...chosen};
                            // At least one stays on; "Turn off" removes all.
                            if (next.contains(lead)) {
                              if (next.length == 1) return;
                              next.remove(lead);
                            } else {
                              next.add(lead);
                            }
                            _save(next);
                          },
                  ),
              ],
            ),
            if (_outcome == EventReminderOutcome.permissionNeeded) ...[
              const SizedBox(height: 12),
              JcfNote(
                tone: JcfTone.orange,
                icon: Icons.notifications_off_outlined,
                child: Text(t.eventReminderNeedsPermission),
              ),
              JcfButton(
                label: t.eventReminderOpenSettings,
                variant: JcfButtonVariant.ghost,
                onPressed: ref
                    .read(eventRemindersProvider.notifier)
                    .openSettings,
              ),
            ],
            if (_outcome == EventReminderOutcome.full) ...[
              const SizedBox(height: 12),
              JcfNote(tone: JcfTone.orange, child: Text(t.eventReminderFull)),
            ],
            const SizedBox(height: 18),
            JcfButton(
              key: const ValueKey('stream-reminder-done'),
              label: t.payDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 6),
            JcfButton(
              key: const ValueKey('stream-reminder-calendar'),
              label: t.liveReminderAddToCalendar,
              icon: Icons.event_rounded,
              variant: JcfButtonVariant.ghost,
              onPressed: _addToCalendar,
            ),
            if (chosen.isNotEmpty)
              JcfButton(
                key: const ValueKey('stream-reminder-off'),
                label: t.liveReminderTurnOff,
                variant: JcfButtonVariant.ghost,
                onPressed: _saving ? null : () => _save(const {}),
              ),
          ],
        ),
      ),
    );
  }
}
