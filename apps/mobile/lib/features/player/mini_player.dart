import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../lessons/learn_widgets.dart' show teachingFallbackAsset;
import 'media_controller.dart';
import 'media_models.dart';

/// The full player's route for what is playing.
String playerRouteFor(MediaKind kind) =>
    kind == MediaKind.audio ? '/player/audio' : '/player/video';

/// The full player for [item]: the chant player for Music & chants and
/// for anything playing in a music list (designs 5.16, 5.18).
///
/// A guided practice reopens its session, and the timer's background
/// sound the timer (designs 6.4, 6.5).
String playerRouteForItem(PlayableItem item, {bool inMusicList = false}) {
  if (item.id.startsWith('practice-sound:')) return '/practice-timer';
  if (item.id.startsWith('practice:')) {
    return '/practice-session/${item.id.substring('practice:'.length)}';
  }
  return item.isTrack || inMusicList
      ? '/player/chant'
      : playerRouteFor(item.kind);
}

/// Mini player (design "Mini player · docked on every tab"): artwork,
/// title, a progress line, play/pause and close, above the tab bar while
/// something is loaded. A tap opens the full player.
///
/// Nothing at all when nothing is loaded, so a screen can always include
/// it.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({
    super.key,
    this.margin = const EdgeInsets.fromLTRB(10, 0, 10, 8),
  });

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediaControllerProvider);
    final item = state.item;
    if (item == null) return const SizedBox.shrink();
    final t = AppLocalizations.of(context)!;
    final controller = ref.read(mediaControllerProvider.notifier);
    final subtitle = item.author;

    return Padding(
      key: const ValueKey('mini-player'),
      padding: margin,
      child: Material(
        color: JcfColors.ink900,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0x4D060E4A),
                blurRadius: 30,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: t.playerOpenSemantics(item.title),
                        excludeSemantics: true,
                        child: InkWell(
                          key: const ValueKey('mini-player-open'),
                          onTap: () => context.push(
                            playerRouteForItem(
                              item,
                              inMusicList: state.tracks.isNotEmpty,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: JcfSpacing.minTap,
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: RemoteImage(
                                    url: item.artworkUrl,
                                    asset: teachingFallbackAsset,
                                    width: 44,
                                    height: 44,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: JcfText.small.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      if (subtitle.isNotEmpty)
                                        Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: JcfText.meta.copyWith(
                                            color: JcfColors.sky300,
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
                    ),
                    IconButton(
                      key: const ValueKey('mini-player-toggle'),
                      tooltip: state.playing ? t.pauseLabel : t.playLabel,
                      onPressed: controller.togglePlay,
                      constraints: const BoxConstraints.tightFor(
                        width: JcfSpacing.minTap,
                        height: JcfSpacing.minTap,
                      ),
                      icon: Icon(
                        state.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('mini-player-close'),
                      tooltip: t.playerStop,
                      onPressed: controller.close,
                      constraints: const BoxConstraints.tightFor(
                        width: JcfSpacing.minTap,
                        height: JcfSpacing.minTap,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: ExcludeSemantics(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: state.fraction,
                    child: Container(height: 3, color: const Color(0xFF5FA8FF)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
