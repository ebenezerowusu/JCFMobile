import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import '../payments/payment_format.dart';
import 'live_catalog.dart';
import 'live_hub_screen.dart' show UpcomingStreamRow;
import 'live_models.dart';
import 'live_widgets.dart';
import 'stream_reminder_sheet.dart';

/// The parts of the player page below the video that change with the
/// stream's state: the stream detail before the join window (9.2), the
/// waiting room's tips (9.14) and the warm close when it ends (9.9).

/// Adds a stream to the phone's calendar (shared by 9.2 and 9.6).
Future<void> addStreamToCalendar(
  BuildContext context,
  WidgetRef ref,
  LiveEventDetail event,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final added = await ref
      .read(calendarAdderProvider)
      .add(
        CalendarEntry(
          title: event.title,
          start: event.startsAt,
          end: event.endsAt,
          allDay: false,
          location: event.venue.isEmpty ? t.onlineLabel : event.venue,
          notes: [
            if (event.shortDescription.isNotEmpty) event.shortDescription,
            if (event.canonicalUrl.isNotEmpty) event.canonicalUrl,
          ].join('\n\n'),
          url: event.canonicalUrl,
          alert: const Duration(minutes: 15),
        ),
      );
  if (added) return;
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t.regCalendarFailed)));
}

/// The facilitator row: an approved portrait or initials, never a stock
/// face on a real person's name.
class LiveFacilitatorRow extends StatelessWidget {
  const LiveFacilitatorRow({super.key, required this.facilitator});

  final LiveFacilitator facilitator;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      flat: true,
      padding: const EdgeInsets.all(12),
      borderColor: JcfColors.line,
      child: Row(
        children: [
          if (facilitator.avatarUrl.isNotEmpty)
            ClipOval(
              child: RemoteImage(
                url: facilitator.avatarUrl,
                asset: '$liveAssets/live_now_player_facilitator_fallback.webp',
                width: 44,
                height: 44,
              ),
            )
          else
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [JcfColors.green, JcfColors.teal],
                ),
              ),
              child: Text(
                facilitator.initials,
                style: JcfText.title.copyWith(color: Colors.white),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(facilitator.displayName, style: JcfText.title),
                if (facilitator.role.isNotEmpty)
                  Text(facilitator.role, style: JcfText.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Before the join window (design 9.2): who and when, what it is about,
/// "Add to calendar" and "Remind me". The video area above counts down.
class StreamDetailBody extends ConsumerWidget {
  const StreamDetailBody({super.key, required this.event});

  final LiveEventDetail event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = ref.watch(eventClockProvider)();
    final reminderOn = ref.watch(eventRemindersProvider).isOn('${event.id}');
    final time = DateFormat.jm(locale);
    final when = [
      liveDayHeader(t, locale, event.startsAt, now),
      '${time.format(event.startsAt)} – ${time.format(event.endsAt)}',
      if (event.facilitator case final f?) t.withFacilitator(f.displayName),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: const ValueKey('stream-detail'),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  JcfBadge(label: t.onlineLabel, tone: JcfTone.blue),
                  LiveAccessBadge(tier: event.access.requiredTier),
                ],
              ),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(event.title, style: JcfText.h2),
              ),
              const SizedBox(height: 6),
              Text(when, style: JcfText.small),
              if (event.facilitator case final f?) ...[
                const SizedBox(height: 12),
                LiveFacilitatorRow(facilitator: f),
              ],
              if (event.fullDescription.isNotEmpty) ...[
                const SizedBox(height: 12),
                SelectableText(
                  event.fullDescription,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
                final stacked = (constraints.maxWidth - 10) / 2 < 150 * scale;
                final calendar = JcfButton(
                  key: const ValueKey('stream-detail-calendar'),
                  label: t.eventAddToCalendar,
                  variant: JcfButtonVariant.soft,
                  onPressed: () => addStreamToCalendar(context, ref, event),
                );
                final remind = JcfButton(
                  key: const ValueKey('stream-detail-remind'),
                  label: reminderOn
                      ? t.eventDetailReminderOn
                      : t.eventDetailRemindMe,
                  icon: reminderOn
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  onPressed: () => StreamReminderSheet.show(
                    context,
                    StreamReminderTarget.fromEvent(event),
                  ),
                );
                if (stacked) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [remind, const SizedBox(height: 8), calendar],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: calendar),
                    const SizedBox(width: 10),
                    Expanded(child: remind),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// The waiting room's "While you wait" (design 9.14): the stream opens by
/// itself; chat is already open.
class WaitingRoomTips extends StatelessWidget {
  const WaitingRoomTips({super.key, required this.onOpenChat});

  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    Widget tip(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: JcfColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: JcfText.small.copyWith(color: JcfColors.white),
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const ValueKey('waiting-room-tips'),
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [JcfColors.cosmic900, JcfColors.cosmic800],
        ),
        borderRadius: BorderRadius.circular(JcfRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.liveOpensBySelf,
            style: JcfText.small.copyWith(color: JcfColors.sky200),
          ),
          const SizedBox(height: 10),
          Text(
            t.liveWhileYouWait.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.gold50),
          ),
          tip(Icons.headphones_rounded, t.liveTipHeadphones),
          tip(Icons.self_improvement_rounded, t.liveTipQuiet),
          tip(Icons.chat_bubble_outline_rounded, t.liveTipChat),
          const SizedBox(height: 10),
          JcfButton(
            key: const ValueKey('waiting-room-open-chat'),
            label: t.liveOpenChat,
            variant: JcfButtonVariant.white,
            size: JcfButtonSize.small,
            expand: false,
            onPressed: onOpenChat,
          ),
        ],
      ),
    );
  }
}

/// When a stream ends (design 9.9): a warm close, not a dead player —
/// what the reader watched, when the replay will be ready, giving, and
/// what is next.
class StreamEndedView extends ConsumerWidget {
  const StreamEndedView({
    super.key,
    required this.event,
    required this.watched,
    required this.onGive,
    required this.onRefresh,
  });

  final LiveEventDetail event;

  /// How long this screen played the stream (zero when opened afterwards).
  final Duration watched;
  final VoidCallback onGive;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = ref.watch(eventClockProvider)();
    final hub = ref.watch(liveHubProvider).asData?.value;
    final next = hub?.upcoming.where((c) => c.id != event.id).firstOrNull;
    final giving = event.giving;
    final stats = <(String, String)>[
      if (watched.inMinutes >= 1)
        (t.liveMinutes(watched.inMinutes), t.liveStatWatched),
      if (event.joinedCount > 0)
        (
          NumberFormat.compact(locale: locale).format(event.joinedCount),
          t.liveStatJoined,
        ),
      if ((giving?.sessionTotal ?? 0) > 0)
        (
          giving!.sessionTotal >= 10000
              ? NumberFormat.compactCurrency(
                  locale: locale,
                  symbol: '${giving.currency} ',
                ).format(giving.sessionTotal)
              : formatMoney(context, giving.currency, giving.sessionTotal),
          t.liveStatGiven,
        ),
    ];
    final processing = event.status == LiveStatus.replayProcessing;

    return ListView(
      key: const ValueKey('stream-ended'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Semantics(
          header: true,
          child: Text(event.title, style: JcfText.h3.copyWith(fontSize: 18)),
        ),
        if (stats.isNotEmpty) ...[
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
              final perRow =
                  (constraints.maxWidth - 16) / stats.length < 90 * scale
                  ? 1
                  : stats.length;
              final width = (constraints.maxWidth - 8 * (perRow - 1)) / perRow;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (value, label) in stats)
                    SizedBox(
                      width: width,
                      child: MergeSemantics(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: JcfColors.sky50,
                            borderRadius: BorderRadius.circular(JcfRadii.md),
                          ),
                          child: Column(
                            children: [
                              Text(
                                value,
                                textAlign: TextAlign.center,
                                style: JcfText.h3,
                              ),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: JcfText.meta,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 12),
        JcfCard(
          key: const ValueKey('stream-ended-replay'),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              JcfIconTile(
                icon: processing
                    ? Icons.hourglass_top_rounded
                    : Icons.video_library_outlined,
                tone: processing ? JcfTone.orange : JcfTone.blue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      processing ? t.liveReplayPreparing : t.liveNoReplayYet,
                      style: JcfText.title,
                    ),
                    Text(
                      processing
                          ? t.liveReplayPreparingBody
                          : t.liveNoReplayYetBody,
                      style: JcfText.meta,
                    ),
                    TextButton(
                      onPressed: processing
                          ? onRefresh
                          : () => context.push('/live/replays'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, JcfSpacing.minTap),
                        foregroundColor: JcfColors.blue700,
                      ),
                      child: Text(
                        processing ? t.liveCheckAgain : t.liveReplayLibrary,
                        style: JcfText.small.copyWith(
                          color: JcfColors.blue700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (event.canGiveHere) ...[
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('stream-ended-give'),
            label: giving?.cause == null
                ? t.giveAction
                : t.liveGiveTo(giving!.cause!.title),
            icon: Icons.volunteer_activism_rounded,
            variant: JcfButtonVariant.soft,
            onPressed: onGive,
          ),
        ],
        if (next != null) ...[
          const SizedBox(height: 18),
          Text(
            t.liveNextLive.toUpperCase(),
            style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
          ),
          const SizedBox(height: 8),
          UpcomingStreamRow(card: next, now: now, compact: true),
        ],
      ],
    );
  }
}
