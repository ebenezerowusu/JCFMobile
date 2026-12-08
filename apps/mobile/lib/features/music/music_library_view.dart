import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart'
    show SectionTitle, cosmicGradient, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart' show LearnAppBar;
import '../player/media_controller.dart';
import 'music_models.dart';
import 'music_repository.dart';
import 'music_widgets.dart';

/// Music & chants (design 5.15) as its own page: the library under an app
/// bar with search.
class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  bool _searching = false;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.learnTabMusic,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
              actions: [
                JcfIconButton(
                  key: const ValueKey('music-search-toggle'),
                  icon: _searching ? Icons.close_rounded : Icons.search_rounded,
                  tooltip: _searching ? t.closeLabel : t.musicSearchAction,
                  onPressed: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) {
                      _search.clear();
                      _query = '';
                    }
                  }),
                ),
              ],
            ),
            if (_searching)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  homeGutter(context),
                  0,
                  homeGutter(context),
                  8,
                ),
                child: JcfTextField(
                  key: const ValueKey('music-search-field'),
                  hint: t.musicSearchHint,
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  prefix: const Icon(Icons.search_rounded),
                  onSubmitted: (value) => setState(() => _query = value.trim()),
                ),
              ),
            Expanded(child: MusicLibraryView(search: _query)),
          ],
        ),
      ),
    );
  }
}

/// The Music & chants library (design 5.15): the playlist of the week,
/// a way to every playlist, what the member played last, then the kind
/// chips and the tracks. Also the Learn home's Music & chants tab.
class MusicLibraryView extends ConsumerStatefulWidget {
  const MusicLibraryView({super.key, this.search = ''});

  /// Searches every kind when set.
  final String search;

  @override
  ConsumerState<MusicLibraryView> createState() => _MusicLibraryViewState();
}

class _MusicLibraryViewState extends ConsumerState<MusicLibraryView> {
  String _kind = trackKinds.first;

  TrackQuery get _query => widget.search.isEmpty
      ? TrackQuery(kind: _kind)
      : TrackQuery(kind: '', search: widget.search);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final home = ref.watch(musicHomeProvider).asData?.value;
    final tracks = ref.watch(tracksProvider(_query));
    final playingId = ref.watch(
      mediaControllerProvider.select((s) => s.item?.trackId),
    );
    final searching = widget.search.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(musicHomeProvider)
          ..invalidate(tracksProvider(_query));
      },
      child: ListView(
        key: const ValueKey('music-library'),
        padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
        children: [
          if (!searching) ...[
            if (home?.featured != null) ...[
              _FeaturedPlaylist(playlist: home!.featured!),
              const SizedBox(height: 10),
            ],
            JcfListRow(
              key: const ValueKey('music-playlists'),
              title: t.playlistsTitle,
              leading: const JcfIconTile(
                icon: Icons.queue_music_rounded,
                size: 40,
              ),
              showChevron: true,
              onTap: () => context.push('/lessons/playlists'),
            ),
            if (home != null && home.recent.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionTitle(title: t.musicRecentlyPlayed),
              const SizedBox(height: 4),
              for (final (index, track) in home.recent.indexed)
                TrackRow(
                  key: ValueKey('recent-${track.id}'),
                  track: track,
                  current: track.id == playingId,
                  onPlay: () => playMusic(context, ref, [
                    for (final r in home.recent) r.toPlayable(),
                  ], index: index),
                ),
            ],
            const SizedBox(height: 14),
            // The four chips, built eagerly so each is always reachable,
            // scrolling sideways when the reader's text is large.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (final kind in trackKinds) ...[
                    JcfChip(
                      key: ValueKey('music-kind-$kind'),
                      label: trackKindChip(t, kind),
                      selected: kind == _kind,
                      onTap: () => setState(() => _kind = kind),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          ...tracks.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (_, _) => [
              LearningPlaceholder(
                compact: true,
                icon: Icons.wifi_off_rounded,
                title: t.musicLoadFailed,
                body: t.learnErrorBody,
                actionLabel: t.learnRetryLoad,
                onAction: () => ref.invalidate(tracksProvider(_query)),
              ),
            ],
            data: (rows) => rows.isEmpty
                ? [
                    LearningPlaceholder(
                      compact: true,
                      icon: Icons.music_note_rounded,
                      title: searching
                          ? t.musicNoResults(widget.search)
                          : t.musicEmptyTitle,
                      body: searching ? t.musicNoResultsBody : t.musicEmptyBody,
                    ),
                  ]
                : [
                    for (final (index, track) in rows.indexed)
                      TrackRow(
                        track: track,
                        current: track.id == playingId,
                        onPlay: () => playMusic(context, ref, [
                          for (final r in rows) r.toPlayable(),
                        ], index: index),
                      ),
                  ],
          ),
        ],
      ),
    );
  }
}

/// "Playlist of the week" on the cosmic gradient, with a play button.
class _FeaturedPlaylist extends ConsumerWidget {
  const _FeaturedPlaylist({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final meta = playlistMeta(t, playlist);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Material(
        child: Ink(
          decoration: const BoxDecoration(gradient: cosmicGradient),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.55,
                  child: RemoteImage(
                    url: playlist.coverUrl,
                    asset: musicFallbackAsset,
                    width: double.infinity,
                    height: 132,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: [t.musicPlaylistOfWeek, playlist.title, meta].join('. '),
                excludeSemantics: true,
                child: InkWell(
                  key: const ValueKey('music-featured'),
                  onTap: () =>
                      context.push('/lessons/playlists/${playlist.id}'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 132),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        16,
                        84,
                        16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.musicPlaylistOfWeek.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              fontSize: 10.5,
                              color: JcfColors.sky200,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            playlist.title,
                            style: JcfText.h2.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            style: JcfText.small.copyWith(
                              fontSize: 12.5,
                              color: const Color(0xFFDCE6FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 16,
                bottom: 16,
                child: _RoundPlay(
                  key: const ValueKey('music-featured-play'),
                  label: t.musicPlayPlaylist(playlist.title),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final full = await ref.read(
                      playlistDetailProvider(playlist.id).future,
                    );
                    if (!context.mounted) return;
                    if (full.playables.isEmpty) {
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(t.playlistNothingToPlay)),
                        );
                      return;
                    }
                    await playMusic(context, ref, full.playables);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The white round play (canvas `.ctl`), 52 px.
class _RoundPlay extends StatelessWidget {
  const _RoundPlay({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: Colors.white,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(
          width: 52,
          height: 52,
          child: Icon(Icons.play_arrow_rounded, color: JcfColors.blue700),
        ),
      ),
    ),
  );
}
