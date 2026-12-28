import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/device_calendar.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../centres/centre_services.dart' show isSafeGroupLink;
import '../consultations/consultation_widgets.dart';
import '../events/event_services.dart' show eventLinkOpenerProvider;
import 'group_models.dart';
import 'group_widgets.dart';
import 'groups_screens.dart' show GroupsSignIn;

void _refreshGroups(WidgetRef ref, String id) {
  ref.invalidate(groupDetailProvider(id));
  ref.invalidate(groupsListProvider);
  ref.invalidate(myGroupsProvider);
}

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Loads a group and builds [builder] with it; a guest, a load error and a
/// missing group each get their own page.
class _GroupLoader extends ConsumerWidget {
  const _GroupLoader({
    required this.id,
    required this.title,
    required this.builder,
  });

  final String id;
  final String Function(AppLocalizations) title;
  final Widget Function(BuildContext, WidgetRef, Group) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return GroupsSignIn(title: title(t));
    final async = ref.watch(groupDetailProvider(id));
    final group = async.asData?.value;
    if (group != null) return builder(context, ref, group);
    return SessionScaffold(
      title: title(t),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (async.hasError)
            SessionMessage(
              icon: async.error is GroupNotFound
                  ? Icons.search_off_rounded
                  : Icons.wifi_off_rounded,
              title: async.error is GroupNotFound
                  ? t.grpNotFound
                  : t.grpLoadError,
              actionLabel: async.error is GroupNotFound
                  ? t.grpFindMore
                  : t.learnRetryLoad,
              onAction: async.error is GroupNotFound
                  ? () => context.go('/groups')
                  : () => ref.invalidate(groupDetailProvider(id)),
            )
          else
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.3 Group detail · 15.10 Group full · 15.9 My group detail
// ---------------------------------------------------------------------------

class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) => _GroupLoader(
    id: groupId,
    title: (t) => t.grpTitle,
    builder: (context, ref, g) =>
        g.isMember ? _MemberGroupView(group: g) : _PublicGroupView(group: g),
  );
}

class _PublicGroupView extends ConsumerStatefulWidget {
  const _PublicGroupView({required this.group});

  final Group group;

  @override
  ConsumerState<_PublicGroupView> createState() => _PublicGroupViewState();
}

class _PublicGroupViewState extends ConsumerState<_PublicGroupView> {
  bool _busy = false;

  Future<void> _watch(bool on) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref.read(groupsRepositoryProvider).watch(widget.group.id, on: on);
      _refreshGroups(ref, widget.group.id);
      if (mounted) _snack(context, on ? t.grpWatchOn : t.grpWatchOff);
    } catch (e) {
      if (mounted) _snack(context, groupRefusal(t, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final g = widget.group;
    final full = g.closedToMe;
    final when = groupLongWhen(t, locale, g);
    final Widget? bottom = switch (g.status) {
      GroupStatus.pending || GroupStatus.declined => JcfButton(
        key: const ValueKey('group-see-request'),
        label: t.grpSeeRequest,
        variant: JcfButtonVariant.outline,
        onPressed: () => context.push('/groups/${g.id}/request'),
      ),
      _ when full => null,
      _ => JcfButton(
        key: const ValueKey('group-ask'),
        label: t.grpAskToJoin,
        onPressed: () => showJoinSheet(context, g),
      ),
    };
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: bottom == null ? null : BottomAction(child: bottom),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(group: g, muted: full),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: full
                      ? JcfBadge(
                          label: g.capacity == null
                              ? t.grpStatusFull
                              : t.grpFullOf(g.memberCount, g.capacity!),
                          tone: JcfTone.dark,
                        )
                      : JcfBadge(
                          label: groupKindLabel(t, g.kind),
                          tone: JcfTone.purple,
                        ),
                ),
                const SizedBox(height: 10),
                Semantics(header: true, child: Text(g.name, style: JcfText.h2)),
                const SizedBox(height: 10),
                if (when.isNotEmpty)
                  GroupFact(icon: Icons.calendar_month_rounded, text: when),
                GroupFact(
                  icon: g.isOnline
                      ? Icons.videocam_outlined
                      : Icons.location_on_outlined,
                  text: groupWhere(t, g),
                ),
                if (full) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: JcfColors.sky50,
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.grpFullTitle, style: JcfText.h3),
                        const SizedBox(height: 4),
                        Text(t.grpFullBody, style: JcfText.small),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (g.watching) ...[
                    JcfNote(
                      icon: Icons.notifications_active_outlined,
                      tone: JcfTone.green,
                      child: Text(t.grpWatching, style: JcfText.small),
                    ),
                    const SizedBox(height: 6),
                    JcfButton(
                      key: const ValueKey('group-unwatch'),
                      label: t.grpStopWatching,
                      variant: JcfButtonVariant.ghost,
                      loading: _busy,
                      onPressed: _busy ? null : () => _watch(false),
                    ),
                  ] else
                    JcfButton(
                      key: const ValueKey('group-watch'),
                      label: t.grpWatch,
                      icon: Icons.notifications_none_rounded,
                      variant: JcfButtonVariant.soft,
                      loading: _busy,
                      onPressed: _busy ? null : () => _watch(true),
                    ),
                  if (g.similar.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(t.grpSimilar.toUpperCase(), style: JcfText.eyebrow),
                    const SizedBox(height: 8),
                    for (final s in g.similar) ...[
                      GroupRow(
                        group: s,
                        subtitle: [
                          groupPlace(t, s),
                          s.placesLeft != null
                              ? t.grpPlacesLeft(s.placesLeft!)
                              : t.grpStatusOpen,
                        ].join(' · '),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ] else ...[
                  if (g.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      g.description,
                      style: JcfText.body.copyWith(color: JcfColors.ink700),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GroupStat(
                          label: t.grpMembersLabel,
                          value: g.capacity == null
                              ? '${g.memberCount}'
                              : t.grpMembersOf(g.memberCount, g.capacity!),
                        ),
                      ),
                      if (g.leaderName.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: GroupStat(
                            label: t.grpLedBy,
                            value: g.leaderName,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(t.grpLeaderReplies, style: JcfText.small),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.group, this.muted = false});

  final Group group;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final image = RemoteImage(
      url: group.image,
      asset: groupFallbackImage,
      width: double.infinity,
      height: 210,
    );
    return SizedBox(
      height: 210,
      child: Stack(
        fit: StackFit.expand,
        children: [
          muted
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.6, 0.3, 0.1, 0, 0, //
                    0.2, 0.7, 0.1, 0, 0, //
                    0.2, 0.3, 0.5, 0, 0, //
                    0, 0, 0, 1, 0,
                  ]),
                  child: image,
                )
              : image,
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x59060E4A), Color(0x00060E4A)],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onDark: true,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/groups'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberGroupView extends ConsumerWidget {
  const _MemberGroupView({required this.group});

  final Group group;

  Future<void> _addToCalendar(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final start = group.nextMeeting!;
    final ok = await ref
        .read(calendarAdderProvider)
        .add(
          CalendarEntry(
            title: group.name,
            start: start,
            end: group.nextMeetingEnd ?? start.add(const Duration(hours: 1)),
            allDay: false,
            location: groupWhere(t, group),
          ),
        );
    if (!ok && context.mounted) _snack(context, t.grpCalendarFailed);
  }

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final ok =
        isSafeGroupLink(group.whatsappLink) &&
        await ref.read(eventLinkOpenerProvider).open(group.whatsappLink);
    if (!ok && context.mounted) _snack(context, t.grpOpenFailed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final g = group;
    final next = g.nextMeeting;
    final note = g.latestNote;
    final hasChat = isSafeGroupLink(g.whatsappLink);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        JcfIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: t.back,
                          onDark: true,
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/groups/mine'),
                        ),
                        const Spacer(),
                        JcfIconButton(
                          key: const ValueKey('group-options'),
                          icon: Icons.more_horiz_rounded,
                          tooltip: t.grpOptions,
                          onDark: true,
                          onPressed: () => showLeaveSheet(context, ref, g),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              g.name,
                              style: JcfText.h2.copyWith(
                                color: JcfColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (g.memberSince != null)
                                t.grpMemberSince(
                                  DateFormat.MMMM(
                                    locale,
                                  ).format(g.memberSince!),
                                ),
                              t.grpMemberCount(g.memberCount),
                            ].join(' · '),
                            style: JcfText.small.copyWith(
                              color: JcfColors.sky200,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JcfCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.grpNextMeeting.toUpperCase(),
                        style: JcfText.eyebrow,
                      ),
                      const SizedBox(height: 4),
                      if (next == null)
                        Text(
                          g.meetingNote.isNotEmpty
                              ? g.meetingNote
                              : t.grpNoNextMeeting,
                          style: JcfText.title.copyWith(fontSize: 15),
                        )
                      else ...[
                        Text(
                          '${DateFormat.MMMEd(locale).format(next)} · ${DateFormat.jm(locale).format(next)}',
                          style: JcfText.title.copyWith(fontSize: 15),
                        ),
                        Text(groupWhere(t, g), style: JcfText.meta),
                        const SizedBox(height: 10),
                        JcfButton(
                          key: const ValueKey('group-calendar'),
                          label: t.grpAddToCalendar,
                          icon: Icons.event_available_rounded,
                          variant: JcfButtonVariant.soft,
                          size: JcfButtonSize.small,
                          expand: false,
                          onPressed: () => _addToCalendar(context, ref),
                        ),
                      ],
                    ],
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 12),
                  JcfCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t
                              .grpFromLeader(
                                DateFormat.MMMd(locale).format(note.createdAt),
                              )
                              .toUpperCase(),
                          style: JcfText.eyebrow,
                        ),
                        const SizedBox(height: 6),
                        Text(note.body, style: JcfText.small),
                        if (note.authorName.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(note.authorName, style: JcfText.meta),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (hasChat)
                      JcfButton(
                        key: const ValueKey('group-chat'),
                        label: t.grpWhatsApp,
                        icon: Icons.chat_outlined,
                        variant: JcfButtonVariant.outline,
                        expand: false,
                        onPressed: () => _openChat(context, ref),
                      ),
                    JcfButton(
                      key: const ValueKey('group-members'),
                      label: t.grpMembersButton,
                      icon: Icons.people_outline_rounded,
                      variant: JcfButtonVariant.outline,
                      expand: false,
                      onPressed: () => context.push('/groups/${g.id}/members'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(t.grpMembersPrivacy, style: JcfText.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.4 Request to join · 15.5 note to the leader
// ---------------------------------------------------------------------------

Future<void> showJoinSheet(BuildContext context, Group group) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: JcfColors.white,
      builder: (_) => JoinGroupSheet(group: group),
    );

class JoinGroupSheet extends ConsumerStatefulWidget {
  const JoinGroupSheet({super.key, required this.group});

  final Group group;

  @override
  ConsumerState<JoinGroupSheet> createState() => _JoinGroupSheetState();
}

class _JoinGroupSheetState extends ConsumerState<JoinGroupSheet> {
  String _note = '';
  bool _sending = false;

  Future<void> _editNote() async {
    final note = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => GroupNoteScreen(initial: _note),
      ),
    );
    if (note != null && mounted) setState(() => _note = note);
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _sending = true);
    try {
      final g = await ref
          .read(groupsRepositoryProvider)
          .join(widget.group.id, message: _note);
      _refreshGroups(ref, widget.group.id);
      if (!mounted) return;
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.push('/groups/${widget.group.id}/sent', extra: g);
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        _snack(context, groupRefusal(t, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final g = widget.group;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.grpJoinTitle(g.name), style: JcfText.h2),
            ),
            const SizedBox(height: 4),
            Text(groupMetaLine(t, locale, g), style: JcfText.small),
            const SizedBox(height: 14),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final (icon, line) in [
                    (Icons.badge_outlined, t.grpJoinSeesName),
                    (Icons.notifications_none_rounded, t.grpJoinHearBack),
                    (Icons.undo_rounded, t.grpJoinWithdraw),
                  ])
                    GroupFact(icon: icon, text: line),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (_note.isNotEmpty) ...[
              JcfCard(
                flat: true,
                color: JcfColors.sky50,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.grpYourNote, style: JcfText.meta),
                    const SizedBox(height: 2),
                    Text(_note, style: JcfText.small),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
            JcfButton(
              key: const ValueKey('join-note'),
              label: _note.isEmpty ? t.grpAddNote : t.grpEditNote,
              variant: JcfButtonVariant.ghost,
              onPressed: _editNote,
            ),
            const SizedBox(height: 6),
            JcfButton(
              key: const ValueKey('join-send'),
              label: t.grpSendRequest,
              loading: _sending,
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}

class GroupNoteScreen extends StatefulWidget {
  const GroupNoteScreen({super.key, this.initial = ''});

  final String initial;

  @override
  State<GroupNoteScreen> createState() => _GroupNoteScreenState();
}

class _GroupNoteScreenState extends State<GroupNoteScreen> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add(String idea) {
    final current = _text.text.trim();
    final next = current.isEmpty ? idea : '$current $idea';
    _text.text = next.length > groupNoteMaxLength
        ? next.substring(0, groupNoteMaxLength)
        : next;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SessionScaffold(
      title: t.grpNoteTitle,
      close: true,
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('note-done'),
          label: t.grpDone,
          onPressed: () => Navigator.of(context).pop(_text.text.trim()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          Text(t.grpNoteIntro, style: JcfText.small),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('note-field'),
            controller: _text,
            maxLength: groupNoteMaxLength,
            maxLines: 6,
            minLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: t.grpNoteHint,
              counterText: '',
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text(t.grpNoteSeenBy, style: JcfText.meta)),
              Text(
                t.grpCounter(_text.text.length, groupNoteMaxLength),
                style: JcfText.meta,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(t.grpIdeas, style: JcfText.meta),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final idea in [t.grpIdeaNew, t.grpIdeaFriend, t.grpIdeaHelp])
                JcfChip(label: idea, onTap: () => _add(idea)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.6 Join request submitted
// ---------------------------------------------------------------------------

class GroupRequestSentScreen extends ConsumerWidget {
  const GroupRequestSentScreen({
    super.key,
    required this.groupId,
    this.initial,
  });

  final String groupId;
  final Group? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return GroupsSignIn(title: t.grpTitle);
    final g = initial ?? ref.watch(groupDetailProvider(groupId)).asData?.value;
    final note = g?.request?.message ?? '';
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JcfButton(
              key: const ValueKey('sent-mine'),
              label: t.grpSeeMine,
              onPressed: () => context.go('/groups/mine'),
            ),
            const SizedBox(height: 6),
            JcfButton(
              key: const ValueKey('sent-browse'),
              label: t.grpKeepBrowsing,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.go('/groups'),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            const Center(
              child: JcfIconTile(
                icon: Icons.check_rounded,
                tone: JcfTone.green,
                size: 72,
              ),
            ),
            const SizedBox(height: 18),
            Semantics(
              header: true,
              child: Text(
                t.grpSentTitle,
                style: JcfText.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.grpSentBody(g?.name ?? ''),
              style: JcfText.body,
              textAlign: TextAlign.center,
            ),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 18),
              JcfCard(
                flat: true,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.grpYourNote, style: JcfText.meta),
                    const SizedBox(height: 2),
                    Text('“$note”', style: JcfText.small),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.7 Join request status · 15.11 Request declined
// ---------------------------------------------------------------------------

class GroupRequestScreen extends StatelessWidget {
  const GroupRequestScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) => _GroupLoader(
    id: groupId,
    title: (t) => t.grpRequestTitle,
    builder: (context, ref, g) => _RequestView(group: g),
  );
}

class _RequestView extends ConsumerStatefulWidget {
  const _RequestView({required this.group});

  final Group group;

  @override
  ConsumerState<_RequestView> createState() => _RequestViewState();
}

class _RequestViewState extends ConsumerState<_RequestView> {
  bool _busy = false;

  Future<void> _withdraw() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref.read(groupsRepositoryProvider).withdraw(widget.group.id);
      _refreshGroups(ref, widget.group.id);
      if (!mounted) return;
      _snack(context, t.grpWithdrawn);
      context.go('/groups/mine');
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _snack(context, groupRefusal(t, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final g = widget.group;
    final r = g.request;
    final day = DateFormat.MMMEd(locale);
    final Widget? bottom = switch (g.status) {
      GroupStatus.pending => JcfButton(
        key: const ValueKey('request-withdraw'),
        label: t.grpWithdraw,
        variant: JcfButtonVariant.ghost,
        loading: _busy,
        onPressed: _busy ? null : _withdraw,
      ),
      GroupStatus.declined when !g.isFull => JcfButton(
        key: const ValueKey('request-again'),
        label: t.grpAskAgain,
        variant: JcfButtonVariant.outline,
        onPressed: () => showJoinSheet(context, g),
      ),
      GroupStatus.approved || GroupStatus.none => JcfButton(
        label: t.grpOpenGroup,
        variant: JcfButtonVariant.outline,
        onPressed: () => context.go('/groups/${g.id}'),
      ),
      _ => null,
    };
    return SessionScaffold(
      title: t.grpRequestTitle,
      background: JcfColors.white,
      bottom: bottom == null ? null : BottomAction(child: bottom),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          GroupRow(group: g, onTap: () => context.push('/groups/${g.id}')),
          const SizedBox(height: 14),
          if (g.status == GroupStatus.pending) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfBadge(label: t.grpWaitingLeader, tone: JcfTone.orange),
            ),
            const SizedBox(height: 14),
            StatusSteps(
              steps: [
                (
                  t.grpStepSent,
                  r?.requestedAt == null ? '' : day.format(r!.requestedAt!),
                  true,
                  false,
                ),
                (t.grpStepReviewing, t.grpStepReviewingWhen, false, true),
                (t.grpStepIn, t.grpStepInWhen, false, false),
              ],
            ),
          ] else if (g.status == GroupStatus.declined) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfBadge(
                label: t.grpStatusNotAccepted,
                tone: JcfTone.dark,
              ),
            ),
            if (r != null && r.decisionNote.isNotEmpty) ...[
              const SizedBox(height: 14),
              JcfCard(
                flat: true,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.decidedAt == null
                          ? t.grpFromLeaderPlain
                          : t.grpFromLeader(
                              DateFormat.MMMd(locale).format(r.decidedAt!),
                            ),
                      style: JcfText.meta,
                    ),
                    const SizedBox(height: 4),
                    Text('“${r.decisionNote}”', style: JcfText.small),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(t.grpDeclinedKind, style: JcfText.small),
            if (g.similar.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(t.grpYouMightLike.toUpperCase(), style: JcfText.eyebrow),
              const SizedBox(height: 8),
              for (final s in g.similar) ...[
                GroupRow(group: s),
                const SizedBox(height: 8),
              ],
            ],
          ] else
            SessionMessage(
              icon: g.isMember
                  ? Icons.check_circle_outline
                  : Icons.info_outline,
              title: g.isMember ? t.grpStepIn : t.grpNoRequest,
            ),
          if (r != null &&
              r.message.isNotEmpty &&
              g.status == GroupStatus.pending) ...[
            const SizedBox(height: 6),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.grpYourNote, style: JcfText.meta),
                  const SizedBox(height: 2),
                  Text('“${r.message}”', style: JcfText.small),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.12 Leave group confirmation
// ---------------------------------------------------------------------------

Future<void> showLeaveSheet(
  BuildContext context,
  WidgetRef ref,
  Group g,
) async {
  final t = AppLocalizations.of(context)!;
  final leave = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: JcfColors.white,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.grpLeaveTitle(g.name), style: JcfText.h2),
            ),
            const SizedBox(height: 12),
            for (final line in [
              t.grpLeaveStop,
              t.grpLeavePlace,
              t.grpLeaveBack,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $line', style: JcfText.small),
              ),
            if (isSafeGroupLink(g.whatsappLink)) ...[
              const SizedBox(height: 6),
              Text(t.grpLeaveWhatsApp, style: JcfText.small),
            ],
            const SizedBox(height: 16),
            JcfButton(
              key: const ValueKey('leave-confirm'),
              label: t.grpLeave,
              variant: JcfButtonVariant.danger,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            const SizedBox(height: 6),
            JcfButton(
              key: const ValueKey('leave-stay'),
              label: t.grpStay,
              variant: JcfButtonVariant.ghost,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  if (leave != true || !context.mounted) return;
  try {
    await ref.read(groupsRepositoryProvider).leave(g.id);
    _refreshGroups(ref, g.id);
    if (!context.mounted) return;
    _snack(context, t.grpLeft(g.name));
    context.go('/groups/mine');
  } catch (e) {
    if (context.mounted) _snack(context, groupRefusal(t, e));
  }
}

// ---------------------------------------------------------------------------
// Members (15.9 "Members"): first names and centres only (D-52)
// ---------------------------------------------------------------------------

class GroupMembersScreen extends ConsumerWidget {
  const GroupMembersScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return GroupsSignIn(title: t.grpMembersButton);
    }
    final async = ref.watch(groupMembersProvider(groupId));
    final rows = async.asData?.value;
    return SessionScaffold(
      title: t.grpMembersButton,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(t.grpMembersPrivacy, style: JcfText.meta),
          const SizedBox(height: 10),
          if (rows == null)
            async.hasError
                ? SessionMessage(
                    icon: Icons.lock_outline_rounded,
                    title: async.error is GroupNotFound
                        ? t.grpMembersOnly
                        : t.grpLoadError,
                  )
                : const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
          else
            JcfCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final m in rows)
                    JcfListRow(
                      // A member who hides their name (21.9, D-329) comes
                      // with an empty first name.
                      title: m.isYou
                          ? t.grpMemberYou(
                              m.firstName.isEmpty ? t.tmAMember : m.firstName,
                            )
                          : (m.firstName.isEmpty ? t.tmAMember : m.firstName),
                      subtitle: m.centre.isEmpty ? null : m.centre,
                      leading: CircleAvatar(
                        backgroundColor: JcfColors.sky100,
                        child: Text(
                          m.firstName.isEmpty ? '?' : m.firstName[0],
                          style: JcfText.title.copyWith(fontSize: 15),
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
