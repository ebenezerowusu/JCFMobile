import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'live_catalog.dart';
import 'live_hub_screen.dart' show LivePage;
import 'live_models.dart';
import 'live_playback_controller.dart';
import 'live_player_screen.dart' show livePlaybackControllerFactoryProvider;
import 'live_widgets.dart';
import 'replay_progress.dart';
import 'restricted_stream_view.dart';

/// Replays (designs 9.10–9.12): the library, a replay's page with its
/// chapters, and the replay player, which remembers where the reader
/// stopped (on this phone, and on the server for a member).

String replayRoute(String id) => '/live/replays/$id';

String replayPlayRoute(String id, {Duration? at}) =>
    '/live/replays/$id/play${at == null ? '' : '?t=${at.inSeconds}'}';

/// How far through [card] the reader is, from this phone or the server.
double _cardProgress(LiveStreamCard card, ReplayPosition? local) {
  final duration = card.replayDurationSeconds ?? local?.durationSeconds ?? 0;
  if (card.completed) return 1;
  final server = duration > 0 ? card.progressSeconds / duration : 0.0;
  return max(local?.fraction ?? 0, server).clamp(0.0, 1.0);
}

// ---------------------------------------------------------------------------
// 9.10 Replay library
// ---------------------------------------------------------------------------

class ReplayLibraryScreen extends ConsumerStatefulWidget {
  const ReplayLibraryScreen({super.key});

  @override
  ConsumerState<ReplayLibraryScreen> createState() =>
      _ReplayLibraryScreenState();
}

class _ReplayLibraryScreenState extends ConsumerState<ReplayLibraryScreen> {
  String _category = '';
  List<String> _categories = const [];
  final _rows = <LiveStreamCard>[];
  int? _nextPage;
  bool _loading = true;
  bool _failed = false;

  /// Bumped so an older load never lands on a newer filter.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    final run = reset ? ++_run : _run;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(liveCatalogRepositoryProvider)
          .replays(category: _category, page: reset ? 1 : (_nextPage ?? 1));
      if (!mounted || run != _run) return;
      setState(() {
        if (reset) _rows.clear();
        _rows.addAll(page.results);
        _nextPage = page.nextPage;
        // Chips come from the unfiltered first page, so they stay put.
        if (reset && _category.isEmpty) _categories = page.categories;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || run != _run) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final local = ref.watch(replayProgressProvider);
    return LivePage(
      title: t.liveReplaysTitle,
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
                      onTap: () {
                        setState(() => _category = c);
                        _load(reset: true);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                children: [
                  if (_rows.isEmpty && _loading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_rows.isEmpty && _failed)
                    LiveMessage(
                      icon: Icons.wifi_off_rounded,
                      title: t.liveLoadError,
                      actionLabel: t.learnRetryLoad,
                      onAction: () => _load(reset: true),
                    )
                  else if (_rows.isEmpty)
                    LiveMessage(
                      icon: Icons.video_library_outlined,
                      title: t.liveNoReplays,
                    ),
                  for (final card in _rows) ...[
                    _ReplayRow(
                      card: card,
                      progress: _cardProgress(card, local[card.id]),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_nextPage != null && _rows.isNotEmpty)
                    JcfButton(
                      key: const ValueKey('replays-load-more'),
                      label: t.liveLoadMore,
                      variant: JcfButtonVariant.soft,
                      loading: _loading,
                      onPressed: () => _load(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplayRow extends StatelessWidget {
  const _ReplayRow({required this.card, required this.progress});

  final LiveStreamCard card;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final date = card.startsAt.year == now.year
        ? DateFormat('d MMM', locale).format(card.startsAt)
        : DateFormat('MMM yyyy', locale).format(card.startsAt);
    final meta = [
      date,
      if (card.facilitatorName.isNotEmpty) card.facilitatorName,
    ].join(' · ');
    final length = card.replayDurationSeconds;
    // A narrower thumbnail leaves room for large text.
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final thumbWidth = scale > 1.3 ? 92.0 : 120.0;
    return Semantics(
      button: true,
      label: [
        card.title,
        meta,
        if (length != null && length > 0) replayLengthLabel(t, length),
        if (!card.access.allowed) t.liveLocked,
        if (progress >= 1)
          t.liveWatched
        else if (progress > 0)
          t.historyWatched((progress * 100).round()),
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push(replayRoute(card.id)),
        child: Row(
          children: [
            LiveThumb(
              url: card.posterUrl,
              width: thumbWidth,
              height: thumbWidth * 0.6,
              badge: replayBadge(card),
              progress: progress,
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
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      LiveAccessBadge(tier: card.access.requiredTier),
                      if (!card.access.allowed) ...[
                        const Icon(
                          Icons.lock_rounded,
                          size: 15,
                          color: JcfColors.ink400,
                        ),
                      ],
                    ],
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

// ---------------------------------------------------------------------------
// 9.11 Replay detail
// ---------------------------------------------------------------------------

class ReplayDetailScreen extends ConsumerStatefulWidget {
  const ReplayDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<ReplayDetailScreen> createState() => _ReplayDetailScreenState();
}

class _ReplayDetailScreenState extends ConsumerState<ReplayDetailScreen> {
  bool _saving = false;

  void _back() =>
      context.canPop() ? context.pop() : context.go('/live/replays');

  Future<void> _toggleSave(LiveEventDetail event) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.signInToSave),
          action: SnackBarAction(
            label: t.signIn,
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(liveRepositoryProvider)
          .setSaved(event.id, saved: !event.saved);
      ref.invalidate(liveEventProvider(event.id));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(liveEventProvider(widget.eventId));
    final event = async.asData?.value;
    if (event == null) {
      return LivePage(
        title: t.replayTitle,
        background: JcfColors.white,
        body: async.hasError
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  LiveMessage(
                    icon: Icons.videocam_off_rounded,
                    title: async.error is LiveEventNotFound
                        ? t.streamUnavailable
                        : t.liveLoadError,
                    actionLabel: t.learnRetryLoad,
                    onAction: () =>
                        ref.invalidate(liveEventProvider(widget.eventId)),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (!event.access.allowed) {
      return RestrictedStreamView(event: event, onBack: _back);
    }

    final replay = event.replay;
    final ready = event.isReplay && (replay?.ready ?? false);
    final progress = ref.watch(replayProgressProvider);
    final resumeSeconds = ref
        .read(replayProgressProvider.notifier)
        .resumeAt(event.id, serverSeconds: replay?.progressSeconds ?? 0);
    final watchedAll = progress[event.id]?.completed ?? false;
    final width = MediaQuery.sizeOf(context).width;
    final length = replay?.durationSeconds;
    final line = [
      if (event.facilitator case final f?) f.displayName,
      if (length != null && length > 0) replayLengthLabel(t, length),
      if (watchedAll)
        t.liveWatched
      else if (resumeSeconds > 0)
        t.liveStoppedAt(formatClock(Duration(seconds: resumeSeconds))),
    ].join(' · ');
    final chapters = replay?.chapters ?? const <ReplayChapter>[];

    return Scaffold(
      backgroundColor: JcfColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: JcfColors.cosmic900,
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RemoteImage(
                      url: replay?.thumbnailUrl.isNotEmpty ?? false
                          ? replay!.thumbnailUrl
                          : event.posterUrl,
                      asset:
                          '$liveAssets/live_now_player_replay_thumbnail.webp',
                      width: width,
                      height: width * 9 / 16,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(color: Color(0x4D060E4A)),
                    ),
                    if (ready)
                      Center(
                        child: Semantics(
                          button: true,
                          label: resumeSeconds > 0
                              ? t.liveResumeReplay
                              : t.livePlayReplay,
                          excludeSemantics: true,
                          child: Material(
                            key: const ValueKey('replay-detail-play'),
                            color: Colors.white,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  context.push(replayPlayRoute(event.id)),
                              child: const SizedBox(
                                width: 64,
                                height: 64,
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  size: 36,
                                  color: JcfColors.blue700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            event.status == LiveStatus.replayProcessing
                                ? t.replayProcessing
                                : t.liveReplayNotReady,
                            textAlign: TextAlign.center,
                            style: JcfText.title.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      top: 4,
                      start: 6,
                      child: JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onDark: true,
                        onPressed: _back,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('replay-detail'),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    JcfBadge(label: t.replayTitle, tone: JcfTone.live),
                    LiveAccessBadge(tier: event.access.requiredTier),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(event.title, style: JcfText.h2),
                ),
                if (line.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(line, style: JcfText.small),
                ],
                if (!ready && event.status == LiveStatus.live) ...[
                  const SizedBox(height: 12),
                  JcfButton(
                    label: t.liveOpenStream,
                    onPressed: () =>
                        context.pushReplacement('/live/${event.id}'),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('replay-detail-save'),
                        label: event.saved ? t.savedLabel2 : t.saveAction,
                        icon: event.saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: JcfButtonSize.small,
                        variant: JcfButtonVariant.soft,
                        onPressed: _saving ? null : () => _toggleSave(event),
                      ),
                    ),
                    if (event.sharingAllowed &&
                        event.canonicalUrl.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: JcfButton(
                          key: const ValueKey('replay-detail-share'),
                          label: t.shareLabel,
                          icon: Icons.share_rounded,
                          size: JcfButtonSize.small,
                          variant: JcfButtonVariant.soft,
                          onPressed: () => SharePlus.instance.share(
                            ShareParams(text: event.canonicalUrl),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (chapters.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    t.learnChapters.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                  ),
                  const SizedBox(height: 4),
                  for (final c in chapters)
                    _ChapterRow(
                      chapter: c,
                      onTap: ready
                          ? () => context.push(
                              replayPlayRoute(event.id, at: c.at),
                            )
                          : null,
                    ),
                ],
                if (event.fullDescription.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    t.liveAboutSession.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    event.fullDescription,
                    style: JcfText.body.copyWith(color: JcfColors.ink700),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({required this.chapter, this.onTap, this.current = false});

  final ReplayChapter chapter;
  final VoidCallback? onTap;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final time = formatClock(chapter.at);
    return Semantics(
      button: onTap != null,
      label: current
          ? t.playerChapterSemantics(time, chapter.title)
          : t.learnChapterSemantics(time, chapter.title),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: current ? JcfColors.blue600 : JcfColors.sky100,
                    borderRadius: BorderRadius.circular(JcfRadii.pill),
                  ),
                  child: Text(
                    time,
                    textScaler: TextScaler.noScaling,
                    style: JcfText.meta.copyWith(
                      fontWeight: FontWeight.w700,
                      color: current ? Colors.white : JcfColors.blue700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    chapter.title,
                    style: JcfText.body.copyWith(
                      color: JcfColors.ink900,
                      fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (current)
                  JcfBadge(label: t.playerChapterNow, tone: JcfTone.blue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 9.12 Replay player
// ---------------------------------------------------------------------------

/// The speeds the replay player cycles through.
const replaySpeeds = [1.0, 1.25, 1.5, 2.0, 0.75];

/// The chapter playing at [position] (the last one started).
int? chapterAt(List<ReplayChapter> chapters, Duration position) {
  int? index;
  for (final (i, c) in chapters.indexed) {
    if (c.at <= position) index = i;
  }
  return index;
}

class ReplayPlayerScreen extends ConsumerStatefulWidget {
  const ReplayPlayerScreen({super.key, required this.eventId, this.startAt});

  final String eventId;

  /// A chapter's start, from the replay page; otherwise where the reader
  /// stopped.
  final Duration? startAt;

  @override
  ConsumerState<ReplayPlayerScreen> createState() => _ReplayPlayerScreenState();
}

class _ReplayPlayerScreenState extends ConsumerState<ReplayPlayerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  LivePlaybackController? _player;
  late final TabController _tabs = TabController(length: 3, vsync: this);
  late final ReplayProgressController _progress = ref.read(
    replayProgressProvider.notifier,
  );
  String? _initializedUrl;
  bool _fullScreen = false;
  bool _chatReplay = true;
  Timer? _saveTimer;
  Duration _lastSaved = Duration.zero;

  /// The live chat as it happened, oldest first.
  List<LiveChatMessage> _chat = const [];
  bool _chatLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Every 15 seconds of playback is kept; the server hears every minute.
    var ticks = 0;
    _saveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final state = _player?.value;
      if (state == null || !state.playing) return;
      ticks++;
      _save(sync: ticks % 4 == 0);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    _save(sync: true);
    _player?.dispose();
    _tabs.dispose();
    if (_fullScreen) _restoreSystemChrome();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _player?.pause();
      _save(sync: true);
    }
  }

  void _save({bool sync = false}) {
    final state = _player?.value;
    if (state == null || !state.initialized) return;
    if (state.position == _lastSaved && !sync) return;
    _lastSaved = state.position;
    _progress.record(
      widget.eventId,
      state.position,
      state.duration,
      sync: sync,
    );
  }

  Future<void> _ensurePlayer(LiveEventDetail event) async {
    final url = event.playableUrl;
    if (!event.isReplay || url == null || url.isEmpty) return;
    if (url == _initializedUrl) return;
    _initializedUrl = url;
    final player = ref.read(livePlaybackControllerFactoryProvider)();
    _player?.dispose();
    _player = player;
    player.addListener(_onPlayback);
    await player.initialize(url, captionsUrl: event.replay?.captionsUrl ?? '');
    if (!mounted) return;
    await _progress.ensureLoaded();
    final start =
        widget.startAt ??
        Duration(
          seconds: _progress.resumeAt(
            event.id,
            serverSeconds: event.replay?.progressSeconds ?? 0,
          ),
        );
    if (start > Duration.zero) await player.seekTo(start);
    await player.play();
    if (mounted) setState(() {});
    _loadChat(event);
  }

  bool _wasPlaying = false;

  void _onPlayback() {
    final player = _player;
    if (player == null || !mounted) return;
    final playing = player.value.playing;
    // A pause is a natural moment to remember the place.
    if (_wasPlaying && !playing) _save(sync: true);
    _wasPlaying = playing;
    setState(() {});
  }

  /// The chat as it happened, read page by page through the same cursor
  /// the live chat uses (at most 500 messages).
  Future<void> _loadChat(LiveEventDetail event) async {
    if (!event.chat.enabled) {
      setState(() => _chatLoaded = true);
      return;
    }
    final repo = ref.read(liveRepositoryProvider);
    final all = <LiveChatMessage>[];
    String? cursor;
    try {
      for (var i = 0; i < 10; i++) {
        final page = await repo.chat(event.id, after: cursor);
        final rows = page.messages.where((m) => !m.deleted).toList();
        all.addAll(rows);
        if (page.messages.length < 50 || page.messages.isEmpty) break;
        cursor = page.messages.last.id;
      }
    } catch (_) {
      // Signed out of a members' chat, or offline: no chat replay.
    }
    if (!mounted) return;
    setState(() {
      _chat = all;
      _chatLoaded = true;
    });
  }

  void _setFullScreen(bool on) {
    setState(() => _fullScreen = on);
    if (on) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      _restoreSystemChrome();
    }
  }

  static void _restoreSystemChrome() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(const []);
  }

  void _back() {
    if (_fullScreen) {
      _setFullScreen(false);
      return;
    }
    context.canPop() ? context.pop() : context.go(replayRoute(widget.eventId));
  }

  void _seek(Duration to) {
    _player?.seekTo(to);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(liveEventProvider(widget.eventId));
    final event = async.asData?.value;
    if (event == null) {
      return LivePage(
        title: t.replayTitle,
        background: JcfColors.white,
        body: async.hasError
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  LiveMessage(
                    icon: Icons.videocam_off_rounded,
                    title: t.liveLoadError,
                    actionLabel: t.learnRetryLoad,
                    onAction: () =>
                        ref.invalidate(liveEventProvider(widget.eventId)),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (!event.access.allowed) {
      return RestrictedStreamView(event: event, onBack: _back);
    }
    if (!event.isReplay || !(event.replay?.ready ?? false)) {
      return LivePage(
        title: event.title,
        background: JcfColors.white,
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            LiveMessage(
              icon: Icons.hourglass_top_rounded,
              title: event.status == LiveStatus.replayProcessing
                  ? t.replayProcessing
                  : t.liveReplayNotReady,
            ),
          ],
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ensurePlayer(event);
    });

    final state = _player?.value ?? const LivePlaybackState();
    final chapters = event.replay!.chapters;
    final current = chapterAt(chapters, state.position);
    final stage = _ReplayStage(
      event: event,
      player: _player,
      state: state,
      fullScreen: _fullScreen,
      onBack: _back,
      onSeek: _seek,
      onToggleFullScreen: () => _setFullScreen(!_fullScreen),
    );

    if (_fullScreen) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _setFullScreen(false);
        },
        child: Scaffold(
          backgroundColor: JcfColors.cosmic900,
          body: Center(child: stage),
        ),
      );
    }

    final visibleChat = [
      for (final m in _chat)
        if (m.createdAt.difference(event.startsAt) <= state.position) m,
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: JcfColors.white,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: JcfColors.cosmic900,
              child: Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top,
                ),
                child: stage,
              ),
            ),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(event.title, style: JcfText.h3),
                          ),
                          if (event.chat.enabled)
                            MergeSemantics(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t.liveChatReplayToggle,
                                      style: JcfText.small.copyWith(
                                        color: JcfColors.ink900,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  JcfSwitch(
                                    key: const ValueKey('replay-chat-toggle'),
                                    value: _chatReplay,
                                    onChanged: (v) =>
                                        setState(() => _chatReplay = v),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: TabBar(
                      controller: _tabs,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsetsDirectional.only(start: 18),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      labelColor: JcfColors.blue700,
                      unselectedLabelColor: JcfColors.ink400,
                      indicatorColor: JcfColors.blue600,
                      indicatorSize: TabBarIndicatorSize.label,
                      dividerColor: JcfColors.line,
                      labelStyle: JcfText.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      tabs: [
                        Tab(text: t.liveTabChatReplay),
                        Tab(text: t.learnChapters),
                        Tab(text: t.liveTabNotes),
                      ],
                    ),
                  ),
                ],
                body: TabBarView(
                  controller: _tabs,
                  children: [
                    _ChatReplay(
                      enabled: event.chat.enabled && _chatReplay,
                      loaded: _chatLoaded,
                      messages: visibleChat,
                      startsAt: event.startsAt,
                    ),
                    ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        if (chapters.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(t.liveNoChapters, style: JcfText.small),
                          ),
                        for (final (i, c) in chapters.indexed)
                          _ChapterRow(
                            chapter: c,
                            current: i == current,
                            onTap: () => _seek(c.at),
                          ),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      children: [
                        SelectableText(
                          event.fullDescription.isNotEmpty
                              ? event.fullDescription
                              : t.liveNoNotes,
                          style: JcfText.body.copyWith(color: JcfColors.ink700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (chapters.length > 1)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: JcfButton(
                          key: const ValueKey('replay-prev-chapter'),
                          label: t.livePrevChapter,
                          size: JcfButtonSize.small,
                          variant: JcfButtonVariant.soft,
                          onPressed: (current ?? 0) > 0
                              ? () => _seek(chapters[current! - 1].at)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: JcfButton(
                          key: const ValueKey('replay-next-chapter'),
                          label: t.liveNextChapter,
                          size: JcfButtonSize.small,
                          variant: JcfButtonVariant.soft,
                          onPressed: (current ?? -1) < chapters.length - 1
                              ? () => _seek(chapters[(current ?? -1) + 1].at)
                              : null,
                        ),
                      ),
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

class _ChatReplay extends StatelessWidget {
  const _ChatReplay({
    required this.enabled,
    required this.loaded,
    required this.messages,
    required this.startsAt,
  });

  final bool enabled;
  final bool loaded;
  final List<LiveChatMessage> messages;
  final DateTime startsAt;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!enabled) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            t.liveChatReplayOff,
            textAlign: TextAlign.center,
            style: JcfText.small,
          ),
        ),
      );
    }
    if (!loaded) return const Center(child: CircularProgressIndicator());
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            t.liveChatReplayEmpty,
            textAlign: TextAlign.center,
            style: JcfText.small,
          ),
        ),
      );
    }
    // Newest at the bottom, kept in view as the replay plays.
    final shown = messages.length > 60
        ? messages.sublist(messages.length - 60)
        : messages;
    return ListView.builder(
      key: const ValueKey('replay-chat'),
      reverse: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final m = shown[shown.length - 1 - i];
        final offset = m.createdAt.difference(startsAt);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatClock(offset.isNegative ? Duration.zero : offset),
                textScaler: TextScaler.noScaling,
                style: JcfText.meta.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.blue700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${m.displayName} ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: JcfColors.ink900,
                        ),
                      ),
                      TextSpan(text: m.text),
                    ],
                  ),
                  style: JcfText.small.copyWith(color: JcfColors.ink700),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The replay's video with its controls: play, the scrubber with time,
/// speed, captions and full screen.
class _ReplayStage extends StatelessWidget {
  const _ReplayStage({
    required this.event,
    required this.player,
    required this.state,
    required this.fullScreen,
    required this.onBack,
    required this.onSeek,
    required this.onToggleFullScreen,
  });

  final LiveEventDetail event;
  final LivePlaybackController? player;
  final LivePlaybackState state;
  final bool fullScreen;
  final VoidCallback onBack;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onToggleFullScreen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final duration = state.duration > Duration.zero
        ? state.duration
        : Duration(seconds: event.replay?.durationSeconds ?? 0);
    final hasCaptions = event.replay?.captionsUrl.isNotEmpty ?? false;
    final speedLabel = t.playerSpeedValue(
      NumberFormat(
        '0.0#',
        Localizations.localeOf(context).toString(),
      ).format(state.speed),
    );
    final white = JcfText.meta.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    Widget control(String label, IconData icon, VoidCallback? onTap) =>
        IconButton(
          tooltip: label,
          onPressed: onTap,
          constraints: const BoxConstraints.tightFor(
            width: JcfSpacing.minTap,
            height: JcfSpacing.minTap,
          ),
          icon: Icon(icon, color: Colors.white, size: 24),
        );

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: JcfColors.cosmic900,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (state.initialized && player != null)
              player!.buildSurface()
            else
              RemoteImage(
                url: event.replay?.thumbnailUrl ?? event.posterUrl,
                asset: '$liveAssets/live_now_player_replay_thumbnail.webp',
                width: width,
                height: width * 9 / 16,
              ),
            if (state.hasError)
              Center(
                child: JcfButton(
                  label: t.retryLabel,
                  icon: Icons.refresh_rounded,
                  variant: JcfButtonVariant.white,
                  size: JcfButtonSize.small,
                  expand: false,
                  onPressed: () => player?.retry(),
                ),
              )
            else if (state.buffering)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            if (state.captionsOn && state.captionText.isNotEmpty)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 70,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    color: JcfTone.dark.surface,
                    child: Text(
                      state.captionText,
                      textAlign: TextAlign.center,
                      style: JcfText.small.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
            PositionedDirectional(
              top: 4,
              start: 6,
              end: 10,
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onDark: true,
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  JcfBadge(label: t.replayTitle, tone: JcfTone.dark),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00060E4A), Color(0xD9060E4A)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 28,
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            activeTrackColor: JcfColors.live,
                            inactiveTrackColor: Colors.white.withValues(
                              alpha: 0.3,
                            ),
                            thumbColor: JcfColors.live,
                          ),
                          child: Slider(
                            key: const ValueKey('replay-scrubber'),
                            value: state.position.inSeconds.toDouble().clamp(
                              0,
                              max(1, duration.inSeconds).toDouble(),
                            ),
                            max: max(1, duration.inSeconds).toDouble(),
                            semanticFormatterCallback: (v) =>
                                formatClock(Duration(seconds: v.round())),
                            onChanged: (v) =>
                                onSeek(Duration(seconds: v.round())),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          control(
                            state.playing ? t.pauseLabel : t.playLabel,
                            state.playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            () => state.playing
                                ? player?.pause()
                                : player?.play(),
                          ),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                '${formatClock(state.position)} / '
                                '${formatClock(duration)}',
                                textScaler: TextScaler.noScaling,
                                style: white,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: '${t.playerSpeed}, $speedLabel',
                            excludeSemantics: true,
                            child: InkResponse(
                              key: const ValueKey('replay-speed'),
                              onTap: () {
                                final i = replaySpeeds.indexOf(state.speed);
                                player?.setSpeed(
                                  replaySpeeds[(i + 1) % replaySpeeds.length],
                                );
                              },
                              child: SizedBox(
                                width: JcfSpacing.minTap,
                                height: JcfSpacing.minTap,
                                child: Center(
                                  child: Text(
                                    speedLabel,
                                    textScaler: TextScaler.noScaling,
                                    style: white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (hasCaptions)
                            Semantics(
                              button: true,
                              toggled: state.captionsOn,
                              label: t.captionsLabel,
                              excludeSemantics: true,
                              child: InkResponse(
                                key: const ValueKey('replay-captions'),
                                onTap: () =>
                                    player?.setCaptions(!state.captionsOn),
                                child: SizedBox(
                                  width: JcfSpacing.minTap,
                                  height: JcfSpacing.minTap,
                                  child: Center(
                                    child: Text(
                                      'CC',
                                      textScaler: TextScaler.noScaling,
                                      style: white.copyWith(
                                        decoration: state.captionsOn
                                            ? TextDecoration.underline
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          control(
                            fullScreen
                                ? t.exitFullScreenLabel
                                : t.fullScreenLabel,
                            fullScreen
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            onToggleFullScreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
