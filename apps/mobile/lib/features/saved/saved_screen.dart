import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/relative_time.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SignInBanner, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart'
    show LearnAppBar, teachingFallbackAsset, teachingKindLabel;
import '../music/music_widgets.dart'
    show lengthLabel, playMusic, playlistMeta, trackKindLabel;
import '../music/music_models.dart' show Track;
import '../music/music_repository.dart' show musicRepositoryProvider;
import 'saved_repository.dart';

/// Saved (design 5.22): everything the member keeps — teachings, music,
/// playlists, inspirations, activities and replays — newest first, with
/// a chip per kind that has something. Unsaving offers Undo. Signed-in
/// only (D-124).
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key, this.now});

  /// Injectable for tests.
  final DateTime? now;

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  String? _kind;

  /// Unsaved here, ahead of a refetch (kind:id).
  final Set<String> _removed = {};

  static String _key(SavedEntry e) => '${e.kind}:${e.objectId}';

  Future<void> _unsave(SavedEntry entry) async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(savedRepositoryProvider);
    setState(() => _removed.add(_key(entry)));
    try {
      await repo.setSaved(entry.kind, entry.objectId, saved: false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _removed.remove(_key(entry)));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.genericError)));
      return;
    }
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.savedRemoved),
          action: SnackBarAction(
            key: const ValueKey('saved-undo'),
            label: t.savedUndo,
            onPressed: () async {
              if (mounted) setState(() => _removed.remove(_key(entry)));
              try {
                await repo.setSaved(entry.kind, entry.objectId, saved: true);
              } catch (_) {
                if (!mounted) return;
                setState(() => _removed.add(_key(entry)));
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(t.genericError)));
              }
            },
          ),
        ),
      );
  }

  Future<void> _open(SavedEntry entry) async {
    switch (entry.kind) {
      case 'teaching':
        final slug = entry.teaching?.slug ?? '';
        if (slug.isNotEmpty) await context.push('/lessons/$slug');
      case 'track':
        // The saved card carries no audio: ask for the track to play it.
        Track? track;
        try {
          track = await ref.read(musicRepositoryProvider).track(entry.objectId);
        } catch (_) {
          track = null;
        }
        if (!mounted) return;
        if (track != null && track.audioUrl.isNotEmpty) {
          await playMusic(context, ref, [track.toPlayable()]);
        }
      case 'playlist':
        await context.push('/lessons/playlists/${entry.objectId}');
      case 'inspiration':
        await context.push(
          '/inspirations/${entry.slug.isEmpty ? entry.objectId : entry.slug}',
        );
      case 'activity':
        await context.push('/activities/${entry.objectId}');
      case 'course':
        if (entry.slug.isNotEmpty) {
          await context.push('/lessons/series/${entry.slug}');
        }
      case 'practice':
        await context.push('/practice/library');
      case 'replay':
        await context.push('/live/${entry.objectId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final signedIn = ref.watch(isLoggedInProvider);
    final async = ref.watch(savedListProvider);

    Widget body;
    if (!signedIn) {
      body = ListView(
        padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 28),
        children: [
          SignInBanner(
            title: t.savedSignInTitle,
            sub: t.savedSignInBody,
            cta: t.signIn,
          ),
        ],
      );
    } else {
      body = async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.savedLoadFailed,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(savedListProvider),
            ),
          ],
        ),
        data: (page) => _list(context, t, gutter, page ?? const SavedPage()),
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
              title: t.savedScreenTitle,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations t,
    double gutter,
    SavedPage page,
  ) {
    final entries = [
      for (final e in page.entries)
        if (!_removed.contains(_key(e))) e,
    ];
    final counts = <String, int>{};
    for (final e in entries) {
      counts[e.kind] = (counts[e.kind] ?? 0) + 1;
    }
    final kinds = [
      for (final kind in savedKinds)
        if ((counts[kind] ?? 0) > 0 || kind == _kind) kind,
    ];
    final shown = _kind == null
        ? entries
        : entries.where((e) => e.kind == _kind).toList();

    return RefreshIndicator(
      onRefresh: () async {
        setState(_removed.clear);
        ref.invalidate(savedListProvider);
      },
      child: ListView(
        key: const ValueKey('saved-list'),
        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 28),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                JcfChip(
                  key: const ValueKey('saved-kind-all'),
                  label: t.savedAllCount(entries.length),
                  selected: _kind == null,
                  onTap: () => setState(() => _kind = null),
                ),
                for (final kind in kinds) ...[
                  const SizedBox(width: 8),
                  JcfChip(
                    key: ValueKey('saved-kind-$kind'),
                    label: savedKindChip(t, kind),
                    selected: kind == _kind,
                    onTap: () => setState(() => _kind = kind),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            LearningPlaceholder(
              compact: true,
              icon: Icons.bookmark_border_rounded,
              title: entries.isEmpty ? t.savedEmptyTitle : t.savedEmptyKind,
              body: t.savedEmptyBody,
            )
          else
            for (final entry in shown) ...[
              _SavedRow(
                key: ValueKey('saved-${_key(entry)}'),
                entry: entry,
                now: widget.now,
                onOpen: () => _open(entry),
                onRemove: () => _unsave(entry),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

/// The Saved screen's chips.
String savedKindChip(AppLocalizations t, String kind) => switch (kind) {
  'teaching' => t.learnTabTeachings,
  'course' => t.learnTabCourses,
  'practice' => t.categoryPractices,
  'track' => t.savedKindMusic,
  'playlist' => t.playlistsTitle,
  'inspiration' => t.savedKindInspirations,
  'activity' => t.savedKindActivities,
  _ => t.savedKindReplays,
};

/// A row's eyebrow: "Teaching · Video", "Chant", "Inspiration"…
String savedEyebrow(AppLocalizations t, SavedEntry entry) =>
    switch (entry.kind) {
      'teaching' => t.savedEyebrowTeaching(
        teachingKindLabel(t, entry.teaching?.effectiveKind ?? 'video'),
      ),
      'track' => trackKindLabel(t, entry.track?.kind ?? 'chant'),
      'playlist' => t.savedEyebrowPlaylist,
      'course' => t.courseEyebrowPlain,
      'practice' => t.kindPractice,
      'inspiration' => t.savedEyebrowInspiration,
      'activity' => t.savedEyebrowActivity,
      _ => t.replayTitle,
    };

(Color, IconData) _look(String kind) => switch (kind) {
  'inspiration' => (JcfColors.warnInk, Icons.wb_sunny_outlined),
  'track' => (JcfColors.purpleInk, Icons.music_note_rounded),
  'playlist' => (JcfColors.purpleInk, Icons.queue_music_rounded),
  'activity' => (JcfColors.greenInk, Icons.event_rounded),
  'course' => (JcfColors.blue700, Icons.school_outlined),
  'practice' => (JcfColors.greenInk, Icons.self_improvement_rounded),
  'replay' => (JcfColors.rose, Icons.live_tv_rounded),
  _ => (JcfColors.blue700, Icons.play_arrow_rounded),
};

class _SavedRow extends StatelessWidget {
  const _SavedRow({
    super.key,
    required this.entry,
    required this.onOpen,
    required this.onRemove,
    this.now,
  });

  final SavedEntry entry;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final eyebrow = savedEyebrow(t, entry);
    final (color, _) = _look(entry.kind);
    final playlist = entry.playlist;
    final seconds = entry.durationSeconds ?? 0;
    final length = switch (entry.kind) {
      'playlist' when playlist != null => playlistMeta(t, playlist),
      'inspiration' when entry.readMinutes != null => t.learnMinRead(
        entry.readMinutes!,
      ),
      'teaching' when entry.teaching?.effectiveKind == 'written' =>
        seconds > 0 ? t.learnMinRead((seconds / 60).ceil()) : '',
      _ => lengthLabel(t, seconds),
    };
    final meta = [
      if (length.isNotEmpty) length,
      t.savedOn(relativeTime(t, locale, entry.savedAt, now: now)),
    ].join(' · ');

    return JcfCard(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: [eyebrow, entry.title, meta].join('. '),
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(JcfRadii.sm),
                      child: RemoteImage(
                        url: entry.imageUrl,
                        asset: teachingFallbackAsset,
                        width: 64,
                        height: 64,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              fontSize: 10,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            entry.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.title.copyWith(fontSize: 14.5),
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
          IconButton(
            key: ValueKey('saved-remove-${entry.kind}:${entry.objectId}'),
            tooltip: t.savedRemove(entry.title),
            constraints: const BoxConstraints.tightFor(
              width: JcfSpacing.minTap,
              height: JcfSpacing.minTap,
            ),
            onPressed: onRemove,
            icon: const Icon(Icons.bookmark_rounded, color: JcfColors.blue700),
          ),
        ],
      ),
    );
  }
}
