import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import 'rsvp_sheet.dart';
import 'session_models.dart';
import 'session_widgets.dart';

/// A session's reminder settings (design 10.14): the lead times, kept on
/// this phone through the events' reminder service (ids 7400–7799,
/// D-202, D-238), plus Add to calendar. Your question being answered
/// arrives in Notifications (D-253).
class SessionRemindersScreen extends ConsumerStatefulWidget {
  const SessionRemindersScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<SessionRemindersScreen> createState() =>
      _SessionRemindersScreenState();
}

class _SessionRemindersScreenState
    extends ConsumerState<SessionRemindersScreen> {
  EventReminderOutcome? _outcome;
  bool _saving = false;

  /// Before it starts, in the design's order.
  static const _leads = [
    ReminderLead.oneDay,
    ReminderLead.oneHour,
    ReminderLead.fifteenMinutes,
    ReminderLead.atStart,
  ];

  @override
  void initState() {
    super.initState();
    ref.read(eventRemindersProvider.notifier).ensureLoaded();
  }

  Future<void> _toggle(OnlineSession s, ReminderLead lead, bool on) async {
    if (_saving) return;
    final current = ref.read(eventRemindersProvider).leadsOf('${s.id}');
    final next = {...current};
    on ? next.add(lead) : next.remove(lead);
    setState(() => _saving = true);
    final outcome = await ref
        .read(eventRemindersProvider.notifier)
        .saveFor(
          eventId: '${s.id}',
          title: s.title,
          startsAt: s.startsAt,
          allDay: false,
          route: sessionRoute(s.id),
          leads: next,
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _outcome = outcome;
    });
    if (outcome == EventReminderOutcome.full) {
      final t = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.qaRemindersFull)));
    }
  }

  String _leadLabel(AppLocalizations t, ReminderLead lead) => switch (lead) {
    ReminderLead.oneDay => t.qaLeadDay,
    ReminderLead.oneHour => t.qaLeadHour,
    ReminderLead.fifteenMinutes => t.qaLead15,
    ReminderLead.atStart => t.qaLeadStart,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(sessionDetailProvider(widget.sessionId));
    final s = async.asData?.value;
    if (s == null) {
      return SessionScaffold(
        title: t.qaRemindersTitle,
        body: Center(
          child: async.hasError
              ? SessionMessage(
                  icon: Icons.wifi_off_rounded,
                  title: t.qaLoadError,
                  actionLabel: t.learnRetryLoad,
                  onAction: () =>
                      ref.invalidate(sessionDetailProvider(widget.sessionId)),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final now = ref.read(eventClockProvider)();
    final leads = ref.watch(eventRemindersProvider).leadsOf('${s.id}');

    return SessionScaffold(
      title: t.qaRemindersTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          JcfCard(
            flat: true,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.notifications_rounded,
                  tone: JcfTone.purple,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.title,
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                      Text(
                        sessionDayTime(localeOf(context), s.startsAt),
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t.qaBeforeItStarts.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
          const SizedBox(height: 8),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, lead) in _leads.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: JcfColors.line),
                  Builder(
                    builder: (context) {
                      final label = _leadLabel(t, lead);
                      final gone = !reminderFireTime(
                        s.startsAt,
                        lead,
                        allDay: false,
                      ).isAfter(now);
                      final on = leads.contains(lead);
                      return JcfListRow(
                        key: ValueKey('lead-${lead.wire}'),
                        title: label,
                        subtitle: gone ? t.qaLeadPassed : null,
                        trailing: JcfSwitch(
                          value: on,
                          semanticsLabel: label,
                          onChanged: gone && !on
                              ? null
                              : (v) => _toggle(s, lead, v),
                        ),
                        onTap: gone && !on ? null : () => _toggle(s, lead, !on),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          if (_outcome == EventReminderOutcome.permissionNeeded) ...[
            const SizedBox(height: 12),
            JcfNote(
              tone: JcfTone.orange,
              icon: Icons.notifications_off_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.qaRemindersPermission),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, JcfSpacing.minTap),
                    ),
                    onPressed: () => ref
                        .read(eventRemindersProvider.notifier)
                        .openSettings(),
                    child: Text(t.qaOpenSettings),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            t.qaAboutThisSession.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
          const SizedBox(height: 8),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: JcfListRow(
              leading: const JcfIconTile(
                icon: Icons.event_available_rounded,
                size: 40,
              ),
              title: t.qaAddToCalendar,
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final ok = await ref
                    .read(calendarAdderProvider)
                    .add(sessionCalendarEntry(s, sessionWhereLine(t, s)));
                if (!ok) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(t.qaCalendarFailed)),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(t.qaRemindersFootnote, style: JcfText.meta),
        ],
      ),
    );
  }
}
