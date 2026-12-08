import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../sessions/session_widgets.dart' show localeOf;
import 'group_models.dart';

/// Shared pieces of the group screens (design 15).

const groupFallbackImage = 'assets/images/guest_find_programme.webp';

String groupKindLabel(AppLocalizations t, GroupKind kind) => switch (kind) {
  GroupKind.study => t.grpKindStudy,
  GroupKind.service => t.grpKindService,
  GroupKind.music => t.grpKindMusic,
  GroupKind.prayer => t.grpKindPrayer,
  GroupKind.other => t.grpKindOther,
};

/// "Accra Centre" or "Online".
String groupPlace(AppLocalizations t, Group g) => g.isOnline
    ? t.grpOnline
    : (g.centreName.isNotEmpty ? g.centreName : t.grpOnline);

/// "Wed 5:30 PM", or the rhythm note ("First Saturday").
String groupShortWhen(String locale, Group g) {
  final next = g.nextMeeting;
  if (next != null) {
    return '${DateFormat.E(locale).format(next)} ${DateFormat.jm(locale).format(next)}';
  }
  return g.meetingNote;
}

/// "Accra Centre · Wed 5:30 PM".
String groupMetaLine(AppLocalizations t, String locale, Group g) => [
  groupPlace(t, g),
  groupShortWhen(locale, g),
].where((s) => s.isNotEmpty).join(' · ');

/// "Every Wednesday, 5:30 – 6:30 PM", in the phone's time.
String groupLongWhen(AppLocalizations t, String locale, Group g) {
  final next = g.nextMeeting;
  if (next == null) return g.meetingNote;
  final day = g.meetingNote.isNotEmpty
      ? g.meetingNote
      : t.grpEvery(DateFormat.EEEE(locale).format(next));
  final end = g.nextMeetingEnd;
  final time = end == null
      ? DateFormat.jm(locale).format(next)
      : '${DateFormat.jm(locale).format(next)} – ${DateFormat.jm(locale).format(end)}';
  return '$day, $time';
}

/// "Accra Centre, library room".
String groupWhere(AppLocalizations t, Group g) =>
    [groupPlace(t, g), g.location].where((s) => s.isNotEmpty).join(', ');

/// The badge every card shows: the caller's own status with the group,
/// so nobody taps a button that can't work (design 15 header).
(String, JcfTone) groupStatusBadge(AppLocalizations t, Group g) {
  switch (g.status) {
    case GroupStatus.approved:
      return (t.grpStatusMember, JcfTone.blue);
    case GroupStatus.pending:
      return (t.grpStatusRequested, JcfTone.orange);
    case GroupStatus.declined:
      if (!g.isFull) return (t.grpStatusNotAccepted, JcfTone.dark);
    case GroupStatus.none:
      break;
  }
  if (g.isFull) return (t.grpStatusFull, JcfTone.dark);
  final left = g.placesLeft;
  if (left != null && left <= 5) return (t.grpPlacesLeft(left), JcfTone.green);
  return (t.grpStatusOpen, JcfTone.green);
}

/// "16 of 20", "28 members" or "Sent 2 Dec".
String groupCountLine(AppLocalizations t, String locale, Group g) {
  if (g.status == GroupStatus.pending && g.request?.requestedAt != null) {
    return t.grpSentOn(DateFormat.MMMd(locale).format(g.request!.requestedAt!));
  }
  if (g.capacity != null && !g.isMember) {
    return t.grpMembersOf(g.memberCount, g.capacity!);
  }
  return t.grpMemberCount(g.memberCount);
}

/// A group in the directory (15.1): picture, name, where and when, status.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, this.onTap});

  final Group group;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final g = group;
    final (status, tone) = groupStatusBadge(t, g);
    return JcfCard(
      key: ValueKey('group-${g.id}'),
      padding: const EdgeInsets.all(12),
      onTap: onTap ?? () => context.push('/groups/${g.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(JcfRadii.sm),
            child: RemoteImage(
              url: g.image,
              asset: groupFallbackImage,
              width: 64,
              height: 64,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.name, style: JcfText.title.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(groupMetaLine(t, locale, g), style: JcfText.meta),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    JcfBadge(label: status, tone: tone),
                    Text(groupCountLine(t, locale, g), style: JcfText.meta),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A plain row for a group (15.2 results, similar groups, requests).
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.group,
    this.subtitle,
    this.badge,
    this.onTap,
  });

  final Group group;
  final String? subtitle;
  final (String, JcfTone)? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final badge = this.badge;
    return JcfCard(
      key: ValueKey('group-row-${group.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: onTap ?? () => context.push('/groups/${group.id}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(group.name, style: JcfText.title.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  subtitle ?? groupMetaLine(t, locale, group),
                  style: JcfText.meta,
                ),
                if (badge != null) ...[
                  const SizedBox(height: 6),
                  JcfBadge(label: badge.$1, tone: badge.$2),
                ],
              ],
            ),
          ),
          const ExcludeSemantics(
            child: Icon(Icons.chevron_right_rounded, color: JcfColors.ink400),
          ),
        ],
      ),
    );
  }
}

/// An icon and a line of text, for when and where (15.3).
class GroupFact extends StatelessWidget {
  const GroupFact({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 18, color: JcfColors.blue600),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: JcfText.body.copyWith(color: JcfColors.ink700),
            ),
          ),
        ],
      ),
    );
  }
}

/// A two-line stat tile (15.3: Members, Led by).
class GroupStat extends StatelessWidget {
  const GroupStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: JcfColors.sky50,
          borderRadius: BorderRadius.circular(JcfRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: JcfText.meta),
            const SizedBox(height: 2),
            Text(value, style: JcfText.title.copyWith(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

/// Snackbar text for a refusal from the server.
String groupRefusal(AppLocalizations t, Object error) => switch (error) {
  GroupRejected(code: 'full') => t.grpErrorFull,
  GroupRejected(code: 'already_member') => t.grpErrorAlreadyMember,
  GroupRejected(code: 'already_requested') => t.grpErrorAlreadyRequested,
  GroupNotFound() => t.grpNotFound,
  _ => t.grpErrorGeneric,
};
