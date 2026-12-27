import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// The route a session's reminders open.
String sessionRoute(int id) => '/sessions/$id';

/// The calendar entry for a session (Add to calendar, 10.2 and 10.3).
CalendarEntry sessionCalendarEntry(OnlineSession s, String whereLine) =>
    CalendarEntry(
      title: s.title,
      start: s.startsAt,
      end: s.endsAt,
      allDay: false,
      location: whereLine,
      notes: s.description,
      alert: const Duration(minutes: 15),
    );

/// Will you attend? (design 10.3) — one sheet: the answer, "Remind me 15
/// minutes before" (the events' device reminders, 7400–7799, D-202) and
/// "Add to my calendar". Holds no seat. Returns the updated session.
class RsvpSheet extends ConsumerStatefulWidget {
  const RsvpSheet({super.key, required this.session});

  final OnlineSession session;

  static Future<OnlineSession?> show(
    BuildContext context,
    OnlineSession session,
  ) => showJcfSheet<OnlineSession>(
    context: context,
    builder: (_) => RsvpSheet(session: session),
  );

  @override
  ConsumerState<RsvpSheet> createState() => _RsvpSheetState();
}

class _RsvpSheetState extends ConsumerState<RsvpSheet> {
  late RsvpStatus _status = widget.session.rsvp ?? RsvpStatus.going;
  bool? _remind;
  bool _calendar = false;
  bool _saving = false;

  OnlineSession get _s => widget.session;

  @override
  void initState() {
    super.initState();
    ref.read(eventRemindersProvider.notifier).ensureLoaded();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final updated = await ref
          .read(sessionsRepositoryProvider)
          .setRsvp(_s.id, _status);
      final reminders = ref.read(eventRemindersProvider.notifier);
      final remind = _remind ?? _defaultRemind();
      final going = _status != RsvpStatus.notGoing;
      final current = ref.read(eventRemindersProvider).leadsOf('${_s.id}');
      if (going && remind && !current.contains(ReminderLead.fifteenMinutes)) {
        await reminders.saveFor(
          eventId: '${_s.id}',
          title: _s.title,
          startsAt: _s.startsAt,
          allDay: false,
          route: sessionRoute(_s.id),
          leads: {...current, ReminderLead.fifteenMinutes},
        );
      } else if ((!going || !remind) && current.isNotEmpty) {
        // Can't make it, or the switch turned off: no reminder.
        final rest = going
            ? ({...current}..remove(ReminderLead.fifteenMinutes))
            : <ReminderLead>{};
        await reminders.saveFor(
          eventId: '${_s.id}',
          title: _s.title,
          startsAt: _s.startsAt,
          allDay: false,
          route: sessionRoute(_s.id),
          leads: rest,
        );
      }
      if (going && _calendar) {
        final added = await ref
            .read(calendarAdderProvider)
            .add(sessionCalendarEntry(_s, sessionWhereLine(t, _s)));
        if (!added) {
          messenger.showSnackBar(SnackBar(content: Text(t.qaCalendarFailed)));
        }
      }
      messenger.showSnackBar(SnackBar(content: Text(t.qaRsvpSaved)));
      navigator.pop(updated);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  bool _defaultRemind() {
    final state = ref.read(eventRemindersProvider);
    if (state.isOn('${_s.id}')) {
      return state.leadsOf('${_s.id}').contains(ReminderLead.fifteenMinutes);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    ref.watch(eventRemindersProvider);
    final remind = _remind ?? _defaultRemind();
    final going = _status != RsvpStatus.notGoing;
    final options = [
      (RsvpStatus.going, t.qaRsvpYes),
      (RsvpStatus.maybe, t.qaRsvpMaybe),
      (RsvpStatus.notGoing, t.qaRsvpNo),
    ];
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.qaRsvpTitle, style: JcfText.h2),
          ),
          const SizedBox(height: 4),
          Text(
            '${_s.title} · ${sessionDayTime(localeOf(context), _s.startsAt)}',
            style: JcfText.small,
          ),
          const SizedBox(height: 12),
          RadioGroup<RsvpStatus>(
            groupValue: _status,
            onChanged: (v) {
              if (v != null) setState(() => _status = v);
            },
            child: Column(
              children: [
                for (final (value, label) in options) ...[
                  _RsvpOption(
                    value: value,
                    label: label,
                    selected: _status == value,
                    onTap: () => setState(() => _status = value),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          if (going) ...[
            const SizedBox(height: 4),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  JcfListRow(
                    title: t.qaRsvpRemind,
                    trailing: JcfSwitch(
                      value: remind,
                      semanticsLabel: t.qaRsvpRemind,
                      onChanged: (v) => setState(() => _remind = v),
                    ),
                    onTap: () => setState(() => _remind = !remind),
                  ),
                  const Divider(height: 1, color: JcfColors.line),
                  JcfListRow(
                    title: t.qaRsvpCalendar,
                    trailing: JcfSwitch(
                      value: _calendar,
                      semanticsLabel: t.qaRsvpCalendar,
                      onChanged: (v) => setState(() => _calendar = v),
                    ),
                    onTap: () => setState(() => _calendar = !_calendar),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(t.qaRsvpNote, style: JcfText.meta),
          const SizedBox(height: 14),
          JcfButton(
            key: const ValueKey('rsvp-save'),
            label: t.qaSave,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _RsvpOption extends StatelessWidget {
  const _RsvpOption({
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final RsvpStatus value;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? JcfColors.sky50 : JcfColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(JcfRadii.md),
        side: BorderSide(
          color: selected ? JcfColors.blue600 : JcfColors.line,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(JcfRadii.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 14),
            child: Row(
              children: [
                Radio<RsvpStatus>(value: value),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: JcfText.body.copyWith(
                      color: JcfColors.ink900,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
