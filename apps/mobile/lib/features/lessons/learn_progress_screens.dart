import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/relative_time.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../learning/learning_models.dart';
import '../learning/learning_repository.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'learn_home_screen.dart' show learnProgressProvider;
import 'learn_widgets.dart';

/// Continue watching / listening (5.24) and viewing & listening history
/// (5.23). Both are private to the account (D-124): a guest is asked to
/// sign in.

void _snack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/lessons');

/// The signed-out state of both screens.
class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return LearningPlaceholder(
      icon: Icons.history_rounded,
      title: t.historySignInTitle,
      body: t.historySignInBody,
      actionLabel: t.signIn,
      onAction: () => context.push('/login'),
    );
  }
}

// ---------------------------------------------------------------------------
// shared row
// ---------------------------------------------------------------------------

/// A thumbnail with a progress line, the title and one meta line, and a
/// remove button (canvas `.rowcard` in 5.23 and 5.24).
class ProgressTeachingRow extends StatelessWidget {
  const ProgressTeachingRow({
    super.key,
    required this.title,
    required this.meta,
    required this.imageUrl,
    required this.progress,
    required this.removeLabel,
    required this.onOpen,
    required this.onRemove,
    this.finished = false,
    this.thumbWidth = 96,
    this.thumbHeight = 62,
  });

  final String title;
  final String meta;
  final String imageUrl;

  /// 0–1.
  final double progress;
  final String removeLabel;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  /// Finished items draw a green line, as the design's history does.
  final bool finished;
  final double thumbWidth;
  final double thumbHeight;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: '$title. $meta',
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: thumbWidth,
                        height: thumbHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            RemoteImage(
                              url: imageUrl,
                              asset: teachingFallbackAsset,
                              width: thumbWidth,
                              height: thumbHeight,
                            ),
                            PositionedDirectional(
                              start: 0,
                              end: 0,
                              bottom: 0,
                              child: Container(
                                height: 4,
                                color: Colors.white.withValues(alpha: 0.45),
                                alignment: AlignmentDirectional.centerStart,
                                child: FractionallySizedBox(
                                  widthFactor: progress.clamp(0.0, 1.0),
                                  child: Container(
                                    color: finished
                                        ? JcfColors.green
                                        : JcfColors.blue600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.title.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(meta, style: JcfText.meta),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          JcfIconButton(
            icon: Icons.close_rounded,
            tooltip: removeLabel,
            flat: true,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5.24 Continue watching / listening
// ---------------------------------------------------------------------------

enum ContinueFilter { all, watching, listening }

class ContinueListScreen extends ConsumerStatefulWidget {
  const ContinueListScreen({super.key});

  @override
  ConsumerState<ContinueListScreen> createState() => _ContinueListScreenState();
}

class _ContinueListScreenState extends ConsumerState<ContinueListScreen> {
  ContinueFilter _filter = ContinueFilter.all;
  final Set<String> _removed = {};

  Future<void> _remove(LessonSummary lesson) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _removed.add(lesson.lessonId));
    try {
      await ref
          .read(learningRepositoryProvider)
          .hideFromHistory(
            lesson.lessonId,
            courseLesson: lesson.destination.courseSlug != null,
          );
      if (mounted) _snack(context, t.continueRemoved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _removed.remove(lesson.lessonId));
      _snack(context, t.genericError);
    }
  }

  bool _matches(LessonSummary lesson) => switch (_filter) {
    ContinueFilter.all => true,
    ContinueFilter.watching => lesson.mediaKind == 'video',
    ContinueFilter.listening => lesson.mediaKind == 'audio',
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    final async = ref.watch(learnProgressProvider);

    Widget body() {
      if (!signedIn) return ListView(children: const [_SignInPrompt()]);
      return async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.learnLoadTeachingFailed,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(learnProgressProvider),
            ),
          ],
        ),
        data: (payload) {
          final rows = [
            for (final lesson in payload?.inProgress ?? const <LessonSummary>[])
              if (!_removed.contains(lesson.lessonId) && _matches(lesson))
                lesson,
          ];
          if (rows.isEmpty) {
            return ListView(
              children: [
                LearningPlaceholder(
                  icon: Icons.play_circle_outline_rounded,
                  title: t.continueEmptyTitle,
                  body: t.continueEmptyBody,
                ),
              ],
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(learnProgressProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final lesson = rows[index];
                final minutes = minutesOf(lesson.remainingSeconds);
                final meta = [
                  teachingKindLabel(t, lesson.mediaKind),
                  if (minutes != null) t.learnRemaining(minutes),
                ].join(' · ');
                final route = lesson.destination.route;
                return ProgressTeachingRow(
                  key: ValueKey('continue-${lesson.lessonId}'),
                  title: lesson.title,
                  meta: meta,
                  imageUrl: lesson.imageUrl,
                  progress: lesson.progressPercentage / 100,
                  removeLabel: t.continueRemove,
                  onOpen: () {
                    if (route != null) context.push(route);
                  },
                  onRemove: () => _remove(lesson),
                );
              },
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(title: t.continueTitle, onBack: () => _back(context)),
            if (signedIn)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: JcfSegmented<ContinueFilter>(
                  segments: [
                    (ContinueFilter.all, t.filterAll),
                    (ContinueFilter.watching, t.continueWatching),
                    (ContinueFilter.listening, t.continueListening),
                  ],
                  selected: _filter,
                  onChanged: (f) => setState(() => _filter = f),
                ),
              ),
            Expanded(child: body()),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5.23 Viewing & listening history
// ---------------------------------------------------------------------------

/// The first page of history. Signed-in only (D-124).
final historyProvider = FutureProvider.autoDispose<HistoryPage?>((ref) async {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(learningRepositoryProvider).history();
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.now});

  /// Injectable for tests; the day headings are relative to it.
  final DateTime? now;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final Set<String> _removed = {};
  bool _cleared = false;

  Future<void> _remove(HistoryEntry entry) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _removed.add(entry.lessonId));
    try {
      await ref
          .read(learningRepositoryProvider)
          .hideFromHistory(entry.lessonId, courseLesson: entry.isCourseLesson);
      ref.invalidate(learnProgressProvider);
      if (mounted) _snack(context, t.historyRemoved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _removed.remove(entry.lessonId));
      _snack(context, t.genericError);
    }
  }

  Future<void> _clearAll() async {
    final t = AppLocalizations.of(context)!;
    final confirmed = await showJcfSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: JcfIconTile(icon: Icons.history_rounded, size: 64),
              ),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  t.historyClearTitle,
                  textAlign: TextAlign.center,
                  style: JcfText.h2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.historyClearBody,
                textAlign: TextAlign.center,
                style: JcfText.body,
              ),
              const SizedBox(height: 20),
              JcfButton(
                key: const ValueKey('history-clear-confirm'),
                label: t.historyClearConfirm,
                variant: JcfButtonVariant.danger,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
              const SizedBox(height: 6),
              JcfButton(
                label: t.searchCancel,
                variant: JcfButtonVariant.ghost,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cleared = true);
    try {
      await ref.read(learningRepositoryProvider).clearHistory();
      ref.invalidate(learnProgressProvider);
      if (mounted) _snack(context, t.historyCleared);
    } catch (_) {
      if (!mounted) return;
      setState(() => _cleared = false);
      _snack(context, t.genericError);
    }
  }

  String _meta(AppLocalizations t, HistoryEntry entry) {
    final progress = switch (entry.kind) {
      'written' => entry.completed ? t.historyRead : t.historyOpened,
      _ when entry.completed => t.historyFinished,
      _ when entry.progressPercentage == 0 => t.historyOpened,
      'audio' => t.historyListened(entry.progressPercentage),
      _ => t.historyWatched(entry.progressPercentage),
    };
    return [teachingKindLabel(t, entry.kind), progress].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final signedIn = ref.watch(isLoggedInProvider);
    final async = ref.watch(historyProvider);
    final entries = _cleared
        ? const <HistoryEntry>[]
        : [
            for (final e
                in async.asData?.value?.results ?? const <HistoryEntry>[])
              if (!_removed.contains(e.lessonId)) e,
          ];

    Widget body() {
      if (!signedIn) return ListView(children: const [_SignInPrompt()]);
      if (async.isLoading && !async.hasValue) {
        return const Center(child: CircularProgressIndicator());
      }
      if (async.hasError && !async.hasValue) {
        return ListView(
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.historyLoadFailed,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(historyProvider),
            ),
          ],
        );
      }
      if (entries.isEmpty) {
        return ListView(
          children: [
            LearningPlaceholder(
              icon: Icons.history_rounded,
              title: t.historyEmptyTitle,
              body: t.historyEmptyBody,
            ),
          ],
        );
      }
      // Grouped by calendar day, most recent first.
      final groups = <DateTime, List<HistoryEntry>>{};
      for (final entry in entries) {
        groups
            .putIfAbsent(calendarDay(entry.lastViewedAt), () => [])
            .add(entry);
      }
      return RefreshIndicator(
        onRefresh: () async {
          setState(() => _removed.clear());
          ref.invalidate(historyProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            for (final MapEntry(key: day, value: rows) in groups.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    relativeDay(t, locale, day, now: widget.now).toUpperCase(),
                    style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                  ),
                ),
              ),
              for (final entry in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ProgressTeachingRow(
                    key: ValueKey('history-${entry.lessonId}'),
                    title: entry.title,
                    meta: _meta(t, entry),
                    imageUrl: entry.imageUrl,
                    progress: entry.completed
                        ? 1
                        : entry.progressPercentage / 100,
                    finished: entry.completed,
                    thumbWidth: 76,
                    thumbHeight: 50,
                    removeLabel: t.historyRemove(entry.title),
                    onOpen: () {
                      final route = lessonRoute(
                        entry.slug,
                        courseSlug: entry.courseSlug,
                      );
                      if (route != null) context.push(route);
                    },
                    onRemove: () => _remove(entry),
                  ),
                ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.historyTitle,
              onBack: () => _back(context),
              actions: [
                if (signedIn && entries.isNotEmpty)
                  TextButton(
                    key: const ValueKey('history-clear-all'),
                    onPressed: _clearAll,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        JcfSpacing.minTap,
                        JcfSpacing.minTap,
                      ),
                      foregroundColor: JcfColors.blue700,
                      textStyle: JcfText.small.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(t.historyClearAll),
                  ),
              ],
            ),
            Expanded(child: body()),
          ],
        ),
      ),
    );
  }
}
