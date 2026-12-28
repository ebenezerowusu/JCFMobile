import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart'
    show SectionTitle, SignInBanner, cosmicGradient, homeGutter;
import '../learning/learning_models.dart';
import '../learning/learning_repository.dart';
import '../learning/learning_widgets.dart'
    show LearningPlaceholder, cardRailHeight, learningAsset;
import '../music/music_library_view.dart';
import 'content_language.dart';
import 'courses_view.dart';
import 'learn_widgets.dart';
import 'lessons_repository.dart';
import 'library_view.dart';
import 'teaching_models.dart';

/// The signed-in reader's place in their learning: the resume lesson and
/// course progress. Null for a guest — /v1/me/learning is private, so
/// nothing is fetched without an account.
final learnProgressProvider =
    FutureProvider.autoDispose<ContinueLearningPayload?>((ref) async {
      if (!ref.watch(isLoggedInProvider)) return null;
      return ref.watch(learningRepositoryProvider).hub();
    });

/// The newest teachings in the reader's languages (design 5.1).
final newTeachingsProvider = FutureProvider.autoDispose<List<Teaching>>((
  ref,
) async {
  ref.watch(authControllerProvider);
  ContentLanguagePrefs? prefs;
  try {
    prefs = await ref.watch(contentLanguageProvider.future);
  } catch (_) {
    prefs = null;
  }
  final page = await ref
      .watch(lessonsRepositoryProvider)
      .library(LibraryQuery(languages: prefs?.libraryLanguages ?? const {}));
  return page.results.take(10).toList();
});

enum LearnTab { forYou, teachings, courses, music }

/// Learn home (design 5.1): what you were doing, then a clear place to
/// start, then what is new. Teachings is the library (5.2); Courses is
/// the course catalogue (5.9); Music & chants is the music library
/// (5.15).
class LearnHomeScreen extends ConsumerStatefulWidget {
  const LearnHomeScreen({super.key, this.initialTab = LearnTab.forYou});

  final LearnTab initialTab;

  @override
  ConsumerState<LearnHomeScreen> createState() => _LearnHomeScreenState();
}

class _LearnHomeScreenState extends ConsumerState<LearnHomeScreen> {
  late LearnTab _tab = widget.initialTab;

  String _tabLabel(AppLocalizations t, LearnTab tab) => switch (tab) {
    LearnTab.forYou => t.learnTabForYou,
    LearnTab.teachings => t.learnTabTeachings,
    LearnTab.courses => t.learnTabCourses,
    LearnTab.music => t.learnTabMusic,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(gutter: gutter),
            // Four chips, built eagerly so each is always reachable (and
            // findable by assistive tech), scrolling sideways when the
            // reader's text is large.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: gutter - 4),
              child: Row(
                children: [
                  for (final tab in LearnTab.values) ...[
                    JcfChip(
                      key: ValueKey('learn-tab-${tab.name}'),
                      label: _tabLabel(t, tab),
                      selected: tab == _tab,
                      onTap: () => setState(() => _tab = tab),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: switch (_tab) {
                LearnTab.forYou => _ForYou(
                  onSeeAll: () => setState(() => _tab = LearnTab.teachings),
                ),
                LearnTab.teachings => const LibraryView(),
                LearnTab.courses => const CourseCatalogue(),
                LearnTab.music => const MusicLibraryView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// "Learn", the teaching-language chip, search and downloads.
class _Header extends ConsumerWidget {
  const _Header({required this.gutter});

  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final prefs = ref.watch(contentLanguageProvider).asData?.value;
    final languages = prefs?.languages ?? const <String>[];
    final available = {
      for (final l in prefs?.available ?? const <FacetValue>[])
        l.value: l.label,
    };
    final names = languages.isEmpty
        ? t.filterAll
        : languages
              .map((c) => contentLanguageName(t, c, available[c] ?? ''))
              .join(', ');
    final chip = languages.isEmpty
        ? t.filterAll
        : languages.length == 1
        ? contentLanguageCode(languages.first)
        : '${contentLanguageCode(languages.first)} +${languages.length - 1}';

    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 10, gutter - 8, 6),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(t.tabLearn, style: JcfText.h1),
            ),
          ),
          Semantics(
            button: true,
            label: t.learnContentLanguageButton(names),
            excludeSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
              child: Center(
                widthFactor: 1,
                child: Material(
                  color: JcfColors.sky100,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey('learn-language-chip'),
                    onTap: () => context.push('/lessons/languages'),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            chip,
                            style: JcfText.small.copyWith(
                              fontWeight: FontWeight.w700,
                              color: JcfColors.blue700,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: JcfColors.blue700,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          JcfIconButton(
            icon: Icons.search_rounded,
            tooltip: t.learnSearchTeachings,
            onPressed: () => context.push('/lessons/search'),
          ),
          // Saved (design 5.22): a guest is asked to sign in there.
          JcfIconButton(
            key: const ValueKey('learn-saved'),
            icon: Icons.bookmark_border_rounded,
            tooltip: t.savedScreenTitle,
            onPressed: () => context.push('/lessons/saved'),
          ),
          // Downloads (design 5.20): a guest is asked to sign in there.
          JcfIconButton(
            key: const ValueKey('learn-downloads'),
            icon: Icons.download_rounded,
            tooltip: t.downloadsLabel,
            onPressed: () => context.push('/lessons/downloads'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// For you
// ---------------------------------------------------------------------------

class _ForYou extends ConsumerWidget {
  const _ForYou({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final signedIn = ref.watch(isLoggedInProvider);
    final resume = signedIn
        ? ref.watch(learnProgressProvider).asData?.value?.resumeItem
        : null;
    final startHere = ref.watch(startHereProvider).asData?.value;
    final latest = ref.watch(newTeachingsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(learnProgressProvider)
          ..invalidate(startHereProvider)
          ..invalidate(newTeachingsProvider);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
        children: [
          if (resume != null) ...[
            // "See all" opens Continue watching / listening (design 5.24).
            SectionTitle(
              title: t.continueTitle,
              onSeeAll: () => context.push('/lessons/continue'),
            ),
            const SizedBox(height: 6),
            _ContinueCard(lesson: resume),
            const SizedBox(height: 16),
          ],
          if (!signedIn) ...[
            SignInBanner(
              title: t.learnGuestTitle,
              sub: t.learnGuestBody,
              cta: t.signIn,
            ),
            const SizedBox(height: 16),
          ],
          if (startHere != null) ...[
            _StartHereCard(series: startHere),
            const SizedBox(height: 20),
          ],
          SectionTitle(title: t.learnNewTeachings, onSeeAll: onSeeAll),
          const SizedBox(height: 8),
          latest.when(
            loading: () => const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => LearningPlaceholder(
              compact: true,
              icon: Icons.wifi_off_rounded,
              title: t.learnLoadTeachingFailed,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(newTeachingsProvider),
            ),
            data: (items) => items.isEmpty
                ? LearningPlaceholder(
                    compact: true,
                    icon: Icons.menu_book_rounded,
                    title: t.learnLibraryEmptyTitle,
                    body: t.learnLibraryEmptyBody,
                  )
                : SizedBox(
                    height: cardRailHeight(
                      context,
                      image: _NewTeachingCard.imageHeight,
                      text: 66,
                    ),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) => _NewTeachingCard(
                        key: ValueKey('new-${items[index].id}'),
                        teaching: items[index],
                      ),
                    ),
                  ),
          ),
          if (signedIn) ...[
            const SizedBox(height: 20),
            // Viewing & listening history (design 5.23), signed-in only
            // (D-124).
            JcfListRow(
              key: const ValueKey('learn-history'),
              title: t.historyEntry,
              leading: const JcfIconTile(icon: Icons.history_rounded, size: 40),
              showChevron: true,
              onTap: () => context.push('/lessons/history'),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Continue watching · The Witnessing Mind · 12 min left" (design 5.1).
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.lesson});

  final LessonSummary lesson;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final eyebrow = switch (lesson.type) {
      LessonType.audio => t.learnContinueListening,
      LessonType.video || LessonType.live => t.learnContinueWatching,
      _ => t.learnContinueReading,
    };
    final remaining = minutesOf(lesson.remainingSeconds);
    final slug = lesson.destination.slug;
    final kind = switch (lesson.type) {
      LessonType.audio => 'audio',
      LessonType.video || LessonType.live => 'video',
      _ => 'written',
    };
    final route = lesson.destination.route;
    final teaching = Teaching(
      id: 0,
      slug: slug ?? '',
      topic: lesson.title,
      format: '',
      language: '',
      tier: 'general',
      mediaKind: kind == 'audio' ? 'audio' : 'video',
      isLocked: false,
      thumbnailUrl: lesson.imageUrl.isNotEmpty
          ? lesson.imageUrl
          : lesson.courseImageUrl,
      kind: kind,
    );

    return Semantics(
      button: true,
      label: [
        eyebrow,
        lesson.title,
        if (remaining != null) t.learnRemaining(remaining),
      ].join('. '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(10),
        onTap: route == null ? null : () => context.push(route),
        child: Row(
          children: [
            TeachingThumb(
              teaching: teaching,
              width: 92,
              height: 64,
              progress: lesson.progressPercentage / 100,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(fontSize: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.title,
                  ),
                  if (remaining != null)
                    Text(t.learnRemaining(remaining), style: JcfText.meta),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const JcfIconTile(
              icon: Icons.play_arrow_rounded,
              solid: true,
              size: 40,
            ),
          ],
        ),
      ),
    );
  }
}

/// "8 lessons · About 2 hours · Free".
String seriesMeta(AppLocalizations t, SeriesSummary series) {
  final minutes = (series.totalDurationSeconds / 60).round();
  return [
    t.learnLessonsOnly(series.teachingCount),
    if (minutes >= 60)
      t.learnAboutHours((minutes / 60).round())
    else if (minutes > 0)
      t.learnAboutMinutes(minutes),
    if (series.isFree) t.learnFree,
  ].join(' · ');
}

/// Opens the course page (design 5.10).
void openSeries(BuildContext context, SeriesSummary series) =>
    openCourse(context, series.slug);

/// The "Start here" course on the cosmic gradient (design 5.1, D-128).
class _StartHereCard extends StatelessWidget {
  const _StartHereCard({required this.series});

  final SeriesSummary series;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = seriesMeta(t, series);
    return Semantics(
      button: true,
      label: [t.learnStartHere, series.title, meta].join('. '),
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          child: Ink(
            decoration: const BoxDecoration(gradient: cosmicGradient),
            child: InkWell(
              onTap: () => openSeries(context, series),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.5,
                      child: RemoteImage(
                        url: series.coverUrl,
                        asset: learningAsset(series.category),
                        width: double.infinity,
                        height: 120,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.learnStartHere.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.sky200,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          series.title,
                          style: JcfText.h2.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: JcfColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta,
                          style: JcfText.small.copyWith(
                            color: const Color(0xFFDCE6FF),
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
    );
  }
}

class _NewTeachingCard extends StatelessWidget {
  const _NewTeachingCard({super.key, required this.teaching});

  static const width = 168.0;
  static const imageHeight = 100.0;

  final Teaching teaching;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final meta = teachingMeta(t, teaching, author: false);
    return Semantics(
      button: true,
      label: [
        teaching.topic,
        meta,
        if (teaching.isLocked) t.learnLockedPath(teaching.pathName),
      ].join('. '),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: InkWell(
          onTap: () => context.push('/lessons/${teaching.slug}'),
          borderRadius: BorderRadius.circular(JcfRadii.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TeachingThumb(
                teaching: teaching,
                width: width,
                height: imageHeight,
                dimmed: teaching.isLocked,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  teaching.topic,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.title.copyWith(fontSize: 14),
                ),
              ),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: JcfText.meta,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
