import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../activities/activity_models.dart';
import '../activities/activity_widgets.dart' show timeLine;
import '../programs/registration_services.dart' show DeviceDirectionsLauncher;

/// Add event to device calendar (design 8.5): one sheet, then the phone's
/// own editor (via the shared [CalendarAdder]). The system asks for
/// calendar access only the first time.
class AddToCalendarSheet extends ConsumerStatefulWidget {
  const AddToCalendarSheet({super.key, required this.activity});

  final Activity activity;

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
        builder: (_) => AddToCalendarSheet(activity: activity),
      );

  /// The calendar entry for [activity]: times, place, and notes carrying
  /// the summary, directions and the joining link when the reader has it.
  static CalendarEntry entryFor(
    AppLocalizations t,
    Activity activity, {
    Duration? alert,
  }) {
    final centre = activity.centre;
    final location = [
      if (activity.venue.isNotEmpty) activity.venue,
      if (centre != null && activity.venue.isEmpty) centre.name,
      if (centre != null && centre.address.isNotEmpty) centre.address,
      if (activity.venue.isEmpty && centre == null) activity.locationLine,
    ].where((part) => part.isNotEmpty).join(', ');
    final directions =
        activity.format == ActivityFormat.online || location.isEmpty
        ? null
        : DeviceDirectionsLauncher.link(
            latitude: centre?.latitude,
            longitude: centre?.longitude,
            query: location,
          ).toString();
    final join = activity.onlineJoin.available ? activity.onlineJoin.url : '';
    return CalendarEntry(
      title: activity.title,
      start: activity.startsAt,
      end: activity.allDay
          ? activity.endsAt.subtract(const Duration(minutes: 1))
          : activity.endsAt,
      allDay: activity.allDay,
      location: location,
      notes: [
        if (activity.summary.isNotEmpty) activity.summary,
        if (directions != null) t.eventCalendarNotesDirections(directions),
        if (join.isNotEmpty) t.eventCalendarNotesJoin(join),
      ].join('\n\n'),
      url: join,
      alert: alert,
    );
  }

  @override
  ConsumerState<AddToCalendarSheet> createState() => _AddToCalendarSheetState();
}

class _AddToCalendarSheetState extends ConsumerState<AddToCalendarSheet> {
  Duration? _alert = const Duration(hours: 1);
  bool _adding = false;

  static const _alerts = <Duration?>[
    null,
    Duration.zero,
    Duration(minutes: 15),
    Duration(hours: 1),
    Duration(days: 1),
  ];

  String _alertLabel(AppLocalizations t, Duration? alert) => switch (alert) {
    null => t.eventCalendarAlertNone,
    Duration.zero => t.eventReminderAtStart,
    Duration(inMinutes: 15) => t.eventReminder15,
    Duration(inHours: 1) => t.eventReminder1h,
    _ => t.eventReminder1d,
  };

  Future<void> _add() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() => _adding = true);
    final added = await ref
        .read(calendarAdderProvider)
        .add(AddToCalendarSheet.entryFor(t, widget.activity, alert: _alert));
    if (!mounted) return;
    setState(() => _adding = false);
    if (added) {
      navigator.pop();
    } else {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.regCalendarFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final activity = widget.activity;
    final place = activity.centre?.name ?? activity.locationLine;
    final meta = [
      timeLine(t, locale, activity),
      if (place.isNotEmpty) place,
    ].join(' · ');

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
              child: Text(t.eventCalendarTitle, style: JcfText.h2),
            ),
            const SizedBox(height: 14),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  EventDateTile(date: activity.startsAt),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activity.title, style: JcfText.title),
                        const SizedBox(height: 2),
                        Text(meta, style: JcfText.meta),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: PopupMenuButton<int>(
                key: const ValueKey('event-calendar-alert'),
                tooltip: t.eventCalendarAlert,
                initialValue: _alerts.indexOf(_alert),
                onSelected: (index) => setState(() => _alert = _alerts[index]),
                itemBuilder: (_) => [
                  for (final (index, alert) in _alerts.indexed)
                    PopupMenuItem(
                      value: index,
                      child: Text(_alertLabel(t, alert)),
                    ),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.eventCalendarAlert,
                            style: JcfText.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: JcfColors.ink900,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            _alertLabel(t, _alert),
                            textAlign: TextAlign.end,
                            style: JcfText.small,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: JcfColors.ink400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(t.eventCalendarNote, style: JcfText.meta),
            const SizedBox(height: 14),
            JcfButton(
              key: const ValueKey('event-calendar-add'),
              label: t.eventAddToCalendar,
              loading: _adding,
              onPressed: _add,
            ),
          ],
        ),
      ),
    );
  }
}

/// The month-over-day tile (designs 8.5, 8.6).
class EventDateTile extends StatelessWidget {
  const EventDateTile({super.key, required this.date, this.width = 54});

  final DateTime date;
  final double width;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return ExcludeSemantics(
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              DateFormat.MMM(locale).format(date).toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: JcfText.meta.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: JcfColors.blue700,
              ),
            ),
            Text(
              '${date.day}',
              style: JcfText.h3.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
