import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'program_widgets.dart';
import 'programs_repository.dart';
import 'registration_widgets.dart';
import 'registration_wizard_models.dart';

/// `/programs/<slug>/schedule`.
String programScheduleRoute(String slug) => '/programs/$slug/schedule';

/// The schedule screen's route, under the programme's.
GoRoute programScheduleChildRoute() => GoRoute(
  path: 'schedule',
  builder: (_, state) =>
      ProgramScheduleScreen(slug: state.pathParameters['slug']!),
);

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// "Sat, Dec 6" in the reader's language.
String scheduleDayLabel(BuildContext context, DateTime day) =>
    DateFormat.MMMEd(_locale(context)).format(day);

/// "07:00" from the server as the reader's clock ("7:00 AM").
String scheduleTime(BuildContext context, String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length < 2) return hhmm;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return hhmm;
  return DateFormat.jm(_locale(context)).format(DateTime(2000, 1, 1, h, m));
}

/// The programme schedule (7.7): a tab per day, then each session with its
/// time, title, who leads it and where.
class ProgramScheduleScreen extends ConsumerStatefulWidget {
  const ProgramScheduleScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProgramScheduleScreen> createState() =>
      _ProgramScheduleScreenState();
}

class _ProgramScheduleScreenState extends ConsumerState<ProgramScheduleScreen> {
  int _day = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final schedule = ref.watch(programScheduleProvider(widget.slug));
    return RegistrationPage(
      title: t.progScheduleTitle,
      body: schedule.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: registrationPagePadding(context),
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.progScheduleError,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () =>
                  ref.invalidate(programScheduleProvider(widget.slug)),
            ),
          ],
        ),
        data: (days) {
          if (days.isEmpty) {
            return ListView(
              padding: registrationPagePadding(context),
              children: [
                LearningPlaceholder(
                  icon: Icons.event_note_rounded,
                  title: t.progScheduleEmpty,
                  body: '',
                ),
              ],
            );
          }
          final index = _day.clamp(0, days.length - 1);
          return ListView(
            padding: registrationPagePadding(context),
            children: [
              if (days.length > 1)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < days.length; i++)
                      JcfChip(
                        key: ValueKey('schedule-day-$i'),
                        label: scheduleDayLabel(context, days[i].date),
                        selected: i == index,
                        onTap: () => setState(() => _day = i),
                      ),
                  ],
                )
              else
                Semantics(
                  header: true,
                  child: Text(
                    scheduleDayLabel(context, days.first.date),
                    style: JcfText.h3,
                  ),
                ),
              const SizedBox(height: 12),
              for (final s in days[index].sessions)
                ScheduleSessionRow(session: s),
            ],
          );
        },
      ),
    );
  }
}

/// One session: time, a dot on the line, title and "With … · where".
class ScheduleSessionRow extends StatelessWidget {
  const ScheduleSessionRow({super.key, required this.session});

  final ScheduleSession session;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final start = scheduleTime(context, session.startTime);
    final time = session.endTime == null
        ? start
        : t.progScheduleTimeRange(
            start,
            scheduleTime(context, session.endTime!),
          );
    final meta = [
      if (session.leader.isNotEmpty) t.progScheduleWith(session.leader),
      if (session.location.isNotEmpty) session.location,
    ].join(' · ');
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Semantics(
      label: [time, session.title, if (meta.isNotEmpty) meta].join('. '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64 * (scale > 1.3 ? 1.4 : 1),
              child: Text(
                start,
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.ink900,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsetsDirectional.only(top: 5, end: 10, start: 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: JcfColors.blue600,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: 9, height: 9),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.title,
                    style: JcfText.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: JcfColors.ink900,
                    ),
                  ),
                  if (session.endTime != null) Text(time, style: JcfText.meta),
                  if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The schedule teaser on the programme page (7.6): the first day's first
/// sessions and "See the full schedule".
class ProgramSchedulePreview extends ConsumerWidget {
  const ProgramSchedulePreview({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final days = ref.watch(programScheduleProvider(slug)).value;
    if (days == null || days.isEmpty) return const SizedBox.shrink();
    final first = days.first;
    return Column(
      key: const ValueKey('program-schedule-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(t.progScheduleTitle, style: JcfText.h3),
        ),
        const SizedBox(height: 4),
        Text(scheduleDayLabel(context, first.date), style: JcfText.meta),
        const SizedBox(height: 8),
        for (final s in first.sessions.take(3)) ScheduleSessionRow(session: s),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ProgramTextLink(
            key: const ValueKey('program-schedule-see-all'),
            label: t.progScheduleSeeAll,
            onTap: () => context.push(programScheduleRoute(slug)),
          ),
        ),
      ],
    );
  }
}
