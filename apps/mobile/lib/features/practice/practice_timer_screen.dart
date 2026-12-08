import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../l10n/app_localizations.dart';
import 'practice_repository.dart';
import 'practice_services.dart';
import 'practice_session.dart';
import 'practice_session_screen.dart' show confirmEndSession, practiceClock;

String timerSoundLabel(AppLocalizations t, TimerSound sound) => switch (sound) {
  TimerSound.none => t.practiceSoundNone,
  TimerSound.rain => t.practiceSoundRain,
};

/// The practice timer (design 6.5): a length from the dial or presets,
/// interval bells and an optional background sound, then start, pause and
/// end. It keeps time by the wall clock and keeps the screen on; the end
/// bell is also a scheduled notification, heard with the app in the
/// background. A finished sitting is logged (kind timer) and "Practice
/// complete" (6.6) takes over.
///
/// [practice] times a library practice that has no guided audio yet.
class PracticeTimerScreen extends ConsumerStatefulWidget {
  const PracticeTimerScreen({super.key, this.practice});

  final Practice? practice;

  @override
  ConsumerState<PracticeTimerScreen> createState() =>
      _PracticeTimerScreenState();
}

class _PracticeTimerScreenState extends ConsumerState<PracticeTimerScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: a provider must not change while the tree
    // builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final practice = widget.practice;
      final timer = ref.read(practiceTimerProvider.notifier);
      if (practice != null) {
        timer.prepare(
          practiceId: practice.id,
          title: practice.title,
          minutes: practice.minutes,
        );
      } else {
        timer.prepare();
      }
    });
  }

  void _complete(PracticeCompletion completion) {
    ref.read(practiceTimerProvider.notifier).reset();
    context.pushReplacement('/practice-complete', extra: completion);
  }

  Future<void> _start() async {
    final t = AppLocalizations.of(context)!;
    final state = ref.read(practiceTimerProvider);
    await ref
        .read(practiceTimerProvider.notifier)
        .start(
          TimerAlertCopy(
            title: t.practiceCompleteTitle,
            body: t.practiceTimerAlertBody(state.minutes),
            channelName: t.practiceTimerChannel,
            soundTitle: timerSoundLabel(t, state.sound),
          ),
        );
  }

  Future<void> _end() async {
    if (!await confirmEndSession(context) || !mounted) return;
    final completion = await ref.read(practiceTimerProvider.notifier).end();
    if (!mounted) return;
    if (completion != null) {
      _complete(completion);
    } else {
      _leave();
    }
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/practice');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    ref.listen(practiceTimerProvider, (previous, next) {
      final completion = next.completion;
      if (completion != null && previous?.completion == null) {
        _complete(completion);
      }
    });
    final state = ref.watch(practiceTimerProvider);
    final title = state.title ?? t.practiceTimerTitle;

    return PopScope(
      canPop: !state.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_end());
      },
      child: Scaffold(
        backgroundColor: JcfColors.sky25,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: state.active
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                      tooltip: state.active ? t.practiceSessionEnd : t.back,
                      onPressed: state.active ? _end : _leave,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(title, style: JcfText.appBar),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: state.active
                      ? _running(context, state)
                      : _setup(context, state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _setup(BuildContext context, PracticeTimerState state) {
    final t = AppLocalizations.of(context)!;
    final timer = ref.read(practiceTimerProvider.notifier);
    return [
      Center(
        child: _TimerDial(
          fraction: state.minutes / 60,
          label: practiceClock(state.total),
          caption: t.practiceTimerDrag,
          onMinutes: timer.setMinutes,
          minutes: state.minutes,
        ),
      ),
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final minutes in timerPresets)
            JcfChip(
              label: t.minutesShort(minutes),
              selected: state.minutes == minutes,
              onTap: () => timer.setMinutes(minutes),
            ),
        ],
      ),
      const SizedBox(height: 18),
      JcfCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            JcfListRow(
              title: t.practiceIntervalBell,
              subtitle: state.intervalOn
                  ? t.practiceIntervalEvery(state.intervalMinutes)
                  : t.practiceIntervalOff,
              onTap: () => _pickInterval(context, state),
              trailing: JcfSwitch(
                value: state.intervalOn,
                semanticsLabel: t.practiceIntervalBell,
                onChanged: timer.setInterval,
              ),
            ),
            const Divider(height: 1, color: JcfColors.line),
            JcfListRow(
              title: t.practiceBackgroundSound,
              onTap: () => _pickSound(context, state),
              showChevron: true,
              trailing: Text(
                timerSoundLabel(t, state.sound),
                style: JcfText.small,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      JcfButton(
        label: t.startLabel,
        icon: Icons.play_arrow_rounded,
        onPressed: _start,
      ),
    ];
  }

  List<Widget> _running(BuildContext context, PracticeTimerState state) {
    final t = AppLocalizations.of(context)!;
    final timer = ref.read(practiceTimerProvider.notifier);
    final paused = state.phase == TimerPhase.paused;
    return [
      Center(
        child: _TimerDial(
          fraction: 1 - state.fraction,
          label: practiceClock(state.remaining),
          caption: paused
              ? t.practiceTimerPaused
              : state.intervalOn
              ? t.practiceIntervalEvery(state.intervalMinutes)
              : '',
          // Whole minutes only: a screen reader is not told every second.
          semanticsValue: t.practiceTimerRemaining(state.remaining.inMinutes),
        ),
      ),
      const SizedBox(height: 24),
      AdaptiveButtonRow(
        children: [
          JcfButton(
            label: paused ? t.resume : t.pauseLabel,
            icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            onPressed: paused ? timer.resume : timer.pause,
          ),
          JcfButton(
            label: t.practiceTimerEnd,
            icon: Icons.stop_rounded,
            variant: JcfButtonVariant.outline,
            onPressed: _end,
          ),
        ],
      ),
      const SizedBox(height: 16),
      JcfNote(
        icon: Icons.do_not_disturb_on_outlined,
        child: Text('${t.practiceSessionScreenOn} · ${t.practiceSessionTip}'),
      ),
    ];
  }

  Future<void> _pickInterval(
    BuildContext context,
    PracticeTimerState state,
  ) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showJcfSheet<int>(
      context: context,
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.practiceIntervalBell, style: JcfText.h3),
            const SizedBox(height: 8),
            for (final minutes in timerIntervalChoices)
              JcfListRow(
                title: t.practiceIntervalEvery(minutes),
                trailing: state.intervalOn && state.intervalMinutes == minutes
                    ? const Icon(Icons.check_rounded, color: JcfColors.blue600)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(minutes),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      ref.read(practiceTimerProvider.notifier).setIntervalMinutes(picked);
    }
  }

  Future<void> _pickSound(
    BuildContext context,
    PracticeTimerState state,
  ) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showJcfSheet<TimerSound>(
      context: context,
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.practiceBackgroundSound, style: JcfText.h3),
            const SizedBox(height: 8),
            for (final sound in TimerSound.values)
              Semantics(
                selected: state.sound == sound,
                child: JcfListRow(
                  title: timerSoundLabel(t, sound),
                  trailing: state.sound == sound
                      ? const Icon(
                          Icons.check_rounded,
                          color: JcfColors.blue600,
                        )
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(sound),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      ref.read(practiceTimerProvider.notifier).setSound(picked);
    }
  }
}

/// The dial (design 6.5): a ring with the time in the middle. In setup
/// a drag around it sets the length (a full turn is an hour) and a screen
/// reader adjusts it a minute at a time; running, it empties as time
/// passes, smoothly unless the reader asks for less motion.
class _TimerDial extends StatelessWidget {
  const _TimerDial({
    required this.fraction,
    required this.label,
    required this.caption,
    this.minutes,
    this.onMinutes,
    this.semanticsValue,
  });

  final double fraction;
  final String label;
  final String caption;
  final int? minutes;
  final ValueChanged<int>? onMinutes;
  final String? semanticsValue;

  void _drag(Offset local, double size) {
    final onMinutes = this.onMinutes;
    if (onMinutes == null) return;
    final center = Offset(size / 2, size / 2);
    final v = local - center;
    // 0 at twelve o'clock, clockwise.
    var angle = math.atan2(v.dx, -v.dy);
    if (angle < 0) angle += 2 * math.pi;
    final value = (angle / (2 * math.pi) * 60).round();
    onMinutes(value == 0 ? 60 : value);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final size = math.min(250.0, width - 64);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final setting = onMinutes != null && minutes != null;

    Widget dial = SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: fraction.clamp(0.0, 1.0)),
        duration: reduceMotion || setting
            ? Duration.zero
            : const Duration(milliseconds: 900),
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(value, knob: setting),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: JcfText.display.copyWith(
                    fontSize: 54,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (caption.isNotEmpty)
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.meta,
                ),
            ],
          ),
        ),
      ),
    );

    if (setting) {
      final value = minutes!;
      dial = Semantics(
        slider: true,
        label: t.practiceTimerLength,
        value: t.practiceTimerMinutesValue(value),
        increasedValue: t.practiceTimerMinutesValue(
          math.min(value + 1, timerMaxMinutes),
        ),
        decreasedValue: t.practiceTimerMinutesValue(
          math.max(value - 1, timerMinMinutes),
        ),
        onIncrease: () => onMinutes!(value + 1),
        onDecrease: () => onMinutes!(value - 1),
        excludeSemantics: true,
        child: GestureDetector(
          onPanDown: (d) => _drag(d.localPosition, size),
          onPanUpdate: (d) => _drag(d.localPosition, size),
          child: dial,
        ),
      );
    } else {
      dial = Semantics(
        container: true,
        label: semanticsValue,
        excludeSemantics: true,
        child: dial,
      );
    }
    return dial;
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, {required this.knob});

  final double value;
  final bool knob;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - stroke;
    final track = Paint()
      ..color = JcfColors.sky100
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);
    final arc = Paint()
      ..color = JcfColors.blue600
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    final sweep = 2 * math.pi * value;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arc,
    );
    if (knob) {
      final angle = -math.pi / 2 + sweep;
      final at = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(at, stroke, Paint()..color = JcfColors.white);
      canvas.drawCircle(
        at,
        stroke,
        Paint()
          ..color = JcfColors.blue600
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.knob != knob;
}
