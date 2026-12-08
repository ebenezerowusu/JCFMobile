import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../events/event_reminders.dart' show eventClockProvider;
import 'live_catalog.dart';
import 'live_widgets.dart';
import 'stream_reminder_sheet.dart';

/// The page frame of the Live list screens: a back button, a title and a
/// body on the sky background.
class LivePage extends StatelessWidget {
  const LivePage({
    super.key,
    required this.title,
    required this.body,
    this.background = JcfColors.sky25,
  });

  final String title;
  final Widget body;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.appBar,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// A section title with an optional link on the end.
class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.link, this.onLink});

  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: JcfText.h3.copyWith(fontSize: 18)),
          ),
        ),
        if (link != null)
          TextButton(
            onPressed: onLink,
            style: TextButton.styleFrom(
              minimumSize: const Size(JcfSpacing.minTap, JcfSpacing.minTap),
              foregroundColor: JcfColors.blue700,
            ),
            child: Text(
              link!,
              style: JcfText.small.copyWith(
                color: JcfColors.blue700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

/// The Live hub (design 9.1): what is on air now at the top, then what is
/// next (with reminders), then recent replays.
class LiveHubScreen extends ConsumerWidget {
  const LiveHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(liveHubProvider);
    final now = ref.watch(eventClockProvider)();
    final hub = async.asData?.value;

    Widget body;
    if (hub == null) {
      body = async.hasError
          ? ListView(
              padding: const EdgeInsets.all(20),
              children: [
                LiveMessage(
                  icon: Icons.wifi_off_rounded,
                  title: t.liveLoadError,
                  actionLabel: t.learnRetryLoad,
                  onAction: () => ref.invalidate(liveHubProvider),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(
        onRefresh: () async => ref.invalidate(liveHubProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            if (hub.liveNow.isEmpty)
              const _NothingLive()
            else
              for (final (i, card) in hub.liveNow.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                _LiveHero(card: card, now: now),
              ],
            const SizedBox(height: 14),
            _SectionHead(
              title: t.liveUpNext,
              link: t.seeAll,
              onLink: () => context.push('/live/upcoming'),
            ),
            if (hub.upcoming.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(t.liveNoUpcoming, style: JcfText.small),
              )
            else
              for (final card in hub.upcoming) ...[
                UpcomingStreamRow(card: card, now: now, compact: true),
                const SizedBox(height: 8),
              ],
            const SizedBox(height: 10),
            // Online Q&A & meetings (design 10).
            JcfCard(
              key: const ValueKey('live-hub-sessions'),
              flat: true,
              padding: EdgeInsets.zero,
              child: JcfListRow(
                leading: const JcfIconTile(
                  icon: Icons.forum_rounded,
                  tone: JcfTone.purple,
                  size: 40,
                ),
                title: t.qaSessionsTitle,
                subtitle: t.qaSessionsHubSubtitle,
                showChevron: true,
                onTap: () => context.push('/sessions'),
              ),
            ),
            const SizedBox(height: 14),
            _SectionHead(
              title: t.liveRecentReplays,
              link: t.liveLibraryLink,
              onLink: () => context.push('/live/replays'),
            ),
            if (hub.replays.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(t.liveNoReplays, style: JcfText.small),
              )
            else
              _ReplayRail(cards: hub.replays),
          ],
        ),
      );
    }
    return LivePage(title: t.liveHubTitle, body: body);
  }
}

class _NothingLive extends StatelessWidget {
  const _NothingLive();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      key: const ValueKey('live-hub-nothing-on'),
      child: Row(
        children: [
          const JcfIconTile(icon: Icons.sensors_off_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.liveNothingOnNow, style: JcfText.title),
                const SizedBox(height: 2),
                Text(t.liveNothingOnBody, style: JcfText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The on-air card: poster, LIVE and viewers, the title and who is
/// teaching, and how long it has been running.
class _LiveHero extends StatelessWidget {
  const _LiveHero({required this.card, required this.now});

  final LiveStreamCard card;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final minutes = now.difference(card.startsAt).inMinutes.clamp(0, 100000);
    final sub = [
      if (card.facilitatorName.isNotEmpty)
        t.withFacilitator(card.facilitatorName),
      t.liveStartedAgo(minutes),
    ].join(' · ');
    return Semantics(
      button: true,
      label: [
        t.statusLive,
        card.title,
        sub,
        if (card.viewerCount != null) t.viewerCount(card.viewerCount!),
      ].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => context.push('/live/${card.id}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 210),
            child: Stack(
              children: [
                Positioned.fill(
                  child: RemoteImage(
                    url: card.posterUrl,
                    asset: '$liveAssets/live_now_player_stream_poster.webp',
                    width: width,
                    height: 210,
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xE6060E4A), Color(0x00060E4A)],
                        stops: [0, 0.6],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          JcfBadge(
                            label: t.statusLive.toUpperCase(),
                            tone: JcfTone.live,
                            dot: true,
                          ),
                          if (card.viewerCount != null)
                            JcfBadge(
                              label: t.viewerCount(card.viewerCount!),
                              tone: JcfTone.dark,
                            ),
                        ],
                      ),
                      const SizedBox(height: 96),
                      Text(
                        card.title,
                        style: JcfText.h2.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: JcfText.small.copyWith(color: JcfColors.sky200),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An upcoming stream: date block (hub) or thumbnail (list), title,
/// time and host, who it is for, and the reminder bell.
class UpcomingStreamRow extends StatelessWidget {
  const UpcomingStreamRow({
    super.key,
    required this.card,
    required this.now,
    this.compact = false,
  });

  final LiveStreamCard card;
  final DateTime now;

  /// The hub's date block instead of a thumbnail.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(locale).format(card.startsAt);
    final meta = [
      if (!compact) time,
      if (card.facilitatorName.isNotEmpty)
        card.facilitatorName
      else
        t.liveMinutes(card.durationMinutes),
    ].join(' · ');
    return JcfCard(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 6, 10),
      onTap: () => context.push('/live/${card.id}'),
      child: Row(
        children: [
          if (compact)
            LiveDateTile(startsAt: card.startsAt, now: now)
          else
            LiveThumb(
              url: card.posterUrl,
              asset: '$liveAssets/live_now_player_stream_poster.webp',
              width: 72,
              height: 56,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.title.copyWith(fontSize: 14.5),
                ),
                const SizedBox(height: 2),
                Text(meta, style: JcfText.meta),
                const SizedBox(height: 4),
                LiveAccessBadge(tier: card.access.requiredTier),
              ],
            ),
          ),
          StreamReminderButton(target: StreamReminderTarget.fromCard(card)),
        ],
      ),
    );
  }
}

class _ReplayRail extends StatelessWidget {
  const _ReplayRail({required this.cards});

  final List<LiveStreamCard> cards;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return SizedBox(
      height: 96 + 8 + 44 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final card = cards[i];
          return SizedBox(
            width: 170,
            child: Semantics(
              button: true,
              label: [card.title, ?replayBadge(card)].join('. '),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.push('/live/replays/${card.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LiveThumb(
                      url: card.posterUrl,
                      width: 170,
                      height: 96,
                      badge: replayBadge(card),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      card.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.title.copyWith(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Upcoming streams (design 9.5): category chips, then streams grouped by
/// day, each with who it is for and a reminder bell.
class UpcomingStreamsScreen extends ConsumerStatefulWidget {
  const UpcomingStreamsScreen({super.key});

  @override
  ConsumerState<UpcomingStreamsScreen> createState() =>
      _UpcomingStreamsScreenState();
}

class _UpcomingStreamsScreenState extends ConsumerState<UpcomingStreamsScreen> {
  String _category = '';

  /// The chips come from the unfiltered list, so they never vanish when
  /// one is chosen.
  List<String> _categories = const [];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = ref.watch(eventClockProvider)();
    final async = ref.watch(upcomingStreamsProvider(_category));
    final page = async.asData?.value;
    if (page != null && _category.isEmpty) _categories = page.categories;

    final days = <DateTime, List<LiveStreamCard>>{};
    for (final card in page?.results ?? const <LiveStreamCard>[]) {
      final s = card.startsAt;
      days.putIfAbsent(DateTime(s.year, s.month, s.day), () => []).add(card);
    }

    return LivePage(
      title: t.liveUpcomingTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_categories.isNotEmpty)
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                children: [
                  for (final c in ['', ..._categories]) ...[
                    JcfChip(
                      label: c.isEmpty ? t.liveFilterAll : c,
                      selected: _category == c,
                      onTap: () => setState(() => _category = c),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          Expanded(
            child: page == null
                ? (async.hasError
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            LiveMessage(
                              icon: Icons.wifi_off_rounded,
                              title: t.liveLoadError,
                              actionLabel: t.learnRetryLoad,
                              onAction: () => ref.invalidate(
                                upcomingStreamsProvider(_category),
                              ),
                            ),
                          ],
                        )
                      : const Center(child: CircularProgressIndicator()))
                : RefreshIndicator(
                    onRefresh: () async =>
                        ref.invalidate(upcomingStreamsProvider(_category)),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                      children: [
                        if (days.isEmpty)
                          LiveMessage(
                            icon: Icons.event_available_rounded,
                            title: t.liveNoUpcoming,
                          ),
                        for (final entry in days.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 8),
                            child: Semantics(
                              header: true,
                              child: Text(
                                liveDayHeader(
                                  t,
                                  locale,
                                  entry.key,
                                  now,
                                ).toUpperCase(),
                                style: JcfText.eyebrow.copyWith(
                                  color: JcfColors.ink500,
                                ),
                              ),
                            ),
                          ),
                          for (final card in entry.value) ...[
                            UpcomingStreamRow(card: card, now: now),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
