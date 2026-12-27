import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../activities/activities_repository.dart';
import '../activities/activity_models.dart';
import '../activities/activity_widgets.dart';
import 'add_to_calendar_sheet.dart' show EventDateTile;
import 'event_format.dart';
import '../centres/centre_follow_card.dart';

/// A centre's page of events (`GET centres/<id>/events/`).
final centreEventsProvider = FutureProvider.autoDispose
    .family<CentreEvents, String>(
      (ref, id) => ref.watch(activitiesRepositoryProvider).centreEvents(id),
    );

/// Opens an event the way the schedule does: a programme's page for a
/// programme entry, the event page otherwise.
void openEvent(BuildContext context, Activity activity) {
  if (activity.isProgrammeEntry &&
      activity.destination.programSlug.isNotEmpty) {
    context.push('/programs/${activity.destination.programSlug}');
    return;
  }
  if (activity.destination.type == 'live') {
    context.push('/live/${activity.destination.eventId}');
    return;
  }
  final day = activity.localDay;
  context.push(
    '/activities/${activity.id}?on=${ActivityQuery.dayParam(day)}',
    extra: activity,
  );
}

/// Centre events (design 8.6, 14.10): the centre's regular gatherings
/// ("Every week") and one-off events ("Coming up"), with "Follow this
/// centre". Reached from an event's centre row and the centre's page.
class CentreEventsScreen extends ConsumerWidget {
  const CentreEventsScreen({super.key, required this.centreId});

  final String centreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(centreEventsProvider(centreId));
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: async.when(
        loading: () => Column(
          children: [
            _Header(centre: null, isMine: false, t: t),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
        error: (_, _) => Column(
          children: [
            _Header(centre: null, isMine: false, t: t),
            Expanded(
              child: ActivityPlaceholder(
                icon: Icons.wifi_off_rounded,
                title: t.activitiesLoadFailed,
                body: t.activitiesLoadFailedBody,
                actionLabel: t.activitiesRetry,
                onAction: () => ref.invalidate(centreEventsProvider(centreId)),
              ),
            ),
          ],
        ),
        data: (data) => _body(context, t, data),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations t, CentreEvents data) {
    final locale = Localizations.localeOf(context).toString();
    final empty = data.weekly.isEmpty && data.upcoming.isEmpty;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Header(centre: data.centre, isMine: data.isMyCentre, t: t),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          sliver: SliverList.list(
            children: [
              if (empty)
                ActivityPlaceholder(
                  icon: Icons.event_available_rounded,
                  title: t.centreEventsEmpty,
                  body: t.centreEventsEmptyBody,
                ),
              if (data.weekly.isNotEmpty) ...[
                _eyebrow(t.centreEventsEveryWeek),
                for (final activity in data.weekly)
                  _row(
                    context,
                    key: ValueKey('centre-weekly-${activity.id}'),
                    leading: JcfIconTile(
                      icon: Icons.repeat_rounded,
                      tone: JcfTone.teal,
                      size: 44,
                      rounded: true,
                    ),
                    title: activity.title,
                    meta: [
                      recurrenceText(t, locale, activity),
                      if (!activity.allDay) timeLine(t, locale, activity),
                    ].where((s) => s.isNotEmpty).join(' · '),
                    activity: activity,
                  ),
              ],
              if (data.upcoming.isNotEmpty) ...[
                const SizedBox(height: 8),
                _eyebrow(t.centreEventsComingUp),
                for (final activity in data.upcoming)
                  _row(
                    context,
                    key: ValueKey('centre-upcoming-${activity.rowKey}'),
                    leading: EventDateTile(date: activity.startsAt, width: 50),
                    title: activity.title,
                    meta: [
                      timeLine(t, locale, activity),
                      _audience(t, activity.audience),
                    ].join(' · '),
                    activity: activity,
                  ),
              ],
              // 14.10: follow the centre from its page of events.
              const SizedBox(height: 12),
              CentreFollowCard(centreId: centreId),
            ],
          ),
        ),
      ],
    );
  }

  static String _audience(AppLocalizations t, String audience) =>
      switch (audience) {
        'members' => t.chipMembers,
        'students' => t.chipStudents,
        _ => t.centreEventsOpenToAll,
      };

  Widget _eyebrow(String text) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
      ),
    ),
  );

  Widget _row(
    BuildContext context, {
    required Key key,
    required Widget leading,
    required String title,
    required String meta,
    required Activity activity,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: JcfCard(
      key: key,
      padding: const EdgeInsets.all(12),
      onTap: () => openEvent(context, activity),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: JcfText.title),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(meta, style: JcfText.meta),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.centre, required this.isMine, required this.t});

  final EventCentre? centre;
  final bool isMine;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final c = centre;
    final line = c == null
        ? ''
        : [
            [c.address, c.location].where((s) => s.isNotEmpty).join(', '),
            if (c.leaderName.isNotEmpty) t.centreEventsLeader(c.leaderName),
          ].where((s) => s.isNotEmpty).join(' · ');
    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 8, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [JcfColors.cosmic900, JcfColors.cosmic600],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JcfIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: t.back,
            onDark: true,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/activities'),
          ),
          const SizedBox(height: 8),
          if (c != null) ...[
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    c.name,
                    style: JcfText.h1.copyWith(color: Colors.white),
                  ),
                ),
                if (isMine)
                  JcfBadge(
                    key: const ValueKey('centre-my-centre'),
                    label: t.eventsChipMyCentre,
                    tone: JcfTone.dark,
                  ),
              ],
            ),
            if (line.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                line,
                style: JcfText.small.copyWith(color: const Color(0xFFDCE6FF)),
              ),
            ],
          ] else
            const SizedBox(height: 28),
        ],
      ),
    );
  }
}
