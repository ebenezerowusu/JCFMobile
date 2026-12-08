import 'dart:async';
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../core/launch.dart';
import '../../core/remote_image.dart' show RemoteImage;
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'inspiration_detail_repository.dart';
import 'inspiration_share_sheet.dart';

const _assets = 'assets/images/daily_inspiration_detail';

/// Height of the full-bleed hero image (design 4.4).
const _heroHeight = 260.0;

/// Daily inspiration detail (design 4.4): a focused reading route. Public
/// to read; save and "mark as reflected" need a member session.
class InspirationDetailScreen extends ConsumerStatefulWidget {
  const InspirationDetailScreen({super.key, required this.identifier});

  /// Either the numeric id or the slug — deep links use the slug.
  final String identifier;

  @override
  ConsumerState<InspirationDetailScreen> createState() =>
      _InspirationDetailScreenState();
}

class _InspirationDetailScreenState
    extends ConsumerState<InspirationDetailScreen> {
  final _scroll = ScrollController();

  /// Local overrides so save/reflect update instantly without refetching the
  /// whole article; cleared when the payload reloads.
  bool? _savedOverride;
  bool? _reflectedOverride;
  bool _busy = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleSave(DailyInspirationDetail detail) async {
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
    final next = !(_savedOverride ?? detail.saved);
    setState(() {
      _savedOverride = next;
      _busy = true;
    });
    try {
      final result = await ref
          .read(inspirationDetailRepositoryProvider)
          .setSaved(widget.identifier, saved: next);
      if (mounted) setState(() => _savedOverride = result);
    } catch (_) {
      // Roll the optimistic change back and say so.
      if (mounted) setState(() => _savedOverride = !next);
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleReflected(DailyInspirationDetail detail) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(isLoggedInProvider)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(t.signInToReflect),
          action: SnackBarAction(
            label: t.signIn,
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }
    final next = !(_reflectedOverride ?? detail.reflected);
    setState(() {
      _reflectedOverride = next;
      _busy = true;
    });
    try {
      final result = await ref
          .read(inspirationDetailRepositoryProvider)
          .setReflected(widget.identifier, reflected: next);
      if (mounted) setState(() => _reflectedOverride = result);
    } catch (_) {
      if (mounted) setState(() => _reflectedOverride = !next);
      messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(String slug) {
    // Replace rather than push, so browsing related items cannot grow the
    // stack without bound.
    context.pushReplacement('/inspirations/$slug');
  }

  void _back() => context.canPop() ? context.pop() : context.go('/home');

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(inspirationDetailProvider(widget.identifier));

    // Checked explicitly rather than with `when`: an error that arrives
    // while the provider is still loading is reported as AsyncLoading
    // carrying an error, which `when` would route back to the skeleton.
    final detail = async.asData?.value;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light status-bar icons over the photo.
      value: detail != null
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: JcfColors.white,
        body: detail != null
            ? _buildArticle(context, detail)
            : async.hasError
            ? InspirationDetailError(
                notFound: async.error is InspirationNotFound,
                onRetry: () => ref.invalidate(
                  inspirationDetailProvider(widget.identifier),
                ),
              )
            : const InspirationDetailSkeleton(),
        bottomNavigationBar: detail == null ? null : _bottomBar(detail),
      ),
    );
  }

  void _listen(DailyInspirationDetail detail) {
    final audio = detail.audio;
    if (audio == null || audio.url.isEmpty) return;
    unawaited(
      ref.read(mediaControllerProvider.notifier).open(
        PlayableItem(
          id: 'inspiration:${detail.id}',
          title: audio.title.isNotEmpty ? audio.title : detail.title,
          author: detail.author ?? '',
          artworkUrl: detail.heroImageUrl,
          mediaUrl: audio.url,
          kind: MediaKind.audio,
          durationSeconds: audio.durationSeconds,
        ),
      ),
    );
    context.push('/player/audio');
  }

  /// The fixed bar: "Listen · 2:40" when there is audio, and "Share card"
  /// when sharing is allowed. Nothing at all when neither applies.
  Widget? _bottomBar(DailyInspirationDetail detail) {
    final t = AppLocalizations.of(context)!;
    final audio = detail.audio;
    final hasAudio = audio != null && audio.url.isNotEmpty;
    if (!hasAudio && !detail.sharingAllowed) return null;
    final seconds = audio?.durationSeconds;
    final listen = seconds == null
        ? t.listenAction
        : t.listenWithDuration(
            '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
          );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: JcfColors.white,
        border: Border(top: BorderSide(color: JcfColors.sky100)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          // A column so the bar takes its buttons' height rather than the
          // whole screen Scaffold offers a bottom bar.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdaptiveButtonRow(
                children: [
                  if (hasAudio)
                    JcfButton(
                      key: const ValueKey('inspiration-listen'),
                      label: listen,
                      icon: Icons.play_arrow_rounded,
                      variant: JcfButtonVariant.soft,
                      // D-100: the in-app audio player, with lock-screen
                      // controls; no progress is kept for an inspiration.
                      onPressed: () => _listen(detail),
                    ),
                  if (detail.sharingAllowed)
                    JcfButton(
                      key: const ValueKey('inspiration-share-card'),
                      label: t.shareCardTitle,
                      onPressed: () => context.push(
                        '/inspirations/${detail.slug}/share-card',
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArticle(BuildContext context, DailyInspirationDetail detail) {
    final t = AppLocalizations.of(context)!;
    final saved = _savedOverride ?? detail.saved;
    final reflected = _reflectedOverride ?? detail.reflected;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 600 ? (width - 560) / 2 : JcfSpacing.gutter;
    final quote = detail.primaryQuote.trim();
    // The headline quote is drawn above the body, so a body pull quote
    // repeating it word for word is skipped.
    final blocks = [
      for (final block in detail.bodyBlocks)
        if (!(block.type == BlockType.pullQuote &&
            quote.isNotEmpty &&
            block.text.trim() == quote))
          block,
    ];

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(
          child: _Hero(
            detail: detail,
            saved: saved,
            busy: _busy,
            onBack: _back,
            onSave: () => _toggleSave(detail),
            onShare: () => showInspirationShareSheet(context, detail),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 4),
          sliver: SliverToBoxAdapter(
            child: _Heading(detail: detail, showByline: quote.isEmpty),
          ),
        ),
        if (quote.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 8),
            sliver: SliverToBoxAdapter(
              child: InspirationPullQuote(
                quote: quote,
                source: detail.author ?? '',
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 4),
          sliver: SliverList.builder(
            itemCount: blocks.length,
            itemBuilder: (context, i) => _Block(block: blocks[i]),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 28),
          sliver: SliverList.list(
            children: [
              if (detail.prompt case final prompt?) ...[
                ReflectionPromptCard(
                  prompt: prompt,
                  reflected: reflected,
                  busy: _busy,
                  onReflect: () => _toggleReflected(detail),
                ),
                const SizedBox(height: 28),
              ],
              if (detail.related.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text(t.continueReflecting, style: JcfText.h3),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height:
                      212 +
                      (MediaQuery.textScalerOf(context).scale(14) / 14 - 1) *
                          120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: detail.related.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => SizedBox(
                      // The next card peeks, showing the row scrolls.
                      width: width * 0.62,
                      child: RelatedInspirationCard(
                        summary: detail.related[i],
                        fallbackAsset: i.isEven
                            ? '$_assets/daily_inspiration_related_path.webp'
                            : '$_assets/daily_inspiration_related_strength.webp',
                        onTap: () => _open(detail.related[i].slug),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
              ],
              _EndActions(
                detail: detail,
                onOpen: _open,
                onHome: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The full-bleed photo with a light top scrim and round overlaid back,
/// save and share buttons.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.detail,
    required this.saved,
    required this.busy,
    required this.onBack,
    required this.onSave,
    required this.onShare,
  });

  final DailyInspirationDetail detail;
  final bool saved;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: _heroHeight + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(
            url: detail.heroImageUrl,
            asset: '$_assets/daily_inspiration_detail_hero.webp',
            width: MediaQuery.sizeOf(context).width,
            height: _heroHeight + top,
            semanticLabel: detail.heroAltText.isEmpty
                ? null
                : detail.heroAltText,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x73060E4A), Color(0x00060E4A)],
                stops: [0, 0.4],
              ),
            ),
          ),
          PositionedDirectional(
            top: top + 6,
            start: 12,
            end: 12,
            child: Row(
              children: [
                JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onDark: true,
                  onPressed: onBack,
                ),
                const Spacer(),
                Semantics(
                  toggled: saved,
                  child: JcfIconButton(
                    icon: saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    tooltip: saved ? t.savedLabel2 : t.saveAction,
                    onDark: true,
                    onPressed: busy ? null : onSave,
                  ),
                ),
                if (detail.sharingAllowed) ...[
                  const SizedBox(width: 4),
                  JcfIconButton(
                    icon: Icons.share_rounded,
                    tooltip: t.shareLabel,
                    onDark: true,
                    onPressed: onShare,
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

/// Category badge and date line, the title, and (when no headline quote
/// carries the attribution) the author.
class _Heading extends StatelessWidget {
  const _Heading({required this.detail, required this.showByline});

  final DailyInspirationDetail detail;
  final bool showByline;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final published = detail.publishedAt;
    final meta = [
      if (published != null)
        DateFormat('EEEE, d MMMM', locale).format(published),
      t.readingTime(detail.readingTimeMinutes),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (detail.category.isNotEmpty) JcfBadge(label: detail.category),
            Text(meta, style: JcfText.meta),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(header: true, child: Text(detail.title, style: JcfText.h1)),
        if (showByline && detail.author != null) ...[
          const SizedBox(height: 6),
          Text(
            detail.author!,
            style: JcfText.small.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

/// Renders one body block. Unsupported types render nothing rather than
/// breaking the article.
class _Block extends StatelessWidget {
  const _Block({required this.block});

  final InspirationBlock block;

  @override
  Widget build(BuildContext context) {
    final body = JcfText.body.copyWith(
      color: JcfColors.ink700,
      fontSize: 16,
      height: 1.6,
    );

    return switch (block.type) {
      BlockType.paragraph => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: SelectableText(block.text, style: body),
      ),
      BlockType.heading => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        child: Semantics(
          header: true,
          child: Text(block.text, style: JcfText.h2),
        ),
      ),
      BlockType.subheading => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Semantics(
          header: true,
          child: Text(block.text, style: JcfText.h3),
        ),
      ),
      BlockType.pullQuote => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: InspirationPullQuote(quote: block.text, source: block.source),
      ),
      BlockType.image => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: RemoteImage(
                  url: block.imageUrl,
                  asset: '$_assets/daily_inspiration_reflection.webp',
                  width: MediaQuery.sizeOf(context).width,
                  height: MediaQuery.sizeOf(context).width * 9 / 16,
                  semanticLabel: block.altText.isEmpty ? null : block.altText,
                ),
              ),
            ),
            if (block.caption.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(block.caption, style: JcfText.small),
            ],
          ],
        ),
      ),
      BlockType.bulletList || BlockType.numberedList => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < block.items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        block.type == BlockType.numberedList
                            ? '${i + 1}.'
                            : '•',
                        style: body.copyWith(
                          color: JcfColors.blue600,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(child: Text(block.items[i], style: body)),
                  ],
                ),
              ),
          ],
        ),
      ),
      BlockType.divider => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Divider(color: JcfColors.line, height: 1),
      ),
      // An unknown block from a newer backend is skipped, not fatal.
      BlockType.unsupported => const SizedBox.shrink(),
    };
  }
}

/// The sky-tinted quote block, with its attribution underneath.
class InspirationPullQuote extends StatelessWidget {
  const InspirationPullQuote({
    super.key,
    required this.quote,
    this.source = '',
  });

  final String quote;
  final String source;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: JcfColors.sky50,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            '“$quote”',
            style: JcfText.h3.copyWith(fontSize: 19, height: 1.35),
          ),
          if (source.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '— $source',
              style: JcfText.small.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Pause and reflect": a dashed card holding the day's question.
///
/// The design's "Write a private reflection" button stays hidden until a
/// journal endpoint exists (D-97); "Mark as reflected" sits in its place
/// as a quiet toggle.
class ReflectionPromptCard extends StatelessWidget {
  const ReflectionPromptCard({
    super.key,
    required this.prompt,
    required this.reflected,
    required this.busy,
    required this.onReflect,
  });

  final ReflectionPrompt prompt;
  final bool reflected;
  final bool busy;
  final VoidCallback onReflect;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return CustomPaint(
      painter: const _DashedBorderPainter(
        color: JcfColors.sky300,
        radius: 18,
        strokeWidth: 1.5,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                t.pauseAndReflect.toUpperCase(),
                style: JcfText.eyebrow,
              ),
            ),
            const SizedBox(height: 10),
            Text(prompt.question, style: JcfText.h3.copyWith(fontSize: 16)),
            if (prompt.guidance.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(prompt.guidance, style: JcfText.small),
            ],
            const SizedBox(height: 6),
            Semantics(
              toggled: reflected,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: JcfSpacing.minTap,
                  ),
                  child: TextButton.icon(
                    key: const ValueKey('inspiration-reflected'),
                    onPressed: busy ? null : onReflect,
                    style: TextButton.styleFrom(
                      foregroundColor: reflected
                          ? JcfColors.green
                          : JcfColors.blue700,
                      minimumSize: const Size(0, JcfSpacing.minTap),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      textStyle: JcfText.button.copyWith(fontSize: 14),
                    ),
                    icon: Icon(
                      reflected
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 20,
                    ),
                    label: Text(
                      reflected ? t.reflectedLabel : t.markAsReflected,
                    ),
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

/// A rounded dashed outline (the canvas `border: 1.5px dashed`).
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final inset = strokeWidth / 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            inset,
            inset,
            size.width - strokeWidth,
            size.height - strokeWidth,
          ),
          Radius.circular(radius),
        ),
      );
    const dash = 6.0;
    const gap = 4.0;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}

class RelatedInspirationCard extends StatelessWidget {
  const RelatedInspirationCard({
    super.key,
    required this.summary,
    required this.fallbackAsset,
    required this.onTap,
  });

  final InspirationSummary summary;
  final String fallbackAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final published = summary.publishedAt;
    final meta = [
      if (published != null) DateFormat('d MMM', locale).format(published),
      t.readingTime(summary.readingTimeMinutes),
    ].join(' · ');

    return Semantics(
      button: true,
      label: '${summary.category}. ${summary.title}',
      child: JcfCard(
        padding: EdgeInsets.zero,
        radius: 18,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RemoteImage(
              url: summary.imageUrl,
              asset: fallbackAsset,
              width: double.infinity,
              height: 96,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            summary.category.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.eyebrow.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        if (summary.saved)
                          const Icon(
                            Icons.bookmark_rounded,
                            size: 14,
                            color: JcfColors.blue600,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        summary.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.title.copyWith(fontSize: 14),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.meta.copyWith(fontSize: 11),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: JcfColors.ink400,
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

class _EndActions extends StatelessWidget {
  const _EndActions({
    required this.detail,
    required this.onOpen,
    required this.onHome,
  });

  final DailyInspirationDetail detail;
  final void Function(String slug) onOpen;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            // Previous/next appear only when the server supplied them.
            if (detail.previous case final previous?)
              Expanded(
                child: JcfButton(
                  label: t.previousInspiration,
                  icon: Icons.chevron_left_rounded,
                  variant: JcfButtonVariant.outline,
                  size: JcfButtonSize.small,
                  onPressed: () => onOpen(previous.slug),
                ),
              ),
            if (detail.previous != null && detail.next != null)
              const SizedBox(width: 10),
            if (detail.next case final next?)
              Expanded(
                child: JcfButton(
                  label: t.nextInspiration,
                  trailingIcon: Icons.chevron_right_rounded,
                  variant: JcfButtonVariant.outline,
                  size: JcfButtonSize.small,
                  onPressed: () => onOpen(next.slug),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            JcfButton(
              label: t.backToHome,
              variant: JcfButtonVariant.ghost,
              expand: false,
              onPressed: onHome,
            ),
            if (detail.canonicalUrl.isNotEmpty)
              JcfButton(
                label: t.openInBrowser,
                variant: JcfButtonVariant.ghost,
                expand: false,
                onPressed: () => openExternalUrl(detail.canonicalUrl),
              ),
          ],
        ),
      ],
    );
  }
}

/// Skeleton matching the article shape — no fake quotation text.
class InspirationDetailSkeleton extends StatelessWidget {
  const InspirationDetailSkeleton({super.key});

  Widget _block({double height = 16, double? width, double radius = 8}) =>
      Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: JcfColors.sky100,
          borderRadius: BorderRadius.circular(radius),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _block(height: _heroHeight, radius: 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _block(height: 14, width: 160),
              const SizedBox(height: 14),
              _block(height: 28, width: 240),
              const SizedBox(height: 18),
              _block(height: 96, radius: 18),
              const SizedBox(height: 18),
              for (var i = 0; i < 5; i++) ...[
                _block(height: 14),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class InspirationDetailError extends StatelessWidget {
  const InspirationDetailError({
    super.key,
    required this.notFound,
    required this.onRetry,
  });

  final bool notFound;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
        children: [
          Center(
            child: JcfIconTile(
              icon: notFound
                  ? Icons.search_off_rounded
                  : Icons.cloud_off_rounded,
              size: 80,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            notFound ? t.inspirationUnavailable : t.genericError,
            textAlign: TextAlign.center,
            style: JcfText.body,
          ),
          const SizedBox(height: 18),
          notFound
              ? JcfButton(
                  label: t.exploreLatest,
                  onPressed: () => context.go('/home'),
                )
              : JcfButton(label: t.retryLabel, onPressed: onRetry),
          if (notFound) ...[
            const SizedBox(height: 8),
            JcfButton(
              label: t.backToHome,
              variant: JcfButtonVariant.ghost,
              onPressed: () => context.go('/home'),
            ),
          ],
        ],
      ),
    );
  }
}
