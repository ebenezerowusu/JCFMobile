import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/relative_time.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show cosmicGradient, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'engagement_repository.dart';

/// The filter chips, in order (design 4.10). Each is a server-side filter.
///
/// "Students" is offered only to a student — nobody else can be sent a
/// students-only announcement — and "Centre" only to someone who belongs
/// to a centre (D-115).
List<(String, String)> announcementFilters(AppLocalizations t, Member? me) => [
  ('all', t.filterAll),
  ('everyone', t.announcementsEveryone),
  ('members', t.chipMembers),
  if (me?.centre != null && me!.centre!.isNotEmpty)
    ('centre', t.announcementsCentre),
  if (me?.canOpenPrivate ?? false) ('students', t.chipStudents),
];

/// The audience badge: "Everyone", "Members", "Students" or the centre's
/// own name.
(String, JcfTone) announcementAudienceLook(AppLocalizations t, Announcement a) {
  if (a.centreName.isNotEmpty) return (a.centreName, JcfTone.green);
  return switch (a.audience) {
    'members' => (t.chipMembers, JcfTone.purple),
    'students' => (t.chipStudents, JcfTone.gold),
    _ => (t.announcementsEveryone, JcfTone.blue),
  };
}

String _when(BuildContext context, AppLocalizations t, Announcement a) {
  final when = a.createdAt == null ? null : DateTime.tryParse(a.createdAt!);
  if (when == null) return '';
  return relativeTime(t, Localizations.localeOf(context).toString(), when);
}

/// Announcements (design 4.10): "Mark all read", audience chips, a dark
/// pinned card, and unread dots that clear when an item is opened.
class AnnouncementsScreen extends ConsumerStatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  ConsumerState<AnnouncementsScreen> createState() =>
      _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends ConsumerState<AnnouncementsScreen> {
  final _scroll = ScrollController();
  String _filter = 'all';
  bool _markingAll = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(announcementsFeedProvider(_filter).notifier).loadMore();
    }
  }

  Future<void> _markAllRead() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _markingAll = true);
    try {
      await ref.read(engagementRepositoryProvider).markAllAnnouncementsRead();
      ref.read(announcementsFeedProvider(_filter).notifier).markAllRead();
      // Other chips and the home card refetch with the new read state.
      ref.invalidate(announcementsProvider);
      for (final (key, _) in announcementFilters(t, _me)) {
        if (key != _filter) ref.invalidate(announcementsFeedProvider(key));
      }
      messenger.showSnackBar(
        SnackBar(content: Text(t.announcementsMarkedAllRead)),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  Member? get _me => ref.read(authControllerProvider).asData?.value;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final me = ref.watch(authControllerProvider).asData?.value;
    final filters = announcementFilters(t, me);
    if (!filters.any((f) => f.$1 == _filter)) _filter = 'all';
    final feed = ref.watch(announcementsFeedProvider(_filter));
    final canMarkAll = me != null && (feed.asData?.value.hasUnread ?? false);
    final gutter = homeGutter(context);

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(t.announcementsTitle, style: JcfText.h2),
                    ),
                  ),
                  if (canMarkAll)
                    Flexible(
                      child: JcfButton(
                        label: t.markAllRead,
                        variant: JcfButtonVariant.ghost,
                        size: JcfButtonSize.small,
                        expand: false,
                        loading: _markingAll,
                        onPressed: _markAllRead,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 4),
              child: Text(t.announcementsTagline, style: JcfText.body),
            ),
            SizedBox(
              height:
                  JcfSpacing.minTap +
                  12 *
                      (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(
                        0.0,
                        2.0,
                      ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: gutter),
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => JcfChip(
                  label: filters[i].$2,
                  selected: filters[i].$1 == _filter,
                  onTap: () => setState(() => _filter = filters[i].$1),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(announcementsFeedProvider(_filter));
                  await ref.read(announcementsFeedProvider(_filter).future);
                },
                child: feed.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => ListView(
                    children: [
                      LearningPlaceholder(
                        icon: Icons.wifi_off_rounded,
                        title: t.announcementsErrorTitle,
                        body: t.learnErrorBody,
                        actionLabel: t.learnRetry,
                        onAction: () =>
                            ref.invalidate(announcementsFeedProvider(_filter)),
                      ),
                    ],
                  ),
                  data: (data) => _list(t, data, gutter),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(AppLocalizations t, AnnouncementsFeed data, double gutter) {
    if (data.items.isEmpty) {
      return ListView(
        children: [
          LearningPlaceholder(
            icon: Icons.campaign_rounded,
            title: _filter == 'all'
                ? t.noAnnouncements
                : t.announcementsFilteredEmpty,
            body: t.announcementsTagline,
          ),
        ],
      );
    }
    final pinned = data.items.where((a) => a.pinned).toList();
    final rest = data.items.where((a) => !a.pinned).toList();
    return ListView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(gutter - 4, 8, gutter - 4, 28),
      children: [
        // 13.1: the newest pin in the dark card; the rest are one tap
        // away on the Pinned page (13.5).
        if (pinned.isNotEmpty) ...[
          PinnedAnnouncementCard(
            announcement: pinned.first,
            onOpen: () => _open(pinned.first),
          ),
          if (pinned.length > 1)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('all-pinned'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => context.push('/announcements/pinned'),
                child: Text(
                  t.announcementsAllPinned(pinned.length),
                  style: JcfText.link,
                ),
              ),
            ),
          const SizedBox(height: 10),
        ],
        for (final a in rest) ...[
          AnnouncementTile(announcement: a, onOpen: () => _open(a)),
          const SizedBox(height: 10),
        ],
        if (data.loadingMore)
          const Padding(
            padding: EdgeInsets.all(14),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          ),
      ],
    );
  }

  void _open(Announcement announcement) {
    if (!announcement.isRead && ref.read(isLoggedInProvider)) {
      ref
          .read(engagementRepositoryProvider)
          .markAnnouncementRead(announcement.id)
          .then((_) {
            ref
                .read(announcementsFeedProvider(_filter).notifier)
                .markRead(announcement.id);
            ref.invalidate(announcementsProvider);
          })
          .catchError((_) {});
    }
    // The page receives it as read, so it does not mark it a second time.
    context.push(
      '/announcements/${announcement.id}',
      extra: announcement.copyWith(isRead: true),
    );
  }
}

/// The pinned announcement (4.10): a dark card with a pin, "PINNED · FROM
/// JCF", the title and its summary.
class PinnedAnnouncementCard extends StatelessWidget {
  const PinnedAnnouncementCard({
    super.key,
    required this.announcement,
    required this.onOpen,
  });

  final Announcement announcement;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final summary = announcement.listSummary;
    return Semantics(
      button: true,
      label: [
        t.announcementsPinnedFrom,
        if (!announcement.isRead) t.announcementUnread,
        announcement.title,
        if (summary.isNotEmpty) summary,
      ].join('. '),
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: cosmicGradient),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.push_pin_rounded,
                          size: 14,
                          color: JcfColors.gold50,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            t.announcementsPinnedFrom.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              fontSize: 10.5,
                              color: JcfColors.sky300,
                            ),
                          ),
                        ),
                        if (!announcement.isRead) ...[
                          const SizedBox(width: 8),
                          const _UnreadDot(onDark: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      announcement.title,
                      style: JcfText.h3.copyWith(
                        fontSize: 18,
                        color: JcfColors.white,
                      ),
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        summary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.small.copyWith(
                          fontSize: 13.5,
                          color: JcfColors.sky200,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One announcement (4.10): unread dot, audience badge and when, the
/// title (bolder while unread) and a line of summary.
class AnnouncementTile extends StatelessWidget {
  const AnnouncementTile({
    super.key,
    required this.announcement,
    required this.onOpen,
  });

  final Announcement announcement;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (audience, tone) = announcementAudienceLook(t, announcement);
    final when = _when(context, t, announcement);
    final summary = announcement.listSummary;
    final unread = !announcement.isRead;
    return Semantics(
      button: true,
      label: [
        if (unread) t.announcementUnread,
        audience,
        if (when.isNotEmpty) when,
        announcement.title,
        if (summary.isNotEmpty) summary,
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(14),
        onTap: onOpen,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: unread
                  ? const _UnreadDot()
                  : const SizedBox(width: 8, height: 8),
            ),
            const SizedBox(width: 12),
            // 13.1: the item's picture as a thumbnail, when it has one.
            if (announcement.imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                child: RemoteImage(
                  url: announcement.imageUrl,
                  asset:
                      'assets/images/member_home/'
                      'member_home_community_announcement.webp',
                  width: 56,
                  height: 56,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: JcfBadge(label: audience, tone: tone),
                      ),
                      if (when.isNotEmpty) Text(when, style: JcfText.meta),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    announcement.title,
                    style: JcfText.title.copyWith(
                      fontWeight: unread ? FontWeight.w800 : FontWeight.w700,
                    ),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.small,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot({this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('unread-dot'),
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: onDark ? JcfColors.sky300 : JcfColors.blue600,
      shape: BoxShape.circle,
    ),
  );
}
