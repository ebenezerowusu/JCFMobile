import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/notification_permission_state.dart';
import 'practice_reminders.dart';
import 'practice_tracking_widgets.dart';

/// Practice reminders (design 6.16): the member's own times and days,
/// each with a label and an on/off switch, kept on the device (D-171).
/// When notifications are off a banner says so and turns them on — asking
/// when the system still can, else opening Settings.
class PracticeRemindersScreen extends ConsumerStatefulWidget {
  const PracticeRemindersScreen({super.key});

  @override
  ConsumerState<PracticeRemindersScreen> createState() =>
      _PracticeRemindersScreenState();
}

class _PracticeRemindersScreenState
    extends ConsumerState<PracticeRemindersScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(
      () => ref.read(practiceRemindersProvider.notifier).ensureLoaded(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from Settings: notifications may be on now.
    if (state == AppLifecycleState.resumed) {
      ref.read(practiceRemindersProvider.notifier).refreshPermission();
    }
  }

  Future<void> _edit([PracticeReminder? reminder]) async {
    final controller = ref.read(practiceRemindersProvider.notifier);
    final slot = reminder?.slot ?? controller.nextSlot();
    if (slot == null) return;
    await showJcfSheet<void>(
      context: context,
      builder: (_) => _ReminderSheet(
        initial: reminder ?? PracticeReminder(slot: slot),
        isNew: reminder == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(practiceRemindersProvider);
    final controller = ref.read(practiceRemindersProvider.notifier);
    return PracticePage(
      title: t.practiceRemindersTitle,
      body: ListView(
        padding: practicePagePadding(context),
        children: [
          Text(t.practiceRemindersIntro, style: JcfText.body),
          const SizedBox(height: 14),
          if (!state.loaded)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (state.reminders.isEmpty)
              JcfNote(
                icon: Icons.notifications_none_rounded,
                child: Text(t.practiceRemindersEmpty),
              ),
            for (final reminder in state.reminders) ...[
              PracticeReminderCard(
                reminder: reminder,
                onTap: () => _edit(reminder),
                onToggle: (on) => controller.setEnabled(reminder, on),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            JcfButton(
              label: t.practiceRemindersAdd,
              icon: Icons.add_rounded,
              variant: JcfButtonVariant.outline,
              onPressed: state.canAdd ? () => _edit() : null,
            ),
            if (!state.canAdd) ...[
              const SizedBox(height: 6),
              Text(
                t.practiceRemindersLimit(practiceReminderMax),
                textAlign: TextAlign.center,
                style: JcfText.meta,
              ),
            ],
            if (state.blocked) ...[
              const SizedBox(height: 14),
              _NotificationsOffBanner(
                status: state.permission,
                onTurnOn: controller.turnOnNotifications,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// "Notifications are off for this app. Turn them on to receive
/// reminders."
class _NotificationsOffBanner extends StatelessWidget {
  const _NotificationsOffBanner({required this.status, required this.onTurnOn});

  final NotificationPermissionStatus status;
  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: JcfColors.orange50,
          borderRadius: BorderRadius.circular(JcfRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.notifications_off_outlined,
                  color: JcfColors.warnInk,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t.practiceRemindersOff,
                    style: JcfText.small.copyWith(
                      color: const Color(0xFF7A3B00),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfButton(
                label: status.needsSettings
                    ? t.practiceRemindersOpenSettings
                    : t.practiceRemindersTurnOn,
                size: JcfButtonSize.small,
                variant: JcfButtonVariant.soft,
                expand: false,
                onPressed: onTurnOn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Every day", "Weekdays", "Weekends" or "Mon, Wed, Fri".
String practiceReminderDays(AppLocalizations t, String locale, Set<int> days) {
  if (days.length == 7) return t.practiceRemindersEveryDay;
  if (days.length == 5 && days.every((d) => d <= 5)) {
    return t.practiceRemindersWeekdays;
  }
  if (days.length == 2 && days.containsAll({6, 7})) {
    return t.practiceRemindersWeekends;
  }
  final name = DateFormat.E(locale);
  final sorted = days.toList()..sort();
  return sorted.map((d) => name.format(DateTime(2024, 1, d))).join(', ');
}

String _time(BuildContext context, int hour, int minute) =>
    practiceClock(context, DateTime(2024, 1, 1, hour, minute));

/// One reminder (design 6.16): the time large, its label, the switch and
/// the seven days.
class PracticeReminderCard extends StatelessWidget {
  const PracticeReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
    required this.onToggle,
  });

  final PracticeReminder reminder;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final time = _time(context, reminder.hour, reminder.minute);
    final label = reminder.label.isEmpty
        ? t.practiceReminderDefaultLabel
        : reminder.label;
    final days = practiceReminderDays(t, locale, reminder.days);
    final letter = DateFormat('ccccc', locale);
    return JcfCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: t.practiceReminderSemantics(time, label, days),
                  hint: t.practiceReminderEditHint,
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        style: JcfText.display.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: reminder.enabled
                              ? JcfColors.ink900
                              : JcfColors.ink400,
                        ),
                      ),
                      Text(label, style: JcfText.meta),
                    ],
                  ),
                ),
              ),
              JcfSwitch(
                value: reminder.enabled,
                onChanged: onToggle,
                semanticsLabel: t.practiceReminderSwitch(time),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: reminder.days.contains(d)
                          ? (reminder.enabled
                                ? JcfColors.blue600
                                : JcfColors.ink400)
                          : JcfColors.sky50,
                    ),
                    child: Text(
                      letter.format(DateTime(2024, 1, d)),
                      style: JcfText.meta.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: reminder.days.contains(d)
                            ? JcfColors.white
                            : JcfColors.ink400,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Add or edit a reminder: time, days, label; Delete when editing.
class _ReminderSheet extends ConsumerStatefulWidget {
  const _ReminderSheet({required this.initial, required this.isNew});

  final PracticeReminder initial;
  final bool isNew;

  @override
  ConsumerState<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<_ReminderSheet> {
  late int _hour = widget.initial.hour;
  late int _minute = widget.initial.minute;
  late Set<int> _days = {...widget.initial.days};
  late final _label = TextEditingController(text: widget.initial.label);
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked != null && mounted) {
      setState(() {
        _hour = picked.hour;
        _minute = picked.minute;
      });
    }
  }

  void _toggleDay(int day) {
    setState(() {
      final next = {..._days};
      if (!next.remove(day)) next.add(day);
      _days = next;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    var label = _label.text.trim();
    if (label.length > practiceReminderLabelMax) {
      label = label.substring(0, practiceReminderLabelMax);
    }
    await ref
        .read(practiceRemindersProvider.notifier)
        .save(
          widget.initial.copyWith(
            hour: _hour,
            minute: _minute,
            days: _days,
            label: label,
            enabled: widget.isNew ? true : null,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await ref.read(practiceRemindersProvider.notifier).delete(widget.initial);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final name = DateFormat.EEEE(locale);
    final letter = DateFormat('ccccc', locale);
    final time = _time(context, _hour, _minute);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.isNew
                  ? t.practiceReminderAddTitle
                  : t.practiceReminderEditTitle,
              style: JcfText.h3,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label: t.practiceReminderTimeSemantics(time),
            excludeSemantics: true,
            child: JcfCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              onTap: _pickTime,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      time,
                      style: JcfText.display.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: JcfColors.ink900,
                      ),
                    ),
                  ),
                  const Icon(Icons.schedule_rounded, color: JcfColors.blue700),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(t.practiceReminderDays, style: JcfText.title),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                Semantics(
                  button: true,
                  toggled: _days.contains(d),
                  label: name.format(DateTime(2024, 1, d)),
                  excludeSemantics: true,
                  child: InkResponse(
                    onTap: () => _toggleDay(d),
                    radius: 26,
                    child: Container(
                      width: JcfSpacing.minTap,
                      height: JcfSpacing.minTap,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _days.contains(d)
                            ? JcfColors.blue600
                            : JcfColors.sky50,
                      ),
                      child: Text(
                        letter.format(DateTime(2024, 1, d)),
                        style: JcfText.title.copyWith(
                          fontSize: 14,
                          color: _days.contains(d)
                              ? JcfColors.white
                              : JcfColors.ink500,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_days.isEmpty) ...[
            const SizedBox(height: 6),
            Text(t.practiceReminderPickDay, style: JcfText.meta),
          ],
          const SizedBox(height: 14),
          JcfTextField(
            label: t.practiceReminderLabel,
            hint: t.practiceReminderLabelHint,
            controller: _label,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 18),
          AdaptiveButtonRow(
            children: [
              if (!widget.isNew)
                JcfButton(
                  label: t.practiceReminderDelete,
                  icon: Icons.delete_outline_rounded,
                  variant: JcfButtonVariant.danger,
                  onPressed: _saving ? null : _delete,
                ),
              JcfButton(
                label: t.saveAction,
                loading: _saving,
                onPressed: _saving || _days.isEmpty ? null : _save,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
