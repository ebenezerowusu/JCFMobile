import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/activities_repository.dart';
import '../activities/activity_models.dart';
import '../activities/activity_widgets.dart' show ActivityPlaceholder;
import 'centre_events_screen.dart' show openEvent;
import 'event_reminders.dart';

/// The next year of special days, soonest first (D-203: public, so this
/// works signed out).
final specialDaysProvider = FutureProvider.autoDispose<List<Activity>>((
  ref,
) async {
  final now = ref.watch(eventClockProvider)();
  final today = DateTime(now.year, now.month, now.day);
  final page = await ref
      .watch(activitiesRepositoryProvider)
      .browse(
        query: ActivityQuery(
          primary: PrimaryFilter.specialDays,
          from: today,
          to: DateTime(today.year + 1, today.month, today.day),
        ),
        limit: 50,
      );
  return page.results;
});

/// Observances & special days (design 8.7): the next one as a hero with
/// "Remind me", then the rest by month with their descriptions. A
/// reminder is all-day: 9:00 on the day, through the same scheduler and
/// id range as other event reminders (D-202).
class SpecialDaysScreen extends ConsumerWidget {
  const SpecialDaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(specialDaysProvider);
    ref.watch(eventRemindersProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/activities'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.specialDaysTitle, style: JcfText.h2),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ActivityPlaceholder(
                  icon: Icons.wifi_off_rounded,
                  title: t.activitiesLoadFailed,
                  body: t.activitiesLoadFailedBody,
                  actionLabel: t.activitiesRetry,
                  onAction: () => ref.invalidate(specialDaysProvider),
                ),
                data: (days) => _list(context, ref, t, days),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations t,
    List<Activity> days,
  ) {
    final locale = Localizations.localeOf(context).toString();
    if (days.isEmpty) {
      return ListView(
        children: [
          ActivityPlaceholder(
            icon: Icons.star_outline_rounded,
            title: t.specialDaysEmpty,
            body: t.specialDaysEmptyBody,
          ),
        ],
      );
    }
    final reminders = ref.watch(eventRemindersProvider);
    final now = ref.watch(eventClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final next = days.first;
    final rows = <Widget>[];
    DateTime? month;
    for (final day in days.skip(1)) {
      final m = DateTime(day.startsAt.year, day.startsAt.month);
      if (month != m) {
        month = m;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                DateFormat.yMMMM(locale).format(m).toUpperCase(),
                style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
              ),
            ),
          ),
        );
      }
      rows.add(
        _DayRow(
          day: day,
          reminderOn: reminders.isOn(day.id),
          onReminder: () => _toggle(context, ref, day, reminders),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _Hero(
          day: next,
          daysAway: next.localDay.difference(today).inDays,
          reminderOn: reminders.isOn(next.id),
          onReminder: () => _toggle(context, ref, next, reminders),
        ),
        const SizedBox(height: 6),
        ...rows,
        const SizedBox(height: 14),
        Text(
          t.specialDaysFooter,
          textAlign: TextAlign.center,
          style: JcfText.meta,
        ),
      ],
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    Activity day,
    EventRemindersState reminders,
  ) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(eventRemindersProvider.notifier);
    final outcome = await controller.save(
      day,
      reminders.isOn(day.id) ? const {} : const {ReminderLead.atStart},
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (outcome) {
            EventReminderOutcome.removed => t.eventReminderOffSnack,
            EventReminderOutcome.full => t.eventReminderFull,
            EventReminderOutcome.permissionNeeded =>
              t.eventReminderNeedsPermission,
            EventReminderOutcome.scheduled => t.specialDaysReminderOnSnack,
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
}

String _dayMeta(String locale, Activity day) => [
  DateFormat('EEE d MMM', locale).format(day.startsAt),
  if (day.summary.isNotEmpty) day.summary,
].join(' · ');

class _Hero extends StatelessWidget {
  const _Hero({
    required this.day,
    required this.daysAway,
    required this.reminderOn,
    required this.onReminder,
  });

  final Activity day;
  final int daysAway;
  final bool reminderOn;
  final VoidCallback onReminder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Container(
      key: const ValueKey('special-days-hero'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [JcfColors.cosmic900, JcfColors.cosmic600],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.specialDaysNextIn(daysAway < 0 ? 0 : daysAway).toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: const Color(0xFFA9C6F5)),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => openEvent(context, day),
            child: Text(
              day.title,
              style: JcfText.h2.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              DateFormat('EEE d MMMM', locale).format(day.startsAt),
              if (day.summary.isNotEmpty) day.summary,
            ].join(' · '),
            style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
          ),
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('special-days-hero-remind'),
            label: reminderOn ? t.eventDetailReminderOn : t.eventDetailRemindMe,
            icon: reminderOn
                ? Icons.notifications_active_rounded
                : Icons.notifications_none_rounded,
            variant: JcfButtonVariant.white,
            size: JcfButtonSize.small,
            expand: false,
            onPressed: onReminder,
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.reminderOn,
    required this.onReminder,
  });

  final Activity day;
  final bool reminderOn;
  final VoidCallback onReminder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: JcfCard(
        key: ValueKey('special-day-${day.rowKey}'),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
        onTap: () => openEvent(context, day),
        child: Row(
          children: [
            const JcfIconTile(
              icon: Icons.star_rounded,
              tone: JcfTone.purple,
              size: 44,
              rounded: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day.title, style: JcfText.title),
                  const SizedBox(height: 2),
                  Text(_dayMeta(locale, day), style: JcfText.meta),
                ],
              ),
            ),
            IconButton(
              key: ValueKey('special-day-remind-${day.id}'),
              onPressed: onReminder,
              tooltip: reminderOn ? t.reminderOnLabel : t.eventDetailRemindMe,
              constraints: const BoxConstraints.tightFor(
                width: JcfSpacing.minTap,
                height: JcfSpacing.minTap,
              ),
              icon: Icon(
                reminderOn
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                color: reminderOn ? JcfColors.blue700 : JcfColors.ink500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
