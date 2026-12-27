import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../events/event_format.dart' show weekdayName;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'centre_finder_controller.dart';
import 'centre_finder_screen.dart' show centreFallbackImage;
import 'centre_models.dart';
import 'centre_services.dart';
import 'centre_sheets.dart';

/// Loads a centre's page, keeping the finder's row (and its distance) in
/// view while it does.
Widget _centrePage({
  required WidgetRef ref,
  required BuildContext context,
  required String id,
  required Widget Function(Centre centre) builder,
  Color background = JcfColors.sky25,
}) {
  final t = AppLocalizations.of(context)!;
  final async = ref.watch(centreDetailProvider(id));
  return Scaffold(
    backgroundColor: background,
    body: async.when(
      loading: () =>
          const SafeArea(child: Center(child: CircularProgressIndicator())),
      error: (_, _) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: JcfIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/centres'),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  LearningPlaceholder(
                    icon: Icons.wifi_off_rounded,
                    title: t.centreNotFound,
                    body: t.learnErrorBody,
                    actionLabel: t.learnRetry,
                    onAction: () => ref.invalidate(centreDetailProvider(id)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      data: builder,
    ),
  );
}

Widget _header(BuildContext context, String title, {String? subtitle}) {
  final t = AppLocalizations.of(context)!;
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
    child: Row(
      children: [
        JcfIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: t.back,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/centres'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: JcfText.h2)),
              if (subtitle != null) Text(subtitle, style: JcfText.meta),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Centre detail (design 14.5): when to come, how to get there and who to
/// ask. Directions, Call and Follow; the next sitting; the description and
/// a first-visit note; the leader; and the way to times, events and
/// contact.
class CentreDetailScreen extends ConsumerWidget {
  const CentreDetailScreen({super.key, required this.id, this.fromList});

  final String id;

  /// The finder's row, for the distance.
  final Centre? fromList;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _centrePage(
    ref: ref,
    context: context,
    id: id,
    background: JcfColors.white,
    builder: (c) => _body(context, ref, c),
  );

  Widget _body(BuildContext context, WidgetRef ref, Centre c) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final distance = c.distanceKm ?? fromList?.distanceKm;
    final address = [
      if (c.address.isNotEmpty) c.address,
      if (c.placeLine.isNotEmpty) c.placeLine,
    ].join(', ');
    final meta = [
      if (address.isNotEmpty) address,
      if (distance != null) t.centresKm(distanceNumber(locale, distance)),
    ].join(' · ');
    final next = c.nextSitting;

    Widget action(
      String key,
      IconData icon,
      String label,
      VoidCallback? onTap,
    ) => Expanded(
      child: JcfButton(
        key: ValueKey(key),
        label: label,
        icon: icon,
        variant: JcfButtonVariant.soft,
        onPressed: onTap,
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              RemoteImage(
                url: c.imageUrl,
                asset: centreFallbackImage,
                width: double.infinity,
                height: 200,
                semanticLabel: c.name,
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/centres'),
                  ),
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          sliver: SliverList.list(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(c.name, style: JcfText.h2),
                  ),
                  if (c.isMyCentre)
                    JcfBadge(label: t.centresMyCentre, tone: JcfTone.blue),
                  if (c.kind != 'centre')
                    JcfBadge(label: kindLabel(t, c.kind), tone: JcfTone.teal),
                ],
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(meta, style: JcfText.meta),
              ],
              if (c.kind == 'home_circle') ...[
                const SizedBox(height: 8),
                Text(t.centreHomeCircleNote, style: JcfText.small),
              ],
              const SizedBox(height: 14),
              // Wraps to a column at large text so the labels never clip.
              LayoutBuilder(
                builder: (context, box) {
                  final buttons = [
                    if (c.hasCoordinates || c.address.isNotEmpty)
                      action(
                        'centre-directions',
                        Icons.directions_outlined,
                        t.centreDirections,
                        () => showDirections(context, ref, c),
                      ),
                    if (c.phone.isNotEmpty)
                      action(
                        'centre-call',
                        Icons.call_outlined,
                        t.centreCall,
                        () => callCentre(context, ref, c),
                      ),
                    action(
                      'centre-follow',
                      c.isFollowing ? Icons.check_rounded : Icons.add_rounded,
                      c.isFollowing ? t.centreFollowing : t.centreFollow,
                      () => toggleCentreFollow(context, ref, c),
                    ),
                  ];
                  final narrow =
                      box.maxWidth / buttons.length <
                      110 * MediaQuery.textScalerOf(context).scale(1);
                  if (narrow) {
                    return Column(
                      children: [
                        for (final b in buttons)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(children: [b]),
                          ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (var i = 0; i < buttons.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        buttons[i],
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              JcfCard(
                flat: true,
                color: JcfColors.sky50,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.centreNextSitting.toUpperCase(),
                      style: JcfText.eyebrow,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next?.nextStartsAt == null
                          ? t.centreTimesEmpty
                          : t.centreNextSittingLine(
                              next!.title,
                              nextWhen(locale, next.nextStartsAt!),
                            ),
                      style: JcfText.title,
                    ),
                    TextButton(
                      key: const ValueKey('centre-all-times'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => context.push('/centres/${c.id}/times'),
                      child: Text(t.centreAllTimes, style: JcfText.link),
                    ),
                  ],
                ),
              ),
              if (c.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(c.description, style: JcfText.body),
              ],
              if (c.firstVisitNote.isNotEmpty) ...[
                const SizedBox(height: 16),
                JcfNote(
                  icon: Icons.waving_hand_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.centreFirstVisit, style: JcfText.title),
                      const SizedBox(height: 2),
                      Text(c.firstVisitNote, style: JcfText.small),
                    ],
                  ),
                ),
              ],
              if (c.wheelchairAccess || c.childrensProgramme) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (c.wheelchairAccess)
                      JcfBadge(label: t.centresWheelchair, tone: JcfTone.green),
                    if (c.childrensProgramme)
                      JcfBadge(label: t.centresChildren, tone: JcfTone.orange),
                  ],
                ),
              ],
              if (c.leaderName.isNotEmpty) ...[
                const SizedBox(height: 16),
                JcfCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: JcfColors.sky100,
                        child: Text(
                          _initials(c.leaderName),
                          style: JcfText.title.copyWith(
                            color: JcfColors.blue700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.leaderName, style: JcfText.title),
                            if (c.leaderTitle.isNotEmpty)
                              Text(c.leaderTitle, style: JcfText.meta),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              JcfCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    JcfListRow(
                      key: const ValueKey('centre-times-row'),
                      leading: const Icon(
                        Icons.schedule_rounded,
                        color: JcfColors.blue600,
                      ),
                      title: t.centreTimesTitle,
                      showChevron: true,
                      onTap: () => context.push('/centres/${c.id}/times'),
                    ),
                    JcfListRow(
                      key: const ValueKey('centre-events-row'),
                      leading: const Icon(
                        Icons.event_outlined,
                        color: JcfColors.blue600,
                      ),
                      title: t.centreEvents,
                      subtitle: t.centreEventsCount(c.upcomingEventsCount),
                      showChevron: true,
                      onTap: () => context.push('/centres/${c.id}/events'),
                    ),
                    JcfListRow(
                      key: const ValueKey('centre-contact-row'),
                      leading: const Icon(
                        Icons.contact_phone_outlined,
                        color: JcfColors.blue600,
                      ),
                      title: t.centreContactTitle,
                      showChevron: true,
                      onTap: () => context.push('/centres/${c.id}/contact'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _initials(String name) {
    final parts = name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.length > 2 ? parts[1] : parts.first;
    return (first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }
}

/// Service times (design 14.6): each weekly gathering with today's state
/// ("On now", "Next in 3 days").
class CentreTimesScreen extends ConsumerWidget {
  const CentreTimesScreen({super.key, required this.id, this.now});

  final String id;

  /// Test seam for "Next in n days".
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return _centrePage(
      ref: ref,
      context: context,
      id: id,
      builder: (c) {
        final soonest = c.nextSitting?.activityId;
        return SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(
                context,
                t.centreTimesTitle,
                subtitle: t.centreTimesSub(c.name),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    if (c.serviceTimes.isEmpty)
                      LearningPlaceholder(
                        icon: Icons.schedule_rounded,
                        title: t.centreTimesEmpty,
                        body: t.centreTimesEmptyBody,
                      ),
                    for (final s in c.serviceTimes) ...[
                      _TimeCard(
                        time: s,
                        badge: _badge(t, s, s.activityId == soonest),
                        locale: locale,
                      ),
                      const SizedBox(height: 10),
                    ],
                    // "This Sunday only: …" — a change for the next
                    // sitting, kept with that sitting by the server.
                    for (final s in c.serviceTimes)
                      if (s.noteForNext.isNotEmpty) ...[
                        JcfNote(
                          key: ValueKey('one-date-note-${s.activityId}'),
                          icon: Icons.info_outline_rounded,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: t.centreThisDayOnly(
                                    weekdayName(locale, s.weekday),
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' ${s.noteForNext}'),
                              ],
                            ),
                            style: JcfText.small.copyWith(
                              color: JcfColors.ink700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    if (c.serviceTimes.any((s) => s.nextStartsAt != null)) ...[
                      const SizedBox(height: 4),
                      JcfButton(
                        key: const ValueKey('times-add-calendar'),
                        label: _calendarLabel(t, c.serviceTimes),
                        icon: Icons.event_available_outlined,
                        variant: JcfButtonVariant.outline,
                        onPressed: () => _addToCalendar(context, ref, c),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// "Add Sundays to my calendar" when every gathering falls on one day,
  /// else "Add to my calendar" (a sheet then asks which).
  String _calendarLabel(AppLocalizations t, List<ServiceTime> times) {
    final days = {for (final s in times) s.weekday};
    return days.length == 1
        ? t.centreAddWeekdaysToCalendar(days.first.toString())
        : t.centreAddToCalendar;
  }

  Future<void> _addToCalendar(
    BuildContext context,
    WidgetRef ref,
    Centre c,
  ) async {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final messenger = ScaffoldMessenger.of(context);
    final times = [
      for (final s in c.serviceTimes)
        if (s.nextStartsAt != null) s,
    ];
    if (times.isEmpty) return;
    var picked = times.first;
    if (times.length > 1) {
      final choice = await showJcfSheet<ServiceTime>(
        context: context,
        builder: (sheet) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(t.centreCalendarPick, style: JcfText.h2),
                ),
                const SizedBox(height: 4),
                Text(t.centreCalendarPickSub, style: JcfText.small),
                const SizedBox(height: 12),
                for (final s in times)
                  JcfListRow(
                    key: ValueKey('calendar-pick-${s.activityId}'),
                    leading: const JcfIconTile(
                      icon: Icons.event_repeat_rounded,
                      size: 40,
                      rounded: true,
                    ),
                    title: s.title,
                    subtitle: t.centreEveryWeekday(
                      weekdayName(locale, s.weekday),
                      clockLabel(locale, s.time),
                    ),
                    showChevron: true,
                    onTap: () => Navigator.of(sheet).pop(s),
                  ),
              ],
            ),
          ),
        ),
      );
      if (choice == null) return;
      picked = choice;
    }
    final start = picked.nextStartsAt!.toLocal();
    final where = [
      if (c.address.isNotEmpty) c.address,
      if (c.placeLine.isNotEmpty) c.placeLine,
    ].join(', ');
    final ok = await ref
        .read(calendarAdderProvider)
        .add(
          CalendarEntry(
            title: '${picked.title} · ${c.name}',
            start: start,
            end: start.add(Duration(minutes: picked.durationMinutes)),
            allDay: false,
            location: where.isEmpty ? c.name : where,
            repeatsWeekly: true,
          ),
        );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(t.centreCalendarFailed)));
    }
  }

  (String, JcfTone) _badge(AppLocalizations t, ServiceTime s, bool soonest) {
    if (s.onNow) return (t.centreOnNow, JcfTone.green);
    final next = s.nextStartsAt?.toLocal();
    if (!soonest || next == null) return (t.centreWeekly, JcfTone.blue);
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final days = DateTime(
      next.year,
      next.month,
      next.day,
    ).difference(today).inDays;
    if (days <= 0) return (t.centreToday, JcfTone.green);
    if (days == 1) return (t.centreTomorrow, JcfTone.green);
    return (t.centreNextInDays(days), JcfTone.green);
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.time,
    required this.badge,
    required this.locale,
  });

  final ServiceTime time;
  final (String, JcfTone) badge;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final audience = switch (time.audience) {
      'members' => t.centreAudienceMembers,
      'students' => t.centreAudienceStudents,
      _ => t.centreAudienceEveryone,
    };
    return JcfCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: JcfColors.sky100,
              borderRadius: BorderRadius.circular(JcfRadii.sm),
            ),
            child: Column(
              children: [
                Text(
                  weekdayShort(locale, time.weekday).toUpperCase(),
                  style: JcfText.eyebrow.copyWith(color: JcfColors.blue700),
                ),
                Text(
                  clockLabel(locale, time.time),
                  textAlign: TextAlign.center,
                  style: JcfText.title.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time.title, style: JcfText.title),
                Text(
                  '${t.centreMinutes(time.durationMinutes)} · $audience',
                  style: JcfText.meta,
                ),
                const SizedBox(height: 6),
                JcfBadge(label: badge.$1, tone: badge.$2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centre contact information (design 14.7): only what the centre has
/// filled in. Group links are for signed-in members (D-48).
class CentreContactScreen extends ConsumerWidget {
  const CentreContactScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return _centrePage(
      ref: ref,
      context: context,
      id: id,
      builder: (c) {
        final launcher = ref.read(centreLauncherProvider);
        final messenger = ScaffoldMessenger.of(context);
        void failed() =>
            messenger.showSnackBar(SnackBar(content: Text(t.centreOpenFailed)));
        final address = [
          if (c.address.isNotEmpty) c.address,
          if (c.placeLine.isNotEmpty) c.placeLine,
          if (c.country.isNotEmpty) c.country,
        ].join(', ');
        final rows = <Widget>[
          if (c.phone.isNotEmpty)
            _ContactRow(
              icon: Icons.call_outlined,
              label: t.centrePhone,
              value: c.phone,
              actionLabel: t.centreCall,
              actionKey: 'contact-call',
              onAction: () => callCentre(context, ref, c),
            ),
          if (c.email.isNotEmpty)
            _ContactRow(
              icon: Icons.mail_outline_rounded,
              label: t.centreEmail,
              value: c.email,
              actionLabel: t.centreEmail,
              actionKey: 'contact-email',
              onAction: () async {
                if (!await launcher.email(c.email)) failed();
              },
            ),
          if (address.isNotEmpty)
            _ContactRow(
              icon: Icons.place_outlined,
              label: t.centreAddress,
              value: address,
              note: c.directionsNote,
              actionLabel: t.centreCopyAddress,
              actionKey: 'contact-copy',
              onAction: () async {
                await launcher.copy(address);
                messenger.showSnackBar(
                  SnackBar(content: Text(t.centreAddressCopied)),
                );
              },
            ),
        ];
        final office = c.office;
        return SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, t.centreContactTitle, subtitle: c.name),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    if (rows.isEmpty)
                      Text(t.centreNoContact, style: JcfText.body)
                    else
                      JcfCard(
                        flat: true,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            for (var i = 0; i < rows.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              rows[i],
                            ],
                          ],
                        ),
                      ),
                    if (c.whatsappLink.isNotEmpty ||
                        c.telegramLink.isNotEmpty ||
                        c.hasGroupLinks) ...[
                      const SizedBox(height: 18),
                      Text(
                        t.centreGroups.toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          color: JcfColors.ink500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (c.whatsappLink.isEmpty && c.telegramLink.isEmpty)
                        Text(t.centreGroupsSignIn, style: JcfText.small)
                      else ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (key, label, url) in [
                              ('whatsapp', t.centreWhatsapp, c.whatsappLink),
                              ('telegram', t.centreTelegram, c.telegramLink),
                            ])
                              if (isSafeGroupLink(url))
                                JcfButton(
                                  key: ValueKey('group-$key'),
                                  label: label,
                                  icon: Icons.groups_outlined,
                                  variant: JcfButtonVariant.outline,
                                  expand: false,
                                  onPressed: () async {
                                    if (!await launcher.openLink(url)) {
                                      failed();
                                    }
                                  },
                                ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(t.centreGroupsNote, style: JcfText.meta),
                      ],
                    ],
                    if (office != null) ...[
                      const SizedBox(height: 18),
                      JcfNote(
                        icon: Icons.schedule_rounded,
                        child: Text(
                          '${t.centreOfficeHours(office.days.map((d) => weekdayShort(locale, d)).join(', '), clockLabel(locale, office.opens), clockLabel(locale, office.closes))} ${t.centreOfficeOutside}',
                          style: JcfText.small,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.actionLabel,
    required this.actionKey,
    required this.onAction,
    this.note = '',
  });

  final IconData icon;
  final String label;
  final String value;
  final String note;
  final String actionLabel;
  final String actionKey;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Icon(icon, color: JcfColors.blue600, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: JcfText.meta),
                SelectableText(
                  value,
                  style: JcfText.body.copyWith(
                    color: JcfColors.ink900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(note, style: JcfText.small),
                ],
              ],
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: TextButton(
            key: ValueKey(actionKey),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onAction,
            child: Text(
              actionLabel,
              textAlign: TextAlign.end,
              style: JcfText.link,
            ),
          ),
        ),
      ],
    ),
  );
}
