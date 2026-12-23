import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/launch.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_models.dart';
import '../downloads/download_widgets.dart';
import '../home/home_widgets.dart' show TileGrid, textScaleOf;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../player/media_controller.dart';
import '../player/media_models.dart';
import '../player/mini_player.dart' show playerRouteFor;
import 'course_lesson_bar.dart';
import 'courses_view.dart';
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'premium_gate.dart';
import 'prerequisite_sheet.dart';
import 'teaching_models.dart';
import 'teaching_playback.dart';

/// One teaching (design 5.5), or its locked preview (5.13).
///
/// Video, audio and written teachings share this page. Play (Read for a
/// written teaching) and the chapters go through
/// [teachingPlaybackProvider]: the in-app players and reader, or YouTube
/// for a teaching that only has a YouTube link (D-121).
///
/// Opened from a course ([courseSlug]), an open teaching also gets the
/// course bar, previous / next and its place in the course (design 5.11).
class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({super.key, required this.slug, this.courseSlug});

  final String slug;
  final String? courseSlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    // A course lesson comes from its course (JIVA's lessons are not
    // library items).
    final source = courseSlug == null
        ? lessonDetailProvider(slug)
        : courseLessonDetailProvider((courseSlug!, slug));
    final lesson = ref.watch(source);
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: lesson.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          // An older server answers a private teaching with 403 instead
          // of a locked preview; the gate still lets a guest sign in.
          if (e is DioException && e.response?.statusCode == 403) {
            return SafeArea(
              child: PremiumGate(onSignedIn: () => ref.invalidate(source)),
            );
          }
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BackButton(),
                Expanded(
                  child: ListView(
                    children: [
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
              ],
            ),
          );
        },
        data: (detail) => detail.locked
            ? LockedTeachingView(
                detail: detail,
                onSignedIn: () => ref.invalidate(source),
              )
            : courseSlug != null && detail.seriesPosition != null
            ? CourseLessonLayout(
                detail: detail,
                courseSlug: courseSlug!,
                child: TeachingDetailView(detail: detail, inCourse: true),
              )
            : TeachingDetailView(detail: detail),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
    child: JcfIconButton(
      icon: Icons.arrow_back_rounded,
      tooltip: AppLocalizations.of(context)!.back,
      onPressed: () =>
          context.canPop() ? context.pop() : context.go('/lessons'),
    ),
  );
}

/// The artwork across the top, with the back button over it and, when
/// there is something to play, the play button in the middle.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.teaching,
    this.onPlay,
    this.playLabel,
    this.playIcon = Icons.play_arrow_rounded,
    this.locked = false,
    this.showBack = true,
  });

  static const height = 262.0;

  final Teaching teaching;
  final VoidCallback? onPlay;

  /// What the play button says to assistive tech.
  final String? playLabel;
  final IconData playIcon;
  final bool locked;

  /// Off inside a course, where the course bar has its own close.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: height + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: locked
                ? const ColorFilter.matrix([
                    0.6, 0.3, 0.1, 0, -20, //
                    0.2, 0.7, 0.1, 0, -20, //
                    0.2, 0.3, 0.5, 0, -20, //
                    0, 0, 0, 1, 0,
                  ])
                : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
            child: RemoteImage(
              url: teaching.thumbnailUrl,
              asset: teachingFallbackAsset,
              width: double.infinity,
              height: height + top,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: locked ? const Color(0x73060E4A) : null,
              gradient: locked
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66060E4A),
                        Color(0x00060E4A),
                        Color(0x59060E4A),
                      ],
                      stops: [0, 0.4, 1],
                    ),
            ),
          ),
          if (locked)
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(
                  Icons.lock_rounded,
                  color: Colors.white,
                  size: 30,
                  semanticLabel: t.learnStatusLocked,
                ),
              ),
            )
          else if (onPlay != null)
            Center(
              child: Semantics(
                button: true,
                label: playLabel ?? t.learnPlaySemantics(teaching.topic),
                excludeSemantics: true,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPlay,
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: Icon(
                        playIcon,
                        size: playIcon == Icons.play_arrow_rounded ? 38 : 30,
                        color: JcfColors.blue600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (showBack)
            PositionedDirectional(
              top: top + 8,
              start: 12,
              child: JcfIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/lessons'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Topic badge, then "Free" when it is open to everyone.
class _Badges extends StatelessWidget {
  const _Badges({required this.teaching, this.extra});

  final Teaching teaching;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final children = [
      if (extra != null) JcfBadge(label: extra!),
      if (extra == null && teaching.topics.isNotEmpty)
        JcfBadge(label: teaching.topics.first.name),
      if (extra == null && teaching.isFree)
        JcfBadge(label: t.learnFree, tone: JcfTone.green),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 6, children: children);
  }
}

// ---------------------------------------------------------------------------
// 5.5 Teaching detail
// ---------------------------------------------------------------------------

class TeachingDetailView extends ConsumerStatefulWidget {
  const TeachingDetailView({
    super.key,
    required this.detail,
    this.inCourse = false,
  });

  final TeachingDetail detail;

  /// Opened from a course: the course bar sits above, so the hero has
  /// no back button of its own.
  final bool inCourse;

  @override
  ConsumerState<TeachingDetailView> createState() => _TeachingDetailViewState();
}

class _TeachingDetailViewState extends ConsumerState<TeachingDetailView> {
  late bool _saved = widget.detail.saved;
  bool _saving = false;

  @override
  void didUpdateWidget(covariant TeachingDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail != widget.detail) _saved = widget.detail.saved;
  }

  Teaching get _teaching => widget.detail.teaching;

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _play({Duration? from}) async {
    final t = AppLocalizations.of(context)!;
    final pre = widget.detail.prerequisite;
    if (pre != null) {
      await showPrerequisiteSheet(
        context,
        prerequisite: pre,
        lessonTitle: _teaching.topic,
      );
      return;
    }
    final opened = await ref
        .read(teachingPlaybackProvider)
        .play(context, widget.detail, from: from);
    if (!opened && mounted) _snack(t.learnPlayFailed);
  }

  /// Audio plays in the in-app player; a PDF or link opens outside.
  Future<void> _openResource(TeachingResource resource) async {
    final t = AppLocalizations.of(context)!;
    if (resource.kind == 'audio') {
      final item = PlayableItem(
        id: 'resource:${resource.id}',
        title: resource.title,
        author: _teaching.author,
        artworkUrl: _teaching.thumbnailUrl,
        mediaUrl: resource.url,
        kind: MediaKind.audio,
      );
      // Not awaited: the player shows its own loading state.
      ref.read(mediaControllerProvider.notifier).open(item).ignore();
      await context.push(playerRouteFor(MediaKind.audio));
      return;
    }
    bool opened;
    try {
      opened = await ref.read(externalUrlOpenerProvider)(resource.url);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) _snack(t.courseResourceOpenFailed);
  }

  /// Download (designs 5.20, 5.21): starts it, or opens the downloads
  /// when it is already there or on its way. Signed-in only (D-124).
  Future<void> _download() async {
    final key = 'teaching:${widget.detail.teaching.id}';
    final record = ref.read(downloadControllerProvider).records[key];
    if (record != null && record.status != DownloadStatus.failed) {
      await context.push(record.isDone ? downloadsRoute : downloadManagerRoute);
      return;
    }
    final outcome = await ref
        .read(downloadControllerProvider.notifier)
        .downloadTeaching(widget.detail);
    if (mounted) showDownloadOutcome(context, outcome);
  }

  Future<void> _toggleSave() async {
    final t = AppLocalizations.of(context)!;
    if (!ref.read(isLoggedInProvider)) {
      await _signInToSave(t);
      return;
    }
    if (_saving) return;
    final next = !_saved;
    setState(() {
      _saved = next;
      _saving = true;
    });
    try {
      final saved = await ref
          .read(lessonsRepositoryProvider)
          .setSaved(widget.detail.itemId, saved: next);
      if (!mounted) return;
      setState(() => _saved = saved);
      _snack(saved ? t.learnSavedSnack : t.learnUnsavedSnack);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saved = !next);
      _snack(t.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Saving belongs to an account (D-124), so a guest is asked to sign in.
  Future<void> _signInToSave(AppLocalizations t) => showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: JcfIconTile(icon: Icons.bookmark_border_rounded, size: 64),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                t.learnSignInToSaveTitle,
                textAlign: TextAlign.center,
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.learnGuestBody,
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
            const SizedBox(height: 20),
            JcfButton(
              label: t.signIn,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.push('/login');
              },
            ),
            const SizedBox(height: 6),
            JcfButton(
              label: t.learnNotNow,
              variant: JcfButtonVariant.ghost,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _share() async {
    final t = AppLocalizations.of(context)!;
    final url = widget.detail.shareUrl;
    await SharePlus.instance.share(
      ShareParams(
        text: url.isEmpty
            ? _teaching.topic
            : t.learnShareText(_teaching.topic, url),
        subject: _teaching.topic,
      ),
    );
  }

  _Action _downloadAction(AppLocalizations t, TeachingDetail detail) {
    final record = ref
        .watch(downloadControllerProvider)
        .records['teaching:${detail.teaching.id}'];
    final signedIn = ref.watch(isLoggedInProvider);
    // A guest is asked to sign in (D-124); a signed-in reader sees it
    // dimmed when this teaching cannot be taken offline.
    final offline = !signedIn || detail.download.available;
    final (IconData icon, String label) = switch (record?.status) {
      DownloadStatus.done => (Icons.download_done_rounded, t.learnDownloaded),
      DownloadStatus.failed => (Icons.refresh_rounded, t.downloadRetryShort),
      DownloadStatus.queued ||
      DownloadStatus.running ||
      DownloadStatus.paused => (
        Icons.downloading_rounded,
        t.downloadPercent((record!.fraction * 100).round()),
      ),
      null => (Icons.download_rounded, t.learnDownload),
    };
    return _Action(
      key: const ValueKey('teaching-download'),
      icon: icon,
      label: label,
      semanticsLabel: offline ? null : t.downloadUnavailable,
      dimmed: !offline,
      selected: record?.isDone ?? false,
      onTap: offline ? _download : () => _snack(t.downloadUnavailable),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final teaching = _teaching;
    final minutes = minutesOf(teaching.durationSeconds);
    final meta = [
      if (teaching.author.isNotEmpty) teaching.author,
      teachingKindLabel(t, teaching.effectiveKind),
      if (minutes != null)
        teaching.effectiveKind == 'written'
            ? t.learnMinRead(minutes)
            : t.minutesShort(minutes),
      if (teaching.language.isNotEmpty)
        contentLanguageName(t, teaching.language),
    ].join(' · ');
    final signedIn = ref.watch(isLoggedInProvider);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Hero(
          teaching: teaching,
          showBack: !widget.inCourse,
          onPlay: detail.isOpenable ? _play : null,
          playIcon: detail.isWritten && !detail.hasMedia
              ? Icons.menu_book_rounded
              : Icons.play_arrow_rounded,
          playLabel: detail.isWritten
              ? t.learnReadSemantics(teaching.topic)
              : detail.isYouTubeOnly
              ? t.learnPlayOnYouTubeSemantics(teaching.topic)
              : t.learnPlaySemantics(teaching.topic),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            JcfSpacing.gutter,
            16,
            JcfSpacing.gutter,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Badges(teaching: teaching),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  teaching.topic,
                  style: JcfText.h2.copyWith(fontSize: 23),
                ),
              ),
              const SizedBox(height: 6),
              Text(meta, style: JcfText.small),
              if (detail.isYouTubeOnly && !detail.isWritten) ...[
                // D-121: no in-app player for a YouTube-only teaching, and
                // the page says so before the tap.
                const SizedBox(height: 12),
                JcfButton(
                  key: const ValueKey('teaching-opens-youtube'),
                  label: t.learnOpensYouTube,
                  trailingIcon: Icons.open_in_new_rounded,
                  variant: JcfButtonVariant.soft,
                  onPressed: _play,
                ),
                const SizedBox(height: 4),
                Text(t.learnOpensYouTubeNote, style: JcfText.meta),
              ],
              const SizedBox(height: 14),
              _ActionRow(
                actions: [
                  _downloadAction(t, detail),
                  if (detail.canSave)
                    _Action(
                      key: const ValueKey('teaching-save'),
                      icon: _saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: _saved ? t.savedLabel : t.saveAction,
                      selected: _saved,
                      onTap: _toggleSave,
                    ),
                  _Action(
                    icon: Icons.ios_share_rounded,
                    label: t.shareLabel,
                    onTap: _share,
                  ),
                  _Action(
                    icon: Icons.language_rounded,
                    label: contentLanguageName(t, teaching.language),
                    semanticsLabel: t.learnContentLanguageButton(
                      contentLanguageName(t, teaching.language),
                    ),
                    onTap: () => context.push('/lessons/languages'),
                  ),
                ],
              ),
              if (teaching.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  teaching.description,
                  style: JcfText.body.copyWith(color: JcfColors.ink700),
                ),
              ],
              if (detail.chapters.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(t.learnChapters.toUpperCase(), style: JcfText.eyebrow),
                const SizedBox(height: 4),
                for (final chapter in detail.chapters)
                  _ChapterRow(
                    chapter: chapter,
                    onTap: detail.hasMedia
                        ? () =>
                              _play(from: Duration(seconds: chapter.atSeconds))
                        : null,
                  ),
              ],
              if (detail.resources.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(t.courseResources.toUpperCase(), style: JcfText.eyebrow),
                const SizedBox(height: 8),
                for (final resource in detail.resources) ...[
                  _ResourceRow(
                    key: ValueKey('resource-${resource.id}'),
                    resource: resource,
                    onTap: () => _openResource(resource),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              if (signedIn) ...[
                const SizedBox(height: 24),
                _MarkCompleteButton(detail: detail),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Action {
  const _Action({
    this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticsLabel,
    this.dimmed = false,
    this.selected = false,
  });

  final Key? key;
  final IconData icon;
  final String label;
  final String? semanticsLabel;
  final VoidCallback onTap;
  final bool dimmed;
  final bool selected;
}

/// Download, Save, Share, Language — four across, or two by two when the
/// reader's text is too large for four.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.actions});

  final List<_Action> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth / textScaleOf(context) < 300 ? 2 : 4;
      return TileGrid(
        columns: columns,
        runSpacing: 8,
        children: [
          for (final action in actions)
            Semantics(
              key: action.key,
              button: true,
              selected: action.selected,
              label: action.semanticsLabel ?? action.label,
              excludeSemantics: true,
              child: Material(
                color: action.selected ? JcfColors.sky100 : JcfColors.sky50,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: action.onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 62),
                    child: Opacity(
                      opacity: action.dimmed ? 0.55 : 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              action.icon,
                              size: 20,
                              color: action.selected
                                  ? JcfColors.blue700
                                  : const Color(0xFF1E2F66),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              action.label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.meta.copyWith(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E2F66),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({required this.chapter, required this.onTap});

  final TeachingChapter chapter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final time = formatClock(chapter.atSeconds).padLeft(5, '0');
    return Semantics(
      button: onTap != null,
      label: t.learnChapterSemantics(time, chapter.title),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Row(
            children: [
              SizedBox(
                width: 56,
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
                  chapter.title,
                  style: JcfText.body.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: JcfColors.ink900,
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

/// "Mark as complete" — the member's explicit completion, for what the
/// players cannot measure (YouTube, or a teaching read elsewhere). The
/// in-app players report progress themselves and complete at 90 %.
class _MarkCompleteButton extends ConsumerStatefulWidget {
  const _MarkCompleteButton({required this.detail});

  final TeachingDetail detail;

  @override
  ConsumerState<_MarkCompleteButton> createState() =>
      _MarkCompleteButtonState();
}

class _MarkCompleteButtonState extends ConsumerState<_MarkCompleteButton> {
  bool _busy = false;
  bool _done = false;

  Future<void> _complete() async {
    setState(() => _busy = true);
    try {
      final repo = ref.read(lessonsRepositoryProvider);
      final detail = widget.detail;
      if (detail.lessonId.isNotEmpty) {
        await repo.reportLessonProgress(
          detail.lessonId,
          positionSeconds: detail.teaching.durationSeconds ?? 0,
          completed: true,
        );
      } else {
        await repo.markCompleted(
          detail.itemId,
          durationSeconds: detail.teaching.durationSeconds,
        );
      }
      ref
        ..invalidate(continueLearningProvider)
        ..invalidate(courseLessonDetailProvider)
        // The course page, its progress and the cards now read differently.
        ..invalidate(seriesDetailProvider)
        ..invalidate(courseProgressProvider)
        ..invalidate(seriesListProvider);
      if (mounted) setState(() => _done = true);
    } catch (_) {
      // Left available to retry.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // Finished here, or on an earlier visit.
    if (_done || (widget.detail.progress?.completed ?? false)) {
      return Semantics(
        liveRegion: true,
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: JcfColors.green),
            const SizedBox(width: 8),
            Text(
              t.completedLabel,
              style: JcfText.body.copyWith(
                fontWeight: FontWeight.w700,
                color: JcfColors.greenInk,
              ),
            ),
          ],
        ),
      );
    }
    return JcfButton(
      label: t.markComplete,
      icon: Icons.check_rounded,
      variant: JcfButtonVariant.outline,
      loading: _busy,
      onPressed: _complete,
    );
  }
}

/// A worksheet, link or audio track under the lesson (design 5.11).
class _ResourceRow extends StatelessWidget {
  const _ResourceRow({super.key, required this.resource, required this.onTap});

  final TeachingResource resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (icon, tone, kind) = switch (resource.kind) {
      'pdf' => (
        Icons.picture_as_pdf_outlined,
        JcfTone.rose,
        t.courseResourcePdf,
      ),
      'audio' => (Icons.headphones_rounded, JcfTone.green, t.learnTypeAudio),
      _ => (Icons.link_rounded, JcfTone.blue, t.courseResourceLink),
    };
    final outside = resource.kind != 'audio';
    final meta = [kind, if (outside) t.courseResourceOpensOutside].join(' · ');
    return Semantics(
      button: true,
      label: '${resource.title}. $meta',
      excludeSemantics: true,
      child: JcfCard(
        flat: true,
        borderColor: JcfColors.line,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 40, rounded: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.title,
                    style: JcfText.title.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(meta, style: JcfText.meta),
                ],
              ),
            ),
            if (outside)
              const Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: JcfColors.ink400,
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5.13 Premium content locked
// ---------------------------------------------------------------------------

/// Enough of a private teaching to know it is worth it, and exactly what
/// opens it. A guest is offered sign-in (the premium gate's behaviour);
/// a member, who signing in again would not help, is told about the path.
class LockedTeachingView extends ConsumerWidget {
  const LockedTeachingView({
    super.key,
    required this.detail,
    required this.onSignedIn,
  });

  final TeachingDetail detail;
  final VoidCallback onSignedIn;

  Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    await context.push('/login');
    if (context.mounted && ref.read(isLoggedInProvider)) onSignedIn();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final teaching = detail.teaching;
    final access = detail.access ?? const LockedAccess(reason: 'tier');
    final signedIn = ref.watch(isLoggedInProvider);
    final needsSignIn = access.needsSignIn && !signedIn;
    final level = access.levelName.isNotEmpty
        ? access.levelName
        : access.pathName;
    final minutes = minutesOf(teaching.durationSeconds);
    final meta = [
      teachingKindLabel(t, teaching.effectiveKind),
      if (minutes != null) t.minutesShort(minutes),
      if (teaching.author.isNotEmpty) teaching.author,
    ].join(' · ');
    final topic = teaching.topics.isEmpty ? null : teaching.topics.first.slug;
    final similar = Uri(
      path: '/lessons/library',
      queryParameters: {'free': '1', 'topic': ?topic},
    ).toString();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Hero(teaching: teaching, locked: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  JcfSpacing.gutter,
                  16,
                  JcfSpacing.gutter,
                  16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (level.isNotEmpty)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _Badges(
                          teaching: teaching,
                          extra: t.learnLockedPath(level),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        teaching.topic,
                        style: JcfText.h2.copyWith(fontSize: 23),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(meta, style: JcfText.small),
                    if (teaching.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        teaching.description,
                        style: JcfText.body.copyWith(color: JcfColors.ink700),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: JcfColors.sky50,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.learnLockedPanelTitle,
                            style: JcfText.h3.copyWith(fontSize: 15.5),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            needsSignIn
                                ? t.premiumTeachingSub
                                : t.premiumStudentsOnlyBody,
                            style: JcfText.small.copyWith(
                              color: const Color(0xFF1E2F66),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              JcfSpacing.gutter,
              8,
              JcfSpacing.gutter,
              12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (needsSignIn)
                  JcfButton(
                    label: t.signIn,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => _signIn(context, ref),
                  )
                else if (access.aboutUrl.isNotEmpty)
                  JcfButton(
                    label: t.learnAboutPath(access.pathName),
                    onPressed: () => openExternalUrl(access.aboutUrl),
                  ),
                const SizedBox(height: 6),
                JcfButton(
                  label: t.learnSimilarFree,
                  variant: JcfButtonVariant.ghost,
                  onPressed: () => context.push(similar),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
