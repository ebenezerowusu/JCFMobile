import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show IconBadge, homeGutter, textScaleOf;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'practice_repository.dart';
import 'practice_screen.dart';

/// A guided practice's page (design 6.3): artwork, category and level
/// badges, title, "20 min · Guided by … · English, Twi", the description,
/// "How it unfolds" and Begin. A students-only practice for a later level
/// is locked (D-167): it says when it opens and cannot begin.
///
/// [initial] — the practice the caller already had — shows at once while
/// the page's own copy loads.
class PracticeDetailScreen extends ConsumerWidget {
  const PracticeDetailScreen({super.key, required this.slug, this.initial});

  final String slug;
  final Practice? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(practiceDetailProvider(slug));
    final practice = detail.asData?.value ?? initial;

    Widget body;
    if (practice != null) {
      body = _PracticeDetailBody(practice: practice);
    } else if (detail.hasError) {
      body = SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () => _back(context),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: LearningPlaceholder(
                    icon: Icons.wifi_off_rounded,
                    title: t.practiceLoadErrorTitle,
                    body: t.learnErrorBody,
                    actionLabel: t.learnRetry,
                    onAction: () =>
                        ref.invalidate(practiceDetailProvider(slug)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }
    return Scaffold(backgroundColor: JcfColors.white, body: body);
  }
}

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/practice');

class _PracticeDetailBody extends StatelessWidget {
  const _PracticeDetailBody({required this.practice});

  final Practice practice;

  static const _heroHeight = 236.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final category = practiceCategoryLabel(t, practice.kind);
    final level = practice.level;
    final (accessBadge, accessTone) = practiceBadge(t, practice);
    final meta = [
      t.minutesShort(practice.minutes),
      if (practice.guide.isNotEmpty) t.practiceGuidedBy(practice.guide),
      if (practice.languages.isNotEmpty)
        practice.languages.map((c) => practiceLanguageLabel(t, c)).join(', '),
    ].join(' · ');
    final stepMinutes = practice.stepMinutes;
    final topInset = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: _heroHeight + topInset,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RemoteImage(
                        url: practice.imageUrl,
                        asset: practiceFallbackAsset,
                        width: MediaQuery.sizeOf(context).width,
                        height: _heroHeight + topInset,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x59060E4A), JcfColors.white],
                            stops: [0, 0.98],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: topInset + 8,
                        start: 12,
                        child: JcfIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: t.back,
                          onPressed: () => _back(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
                sliver: SliverList.list(
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (category != null)
                          JcfBadge(label: category, tone: JcfTone.green),
                        if (practice.locked)
                          IconBadge(
                            label: accessBadge,
                            icon: Icons.lock_rounded,
                            tone: accessTone,
                          )
                        else if (level != null)
                          JcfBadge(
                            label: t.levelLabel(level.number),
                            tone: JcfTone.blue,
                          )
                        else
                          JcfBadge(label: accessBadge, tone: accessTone),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        practice.title,
                        style: JcfText.h2.copyWith(fontSize: 23),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(meta, style: JcfText.small),
                    if (practice.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        practice.description,
                        style: JcfText.body.copyWith(color: JcfColors.ink700),
                      ),
                    ],
                    if (practice.locked && level != null) ...[
                      const SizedBox(height: 14),
                      JcfNote(
                        icon: Icons.lock_rounded,
                        tone: JcfTone.orange,
                        child: Text(t.practiceLockedBody(level.number)),
                      ),
                    ],
                    if (practice.steps.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        child: Text(
                          t.practiceHowItUnfolds.toUpperCase(),
                          style: JcfText.eyebrow,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (var i = 0; i < practice.steps.length; i++)
                        _StepRow(
                          number: i + 1,
                          total: practice.steps.length,
                          step: practice.steps[i],
                          minutes: stepMinutes[i],
                        ),
                    ],
                    const SizedBox(height: 8),
                    JcfNote(
                      icon: Icons.self_improvement_rounded,
                      child: Text(t.practiceBeforeYouBegin),
                    ),
                    if (!practice.locked && !practice.hasAudio) ...[
                      const SizedBox(height: 10),
                      JcfNote(
                        icon: Icons.timer_outlined,
                        child: Text(t.practiceNoAudioNote),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        _DetailFoot(practice: practice),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.total,
    required this.step,
    required this.minutes,
  });

  final int number;
  final int total;
  final PracticeStep step;
  final int? minutes;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = [
      if (minutes != null) t.minutesShort(minutes!),
      if (step.detail.isNotEmpty) step.detail,
    ].join(' · ');
    return Semantics(
      container: true,
      label: [
        t.practiceStepOf(number, total),
        step.title,
        meta,
      ].where((s) => s.isNotEmpty).join('. '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: JcfColors.green50,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$number',
                style: JcfText.meta.copyWith(
                  fontSize: 12.5,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  color: JcfColors.greenInk,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: JcfText.body.copyWith(
                      fontSize: 14.5,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: JcfColors.ink900,
                    ),
                  ),
                  if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Download (later) and Begin practice; "Opens at Level n" when locked.
class _DetailFoot extends StatelessWidget {
  const _DetailFoot({required this.practice});

  final Practice practice;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final level = practice.level;
    // Practice downloads come later (D-173): shown, but not offered yet.
    final download = Semantics(
      button: true,
      enabled: false,
      label: t.learnDownloadSoonSemantics,
      excludeSemantics: true,
      child: Tooltip(
        message: t.practiceDownloadLater,
        child: JcfButton(
          label: t.learnDownload,
          icon: Icons.download_rounded,
          variant: JcfButtonVariant.soft,
          onPressed: null,
        ),
      ),
    );
    final begin = JcfButton(
      label: practice.locked && level != null
          ? t.practiceOpensAtLevel(level.number)
          : t.practiceBeginPractice,
      icon: practice.locked ? Icons.lock_rounded : Icons.play_arrow_rounded,
      onPressed: practice.locked
          ? null
          : () => beginPractice(context, practice),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: JcfColors.white,
        border: Border(top: BorderSide(color: JcfColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth / textScaleOf(context) < 300;
              if (stacked) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [begin, const SizedBox(height: 8), download],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 10, child: download),
                  const SizedBox(width: 10),
                  Expanded(flex: 16, child: begin),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
