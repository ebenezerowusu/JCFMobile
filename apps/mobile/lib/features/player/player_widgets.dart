import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../lessons/learn_widgets.dart' show formatClock;
import 'media_controller.dart';
import 'media_models.dart';

/// Pieces shared by the video, audio and mini players.

/// "8:12" — a position or a length on a player.
String clockOf(Duration d) => formatClock(d.inSeconds);

/// "1.25×", with the reader's decimal separator.
String speedLabel(BuildContext context, double speed) {
  final t = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return t.playerSpeedValue(NumberFormat('0.0#', locale).format(speed));
}

/// The scrubber: a slider over the item's length that announces
/// "8:12 of 24:36" and seeks when dragged.
class PlayerScrubber extends ConsumerWidget {
  const PlayerScrubber({super.key, this.onDark = true});

  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(mediaControllerProvider);
    final total = state.length.inSeconds;
    final max = total <= 0 ? 1.0 : total.toDouble();
    final value = state.position.inSeconds.toDouble().clamp(0.0, max);
    final active = onDark ? Colors.white : JcfColors.blue600;
    return Semantics(
      label: t.playerPosition,
      value: t.playerPositionValue(
        clockOf(state.position),
        clockOf(state.length),
      ),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 4,
          activeTrackColor: onDark ? const Color(0xFF5FA8FF) : active,
          inactiveTrackColor: onDark
              ? Colors.white.withValues(alpha: 0.28)
              : JcfColors.sky100,
          thumbColor: active,
          overlayColor: active.withValues(alpha: 0.18),
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
        ),
        child: Slider(
          key: const ValueKey('player-scrubber'),
          value: value,
          max: max,
          onChanged: total <= 0
              ? null
              : (v) => ref
                    .read(mediaControllerProvider.notifier)
                    .seek(Duration(seconds: v.round())),
        ),
      ),
    );
  }
}

/// The big round white play / pause (canvas `.ctl`).
class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({
    super.key,
    this.size = 64,
    this.background = Colors.white,
    this.foreground = JcfColors.blue700,
  });

  final double size;

  /// White on the dark players; navy on the chant player (design 5.16).
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(mediaControllerProvider);
    final playing = state.playing;
    return Semantics(
      button: true,
      label: playing ? t.pauseLabel : t.playLabel,
      excludeSemantics: true,
      child: Material(
        key: const ValueKey('player-play-pause'),
        color: background,
        shape: const CircleBorder(),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ref.read(mediaControllerProvider.notifier).togglePlay(),
          child: SizedBox(
            width: size,
            height: size,
            child: state.buffering && !state.ready
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: size * 0.45,
                    color: foreground,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Back or forward by [seconds] (canvas `.ctl-sm`), 48 px or more.
class SkipButton extends ConsumerWidget {
  const SkipButton({super.key, required this.seconds, this.size = 28});

  /// Negative goes back.
  final int seconds;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final back = seconds < 0;
    final label = back
        ? t.playerSkipBack(-seconds)
        : t.playerSkipForward(seconds);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          key: ValueKey(back ? 'player-back' : 'player-forward'),
          onTap: () => ref
              .read(mediaControllerProvider.notifier)
              .skip(Duration(seconds: seconds)),
          radius: 28,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              back ? Icons.replay_rounded : Icons.forward_rounded,
              size: size,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// A text control on a dark player ("1.25×", "Sleep timer", "Queue"),
/// at least 48 px high.
class PlayerTextControl extends StatelessWidget {
  const PlayerTextControl({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticsLabel,
    this.semanticsValue,
    this.icon,
    this.dimmed = false,
    this.selected = false,
  });

  final String label;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final String? semanticsValue;
  final IconData? icon;
  final bool dimmed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : const Color(0xFFDCE6FF);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel ?? label,
      value: semanticsValue,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: JcfSpacing.minTap,
            minWidth: JcfSpacing.minTap,
          ),
          child: Opacity(
            opacity: dimmed ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: color),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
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

/// Choose a playback speed (0.75–2×).
Future<void> showSpeedSheet(BuildContext context, WidgetRef ref) {
  final t = AppLocalizations.of(context)!;
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.playerSpeed, style: JcfText.h3),
            ),
            const SizedBox(height: 8),
            for (final speed in playbackSpeeds)
              Consumer(
                builder: (context, ref, _) => _ChoiceRow(
                  key: ValueKey('speed-$speed'),
                  label: speedLabel(context, speed),
                  selected:
                      ref.watch(
                        mediaControllerProvider.select((s) => s.speed),
                      ) ==
                      speed,
                  onTap: () {
                    ref.read(mediaControllerProvider.notifier).setSpeed(speed);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A row of a choice sheet, with a check on the chosen one.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: JcfText.body.copyWith(
                  color: JcfColors.ink900,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, color: JcfColors.blue600),
          ],
        ),
      ),
    ),
  );
}

/// The label of a sleep-timer choice.
String sleepLabel(AppLocalizations t, SleepTimerChoice choice) =>
    switch (choice) {
      SleepTimerChoice.off => t.playerSleepOff,
      SleepTimerChoice.endOfTrack => t.playerSleepEndOfTrack,
      _ => t.minutesShort(choice.duration!.inMinutes),
    };

/// Off / 15 / 30 / 45 minutes / end of track (design 5.7).
Future<void> showSleepSheet(BuildContext context, WidgetRef ref) {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.playerSleepTimer, style: JcfText.h3),
            ),
            const SizedBox(height: 8),
            for (final choice in SleepTimerChoice.values)
              Consumer(
                builder: (context, ref, _) => _ChoiceRow(
                  key: ValueKey('sleep-${choice.name}'),
                  label: sleepLabel(t, choice),
                  selected:
                      ref.watch(
                        mediaControllerProvider.select((s) => s.sleep),
                      ) ==
                      choice,
                  onTap: () {
                    ref
                        .read(mediaControllerProvider.notifier)
                        .setSleepTimer(choice);
                    Navigator.of(sheetContext).pop();
                    final minutes = choice.duration?.inMinutes;
                    final message = choice == SleepTimerChoice.endOfTrack
                        ? t.playerSleepSetEnd
                        : minutes == null
                        ? null
                        : t.playerSleepSet(minutes);
                    if (message != null) {
                      messenger
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
