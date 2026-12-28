import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/event_services.dart' show eventSharerProvider;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'announcements_screen.dart' show announcementAudienceLook;
import 'engagement_repository.dart';

const _fallbackImage =
    'assets/images/member_home/member_home_community_announcement.webp';

final announcementProvider = FutureProvider.autoDispose
    .family<Announcement, String>(
      (ref, id) => ref.watch(engagementRepositoryProvider).announcement(id),
    );

final pinnedAnnouncementsProvider =
    FutureProvider.autoDispose<List<Announcement>>((ref) {
      ref.watch(authControllerProvider);
      return ref.watch(engagementRepositoryProvider).pinnedAnnouncements();
    });

String _date(BuildContext context, String? iso, {bool long = true}) {
  final when = DateTime.tryParse(iso ?? '')?.toLocal();
  if (when == null) return '';
  final locale = Localizations.localeOf(context).toString();
  return (long ? DateFormat.yMMMEd(locale) : DateFormat.MMMd(locale)).format(
    when,
  );
}

/// Announcement detail (design 13.2): a full page reached from the list,
/// a pinned card or a notification. Opening it clears the unread dot.
class AnnouncementDetailScreen extends ConsumerStatefulWidget {
  const AnnouncementDetailScreen({super.key, required this.id, this.initial});

  final String id;
  final Announcement? initial;

  @override
  ConsumerState<AnnouncementDetailScreen> createState() =>
      _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState
    extends ConsumerState<AnnouncementDetailScreen> {
  bool _marked = false;

  void _markRead(Announcement a) {
    if (_marked || a.isRead || !ref.read(isLoggedInProvider)) return;
    _marked = true;
    ref
        .read(engagementRepositoryProvider)
        .markAnnouncementRead(a.id)
        .then((_) => ref.invalidate(announcementsProvider))
        .catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = widget.initial != null
        ? AsyncValue.data(widget.initial!)
        : ref.watch(announcementProvider(widget.id));
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: async.when(
        loading: () =>
            const SafeArea(child: Center(child: CircularProgressIndicator())),
        error: (_, _) => SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _backButton(context, t),
              Expanded(
                child: ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.campaign_outlined,
                      title: t.announcementNotFound,
                      body: t.learnErrorBody,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        data: (a) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _markRead(a));
          return _body(context, t, a);
        },
      ),
    );
  }

  Widget _backButton(BuildContext context, AppLocalizations t) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
    child: JcfIconButton(
      icon: Icons.arrow_back_rounded,
      tooltip: t.back,
      onPressed: () =>
          context.canPop() ? context.pop() : context.go('/announcements'),
    ),
  );

  Widget _body(BuildContext context, AppLocalizations t, Announcement a) {
    final (audience, tone) = announcementAudienceLook(t, a);
    final date = _date(context, a.createdAt);
    final from = a.centreName.isNotEmpty ? a.centreName : t.announcementFromJcf;
    final paragraphs = a.body
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty);
    final share = JcfIconButton(
      icon: Icons.ios_share_rounded,
      tooltip: t.announcementShare,
      onPressed: () => ref
          .read(eventSharerProvider)
          .share('${a.title}\n\n${a.listSummary}')
          .ignore(),
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: a.imageUrl.isEmpty
              ? SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      _backButton(context, t),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 6, 12, 0),
                        child: share,
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    RemoteImage(
                      url: a.imageUrl,
                      asset: _fallbackImage,
                      width: double.infinity,
                      height: 240,
                    ),
                    SafeArea(
                      bottom: false,
                      child: Row(
                        children: [
                          _backButton(context, t),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(0, 6, 12, 0),
                            child: share,
                          ),
                        ],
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
                children: [
                  JcfBadge(label: audience, tone: tone),
                  if (a.pinned)
                    JcfBadge(label: t.announcementPinned, tone: JcfTone.gold),
                ],
              ),
              const SizedBox(height: 10),
              Semantics(header: true, child: Text(a.title, style: JcfText.h2)),
              const SizedBox(height: 6),
              Text(
                date.isEmpty ? from : t.announcementFromOn(from, date),
                style: JcfText.meta,
              ),
              const SizedBox(height: 14),
              for (final p in paragraphs) ...[
                Text(
                  p,
                  style: JcfText.body.copyWith(
                    fontSize: 15.5,
                    height: 1.7,
                    color: JcfColors.ink700,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Pinned announcements (design 13.5): what the foundation wants everyone
/// to keep in view, each with the date its pin ends.
class PinnedAnnouncementsScreen extends ConsumerWidget {
  const PinnedAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(pinnedAnnouncementsProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/announcements'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        t.announcementsPinnedTitle,
                        style: JcfText.h2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ListView(
                  children: [
                    LearningPlaceholder(
                      icon: Icons.wifi_off_rounded,
                      title: t.announcementsErrorTitle,
                      body: t.learnErrorBody,
                      actionLabel: t.learnRetry,
                      onAction: () =>
                          ref.invalidate(pinnedAnnouncementsProvider),
                    ),
                  ],
                ),
                data: (items) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    Text(t.announcementsPinnedIntro, style: JcfText.small),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      LearningPlaceholder(
                        icon: Icons.push_pin_outlined,
                        title: t.announcementsPinnedEmpty,
                        body: t.announcementsTagline,
                      ),
                    for (final a in items) ...[
                      _PinnedCard(announcement: a),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedCard extends StatelessWidget {
  const _PinnedCard({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final a = announcement;
    final (audience, _) = announcementAudienceLook(t, a);
    final until = _date(context, a.pinnedUntil, long: false);
    final posted = _date(context, a.createdAt, long: false);
    return Semantics(
      button: true,
      label: [
        a.title,
        audience,
        if (until.isNotEmpty) t.announcementsPinnedUntil(until),
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push('/announcements/${a.id}', extra: a),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(JcfRadii.lg),
                  ),
                  child: RemoteImage(
                    url: a.imageUrl,
                    asset: _fallbackImage,
                    width: double.infinity,
                    height: 120,
                  ),
                ),
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: JcfBadge(
                      label: until.isEmpty
                          ? t.announcementPinned
                          : t.announcementsPinnedUntil(until),
                      tone: JcfTone.dark,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: JcfText.title),
                  const SizedBox(height: 2),
                  Text(
                    [audience, if (posted.isNotEmpty) posted].join(' · '),
                    style: JcfText.meta,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
