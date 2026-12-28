import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../activities/activities_controller.dart';
import '../activities/activities_repository.dart';
import '../activities/activity_models.dart';
import '../activities/activity_widgets.dart';
import '../auth/auth_controller.dart';
import '../programs/registration_services.dart' show directionsLauncherProvider;
import 'add_to_calendar_sheet.dart';
import 'event_format.dart';
import 'event_reminder_sheet.dart';
import 'event_reminders.dart';
import 'event_services.dart';

/// Event detail (design 8.3), a full page at `/activities/:id`.
///
/// Opens at once from the row the list already holds ([initial]) and
/// refreshes from `activities/<id>/`, which adds what a row may lack —
/// the joining link once registered, say. A repeating event stays on the
/// occurrence that was opened ([on]).
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.activityId,
    this.initial,
    this.on,
  });

  /// The event's id in the JIVA API.
  final String activityId;
  final Activity? initial;
  final DateTime? on;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  Activity? _activity;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _activity = widget.initial;
    ref.read(eventRemindersProvider.notifier).ensureLoaded();
    _load();
  }

  Future<void> _load() async {
    final on = widget.on ?? widget.initial?.localDay;
    try {
      final repository = ref.read(activitiesRepositoryProvider);
      var fresh = await repository.detail(widget.activityId, on: on);
      // Saved is the reader's own: JIVA keeps it apart from the event.
      if (ref.read(isLoggedInProvider)) {
        fresh = fresh.copyWith(
          saved: await repository.savedState(widget.activityId),
        );
      }
      if (!mounted) return;
      setState(() {
        _activity = fresh;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      if (_activity == null) setState(() => _failed = true);
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  bool _requireSignIn() {
    if (!ref.read(isLoggedInProvider)) {
      context.push('/login');
      return true;
    }
    return false;
  }

  void _update(Activity updated) {
    setState(() => _activity = updated);
    ref.read(activitiesControllerProvider.notifier).patch(updated);
  }

  Future<void> _toggleSave(Activity activity) async {
    if (_requireSignIn()) return;
    final t = AppLocalizations.of(context)!;
    _update(activity.copyWith(saved: !activity.saved));
    try {
      final saved = await ref
          .read(activitiesRepositoryProvider)
          .setSaved(activity.id, saved: !activity.saved);
      if (!mounted) return;
      _update(_activity!.copyWith(saved: saved));
      _snack(saved ? t.activitiesSavedSnack : t.activitiesUnsavedSnack);
    } catch (_) {
      if (!mounted) return;
      _update(_activity!.copyWith(saved: activity.saved));
      _snack(t.genericError);
    }
  }

  /// Not optimistic: whether a tap becomes a seat or a waitlist place is
  /// the server's to decide.
  Future<void> _register(Activity activity) async {
    final t = AppLocalizations.of(context)!;
    if (activity.registration.state == RegistrationState.external) {
      await ref
          .read(eventLinkOpenerProvider)
          .open(activity.registration.externalUrl);
      return;
    }
    if (_requireSignIn()) return;
    final mine = activity.registration.mine;
    final cancelling =
        mine != MyRegistration.none && mine != MyRegistration.cancelled;
    setState(() => _busy = true);
    try {
      final info = await ref
          .read(activitiesRepositoryProvider)
          .register(activity.id, cancel: cancelling);
      if (!mounted) return;
      _update(_activity!.copyWith(registration: info));
      _snack(switch (info.mine) {
        MyRegistration.registered => t.activitiesRegistrationConfirmed(
          activity.title,
        ),
        MyRegistration.waitlisted => t.activitiesWaitlistConfirmed(
          activity.title,
        ),
        _ => t.activitiesPlaceReleased,
      });
      // A place may unlock the joining link.
      _load();
    } catch (_) {
      if (mounted) _snack(t.activitiesRegistrationFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _directions(Activity activity) async {
    final t = AppLocalizations.of(context)!;
    final centre = activity.centre;
    final query = [
      if (activity.venue.isNotEmpty) activity.venue,
      if (centre != null) ...[centre.name, centre.address],
      if (activity.city.isNotEmpty) activity.city,
    ].where((s) => s.isNotEmpty).join(', ');
    final ok = await ref
        .read(directionsLauncherProvider)
        .open(
          latitude: centre?.latitude,
          longitude: centre?.longitude,
          query: query.isEmpty ? activity.locationLine : query,
        );
    if (!ok && mounted) _snack(t.genericError);
  }

  Future<void> _join(Activity activity) async {
    final t = AppLocalizations.of(context)!;
    final ok = await ref
        .read(eventLinkOpenerProvider)
        .open(activity.onlineJoin.url);
    if (!ok && mounted) _snack(t.genericError);
  }

  Future<void> _share(Activity activity) async {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final lines = [
      activity.title,
      '${DateFormat('EEEE d MMMM', locale).format(activity.startsAt)} · '
          '${timeLine(t, locale, activity)}',
      if (activity.isRecurring) recurrenceText(t, locale, activity),
      if (activity.centre != null)
        activity.centre!.name
      else if (activity.locationLine.isNotEmpty)
        activity.locationLine,
      if (activity.summary.isNotEmpty) activity.summary,
    ];
    await ref.read(eventSharerProvider).share(lines.join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final activity = _activity;
    if (activity == null) {
      return Scaffold(
        backgroundColor: JcfColors.white,
        appBar: AppBar(
          backgroundColor: JcfColors.white,
          leading: BackButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/activities'),
          ),
        ),
        body: _failed
            ? ActivityPlaceholder(
                icon: Icons.event_busy_rounded,
                title: t.eventDetailNotFound,
                body: t.activitiesLoadFailedBody,
                actionLabel: t.activitiesRetry,
                onAction: () {
                  setState(() => _failed = false);
                  _load();
                },
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    return _page(t, activity);
  }

  Widget _page(AppLocalizations t, Activity activity) {
    final locale = Localizations.localeOf(context).toString();
    final reminderOn = ref.watch(
      eventRemindersProvider.select((s) => s.isOn(activity.id)),
    );
    final repeats = recurrenceText(t, locale, activity);
    final registration = activity.registration;
    final cta = registrationCta(t, locale, activity);
    final mine = registration.mine;
    final centre = activity.centre;
    final leaderName = centre?.leaderName.isNotEmpty == true
        ? centre!.leaderName
        : activity.facilitator?.displayName ?? '';
    final leaderRole = centre?.leaderName.isNotEmpty == true
        ? (centre!.leaderTitle.isEmpty
              ? t.eventDetailLeader
              : centre.leaderTitle)
        : activity.facilitator?.role ?? '';
    final inPerson = activity.format != ActivityFormat.online;
    final placeTitle = centre?.name.isNotEmpty == true
        ? centre!.name
        : activity.venue.isNotEmpty
        ? activity.venue
        : activity.locationLine;
    final placeSubtitle = [
      if (centre != null && activity.venue.isNotEmpty) activity.venue,
      if (centre != null && centre.location.isNotEmpty) centre.location,
      if (centre == null && activity.city.isNotEmpty) activity.city,
      if (activity.format == ActivityFormat.hybrid) t.eventDetailAlsoOnline,
    ].join(' · ');
    final audience = activity.audience;

    return Scaffold(
      backgroundColor: JcfColors.white,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _hero(t, activity)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  sliver: SliverList.list(
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          JcfBadge(
                            key: const ValueKey('event-category-badge'),
                            label: activity.category.longLabel(t),
                            tone: activity.category.tone,
                          ),
                          if (audience == 'members')
                            JcfBadge(
                              label: t.chipMembers,
                              tone: JcfTone.purple,
                            ),
                          if (audience == 'students')
                            JcfBadge(
                              label: t.chipStudents,
                              tone: JcfTone.purple,
                            ),
                          if (activity.isLiveNow)
                            JcfBadge(
                              label: t.statusLive,
                              tone: JcfTone.live,
                              dot: true,
                            ),
                          if (activity.cancelled)
                            JcfBadge(
                              label: t.activitiesCancelled,
                              tone: JcfTone.rose,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Semantics(
                        header: true,
                        child: Text(activity.title, style: JcfText.h2),
                      ),
                      const SizedBox(height: 14),
                      JcfCard(
                        flat: true,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _infoRow(
                              key: const ValueKey('event-detail-when'),
                              icon: Icons.event_rounded,
                              tone: JcfTone.blue,
                              title: DateFormat(
                                'EEEE d MMMM',
                                locale,
                              ).format(activity.startsAt),
                              lines: [
                                timeLine(t, locale, activity),
                                if (repeats.isNotEmpty) repeats,
                              ],
                            ),
                            if (inPerson && placeTitle.isNotEmpty) ...[
                              const Divider(
                                height: 1,
                                indent: 64,
                                color: JcfColors.line,
                              ),
                              _infoRow(
                                key: const ValueKey('event-detail-where'),
                                icon: Icons.place_rounded,
                                tone: JcfTone.teal,
                                title: placeTitle,
                                lines: [
                                  if (placeSubtitle.isNotEmpty) placeSubtitle,
                                ],
                                trailing: TextButton(
                                  key: const ValueKey('event-detail-map'),
                                  onPressed: () => _directions(activity),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(
                                      JcfSpacing.minTap,
                                      JcfSpacing.minTap,
                                    ),
                                  ),
                                  child: Text(
                                    t.eventDetailMap,
                                    semanticsLabel: t.eventDetailDirections,
                                  ),
                                ),
                              ),
                            ],
                            if (activity.isOnline) ...[
                              const Divider(
                                height: 1,
                                indent: 64,
                                color: JcfColors.line,
                              ),
                              _infoRow(
                                key: const ValueKey('event-detail-online'),
                                icon: Icons.videocam_rounded,
                                tone: JcfTone.blue,
                                title: activity.onlineJoin.platform.isNotEmpty
                                    ? activity.onlineJoin.platform
                                    : activity.onlinePlatform,
                                lines: [_joinLine(t, activity)],
                              ),
                            ],
                            if (leaderName.isNotEmpty) ...[
                              const Divider(
                                height: 1,
                                indent: 64,
                                color: JcfColors.line,
                              ),
                              _infoRow(
                                key: const ValueKey('event-detail-leader'),
                                icon: Icons.person_rounded,
                                tone: JcfTone.purple,
                                title: leaderName,
                                lines: [if (leaderRole.isNotEmpty) leaderRole],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (registration.required_) ...[
                        const SizedBox(height: 12),
                        if (registration.seatsLeft != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              t.activitiesSeatsLeft(registration.seatsLeft!),
                              style: JcfText.meta,
                            ),
                          ),
                        JcfButton(
                          key: const ValueKey('event-detail-register'),
                          label: cta.label,
                          loading: _busy,
                          variant: cta.destructive
                              ? JcfButtonVariant.danger
                              : JcfButtonVariant.outline,
                          onPressed: cta.enabled
                              ? () => _register(activity)
                              : null,
                        ),
                      ],
                      if (activity.onlineJoin.available) ...[
                        const SizedBox(height: 12),
                        JcfButton(
                          key: const ValueKey('event-detail-join'),
                          label: t.eventDetailJoinOnline,
                          icon: Icons.videocam_rounded,
                          variant: JcfButtonVariant.soft,
                          onPressed: () => _join(activity),
                        ),
                      ],
                      // The session page: RSVP, questions, attendance and
                      // the recording (design 10.2). Still the old API,
                      // keyed by its own ids: hidden for JIVA's events
                      // until sessions move (D-347).
                      if (activity.isOnline &&
                          int.tryParse(activity.id) != null) ...[
                        const SizedBox(height: 8),
                        JcfButton(
                          key: const ValueKey('event-detail-session'),
                          label: t.qaOpenSessionPage,
                          icon: Icons.forum_rounded,
                          variant: JcfButtonVariant.ghost,
                          onPressed: () =>
                              context.push('/sessions/${activity.id}'),
                        ),
                      ],
                      if (activity.rescheduledNote.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        JcfNote(
                          tone: JcfTone.orange,
                          icon: Icons.update_rounded,
                          child: Text(
                            '${t.activitiesRescheduled} · '
                            '${activity.rescheduledNote}',
                          ),
                        ),
                      ],
                      if (mine == MyRegistration.registered ||
                          mine == MyRegistration.waitlisted) ...[
                        const SizedBox(height: 12),
                        JcfNote(
                          tone: JcfTone.green,
                          icon: Icons.check_circle_rounded,
                          child: Text(
                            mine == MyRegistration.registered
                                ? t.activitiesRegistered
                                : t.activitiesWaitlisted,
                          ),
                        ),
                      ],
                      if (activity.summary.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          activity.summary,
                          style: JcfText.body.copyWith(color: JcfColors.ink700),
                        ),
                      ],
                      if (centre != null) ...[
                        const SizedBox(height: 8),
                        JcfListRow(
                          key: const ValueKey('event-detail-centre-events'),
                          title: t.eventDetailMoreAtCentre(centre.name),
                          leading: const Icon(
                            Icons.groups_rounded,
                            color: JcfColors.blue600,
                          ),
                          showChevron: true,
                          onTap: () =>
                              context.push('/centres/${centre.id}/events'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          _footer(t, activity, reminderOn),
        ],
      ),
    );
  }

  String _joinLine(AppLocalizations t, Activity activity) =>
      switch (activity.onlineJoin.reason) {
        '' => t.eventDetailJoinReady,
        'register' => t.eventDetailJoinRegister,
        'sign_in' => t.eventDetailJoinSignIn,
        _ => t.eventDetailJoinLater,
      };

  Widget _hero(AppLocalizations t, Activity activity) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 220 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(
            url: activity.imageUrl,
            asset: activityAsset(activity.imageKey, activity.activityType),
            width: double.infinity,
            height: 220 + top,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66060E4A), Color(0x00060E4A)],
                stops: [0, 0.45],
              ),
            ),
          ),
          PositionedDirectional(
            top: top + 8,
            start: 12,
            end: 12,
            child: Row(
              children: [
                JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/activities'),
                ),
                const Spacer(),
                if (ActivitiesRepository.canSave) ...[
                  Semantics(
                    toggled: activity.saved,
                    child: JcfIconButton(
                      key: const ValueKey('event-detail-save'),
                      icon: activity.saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: activity.saved ? t.savedLabel2 : t.saveForLater,
                      onPressed: () => _toggleSave(activity),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                JcfIconButton(
                  key: const ValueKey('event-detail-share'),
                  icon: Icons.ios_share_rounded,
                  tooltip: t.shareLabel,
                  onPressed: () => _share(activity),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required Key key,
    required IconData icon,
    required JcfTone tone,
    required String title,
    required List<String> lines,
    Widget? trailing,
  }) => ConstrainedBox(
    key: key,
    constraints: const BoxConstraints(minHeight: 56),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
      child: Row(
        children: [
          JcfIconTile(icon: icon, tone: tone, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: JcfColors.ink900,
                  ),
                ),
                for (final line in lines) Text(line, style: JcfText.meta),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );

  Widget _footer(AppLocalizations t, Activity activity, bool reminderOn) =>
      Container(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          10 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: const BoxDecoration(
          color: JcfColors.white,
          border: Border(top: BorderSide(color: JcfColors.sky100)),
        ),
        child: Row(
          children: [
            Expanded(
              child: JcfButton(
                key: const ValueKey('event-detail-calendar'),
                label: t.eventAddToCalendar,
                variant: JcfButtonVariant.soft,
                onPressed: activity.cancelled
                    ? null
                    : () => AddToCalendarSheet.show(context, activity),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: JcfButton(
                key: const ValueKey('event-detail-remind'),
                label: reminderOn
                    ? t.eventDetailReminderOn
                    : t.eventDetailRemindMe,
                icon: reminderOn
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                onPressed: activity.cancelled
                    ? null
                    : () => EventReminderSheet.show(context, activity),
              ),
            ),
          ],
        ),
      );
}
