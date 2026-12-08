import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/activity_models.dart';
import 'event_reminders.dart';

/// Event reminder setup (design 8.4): choose one or more lead times; they
/// are scheduled on this phone (D-202). Turning them all off is its own
/// button, shown when some are on.
class EventReminderSheet extends ConsumerStatefulWidget {
  const EventReminderSheet({super.key, required this.activity});

  final Activity activity;

  /// Opens the sheet; resolves when it closes.
  static Future<void> show(BuildContext context, Activity activity) =>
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
        builder: (_) => EventReminderSheet(activity: activity),
      );

  @override
  ConsumerState<EventReminderSheet> createState() => _EventReminderSheetState();
}

class _EventReminderSheetState extends ConsumerState<EventReminderSheet> {
  Set<ReminderLead>? _chosen;
  bool _saving = false;

  Activity get _activity => widget.activity;

  String _leadLabel(AppLocalizations t, String locale, ReminderLead lead) {
    if (_activity.allDay) {
      final time = DateFormat.jm(
        locale,
      ).format(DateTime(2024, 1, 1, allDayReminderHour));
      return lead == ReminderLead.oneDay
          ? t.eventReminderDayBefore(time)
          : t.eventReminderOnTheDay(time);
    }
    return switch (lead) {
      ReminderLead.atStart => t.eventReminderAtStart,
      ReminderLead.fifteenMinutes => t.eventReminder15,
      ReminderLead.oneHour => t.eventReminder1h,
      ReminderLead.oneDay => t.eventReminder1d,
    };
  }

  Future<void> _save(Set<ReminderLead> leads) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(eventRemindersProvider.notifier);
    setState(() => _saving = true);
    final outcome = await controller.save(_activity, leads);
    if (!mounted) return;
    setState(() => _saving = false);
    if (outcome == EventReminderOutcome.full) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.eventReminderFull)));
      return;
    }
    navigator.pop();
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (outcome) {
            EventReminderOutcome.removed => t.eventReminderOffSnack,
            EventReminderOutcome.permissionNeeded =>
              t.eventReminderNeedsPermission,
            _ => t.eventReminderSavedSnack(leads.length),
          }),
          action: outcome == EventReminderOutcome.permissionNeeded
              ? SnackBarAction(
                  label: t.eventReminderOpenSettings,
                  onPressed: controller.openSettings,
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final state = ref.watch(eventRemindersProvider);
    final existing = state.leadsOf(_activity.id);
    final chosen = _chosen ?? {...existing};
    final now = ref.watch(eventClockProvider)();
    final leads = leadsFor(allDay: _activity.allDay);
    final when = _activity.allDay
        ? DateFormat('EEE d MMM', locale).format(_activity.startsAt)
        : '${DateFormat('EEE d MMM', locale).format(_activity.startsAt)}, '
              '${DateFormat.jm(locale).format(_activity.startsAt)}';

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
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(t.eventReminderTitle, style: JcfText.h2),
            ),
            const SizedBox(height: 4),
            Text('${_activity.title} · $when', style: JcfText.small),
            const SizedBox(height: 14),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (index, lead) in leads.indexed) ...[
                    if (index > 0)
                      const Divider(height: 1, color: JcfColors.line),
                    _leadRow(
                      t,
                      lead: lead,
                      label: _leadLabel(t, locale, lead),
                      on: chosen.contains(lead),
                      past: !reminderFireTime(
                        _activity.startsAt,
                        lead,
                        allDay: _activity.allDay,
                      ).isAfter(now),
                      onChanged: (value) => setState(() {
                        // Read the latest choice, not this build's copy.
                        final next = {...(_chosen ?? existing)};
                        value ? next.add(lead) : next.remove(lead);
                        _chosen = next;
                      }),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(t.eventReminderNote, style: JcfText.meta),
            const SizedBox(height: 14),
            JcfButton(
              key: const ValueKey('event-reminder-save'),
              label: t.eventReminderSave,
              loading: _saving,
              onPressed: chosen.isEmpty && existing.isEmpty
                  ? null
                  : () => _save(chosen),
            ),
            if (existing.isNotEmpty) ...[
              const SizedBox(height: 6),
              JcfButton(
                key: const ValueKey('event-reminder-off'),
                label: t.eventReminderTurnOff,
                variant: JcfButtonVariant.ghost,
                onPressed: _saving ? null : () => _save(const {}),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _leadRow(
    AppLocalizations t, {
    required ReminderLead lead,
    required String label,
    required bool on,
    required bool past,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: InkWell(
      key: ValueKey('event-reminder-lead-${lead.wire}'),
      onTap: past ? null : () => onChanged(!on),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: JcfText.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: past ? JcfColors.ink400 : JcfColors.ink900,
                      ),
                    ),
                    if (past) Text(t.eventReminderPast, style: JcfText.meta),
                  ],
                ),
              ),
              Checkbox(
                value: on && !past,
                onChanged: past ? null : (v) => onChanged(v ?? false),
                activeColor: JcfColors.blue600,
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
