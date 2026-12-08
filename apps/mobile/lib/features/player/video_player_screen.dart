import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../lessons/learn_widgets.dart' show formatClock, teachingFallbackAsset;
import 'media_controller.dart';
import 'media_models.dart';
import 'player_widgets.dart';

/// Video player (design 5.6): the picture with play/pause and ±10 s over
/// it; below, the clock, speed, captions (D-111), full screen and the
/// scrubber; then the chapters, Download (Learn phase 5) and Next teaching.
///
/// A view of [mediaControllerProvider]: leaving it keeps the video going
/// in the mini player.
class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  bool _fullScreen = false;

  @override
  void dispose() {
    if (_fullScreen) _restoreSystemChrome();
    super.dispose();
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

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _close() => context.canPop() ? context.pop() : context.go('/lessons');

  Future<void> _next() async {
    final state = ref.read(mediaControllerProvider);
    final next = state.nextInQueue;
    if (next == null) return;
    final played = await ref
        .read(mediaControllerProvider.notifier)
        .playNext(kind: MediaKind.video);
    // Audio, written or YouTube: its own page shows how it opens.
    if (!played && mounted) context.go('/lessons/${next.slug}');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(mediaControllerProvider);
    final item = state.item;
    if (item == null) {
      return Scaffold(
        backgroundColor: JcfColors.cosmic900,
        body: SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: JcfIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onDark: true,
                onPressed: _close,
              ),
            ),
          ),
        ),
      );
    }

    final stage = _Stage(
      item: item,
      state: state,
      onToggleFullScreen: () => _setFullScreen(!_fullScreen),
      fullScreen: _fullScreen,
    );

    if (_fullScreen) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _setFullScreen(false);
        },
        child: Scaffold(backgroundColor: Colors.black, body: stage),
      );
    }

    final signedIn = ref.watch(isLoggedInProvider);
    final next = state.nextInQueue;
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconButton(
                  icon: Icons.keyboard_arrow_down_rounded,
                  tooltip: t.playerMinimise,
                  onDark: true,
                  onPressed: _close,
                ),
              ),
            ),
            const SizedBox(height: 4),
            stage,
            const SizedBox(height: 12),
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: JcfColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    JcfSpacing.gutter,
                    18,
                    JcfSpacing.gutter,
                    18 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Semantics(
                      header: true,
                      child: Text(item.title, style: JcfText.h3),
                    ),
                    if (signedIn && item.teachingId != null) ...[
                      const SizedBox(height: 4),
                      Text(t.playerSavesPlace, style: JcfText.meta),
                    ],
                    if (item.chapters.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        t.learnChapters.toUpperCase(),
                        style: JcfText.eyebrow,
                      ),
                      const SizedBox(height: 6),
                      for (final (index, chapter) in item.chapters.indexed)
                        _ChapterRow(
                          time: formatClock(chapter.atSeconds).padLeft(5, '0'),
                          title: chapter.title,
                          now: index == state.chapterIndex,
                          onTap: () => ref
                              .read(mediaControllerProvider.notifier)
                              .seek(Duration(seconds: chapter.atSeconds)),
                        ),
                    ],
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        Semantics(
                          label: t.learnDownloadSoonSemantics,
                          excludeSemantics: true,
                          button: true,
                          child: Opacity(
                            opacity: 0.55,
                            child: JcfButton(
                              label: t.learnDownload,
                              icon: Icons.download_rounded,
                              variant: JcfButtonVariant.soft,
                              expand: false,
                              // Downloads arrive in Learn phase 5.
                              onPressed: () => _snack(t.learnDownloadsSoon),
                            ),
                          ),
                        ),
                        if (next != null)
                          JcfButton(
                            key: const ValueKey('player-next-teaching'),
                            label: t.playerNextTeaching,
                            trailingIcon: Icons.skip_next_rounded,
                            variant: JcfButtonVariant.soft,
                            expand: false,
                            onPressed: _next,
                          ),
                      ],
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

/// The picture with its overlay, and the controls bar under it (or over
/// it in full screen).
class _Stage extends ConsumerWidget {
  const _Stage({
    required this.item,
    required this.state,
    required this.fullScreen,
    required this.onToggleFullScreen,
  });

  final PlayableItem item;
  final MediaSessionState state;
  final bool fullScreen;
  final VoidCallback onToggleFullScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final controller = ref.read(mediaControllerProvider.notifier);
    final picture = Stack(
      fit: StackFit.expand,
      children: [
        if (!state.ready)
          RemoteImage(
            url: item.artworkUrl,
            asset: teachingFallbackAsset,
            width: double.infinity,
            height: double.infinity,
          ),
        if (state.ready)
          ColoredBox(
            color: Colors.black,
            child: controller.engine?.buildSurface() ?? const SizedBox(),
          ),
        const ColoredBox(color: Color(0x40060E4A)),
        if (state.hasError)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.playerLoadFailed,
                    textAlign: TextAlign.center,
                    style: JcfText.small.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  JcfButton(
                    label: t.learnRetryLoad,
                    variant: JcfButtonVariant.white,
                    size: JcfButtonSize.small,
                    expand: false,
                    onPressed: controller.retry,
                  ),
                ],
              ),
            ),
          )
        else
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SkipButton(seconds: -10),
                SizedBox(width: 20),
                PlayPauseButton(size: 58),
                SizedBox(width: 20),
                SkipButton(seconds: 10),
              ],
            ),
          ),
        if (state.captionsOn && state.captionText.isNotEmpty)
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: fullScreen ? 104 : 10,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: JcfTone.dark.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  state.captionText,
                  textAlign: TextAlign.center,
                  style: JcfText.small.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );

    final bar = _ControlsBar(
      item: item,
      state: state,
      fullScreen: fullScreen,
      onToggleFullScreen: onToggleFullScreen,
    );

    if (fullScreen) {
      return Stack(
        fit: StackFit.expand,
        children: [
          picture,
          PositionedDirectional(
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
              child: SafeArea(top: false, child: bar),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(aspectRatio: 16 / 9, child: picture),
        bar,
      ],
    );
  }
}

/// "08:12 / 24:36", speed, CC, full screen, then the scrubber.
class _ControlsBar extends ConsumerWidget {
  const _ControlsBar({
    required this.item,
    required this.state,
    required this.fullScreen,
    required this.onToggleFullScreen,
  });

  final PlayableItem item;
  final MediaSessionState state;
  final bool fullScreen;
  final VoidCallback onToggleFullScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final clock =
        '${clockOf(state.position).padLeft(5, '0')} / '
        '${clockOf(state.length).padLeft(5, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    clock,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.meta.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              PlayerTextControl(
                key: const ValueKey('player-speed'),
                label: speedLabel(context, state.speed),
                semanticsLabel: t.playerSpeed,
                semanticsValue: speedLabel(context, state.speed),
                onTap: () => showSpeedSheet(context, ref),
              ),
              if (item.hasCaptions)
                Semantics(
                  button: true,
                  toggled: state.captionsOn,
                  label: t.captionsLabel,
                  excludeSemantics: true,
                  child: InkResponse(
                    key: const ValueKey('captions-button'),
                    onTap: () => ref
                        .read(mediaControllerProvider.notifier)
                        .toggleCaptions(),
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
                            color: state.captionsOn ? Colors.white : null,
                            border: Border.all(color: Colors.white, width: 1.5),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            'CC',
                            style: JcfText.meta.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: state.captionsOn
                                  ? JcfColors.cosmic900
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              IconButton(
                tooltip: fullScreen ? t.exitFullScreenLabel : t.fullScreenLabel,
                onPressed: onToggleFullScreen,
                constraints: const BoxConstraints.tightFor(
                  width: JcfSpacing.minTap,
                  height: JcfSpacing.minTap,
                ),
                icon: Icon(
                  fullScreen
                      ? Icons.fullscreen_exit_rounded
                      : Icons.fullscreen_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const PlayerScrubber(),
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.time,
    required this.title,
    required this.now,
    required this.onTap,
  });

  final String time;
  final String title;
  final bool now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      selected: now,
      label: now
          ? t.playerChapterSemantics(time, title)
          : t.learnChapterSemantics(time, title),
      excludeSemantics: true,
      child: Material(
        color: now ? JcfColors.sky100 : Colors.transparent,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      time,
                      style: JcfText.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.blue700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: JcfText.body.copyWith(
                        fontSize: 14.5,
                        fontWeight: now ? FontWeight.w700 : FontWeight.w500,
                        color: JcfColors.ink900,
                      ),
                    ),
                  ),
                  if (now) ...[
                    const SizedBox(width: 6),
                    JcfBadge(label: t.playerChapterNow),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
