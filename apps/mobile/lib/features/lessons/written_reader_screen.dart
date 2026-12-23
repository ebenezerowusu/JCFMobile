import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../learning/learning_repository.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../player/media_controller.dart';
import '../player/media_models.dart';
import '../player/mini_player.dart';
import 'learn_home_screen.dart' show learnProgressProvider;
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'markdown_body.dart';
import 'teaching_models.dart';

/// The reader's text sizes, as multiples of the design's 17 px.
enum ReaderTextSize { small, standard, large, largest }

extension ReaderTextScale on ReaderTextSize {
  double get scale => switch (this) {
    ReaderTextSize.small => 0.88,
    ReaderTextSize.standard => 1.0,
    ReaderTextSize.large => 1.18,
    ReaderTextSize.largest => 1.36,
  };
}

/// The chosen reader text size, for the session. On top of the system
/// text scale, never instead of it.
class ReaderTextSizeController extends Notifier<ReaderTextSize> {
  @override
  ReaderTextSize build() => ReaderTextSize.standard;

  void set(ReaderTextSize size) => state = size;
}

final readerTextSizeProvider =
    NotifierProvider<ReaderTextSizeController, ReaderTextSize>(
      ReaderTextSizeController.new,
    );

/// Written teaching reader (design 5.8): text size, reading progress,
/// "Also in Twi" when a translation is linked, Listen when the teaching
/// has audio, and Mark as read.
class WrittenReaderScreen extends ConsumerWidget {
  const WrittenReaderScreen({super.key, required this.slug, this.courseSlug});

  final String slug;

  /// Set for a course lesson: it is read from its course.
  final String? courseSlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final source = courseSlug == null
        ? lessonDetailProvider(slug)
        : courseLessonDetailProvider((courseSlug!, slug));
    final lesson = ref.watch(source);
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: lesson.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => SafeArea(
          child: ListView(
            children: [
              _BackRow(),
              LearningPlaceholder(
                icon: Icons.wifi_off_rounded,
                title: t.learnLoadTeachingFailed,
                body: t.learnErrorBody,
                actionLabel: t.learnRetryLoad,
                onAction: () => ref.invalidate(source),
              ),
            ],
          ),
        ),
        // A locked teaching has no text to read; its page explains why.
        data: (detail) => detail.locked
            ? SafeArea(
                child: ListView(
                  children: [
                    _BackRow(),
                    LearningPlaceholder(
                      icon: Icons.lock_rounded,
                      title: t.learnLockedPanelTitle,
                      body: t.premiumStudentsOnlyBody,
                    ),
                  ],
                ),
              )
            : _Reader(detail: detail),
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: JcfIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: AppLocalizations.of(context)!.back,
        flat: true,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/lessons'),
      ),
    ),
  );
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({required this.detail});

  final TeachingDetail detail;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  final _scroll = ScrollController();
  double _progress = 0;
  bool _busy = false;
  late bool _read = widget.detail.progress?.completed ?? false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scroll.position;
    final max = position.maxScrollExtent;
    final next = max <= 0 ? 1.0 : (position.pixels / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.01) setState(() => _progress = next);
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _markRead() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final detail = widget.detail;
      if (detail.lessonId.isNotEmpty) {
        // A course lesson: its progress belongs to the course.
        await ref
            .read(lessonsRepositoryProvider)
            .reportLessonProgress(
              detail.lessonId,
              positionSeconds: 0,
              completed: true,
            );
        ref
          ..invalidate(courseLessonDetailProvider)
          ..invalidate(seriesDetailProvider)
          ..invalidate(courseProgressProvider)
          ..invalidate(seriesListProvider);
      } else {
        // 100 % completes it, as any lesson reaching 90 % does.
        await ref
            .read(learningRepositoryProvider)
            .reportProgress(detail.teaching.id, percent: 100);
      }
      ref
        ..invalidate(continueLearningProvider)
        ..invalidate(learnProgressProvider);
      if (!mounted) return;
      setState(() => _read = true);
      _snack(t.readerMarkedRead);
    } catch (_) {
      if (mounted) _snack(t.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Listen plays the audio here, under the text: the mini player docks
  /// above the footer so the reader can follow along.
  Future<void> _listen() async {
    final item = PlayableItem.fromDetail(widget.detail);
    if (item == null) return;
    unawaited(
      ref
          .read(mediaControllerProvider.notifier)
          .open(item, queue: widget.detail.seriesPosition?.items ?? const []),
    );
  }

  Future<void> _textSize() {
    final t = AppLocalizations.of(context)!;
    return showJcfSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Consumer(
          builder: (context, ref, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(t.readerTextSize, style: JcfText.h3),
              ),
              const SizedBox(height: 12),
              for (final size in ReaderTextSize.values)
                Semantics(
                  button: true,
                  selected: ref.watch(readerTextSizeProvider) == size,
                  inMutuallyExclusiveGroup: true,
                  label: _sizeLabel(t, size),
                  excludeSemantics: true,
                  child: InkWell(
                    key: ValueKey('reader-size-${size.name}'),
                    onTap: () {
                      ref.read(readerTextSizeProvider.notifier).set(size);
                      Navigator.of(sheetContext).pop();
                    },
                    borderRadius: BorderRadius.circular(JcfRadii.sm),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: JcfSpacing.minTap,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child: Text(
                              'Aa',
                              style: JcfText.title.copyWith(
                                fontSize: 15 * size.scale,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _sizeLabel(t, size),
                              style: JcfText.body.copyWith(
                                color: JcfColors.ink900,
                              ),
                            ),
                          ),
                          if (ref.watch(readerTextSizeProvider) == size)
                            const Icon(
                              Icons.check_rounded,
                              color: JcfColors.blue600,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _sizeLabel(AppLocalizations t, ReaderTextSize size) =>
      switch (size) {
        ReaderTextSize.small => t.readerTextSmall,
        ReaderTextSize.standard => t.readerTextDefault,
        ReaderTextSize.large => t.readerTextLarge,
        ReaderTextSize.largest => t.readerTextLargest,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final teaching = detail.teaching;
    final size = ref.watch(readerTextSizeProvider);
    final signedIn = ref.watch(isLoggedInProvider);
    final canListen = PlayableItem.fromDetail(detail) != null;
    final minutes = detail.readMinutes ?? minutesOf(teaching.durationSeconds);
    final eyebrow = [
      t.learnTypeWritten,
      if (minutes != null) t.learnMinRead(minutes),
    ].join(' · ');
    final translation = detail.translations.isEmpty
        ? null
        : detail.translations.first;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
            child: Row(
              children: [
                JcfIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  flat: true,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/lessons'),
                ),
                const Spacer(),
                Semantics(
                  button: true,
                  label: t.readerTextSize,
                  value: _sizeLabel(t, size),
                  excludeSemantics: true,
                  child: Tooltip(
                    message: t.readerTextSize,
                    child: InkResponse(
                      key: const ValueKey('reader-text-size'),
                      onTap: _textSize,
                      child: SizedBox(
                        width: JcfSpacing.minTap,
                        height: JcfSpacing.minTap,
                        child: Center(
                          child: Text(
                            'Aa',
                            style: JcfText.title.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: JcfSpacing.gutter),
            child: JcfProgressBar(
              value: _progress,
              height: 3,
              semanticsLabel: t.readerProgress,
            ),
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('reader-scroll'),
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(
                JcfSpacing.gutter,
                18,
                JcfSpacing.gutter,
                24,
              ),
              children: [
                Text(eyebrow.toUpperCase(), style: JcfText.eyebrow),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(
                    teaching.topic,
                    style: JcfText.h1.copyWith(fontSize: 26),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (teaching.author.isNotEmpty)
                      Text(teaching.author, style: JcfText.small),
                    if (teaching.author.isNotEmpty && translation != null)
                      Text(' · ', style: JcfText.small),
                    if (translation != null)
                      TextButton(
                        key: const ValueKey('reader-also-in'),
                        onPressed: () => context.pushReplacement(
                          '/read/${translation.slug}',
                        ),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, JcfSpacing.minTap),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          textStyle: JcfText.small.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          foregroundColor: JcfColors.blue700,
                        ),
                        child: Text(
                          t.readerAlsoIn(
                            contentLanguageName(t, translation.language),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (detail.body.trim().isEmpty)
                  Text(
                    teaching.description.isNotEmpty
                        ? teaching.description
                        : t.readerEmptyBody,
                    style: JcfText.body.copyWith(
                      fontSize: 17 * size.scale,
                      height: 1.7,
                    ),
                  )
                else
                  MarkdownBody(source: detail.body, scale: size.scale),
              ],
            ),
          ),
          const MiniPlayer(margin: EdgeInsets.fromLTRB(10, 4, 10, 4)),
          if (canListen || signedIn)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: JcfColors.sky100)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  JcfSpacing.gutter,
                  10,
                  JcfSpacing.gutter,
                  10,
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (canListen)
                      _FooterButton(
                        half: canListen && signedIn,
                        child: JcfButton(
                          key: const ValueKey('reader-listen'),
                          label: t.listenAction,
                          icon: Icons.headphones_rounded,
                          variant: JcfButtonVariant.soft,
                          onPressed: _listen,
                        ),
                      ),
                    if (signedIn)
                      _FooterButton(
                        half: canListen && signedIn,
                        child: _read
                            ? Semantics(
                                liveRegion: true,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: JcfSpacing.minTap,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: JcfColors.green,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          t.readerMarkedRead,
                                          style: JcfText.body.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: JcfColors.greenInk,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : JcfButton(
                                key: const ValueKey('reader-mark-read'),
                                label: t.readerMarkAsRead,
                                loading: _busy,
                                onPressed: _markRead,
                              ),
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

/// Half the footer when two buttons fit side by side; the whole width
/// when the reader's text is large.
class _FooterButton extends StatelessWidget {
  const _FooterButton({required this.half, required this.child});

  final bool half;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final full = MediaQuery.sizeOf(context).width - JcfSpacing.gutter * 2;
    final width = half && scale <= 1.3 ? (full - 10) / 2 : full;
    return SizedBox(width: width, child: child);
  }
}
