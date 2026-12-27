import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart';
import 'live_catalog.dart';
import 'stream_reminder_sheet.dart';

/// Shared pieces of the Live screens (design 9).

const liveAssets = 'assets/images/live_now_player';

/// Who a stream is for: Everyone (green), Members (purple), Students
/// (blue), as the design's badges.
class LiveAccessBadge extends StatelessWidget {
  const LiveAccessBadge({super.key, required this.tier});

  final String tier;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (label, tone) = switch (tier) {
      'students' => (t.liveAccessStudents, JcfTone.blue),
      'members' => (t.liveAccessMembers, JcfTone.purple),
      _ => (t.liveAccessEveryone, JcfTone.green),
    };
    return JcfBadge(label: label, tone: tone);
  }
}

/// "Today · Wed 3 Dec" / "Tomorrow · Thu 4 Dec" / "Sun 7 Dec".
String liveDayHeader(
  AppLocalizations t,
  String locale,
  DateTime day,
  DateTime now,
) {
  final date = DateFormat('EEE d MMM', locale).format(day);
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(day.year, day.month, day.day);
  return switch (d.difference(today).inDays) {
    0 => t.liveDayToday(date),
    1 => t.liveDayTomorrow(date),
    _ => date,
  };
}

/// The small day-and-time block of an "Up next" row (design 9.1).
class LiveDateTile extends StatelessWidget {
  const LiveDateTile({super.key, required this.startsAt, required this.now});

  final DateTime startsAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final sameDay =
        startsAt.year == now.year &&
        startsAt.month == now.month &&
        startsAt.day == now.day;
    final day = sameDay
        ? t.liveToday.toUpperCase()
        : DateFormat.E(locale).format(startsAt).toUpperCase();
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 58),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              day,
              style: JcfText.meta.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: JcfColors.blue700,
              ),
            ),
            Text(
              DateFormat.jm(locale).format(startsAt),
              textAlign: TextAlign.center,
              style: JcfText.title.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bell on an upcoming stream: filled when a reminder is on. A tap
/// turns it on and confirms it in the reminder sheet (design 9.6).
class StreamReminderButton extends ConsumerWidget {
  const StreamReminderButton({super.key, required this.target});

  final StreamReminderTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final on = ref.watch(eventRemindersProvider).isOn('${target.eventId}');
    return Semantics(
      toggled: on,
      child: IconButton(
        key: ValueKey('stream-bell-${target.eventId}'),
        tooltip: on ? t.reminderOnLabel : t.setReminderLabel,
        constraints: const BoxConstraints.tightFor(
          width: JcfSpacing.minTap,
          height: JcfSpacing.minTap,
        ),
        style: IconButton.styleFrom(
          backgroundColor: on ? JcfColors.sky100 : Colors.transparent,
        ),
        icon: Icon(
          on
              ? Icons.notifications_active_rounded
              : Icons.notifications_none_rounded,
          color: on ? JcfColors.blue700 : JcfColors.ink500,
          size: 22,
        ),
        onPressed: () => StreamReminderSheet.show(context, target),
      ),
    );
  }
}

/// A stream's poster with an optional length badge and a resume line.
class LiveThumb extends StatelessWidget {
  const LiveThumb({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.asset = '$liveAssets/live_now_player_replay_thumbnail.webp',
    this.badge,
    this.progress,
  });

  final String url;
  final String asset;
  final double width;
  final double height;
  final String? badge;

  /// 0–1; nothing drawn when null or 0.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RemoteImage(url: url, asset: asset, width: width, height: height),
            if (badge case final label?)
              PositionedDirectional(
                end: 6,
                bottom: (progress ?? 0) > 0 ? 9 : 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: JcfTone.dark.surface,
                    borderRadius: BorderRadius.circular(JcfRadii.pill),
                  ),
                  child: Text(
                    label,
                    textScaler: TextScaler.noScaling,
                    style: JcfText.meta.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if ((progress ?? 0) > 0)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  color: JcfColors.live,
                  backgroundColor: Colors.white.withValues(alpha: 0.4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "1 h 12 min" / "58 min" for a replay's length.
String replayLengthLabel(AppLocalizations t, int seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 60) return t.liveMinutes(minutes);
  return t.liveHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// The length badge on a replay thumbnail ("1:12:40").
String? replayBadge(LiveStreamCard card) {
  final s = card.replayDurationSeconds;
  return s == null || s <= 0 ? null : formatClock(Duration(seconds: s));
}

/// A centred message with an optional action, for empty and error states.
class LiveMessage extends StatelessWidget {
  const LiveMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    // The shared empty / error layout (design 22.1, 22.3), compact.
    return JcfStateMessage(
      icon: icon,
      title: title,
      body: body,
      actionLabel: actionLabel,
      onAction: onAction,
      compact: true,
      tileSize: 64,
      padding: const EdgeInsets.symmetric(vertical: 32),
    );
  }
}
