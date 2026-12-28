import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../../core/remote_image.dart' show RemoteImage;
import '../events/event_reminders.dart' show eventClockProvider;
import '../sessions/live_questions_panel.dart';
import 'live_chat_panel.dart';
import 'live_give_sheet.dart';
import 'live_models.dart';
import 'live_panels.dart';
import 'live_playback_controller.dart';
import 'restricted_stream_view.dart';

const _assets = 'assets/images/live_now_player';

/// Builds the playback engine. Overridden in tests with an inert one.
final livePlaybackControllerFactoryProvider =
    Provider<LivePlaybackController Function()>(
      (ref) => VideoPlayerPlaybackController.new,
    );

/// Live now (designs 4.6 and 9.2–9.4, 9.7–9.9, 9.13, 9.14): a focused
/// player route with no bottom navigation. The video sits edge to edge
/// under the status bar with its status overlaid; below it the title,
/// Share / Save / Give, and Chat, Questions and About tabs (Questions is
/// the session's Q&A queue, design 10.9; D-99 resolved).
///
/// What sits below the video follows the stream's state: the stream
/// detail with Remind me before the join window (9.2), the waiting room's
/// tips inside it (9.14), the warm close once it ends (9.9). A stream the
/// reader may not open shows who it is for instead (9.13).
class LivePlayerScreen extends ConsumerStatefulWidget {
  const LivePlayerScreen({
    super.key,
    required this.eventId,
    this.openQuestions = false,
  });

  final String eventId;

  /// Opens on the Questions tab (joining a live Q&A, design 10.9).
  final bool openQuestions;

  @override
  ConsumerState<LivePlayerScreen> createState() => _LivePlayerScreenState();
}

class _LivePlayerScreenState extends ConsumerState<LivePlayerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  LivePlaybackController? _player;
  TabController? _tabs;

  /// Identifies this device's viewer session; sent only once playback runs.
  late final String _viewerKey =
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}';
  Timer? _heartbeat;
  Timer? _statusPoll;
  bool _viewerSessionOpen = false;
  bool _controlsVisible = true;
  Timer? _hideControls;
  String? _initializedUrl;
  bool _saving = false;
  bool _fullScreen = false;

  /// How long this screen has played the stream ("You watched", 9.9).
  final _watched = Stopwatch();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.openQuestions ? 1 : 0,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeat?.cancel();
    _statusPoll?.cancel();
    _hideControls?.cancel();
    _endViewerSession();
    _player?.dispose();
    _tabs?.dispose();
    if (_fullScreen) _restoreSystemChrome();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No background audio for a session the viewer stepped away from.
    if (state == AppLifecycleState.paused) {
      _player?.pause();
    } else if (state == AppLifecycleState.resumed) {
      // Reconcile status rather than assuming the stream is still running.
      ref.invalidate(liveEventProvider(widget.eventId));
    }
  }

  // --- status polling & countdown -------------------------------------

  /// Backs off when the event is far away and tightens near start time,
  /// so the server is not polled needlessly.
  Duration _pollInterval(LiveEventDetail event) {
    final until = event.startsAt.difference(DateTime.now());
    if (until > const Duration(minutes: 15)) return const Duration(minutes: 5);
    if (until > Duration.zero) return const Duration(seconds: 45);
    return const Duration(seconds: 15);
  }

  void _syncTimers(LiveEventDetail event) {
    final wanted = event.status.isBeforeStart;
    if (wanted == (_statusPoll?.isActive ?? false)) return;
    _statusPoll?.cancel();
    if (!wanted) return;
    // Only the status poll lives here. The countdown ticks inside its own
    // widget so a second passing never rebuilds the player.
    _statusPoll = Timer.periodic(_pollInterval(event), (_) {
      if (mounted) ref.invalidate(liveEventProvider(widget.eventId));
    });
  }

  // --- playback --------------------------------------------------------

  Future<void> _ensurePlayer(LiveEventDetail event) async {
    final url = event.playableUrl;
    if (url == null || url.isEmpty || url == _initializedUrl) return;
    _initializedUrl = url;
    final player = ref.read(livePlaybackControllerFactoryProvider)();
    _player?.dispose();
    _player = player;
    player.addListener(_onPlayback);
    await player.initialize(url, captionsUrl: _captionsUrl(event));
    if (!mounted) return;
    setState(() {});
  }

  void _onPlayback() {
    final player = _player;
    if (player == null || !mounted) return;
    // A viewer only counts once something is actually playing.
    if (player.value.playing && !_viewerSessionOpen) {
      _startViewerSession();
    }
    if (player.value.playing) {
      _watched.start();
    } else {
      _watched.stop();
    }
    setState(() {});
  }

  void _startViewerSession() {
    _viewerSessionOpen = true;
    final repo = ref.read(liveRepositoryProvider);
    repo.heartbeat(widget.eventId, _viewerKey).catchError((_) => 0);
    _heartbeat = Timer.periodic(const Duration(seconds: 45), (_) {
      repo.heartbeat(widget.eventId, _viewerKey).catchError((_) => 0);
    });
  }

  void _endViewerSession() {
    if (!_viewerSessionOpen) return;
    _viewerSessionOpen = false;
    ref
        .read(liveRepositoryProvider)
        .endViewerSession(widget.eventId, _viewerKey)
        .catchError((_) {});
  }

  void _flashControls() {
    setState(() => _controlsVisible = true);
    _hideControls?.cancel();
    _hideControls = Timer(const Duration(seconds: 4), () {
      if (mounted && (_player?.value.playing ?? false)) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  /// The captions file for whatever is playing; empty when there is none.
  static String _captionsUrl(LiveEventDetail event) =>
      (event.isReplay
          ? event.replay?.captionsUrl
          : event.stream?.captionsUrl) ??
      '';

  // --- full screen -----------------------------------------------------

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

  // --- actions ---------------------------------------------------------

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
          .setSaved(widget.eventId, saved: !event.saved);
      ref.invalidate(liveEventProvider(widget.eventId));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _react(String kind) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(SnackBar(content: Text(t.signInToParticipate)));
      return;
    }
    try {
      await ref.read(liveRepositoryProvider).react(widget.eventId, kind);
    } catch (_) {
      // Rate-limited or offline; nothing worth interrupting playback for.
    }
  }

  /// Give (9.8): the sheet over the stream, then the shared checkout
  /// above it; the stream keeps playing. Without giving data from the
  /// server, the stream's cause page, else the causes list.
  Future<void> _give(LiveEventDetail event) async {
    if (!event.canGiveHere) {
      final slug = event.giveCauseSlug;
      context.push(slug.isEmpty ? '/give' : '/give/causes/$slug');
      return;
    }
    final gift = await LiveGiveSheet.show(context, event);
    if (gift == null || !mounted) return;
    final confirmed = await openLiveGiftCheckout(context, ref, event, gift);
    if (confirmed && mounted) {
      ref.invalidate(liveEventProvider(widget.eventId));
    }
  }

  void _back() {
    if (_fullScreen) {
      _setFullScreen(false);
      return;
    }
    context.canPop() ? context.pop() : context.go('/home');
  }

  Future<void> _copyLink(LiveEventDetail event) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: event.canonicalUrl));
    messenger.showSnackBar(SnackBar(content: Text(t.linkCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(liveEventProvider(widget.eventId));
    final event = async.asData?.value;

    if (event == null) {
      return Scaffold(
        backgroundColor: JcfColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: _back,
                ),
              ),
              Expanded(
                child: async.hasError
                    ? _ErrorView(
                        notFound: async.error is LiveEventNotFound,
                        onRetry: () =>
                            ref.invalidate(liveEventProvider(widget.eventId)),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    }

    // A stream the reader may not open explains who it is for (9.13).
    if (!event.access.allowed) {
      return RestrictedStreamView(event: event, onBack: _back);
    }

    // Keep timers and the engine in step with the latest payload.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncTimers(event);
      _ensurePlayer(event);
    });

    final stage = _Stage(
      event: event,
      player: _player,
      controlsVisible: _controlsVisible,
      fullScreen: _fullScreen,
      hasCaptions: _captionsUrl(event).isNotEmpty,
      onBack: _back,
      onTapSurface: _flashControls,
      onTogglePlay: () {
        final player = _player;
        if (player == null) return;
        player.value.playing ? player.pause() : player.play();
        _flashControls();
      },
      onToggleMute: () {
        final player = _player;
        if (player == null) return;
        player.setMuted(!player.value.muted);
        _flashControls();
      },
      onToggleCaptions: () {
        final player = _player;
        if (player == null) return;
        player.setCaptions(!player.value.captionsOn);
        _flashControls();
      },
      onToggleFullScreen: () => _setFullScreen(!_fullScreen),
      onGoLive: () => _player?.jumpToLive(),
      onRetry: () => _player?.retry(),
      onRefreshStatus: () => ref.invalidate(liveEventProvider(widget.eventId)),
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

    final now = ref.read(eventClockProvider)();
    final ended =
        event.status == LiveStatus.ended ||
        event.status == LiveStatus.replayProcessing;
    final waiting = event.status.isBeforeStart;
    final Widget below;
    if (event.isPreLive(now)) {
      below = StreamDetailBody(event: event);
    } else if (ended) {
      below = StreamEndedView(
        event: event,
        watched: _watched.elapsed,
        onGive: () => _give(event),
        onRefresh: () => ref.invalidate(liveEventProvider(widget.eventId)),
      );
    } else {
      below = NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: _EventInfo(
              event: event,
              saving: _saving,
              onShare: () => SharePlus.instance.share(
                // Only ever the canonical page, never the stream.
                ShareParams(text: event.canonicalUrl),
              ),
              onSave: () => _toggleSave(event),
              onGive: () => _give(event),
              onReact: () => _react('appreciate'),
            ),
          ),
          if (waiting)
            SliverToBoxAdapter(
              child: WaitingRoomTips(onOpenChat: () => _tabs?.animateTo(0)),
            ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabsHeader(
              height: MediaQuery.textScalerOf(context).scale(15) + 34,
              tabs: TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsetsDirectional.only(start: 18),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                labelColor: JcfColors.blue700,
                unselectedLabelColor: JcfColors.ink400,
                indicatorColor: JcfColors.blue600,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                labelStyle: JcfText.body.copyWith(fontWeight: FontWeight.w700),
                unselectedLabelStyle: JcfText.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                tabs: [
                  Tab(text: t.chatTab),
                  // The session's Q&A (design 10.9, D-99 resolved).
                  Tab(text: t.qaQuestionsTab),
                  Tab(text: t.aboutTab),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _MinHeight(
              child: LiveChatPanel(eventId: widget.eventId, config: event.chat),
            ),
            _MinHeight(
              child: LiveQuestionsPanel(
                sessionId: widget.eventId,
                enabled: event.questionsEnabled,
                hostName: event.facilitator?.displayName ?? '',
              ),
            ),
            _AboutTab(event: event, onCopyLink: () => _copyLink(event)),
          ],
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: JcfColors.white,
        body: Column(
          children: [
            // Navy behind the status bar, the video edge to edge below it.
            ColoredBox(
              color: JcfColors.cosmic900,
              child: Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top,
                ),
                child: stage,
              ),
            ),
            Expanded(child: below),
          ],
        ),
      ),
    );
  }
}

/// Keeps the chat usable while the title block above still takes most of
/// the page (large text on a small phone): below [minHeight] it scrolls
/// as a whole instead of overflowing, until the title scrolls away.
class _MinHeight extends StatelessWidget {
  const _MinHeight({required this.child});

  final Widget child;

  static const minHeight = 160.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxHeight >= minHeight) return child;
      return SingleChildScrollView(
        child: SizedBox(height: minHeight, child: child),
      );
    },
  );
}

/// Pins the Chat / Questions / About tabs under the scrolling title.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  const _TabsHeader({required this.height, required this.tabs});

  final double height;
  final TabBar tabs;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Container(
        color: JcfColors.white,
        alignment: AlignmentDirectional.bottomStart,
        child: Stack(
          children: [
            const PositionedDirectional(
              start: 20,
              end: 20,
              bottom: 0,
              child: Divider(height: 1, thickness: 1, color: JcfColors.line),
            ),
            tabs,
          ],
        ),
      );

  @override
  bool shouldRebuild(_TabsHeader old) =>
      old.height != height || old.tabs != tabs;
}

/// The video area: poster, waiting room, player or an explanatory state,
/// always with the back button overlaid.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.event,
    required this.player,
    required this.controlsVisible,
    required this.fullScreen,
    required this.hasCaptions,
    required this.onBack,
    required this.onTapSurface,
    required this.onTogglePlay,
    required this.onToggleMute,
    required this.onToggleCaptions,
    required this.onToggleFullScreen,
    required this.onGoLive,
    required this.onRetry,
    required this.onRefreshStatus,
  });

  final LiveEventDetail event;
  final LivePlaybackController? player;
  final bool controlsVisible;
  final bool fullScreen;
  final bool hasCaptions;
  final VoidCallback onBack;
  final VoidCallback onTapSurface;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCaptions;
  final VoidCallback onToggleFullScreen;
  final VoidCallback onGoLive;
  final VoidCallback onRetry;
  final VoidCallback onRefreshStatus;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (event.status.isBeforeStart) {
      return _StageFrame(
        posterUrl: '',
        asset: '$_assets/live_now_player_waiting_room.webp',
        onBack: onBack,
        child: _WaitingRoom(event: event, onRefresh: onRefreshStatus),
      );
    }

    if (event.status == LiveStatus.cancelled ||
        event.status == LiveStatus.rescheduled) {
      return _StageFrame(
        posterUrl: event.posterUrl,
        asset: '$_assets/live_now_player_stream_poster.webp',
        onBack: onBack,
        child: _Notice(
          icon: Icons.event_busy_rounded,
          text: event.cancellationNote.isNotEmpty
              ? event.cancellationNote
              : (event.status == LiveStatus.cancelled
                    ? t.eventCancelled
                    : t.eventRescheduled),
        ),
      );
    }

    if (event.status == LiveStatus.replayProcessing) {
      return _StageFrame(
        posterUrl: event.replay?.thumbnailUrl ?? '',
        asset: '$_assets/live_now_player_replay_thumbnail.webp',
        onBack: onBack,
        child: _Notice(
          icon: Icons.hourglass_top_rounded,
          text: t.replayProcessing,
        ),
      );
    }

    if (event.status == LiveStatus.ended ||
        event.status == LiveStatus.unavailable) {
      return _StageFrame(
        posterUrl: event.posterUrl,
        asset: '$_assets/live_now_player_stream_poster.webp',
        onBack: onBack,
        child: event.status == LiveStatus.ended
            ? Column(
                key: const ValueKey('stage-ended'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  JcfBadge(label: t.liveSessionEnded, tone: JcfTone.dark),
                  const SizedBox(height: 10),
                  Text(
                    t.liveThanksForJoining,
                    textAlign: TextAlign.center,
                    style: JcfText.h2.copyWith(color: Colors.white),
                  ),
                ],
              )
            : _Notice(
                icon: Icons.videocam_off_rounded,
                text: t.streamUnavailable,
              ),
      );
    }

    // Playing (live or replay).
    final state = player?.value;
    final isLive = event.status == LiveStatus.live;
    final width = MediaQuery.sizeOf(context).width;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: GestureDetector(
        onTap: onTapSurface,
        child: ColoredBox(
          color: JcfColors.cosmic900,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (state?.initialized ?? false)
                player!.buildSurface()
              else
                RemoteImage(
                  url: event.posterUrl,
                  asset: event.isReplay
                      ? '$_assets/live_now_player_replay_thumbnail.webp'
                      : '$_assets/live_now_player_stream_poster.webp',
                  width: width,
                  height: width * 9 / 16,
                ),

              if (state?.hasError ?? false)
                Center(
                  child: JcfButton(
                    label: t.retryLabel,
                    icon: Icons.refresh_rounded,
                    variant: JcfButtonVariant.white,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: onRetry,
                  ),
                )
              else if (state?.buffering ?? false)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),

              if ((state?.captionsOn ?? false) &&
                  (state?.captionText.isNotEmpty ?? false))
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  bottom: controlsVisible ? 64 : 16,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: JcfTone.dark.surface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        state!.captionText,
                        textAlign: TextAlign.center,
                        style: JcfText.small.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ),

              if (controlsVisible)
                _PlayerControls(
                  playing: state?.playing ?? false,
                  muted: state?.muted ?? false,
                  captionsOn: state?.captionsOn ?? false,
                  hasCaptions: hasCaptions,
                  fullScreen: fullScreen,
                  isLive: isLive,
                  // A live stream shows no scrubber unless DVR is on.
                  showTimeline:
                      event.isReplay || (event.stream?.dvrEnabled ?? false),
                  position: state?.position ?? Duration.zero,
                  duration: state?.duration ?? Duration.zero,
                  onTogglePlay: onTogglePlay,
                  onToggleMute: onToggleMute,
                  onToggleCaptions: onToggleCaptions,
                  onToggleFullScreen: onToggleFullScreen,
                  onGoLive: onGoLive,
                  onSeek: (value) =>
                      player?.seekTo(Duration(seconds: value.round())),
                ),

              // Status is always visible; the controls fade during play.
              _TopOverlay(
                onBack: onBack,
                badges: [
                  if (isLive)
                    JcfBadge(
                      key: const ValueKey('live-badge'),
                      label: t.statusLive.toUpperCase(),
                      tone: JcfTone.live,
                      dot: true,
                    ),
                  if (event.isReplay)
                    JcfBadge(label: t.replayTitle, tone: JcfTone.dark),
                  if (event.viewerCountVisible)
                    JcfBadge(
                      key: const ValueKey('viewer-count'),
                      label: t.viewerCount(event.viewerCount),
                      tone: JcfTone.dark,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The back button and the status pills along the top of the video.
class _TopOverlay extends StatelessWidget {
  const _TopOverlay({required this.onBack, this.badges = const []});

  final VoidCallback onBack;
  final List<Widget> badges;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return PositionedDirectional(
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
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 6,
              children: badges,
            ),
          ),
        ],
      ),
    );
  }
}

class _StageFrame extends StatelessWidget {
  const _StageFrame({
    required this.posterUrl,
    required this.asset,
    required this.onBack,
    required this.child,
  });

  final String posterUrl;
  final String asset;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(
            url: posterUrl,
            asset: asset,
            width: width,
            height: width * 9 / 16,
          ),
          DecoratedBox(decoration: BoxDecoration(color: JcfTone.dark.surface)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 52, 16, 12),
            // Shrinks rather than overflows when the reader's text is
            // large and the video is short.
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
          _TopOverlay(onBack: onBack),
        ],
      ),
    );
  }
}

class _WaitingRoom extends StatefulWidget {
  const _WaitingRoom({required this.event, required this.onRefresh});

  final LiveEventDetail event;
  final VoidCallback onRefresh;

  @override
  State<_WaitingRoom> createState() => _WaitingRoomState();
}

class _WaitingRoomState extends State<_WaitingRoom> {
  Timer? _tick;
  Duration _untilStart = Duration.zero;
  bool _askedAtZero = false;

  @override
  void initState() {
    super.initState();
    _recompute();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _recompute());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _recompute() {
    if (!mounted) return;
    final remaining = widget.event.startsAt.difference(DateTime.now());
    // Never negative: at zero the server decides, not the device clock.
    final next = remaining.isNegative ? Duration.zero : remaining;
    if (next.inSeconds != _untilStart.inSeconds) {
      setState(() => _untilStart = next);
    }
    // At zero, ask the server once: the stream opens by itself (9.14).
    if (next == Duration.zero && !_askedAtZero) {
      _askedAtZero = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onRefresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final untilStart = _untilStart;
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    String two(int v) => v.toString().padLeft(2, '0');
    final hours = untilStart.inHours;
    final label = hours > 0
        ? '$hours:${two(untilStart.inMinutes % 60)}:${two(untilStart.inSeconds % 60)}'
        : '${two(untilStart.inMinutes)}:${two(untilStart.inSeconds % 60)}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          event.status == LiveStatus.startingSoon
              ? t.statusStartingSoon.toUpperCase()
              : t.statusScheduled.toUpperCase(),
          style: JcfText.eyebrow.copyWith(color: JcfColors.gold50),
        ),
        const SizedBox(height: 6),
        Text(
          '${DateFormat('EEE, d MMM', locale).format(event.startsAt)}'
          ' · ${DateFormat.jm(locale).format(event.startsAt)}',
          style: JcfText.title.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 6),
        // Never negative: at zero the app asks the server, it does not
        // assume the stream started.
        Text(
          untilStart == Duration.zero ? t.reconnecting : t.startsIn(label),
          style: JcfText.small.copyWith(color: JcfColors.sky200),
        ),
        const SizedBox(height: 8),
        Text(
          t.streamWillBeginHere,
          textAlign: TextAlign.center,
          style: JcfText.meta.copyWith(color: JcfColors.sky300),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: JcfText.title.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}

/// The control strip along the bottom of the video: play, mute, the red
/// progress line (a scrubber for replays and DVR), Go Live, captions and
/// full screen.
class _PlayerControls extends StatelessWidget {
  const _PlayerControls({
    required this.playing,
    required this.muted,
    required this.captionsOn,
    required this.hasCaptions,
    required this.fullScreen,
    required this.isLive,
    required this.showTimeline,
    required this.position,
    required this.duration,
    required this.onTogglePlay,
    required this.onToggleMute,
    required this.onToggleCaptions,
    required this.onToggleFullScreen,
    required this.onGoLive,
    required this.onSeek,
  });

  final bool playing;
  final bool muted;
  final bool captionsOn;
  final bool hasCaptions;
  final bool fullScreen;
  final bool isLive;
  final bool showTimeline;
  final Duration position;
  final Duration duration;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCaptions;
  final VoidCallback onToggleFullScreen;
  final VoidCallback onGoLive;
  final ValueChanged<double> onSeek;

  String _clock(Duration d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return d.inHours > 0
        ? '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}'
        : '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final behindLive =
        isLive &&
        showTimeline &&
        duration > Duration.zero &&
        (duration - position) > const Duration(seconds: 10);
    final clockStyle = JcfText.meta.copyWith(color: Colors.white);

    Widget control({
      required String label,
      required IconData icon,
      required VoidCallback onTap,
      bool? toggled,
    }) => Semantics(
      toggled: toggled,
      child: IconButton(
        tooltip: label,
        onPressed: onTap,
        constraints: const BoxConstraints.tightFor(
          width: JcfSpacing.minTap,
          height: JcfSpacing.minTap,
        ),
        icon: Icon(icon, color: Colors.white, size: 24),
      ),
    );

    return PositionedDirectional(
      start: 0,
      end: 0,
      bottom: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00060E4A), Color(0xCC060E4A)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showTimeline)
                Row(
                  children: [
                    const SizedBox(width: 8),
                    Text(_clock(position), style: clockStyle),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          activeTrackColor: JcfColors.live,
                          inactiveTrackColor: Colors.white.withValues(
                            alpha: 0.3,
                          ),
                          thumbColor: JcfColors.live,
                          overlayColor: JcfColors.live.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: position.inSeconds.toDouble().clamp(
                            0,
                            max(1, duration.inSeconds).toDouble(),
                          ),
                          max: max(1, duration.inSeconds).toDouble(),
                          onChanged: onSeek,
                        ),
                      ),
                    ),
                    Text(_clock(duration), style: clockStyle),
                    const SizedBox(width: 8),
                  ],
                ),
              Row(
                children: [
                  control(
                    label: playing ? t.pauseLabel : t.playLabel,
                    icon: playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    onTap: onTogglePlay,
                  ),
                  control(
                    // The label says what a tap does.
                    label: muted ? t.unmuteLabel : t.muteLabel,
                    icon: muted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    onTap: onToggleMute,
                  ),
                  Expanded(
                    child: showTimeline
                        ? const SizedBox.shrink()
                        // At the live edge: a full red line.
                        : Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: JcfColors.live,
                              borderRadius: BorderRadius.circular(
                                JcfRadii.pill,
                              ),
                            ),
                          ),
                  ),
                  if (behindLive)
                    TextButton(
                      onPressed: onGoLive,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, JcfSpacing.minTap),
                        textStyle: JcfText.small.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: Text(t.goLive),
                    ),
                  if (hasCaptions)
                    Semantics(
                      button: true,
                      toggled: captionsOn,
                      label: t.captionsLabel,
                      excludeSemantics: true,
                      child: InkResponse(
                        key: const ValueKey('captions-button'),
                        onTap: onToggleCaptions,
                        child: SizedBox(
                          width: JcfSpacing.minTap,
                          height: JcfSpacing.minTap,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: captionsOn ? Colors.white : null,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                'CC',
                                style: JcfText.meta.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: captionsOn
                                      ? JcfColors.cosmic900
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  control(
                    label: fullScreen
                        ? t.exitFullScreenLabel
                        : t.fullScreenLabel,
                    icon: fullScreen
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    onTap: onToggleFullScreen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Title, one subtitle line, a quiet React, and Share / Save / Give.
class _EventInfo extends StatelessWidget {
  const _EventInfo({
    required this.event,
    required this.saving,
    required this.onShare,
    required this.onSave,
    required this.onGive,
    required this.onReact,
  });

  final LiveEventDetail event;
  final bool saving;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onGive;
  final VoidCallback onReact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final facilitator = event.facilitator;
    final subtitle = [
      if (event.shortDescription.isNotEmpty) event.shortDescription,
      if (facilitator != null) t.withFacilitator(facilitator.displayName),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Semantics(
                    header: true,
                    child: Text(event.title, style: JcfText.h2),
                  ),
                ),
              ),
              JcfIconButton(
                key: const ValueKey('live-react'),
                icon: Icons.favorite_border_rounded,
                tooltip: t.reactLabel,
                flat: true,
                onPressed: onReact,
              ),
            ],
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: JcfText.body.copyWith(color: JcfColors.ink700),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
                final count = event.sharingAllowed ? 3 : 2;
                // Icons go above the labels when a third of the row is too
                // narrow for both side by side at this text size.
                final compact =
                    (constraints.maxWidth - 8 * (count - 1)) / count <
                    96 * scale;
                final buttons = [
                  if (event.sharingAllowed)
                    _ActionButton(
                      key: const ValueKey('live-share'),
                      icon: Icons.share_rounded,
                      label: t.shareLabel,
                      compact: compact,
                      onTap: onShare,
                    ),
                  _ActionButton(
                    key: const ValueKey('live-save'),
                    icon: event.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    label: event.saved ? t.savedLabel2 : t.saveAction,
                    selected: event.saved,
                    compact: compact,
                    onTap: saving ? null : onSave,
                  ),
                  _ActionButton(
                    key: const ValueKey('live-give'),
                    icon: Icons.favorite_rounded,
                    label: t.giveAction,
                    tone: JcfTone.rose,
                    compact: compact,
                    onTap: onGive,
                  ),
                ];
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < buttons.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: buttons[i]),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft action tile of the Share / Save / Give row.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = JcfTone.blue,
    this.selected = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final JcfTone tone;
  final bool selected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = tone == JcfTone.blue ? JcfColors.blue700 : tone.ink;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: JcfText.button.copyWith(fontSize: 14, color: foreground),
    );
    final iconWidget = Icon(icon, size: 18, color: foreground);
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: tone.surface,
        borderRadius: BorderRadius.circular(JcfRadii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(JcfRadii.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Center(
                child: compact
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [iconWidget, const SizedBox(height: 2), text],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          iconWidget,
                          const SizedBox(width: 6),
                          Flexible(child: text),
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

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.event, required this.onCopyLink});

  final LiveEventDetail event;
  final VoidCallback onCopyLink;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final schedule =
        '${DateFormat('EEE, d MMM yyyy', locale).format(event.startsAt)}'
        ' · ${DateFormat.jm(locale).format(event.startsAt)}'
        ' – ${DateFormat.jm(locale).format(event.endsAt)}';
    final facilitator = event.facilitator;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (facilitator != null) ...[
          Row(
            children: [
              // A real name without an approved portrait gets initials,
              // never a stock face.
              if (facilitator.avatarUrl.isNotEmpty)
                ClipOval(
                  child: RemoteImage(
                    url: facilitator.avatarUrl,
                    asset: '$_assets/live_now_player_facilitator_fallback.webp',
                    width: 40,
                    height: 40,
                  ),
                )
              else
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: JcfColors.sky100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    facilitator.initials,
                    style: JcfText.title.copyWith(
                      fontSize: 14,
                      color: JcfColors.blue700,
                    ),
                  ),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            facilitator.displayName,
                            style: JcfText.title,
                          ),
                        ),
                        if (facilitator.verified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: JcfColors.blue600,
                          ),
                        ],
                      ],
                    ),
                    if (facilitator.role.isNotEmpty)
                      Text(facilitator.role, style: JcfText.meta),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (event.fullDescription.isNotEmpty) ...[
          SelectableText(
            event.fullDescription,
            style: JcfText.body.copyWith(color: JcfColors.ink700),
          ),
          const SizedBox(height: 18),
        ],
        _Fact(label: t.eventSchedule, value: schedule),
        if (event.language.isNotEmpty)
          _Fact(label: t.eventLanguage, value: event.language),
        if (facilitator != null)
          _Fact(label: t.eventFacilitator, value: facilitator.displayName),
        _Fact(
          label: t.onlineLabel,
          value: event.venue.isEmpty ? t.onlineLabel : event.venue,
        ),
        if (event.replay case final replay?)
          _Fact(
            label: t.replayTitle,
            value: replay.ready ? t.watchReplay : t.replayProcessing,
          ),
        if (event.sharingAllowed && event.canonicalUrl.isNotEmpty) ...[
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JcfButton(
              label: t.copyLink,
              icon: Icons.link_rounded,
              variant: JcfButtonVariant.ghost,
              expand: false,
              onPressed: onCopyLink,
            ),
          ),
        ],
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 12,
        runSpacing: 2,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 110),
            child: Text(
              label,
              style: JcfText.small.copyWith(
                fontWeight: FontWeight.w700,
                color: JcfColors.ink400,
              ),
            ),
          ),
          Text(value, style: JcfText.small.copyWith(color: JcfColors.ink900)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.notFound, required this.onRetry});

  final bool notFound;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      children: [
        const Center(
          child: JcfIconTile(icon: Icons.videocam_off_rounded, size: 72),
        ),
        const SizedBox(height: 16),
        Text(
          notFound ? t.streamUnavailable : t.genericError,
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 16),
        notFound
            ? JcfButton(
                label: t.backToHome,
                onPressed: () => context.go('/home'),
              )
            : JcfButton(label: t.retryLabel, onPressed: onRetry),
      ],
    );
  }
}
