import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'practice_repository.dart';
import 'practice_services.dart';
import 'practice_session.dart';

/// "m:ss", or "h:mm:ss" past an hour.
String practiceClock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// Asks before a session is cut short. True to end it.
Future<bool> confirmEndSession(BuildContext context) async {
  final t = AppLocalizations.of(context)!;
  final end = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t.practiceEndTitle),
      content: Text(t.practiceEndBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(t.practiceEndKeepGoing),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(t.practiceSessionEnd),
        ),
      ],
    ),
  );
  return end ?? false;
}

/// The cosmic session background (designs 6.4).
const practiceSessionGradient = RadialGradient(
  center: Alignment(0, -0.4),
  radius: 1.2,
  colors: [Color(0xFF1C3FB8), JcfColors.cosmic800, JcfColors.cosmic900],
  stops: [0, 0.55, 1],
);

/// The guided audio session (design 6.4): the practice plays in the app's
/// own player, the caption follows "How it unfolds", the screen stays on,
/// and the session is logged when the audio ends, then "Practice
/// complete" (6.6) takes over.
class PracticeSessionScreen extends ConsumerWidget {
  const PracticeSessionScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Practice? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practice =
        initial ?? ref.watch(practiceDetailProvider(slug)).asData?.value;
    final failed =
        initial == null && ref.watch(practiceDetailProvider(slug)).hasError;
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: practiceSessionGradient),
        child: practice != null
            ? _GuidedSession(practice: practice)
            : Center(
                child: failed
                    ? _SessionError(
                        onRetry: () =>
                            ref.invalidate(practiceDetailProvider(slug)),
                      )
                    : const CircularProgressIndicator(color: JcfColors.white),
              ),
      ),
    );
  }
}

class _SessionError extends StatelessWidget {
  const _SessionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            t.practiceSessionError,
            textAlign: TextAlign.center,
            style: JcfText.h3.copyWith(color: JcfColors.white),
          ),
          const SizedBox(height: 16),
          JcfButton(
            label: t.learnRetry,
            variant: JcfButtonVariant.white,
            expand: false,
            onPressed: onRetry,
          ),
          const SizedBox(height: 8),
          JcfButton(
            label: t.closeLabel,
            variant: JcfButtonVariant.ghost,
            expand: false,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/practice'),
          ),
        ],
      ),
    );
  }
}

class _GuidedSession extends ConsumerStatefulWidget {
  const _GuidedSession({required this.practice});

  final Practice practice;

  @override
  ConsumerState<_GuidedSession> createState() => _GuidedSessionState();
}

class _GuidedSessionState extends ConsumerState<_GuidedSession> {
  late final ScreenAwake _awake;
  late final DateTime _startedAt;
  bool _finishing = false;

  Practice get _practice => widget.practice;
  String get _itemId => practicePlayable(_practice).id;

  @override
  void initState() {
    super.initState();
    _awake = ref.read(screenAwakeProvider);
    _startedAt = ref.read(practiceClockProvider)();
    unawaited(_awake.enable());
    // Opening the same practice again (from the mini player) carries on.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_practice.hasAudio) return;
      unawaited(
        ref
            .read(mediaControllerProvider.notifier)
            .open(practicePlayable(_practice)),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_awake.disable());
    super.dispose();
  }

  bool _ours(MediaSessionState s) => s.item?.id == _itemId;

  Future<void> _finish({required int minutes}) async {
    if (_finishing) return;
    _finishing = true;
    final completion = await ref
        .read(practiceSessionLoggerProvider)
        .log(
          kind: PracticeLogKind.guided,
          title: _practice.title,
          minutes: minutes,
          practiceId: _practice.id,
          startedAt: _startedAt,
        );
    await ref.read(mediaControllerProvider.notifier).close();
    if (!mounted) return;
    context.pushReplacement('/practice-complete', extra: completion);
  }

  Future<void> _end() async {
    final media = ref.read(mediaControllerProvider);
    final elapsed = _ours(media) ? media.position : Duration.zero;
    final minutes = practisedMinutes(elapsed);
    if (minutes != null && !await confirmEndSession(context)) return;
    if (!mounted) return;
    if (minutes != null) {
      await _finish(minutes: minutes);
      return;
    }
    await ref.read(mediaControllerProvider.notifier).close();
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/practice');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    ref.listen(mediaControllerProvider, (previous, next) {
      if (_ours(next) && next.completed && !(previous?.completed ?? false)) {
        unawaited(_finish(minutes: _practice.minutes));
      }
    });
    final media = ref.watch(mediaControllerProvider);
    final ours = _ours(media);
    final position = ours ? media.position : Duration.zero;
    final length = ours && media.length > Duration.zero
        ? media.length
        : Duration(minutes: _practice.minutes);
    final playing = ours && media.playing;
    final step = _practice.stepAt(position);
    final steps = _practice.steps;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final caption = step >= 0 ? steps[step].title : t.practiceSessionListen;
    final stepLine = step >= 0
        ? [
            t.practiceStepOf(step + 1, steps.length),
            if (steps[step].detail.isNotEmpty) steps[step].detail,
          ].join(' · ')
        : '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_end());
      },
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        JcfIconButton(
                          icon: Icons.close_rounded,
                          tooltip: t.practiceSessionEnd,
                          onDark: true,
                          onPressed: _end,
                        ),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              _practice.title,
                              textAlign: TextAlign.center,
                              style: JcfText.body.copyWith(
                                fontWeight: FontWeight.w700,
                                color: JcfColors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: JcfSpacing.minTap),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: Column(
                      children: [
                        _BreathingOrb(
                          animate: playing && !reduceMotion,
                          size: (constraints.maxWidth - 80).clamp(140, 250),
                        ),
                        const SizedBox(height: 24),
                        // Announced when the step changes.
                        Semantics(
                          liveRegion: true,
                          container: true,
                          label: [
                            caption,
                            stepLine,
                          ].where((s) => s.isNotEmpty).join('. '),
                          excludeSemantics: true,
                          child: Column(
                            key: const ValueKey('practice-step-caption'),
                            children: [
                              Text(
                                caption,
                                textAlign: TextAlign.center,
                                style: JcfText.h2.copyWith(
                                  fontSize: 26,
                                  color: JcfColors.white,
                                ),
                              ),
                              if (stepLine.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  stepLine,
                                  textAlign: TextAlign.center,
                                  style: JcfText.body.copyWith(
                                    fontSize: 14,
                                    color: const Color(0xFFC9D8FF),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                    child: Column(
                      children: [
                        if (ours && media.hasError) ...[
                          Text(
                            t.practiceSessionError,
                            textAlign: TextAlign.center,
                            style: JcfText.small.copyWith(
                              color: JcfColors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          JcfButton(
                            label: t.learnRetry,
                            variant: JcfButtonVariant.white,
                            size: JcfButtonSize.small,
                            expand: false,
                            onPressed: () => ref
                                .read(mediaControllerProvider.notifier)
                                .retry(),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Semantics(
                          label: t.playerPosition,
                          value: t.playerPositionValue(
                            practiceClock(position),
                            practiceClock(length),
                          ),
                          excludeSemantics: true,
                          child: Column(
                            children: [
                              JcfProgressBar(
                                value: length.inMilliseconds == 0
                                    ? 0
                                    : position.inMilliseconds /
                                          length.inMilliseconds,
                                height: 4,
                                onDark: true,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    practiceClock(position),
                                    style: JcfText.meta.copyWith(
                                      color: const Color(0xFFC9D8FF),
                                    ),
                                  ),
                                  Text(
                                    practiceClock(length),
                                    style: JcfText.meta.copyWith(
                                      color: const Color(0xFFC9D8FF),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _PlayPause(
                          playing: playing,
                          busy: ours && media.buffering && !media.playing,
                          onPressed: () => ref
                              .read(mediaControllerProvider.notifier)
                              .togglePlay(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${t.practiceSessionScreenOn} · ${t.practiceSessionTip}',
                          textAlign: TextAlign.center,
                          style: JcfText.meta.copyWith(color: JcfColors.sky300),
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
    );
  }
}

class _PlayPause extends StatelessWidget {
  const _PlayPause({
    required this.playing,
    required this.busy,
    required this.onPressed,
  });

  final bool playing;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final label = playing ? t.pauseLabel : t.playLabel;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.white.withValues(alpha: 0.16),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 72,
              height: 72,
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: JcfColors.white,
                      ),
                    )
                  : Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 32,
                      color: JcfColors.white,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A softly breathing orb; still when the reader asks for less motion or
/// the audio is paused.
class _BreathingOrb extends StatefulWidget {
  const _BreathingOrb({required this.animate, required this.size});

  final bool animate;
  final double size;

  @override
  State<_BreathingOrb> createState() => _BreathingOrbState();
}

class _BreathingOrbState extends State<_BreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
    value: 0.5,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_BreathingOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _sync();
  }

  void _sync() {
    if (widget.animate) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final scale =
                0.85 + 0.15 * Curves.easeInOut.transform(_controller.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x2E8FE3FF), Color(0x008FE3FF)],
                      stops: [0, 0.7],
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.all(size * 0.12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x598FE3FF),
                      width: 1.5,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size * 0.6,
                    height: size * 0.6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(-0.2, -0.3),
                        colors: [Color(0xFFBDEFFF), Color(0xFF5FA8FF)],
                        stops: [0, 0.7],
                      ),
                      boxShadow: [
                        BoxShadow(color: Color(0x995FA8FF), blurRadius: 60),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
