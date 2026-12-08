import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show cosmicGradient;
import '../lessons/learn_widgets.dart'
    show teachingFallbackAsset, teachingKindLabel, formatClock;
import '../lessons/teaching_models.dart';
import 'media_controller.dart';
import 'media_models.dart';
import 'player_widgets.dart';

/// Audio player (design 5.7): artwork, title, speaker and course
/// position ("3 of 6"), the scrubber, ±15 s, then speed, sleep timer,
/// Download (Learn phase 5) and the course queue. Plays on in the
/// background, with lock-screen and notification controls.
class AudioPlayerScreen extends ConsumerWidget {
  const AudioPlayerScreen({super.key});

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/lessons');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(mediaControllerProvider);
    final item = state.item;
    final width = MediaQuery.sizeOf(context).width;
    final artwork = math.min(270.0, width - 80);

    void snack(String message) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    final subtitle = item == null
        ? ''
        : [
            if (item.author.isNotEmpty) item.author,
            if (item.seriesTitle.isNotEmpty) item.seriesTitle,
            if (item.seriesIndex != null && item.seriesTotal != null)
              t.playerSeriesPosition(item.seriesIndex!, item.seriesTotal!),
          ].join(' · ');
    final remaining = state.length - state.position;

    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: cosmicGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      tooltip: t.playerMinimise,
                      onDark: true,
                      onPressed: () => _close(context),
                    ),
                    Expanded(
                      child: Text(
                        t.playerNowPlaying.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.eyebrow.copyWith(
                          color: const Color(0xFFA9C6F5),
                        ),
                      ),
                    ),
                    const SizedBox(width: JcfSpacing.minTap),
                  ],
                ),
              ),
              Expanded(
                child: item == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                        children: [
                          Center(
                            child: Container(
                              width: artwork,
                              height: artwork,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x66000000),
                                    blurRadius: 60,
                                    offset: Offset(0, 30),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: RemoteImage(
                                url: item.artworkUrl,
                                asset: teachingFallbackAsset,
                                width: artwork,
                                height: artwork,
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Semantics(
                            header: true,
                            child: Text(
                              item.title,
                              style: JcfText.h2.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              style: JcfText.small.copyWith(
                                fontSize: 14,
                                color: const Color(0xFFC9D8FF),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const PlayerScrubber(),
                          ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    clockOf(state.position),
                                    style: JcfText.meta.copyWith(
                                      color: const Color(0xFFC9D8FF),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '−${formatClock(remaining.isNegative ? 0 : remaining.inSeconds)}',
                                    style: JcfText.meta.copyWith(
                                      color: const Color(0xFFC9D8FF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (state.hasError) ...[
                            const SizedBox(height: 8),
                            Text(
                              t.playerLoadFailed,
                              textAlign: TextAlign.center,
                              style: JcfText.small.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: JcfButton(
                                label: t.learnRetryLoad,
                                variant: JcfButtonVariant.white,
                                size: JcfButtonSize.small,
                                expand: false,
                                onPressed: ref
                                    .read(mediaControllerProvider.notifier)
                                    .retry,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SkipButton(seconds: -15, size: 30),
                              SizedBox(width: 24),
                              PlayPauseButton(size: 76),
                              SizedBox(width: 24),
                              SkipButton(seconds: 15, size: 30),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            alignment: WrapAlignment.spaceAround,
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              PlayerTextControl(
                                key: const ValueKey('player-speed'),
                                label: speedLabel(context, state.speed),
                                semanticsLabel: t.playerSpeed,
                                semanticsValue: speedLabel(
                                  context,
                                  state.speed,
                                ),
                                onTap: () => showSpeedSheet(context, ref),
                              ),
                              PlayerTextControl(
                                key: const ValueKey('player-sleep'),
                                label: state.sleep == SleepTimerChoice.off
                                    ? t.playerSleepTimer
                                    : sleepLabel(t, state.sleep),
                                icon: Icons.bedtime_outlined,
                                semanticsLabel: t.playerSleepTimer,
                                semanticsValue: sleepLabel(t, state.sleep),
                                selected: state.sleep != SleepTimerChoice.off,
                                onTap: () => showSleepSheet(context, ref),
                              ),
                              PlayerTextControl(
                                label: t.learnDownload,
                                semanticsLabel: t.learnDownloadSoonSemantics,
                                dimmed: true,
                                // Downloads arrive in Learn phase 5.
                                onTap: () => snack(t.learnDownloadsSoon),
                              ),
                              if (state.queue.length > 1)
                                PlayerTextControl(
                                  key: const ValueKey('player-queue'),
                                  label: t.playerQueue,
                                  icon: Icons.queue_music_rounded,
                                  onTap: () => _showQueue(context, ref),
                                ),
                            ],
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showQueue(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    return showJcfSheet<void>(
      context: context,
      builder: (sheetContext) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(mediaControllerProvider);
          final item = state.item;
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.7,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Semantics(
                    header: true,
                    child: Text(t.playerQueue, style: JcfText.h3),
                  ),
                  if (item != null && item.seriesTitle.isNotEmpty)
                    Text(item.seriesTitle, style: JcfText.small),
                  const SizedBox(height: 8),
                  for (final (index, entry) in state.queue.indexed)
                    _QueueRow(
                      position: index + 1,
                      total: state.queue.length,
                      entry: entry,
                      current: entry.slug == item?.slug,
                      onTap: () async {
                        if (entry.slug == item?.slug) {
                          Navigator.of(sheetContext).pop();
                          return;
                        }
                        final played = await ref
                            .read(mediaControllerProvider.notifier)
                            .playQueueEntry(entry, kind: MediaKind.audio);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        if (!played) {
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(content: Text(t.playerQueueUnavailable)),
                            );
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.position,
    required this.total,
    required this.entry,
    required this.current,
    required this.onTap,
  });

  final int position;
  final int total;
  final SeriesItem entry;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final seconds = entry.durationSeconds;
    final meta = [
      teachingKindLabel(t, entry.kind),
      if (seconds != null && seconds > 0) formatClock(seconds),
      if (entry.locked) t.learnStatusLocked,
    ].join(' · ');
    return Semantics(
      button: !entry.locked,
      selected: current,
      label: [
        t.playerSeriesPosition(position, total),
        entry.topic,
        meta,
        if (current) t.playerChapterNow,
      ].join(', '),
      excludeSemantics: true,
      child: Material(
        color: current ? JcfColors.sky50 : Colors.transparent,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: InkWell(
          onTap: entry.locked ? null : onTap,
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$position',
                      style: JcfText.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.blue700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.topic,
                          style: JcfText.title.copyWith(fontSize: 14.5),
                        ),
                        Text(meta, style: JcfText.meta),
                      ],
                    ),
                  ),
                  if (current)
                    JcfBadge(label: t.playerChapterNow)
                  else if (entry.locked)
                    const Icon(
                      Icons.lock_rounded,
                      size: 18,
                      color: JcfColors.ink400,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
