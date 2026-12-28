import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/adaptive_button_row.dart';
import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_widgets.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SignInBanner, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart'
    show LearnAppBar, formatClock, teachingKindLabel;
import '../player/media_controller.dart';
import '../saved/saved_repository.dart';
import 'music_models.dart';
import 'music_repository.dart';
import 'music_widgets.dart';

// ---------------------------------------------------------------------------
// 5.17 Playlists
// ---------------------------------------------------------------------------

/// Playlists (design 5.17): JCF's, then the member's own with New
/// playlist, rename and delete. Member playlists are signed-in only
/// (D-124) and private (D-125).
class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final signedIn = ref.watch(isLoggedInProvider);
    final curated = ref.watch(curatedPlaylistsProvider);
    final mine = ref.watch(myPlaylistsProvider);

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.playlistsTitle,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref
                    ..invalidate(curatedPlaylistsProvider)
                    ..invalidate(myPlaylistsProvider);
                },
                child: ListView(
                  padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 28),
                  children: [
                    _Eyebrow(t.playlistsFromJcf),
                    const SizedBox(height: 8),
                    ...curated.when(
                      loading: () => const [
                        Padding(
                          padding: EdgeInsets.all(24),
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
                          onAction: () =>
                              ref.invalidate(curatedPlaylistsProvider),
                        ),
                      ],
                      data: (rows) => rows.isEmpty
                          ? [Text(t.playlistsEmptyJcf, style: JcfText.small)]
                          : [_CuratedGrid(playlists: rows)],
                    ),
                    const SizedBox(height: 18),
                    _Eyebrow(t.playlistsYours),
                    const SizedBox(height: 8),
                    if (!signedIn)
                      SignInBanner(
                        title: t.playlistsSignInTitle,
                        sub: t.playlistsSignInBody,
                        cta: t.signIn,
                      )
                    else ...[
                      _NewPlaylistCard(
                        onTap: () async {
                          final created = await createPlaylist(context, ref);
                          if (created != null && context.mounted) {
                            await context.push(
                              '/lessons/playlists/${created.id}',
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      ...mine.when(
                        loading: () => const [
                          Center(child: CircularProgressIndicator()),
                        ],
                        error: (_, _) => [
                          Text(t.genericError, style: JcfText.small),
                        ],
                        data: (rows) => rows.isEmpty
                            ? [Text(t.playlistsEmptyMine, style: JcfText.small)]
                            : [
                                for (final playlist in rows) ...[
                                  _MyPlaylistRow(playlist: playlist),
                                  const SizedBox(height: 10),
                                ],
                              ],
                      ),
                    ],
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

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
    ),
  );
}

/// Two columns of covers; rows grow with the reader's text.
class _CuratedGrid extends StatelessWidget {
  const _CuratedGrid({required this.playlists});

  final List<Playlist> playlists;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      children: [
        for (var i = 0; i < playlists.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = i; j < i + 2; j++) ...[
                if (j > i) const SizedBox(width: 12),
                Expanded(
                  child: j < playlists.length
                      ? _CuratedCard(playlist: playlists[j], t: t)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _CuratedCard extends StatelessWidget {
  const _CuratedCard({required this.playlist, required this.t});

  final Playlist playlist;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final meta = playlistMeta(t, playlist);
    return Semantics(
      button: true,
      label: [playlist.title, meta].join('. '),
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('playlist-${playlist.id}'),
        onTap: () => context.push('/lessons/playlists/${playlist.id}'),
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 1,
                child: RemoteImage(
                  url: playlist.coverUrl,
                  asset: musicFallbackAsset,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              playlist.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: JcfText.title.copyWith(fontSize: 14.5),
            ),
            Text(meta, style: JcfText.meta),
          ],
        ),
      ),
    );
  }
}

/// The dashed "New playlist" card.
class _NewPlaylistCard extends StatelessWidget {
  const _NewPlaylistCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: t.playlistNew,
      excludeSemantics: true,
      child: Material(
        color: JcfColors.sky25,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          side: const BorderSide(color: JcfColors.sky300, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('playlist-new'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.add_rounded,
                  size: 48,
                  rounded: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.playlistNew,
                    style: JcfText.title.copyWith(color: JcfColors.blue700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _PlaylistAction { rename, delete }

class _MyPlaylistRow extends ConsumerWidget {
  const _MyPlaylistRow({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final meta = playlistMeta(t, playlist);
    return JcfCard(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: [playlist.title, meta].join('. '),
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('my-playlist-${playlist.id}'),
                onTap: () => context.push('/lessons/playlists/${playlist.id}'),
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: JcfSpacing.minTap,
                  ),
                  child: Row(
                    children: [
                      MusicCover(url: playlist.coverUrl, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playlist.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.title.copyWith(fontSize: 14.5),
                            ),
                            Text(meta, style: JcfText.meta),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _PlaylistMenu(playlist: playlist),
        ],
      ),
    );
  }
}

/// Rename / Delete for the member's own playlist.
class _PlaylistMenu extends ConsumerWidget {
  const _PlaylistMenu({
    required this.playlist,
    this.onDark = false,
    this.onDeleted,
  });

  final Playlist playlist;
  final bool onDark;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return PopupMenuButton<_PlaylistAction>(
      key: ValueKey('playlist-menu-${playlist.id}'),
      tooltip: t.playlistOptions(playlist.title),
      icon: Icon(
        Icons.more_vert_rounded,
        color: onDark ? Colors.white : JcfColors.ink700,
      ),
      onSelected: (action) => switch (action) {
        _PlaylistAction.rename => renamePlaylist(context, ref, playlist),
        _PlaylistAction.delete => deletePlaylist(context, ref, playlist).then((
          deleted,
        ) {
          if (deleted) onDeleted?.call();
        }),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const ValueKey('playlist-rename'),
          value: _PlaylistAction.rename,
          child: Text(t.playlistRename),
        ),
        PopupMenuItem(
          key: const ValueKey('playlist-delete'),
          value: _PlaylistAction.delete,
          child: Text(t.playlistDelete),
        ),
      ],
    );
  }
}

Future<void> renamePlaylist(
  BuildContext context,
  WidgetRef ref,
  Playlist playlist,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final name = await showPlaylistNameDialog(context, initial: playlist.title);
  if (name == null || name == playlist.title) return;
  try {
    await ref.read(musicRepositoryProvider).rename(playlist.id, name);
    ref
      ..invalidate(myPlaylistsProvider)
      ..invalidate(playlistDetailProvider(playlist.id));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.playlistRenamed)));
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.genericError)));
  }
}

/// Asks first; true when it was deleted.
Future<bool> deletePlaylist(
  BuildContext context,
  WidgetRef ref,
  Playlist playlist,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t.playlistDeleteTitle(playlist.title)),
      content: Text(t.playlistDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(t.playlistCancel),
        ),
        TextButton(
          key: const ValueKey('playlist-delete-confirm'),
          style: TextButton.styleFrom(foregroundColor: JcfColors.rose),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(t.playlistDelete),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  try {
    await ref.read(musicRepositoryProvider).delete(playlist.id);
    ref
      ..invalidate(myPlaylistsProvider)
      ..invalidate(savedListProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.playlistDeleted)));
    return true;
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.genericError)));
    return false;
  }
}

// ---------------------------------------------------------------------------
// 5.18 Playlist detail
// ---------------------------------------------------------------------------

/// Playlist detail (design 5.18): cover, title, count and length, Play,
/// Shuffle, "Download all" (Learn phase 5), and the entries. On the
/// member's own playlist each entry can move up or down or be removed.
class PlaylistDetailScreen extends ConsumerStatefulWidget {
  const PlaylistDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<PlaylistDetailScreen> createState() =>
      _PlaylistDetailScreenState();
}

enum _EntryAction { up, down, remove }

class _PlaylistDetailScreenState extends ConsumerState<PlaylistDetailScreen> {
  /// The latest the member changed, ahead of a refetch.
  Playlist? _local;
  bool? _saved;
  bool _busy = false;

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _back() => context.canPop() ? context.pop() : context.go('/lessons');

  Future<void> _play(Playlist playlist, {bool shuffle = false}) async {
    final t = AppLocalizations.of(context)!;
    final items = playlist.playables;
    if (items.isEmpty) {
      _snack(t.playlistNothingToPlay);
      return;
    }
    await playMusic(context, ref, items, shuffle: shuffle);
  }

  Future<void> _openEntry(Playlist playlist, PlaylistEntry entry) async {
    final playables = playlist.playables;
    final item = entry.playable(playlist.teachingMedia[entry.id] ?? '');
    if (item != null) {
      final index = playables.indexWhere((p) => p.id == item.id);
      await playMusic(context, ref, playables, index: index < 0 ? 0 : index);
      return;
    }
    final slug = entry.teaching?.slug;
    if (slug != null && slug.isNotEmpty) {
      await context.push('/lessons/$slug');
    }
  }

  Future<void> _entryAction(
    Playlist playlist,
    PlaylistEntry entry,
    _EntryAction action,
  ) async {
    final t = AppLocalizations.of(context)!;
    if (_busy) return;
    final repo = ref.read(musicRepositoryProvider);
    final entries = [...playlist.entries];
    final at = entries.indexOf(entry);
    setState(() => _busy = true);
    try {
      if (action == _EntryAction.remove) {
        entries.removeAt(at);
        setState(() => _local = playlist.copyWith(entries: entries));
        final fresh = await repo.removeItem(playlist.id, entry.id);
        if (!mounted) return;
        setState(() => _local = fresh);
        _snack(t.playlistItemRemoved(playlist.title));
      } else {
        final to = action == _EntryAction.up ? at - 1 : at + 1;
        if (to < 0 || to >= entries.length) return;
        entries
          ..removeAt(at)
          ..insert(to, entry);
        setState(() => _local = playlist.copyWith(entries: entries));
        final fresh = await repo.reorder(playlist.id, [
          for (final e in entries) e.id,
        ]);
        if (!mounted) return;
        setState(() => _local = fresh);
      }
      ref.invalidate(myPlaylistsProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _local = playlist);
      _snack(t.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSave(Playlist playlist) async {
    final t = AppLocalizations.of(context)!;
    if (!ref.read(isLoggedInProvider)) {
      await showMusicSignInSheet(context);
      return;
    }
    final next = !(_saved ?? playlist.saved);
    setState(() => _saved = next);
    try {
      final saved = await ref
          .read(savedRepositoryProvider)
          .setSaved('playlist', '${playlist.id}', saved: next);
      if (!mounted) return;
      setState(() => _saved = saved);
      ref.invalidate(savedListProvider);
      _snack(saved ? t.learnSavedSnack : t.learnUnsavedSnack);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saved = !next);
      _snack(t.genericError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(playlistDetailProvider(widget.id));
    ref.listen(playlistDetailProvider(widget.id), (_, next) {
      // A refetch (rename, pull to refresh) is the truth again.
      if (next.hasValue) setState(() => _local = null);
    });
    final playlist = _local ?? async.asData?.value;

    if (playlist == null) {
      return Scaffold(
        backgroundColor: JcfColors.sky25,
        body: SafeArea(
          child: Column(
            children: [
              LearnAppBar(title: '', onBack: _back),
              Expanded(
                child: async.hasError
                    ? ListView(
                        children: [
                          LearningPlaceholder(
                            icon: Icons.wifi_off_rounded,
                            title: t.playlistLoadFailed,
                            body: t.learnErrorBody,
                            actionLabel: t.learnRetryLoad,
                            onAction: () => ref.invalidate(
                              playlistDetailProvider(widget.id),
                            ),
                          ),
                        ],
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    }

    final gutter = homeGutter(context);
    final playingId = ref.watch(
      mediaControllerProvider.select((s) => s.item?.id),
    );
    final saved = _saved ?? playlist.saved;
    final meta = [
      playlistMeta(t, playlist),
      playlist.isMine ? t.playlistYours : t.playlistCuratedByJcf,
    ].join(' · ');
    final size = playlist.totalSizeBytes;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: ListView(
        key: const ValueKey('playlist-detail'),
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 230,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RemoteImage(
                  url: playlist.coverUrl,
                  asset: musicFallbackAsset,
                  width: double.infinity,
                  height: 230,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x4D060E4A), JcfColors.sky25],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Row(
                        children: [
                          JcfIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: t.back,
                            onPressed: _back,
                          ),
                          const Spacer(),
                          if (playlist.isMine)
                            _PlaylistMenu(
                              playlist: playlist,
                              onDark: true,
                              onDeleted: _back,
                            )
                          else if (SavedRepository.canSave('playlist'))
                            JcfIconButton(
                              key: const ValueKey('playlist-save'),
                              icon: saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              tooltip: saved ? t.savedLabel : t.saveAction,
                              onPressed: () => _toggleSave(playlist),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -40),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      playlist.title,
                      style: JcfText.h1.copyWith(fontSize: 26),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(meta, style: JcfText.small),
                  if (playlist.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(playlist.description, style: JcfText.body),
                  ],
                  const SizedBox(height: 12),
                  AdaptiveButtonRow(
                    breakpoint: 120,
                    children: [
                      JcfButton(
                        key: const ValueKey('playlist-play'),
                        label: t.playlistPlay,
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => _play(playlist),
                      ),
                      JcfButton(
                        key: const ValueKey('playlist-shuffle'),
                        label: t.playlistShuffle,
                        icon: Icons.shuffle_rounded,
                        variant: JcfButtonVariant.soft,
                        onPressed: () => _play(playlist, shuffle: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Download all (designs 5.18, 5.20): the playlist's
                  // tracks; a teaching downloads from its own page.
                  _PlaylistDownloadRow(playlist: playlist, size: size),
                  const SizedBox(height: 8),
                  if (playlist.entries.isEmpty)
                    LearningPlaceholder(
                      compact: true,
                      icon: Icons.queue_music_rounded,
                      title: t.playlistEmptyTitle,
                      body: t.playlistEmptyBody,
                    )
                  else
                    for (final (index, entry) in playlist.entries.indexed)
                      _EntryRow(
                        key: ValueKey('entry-${entry.id}'),
                        position: index + 1,
                        total: playlist.entries.length,
                        entry: entry,
                        current: _isCurrent(entry, playingId),
                        own: playlist.isMine,
                        onTap: () => _openEntry(playlist, entry),
                        onAction: (action) =>
                            _entryAction(playlist, entry, action),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isCurrent(PlaylistEntry entry, String? playingId) {
    if (playingId == null) return false;
    if (entry.track != null) return playingId == 'track:${entry.track!.id}';
    return playingId == 'teaching:${entry.teaching?.id}';
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({
    super.key,
    required this.position,
    required this.total,
    required this.entry,
    required this.current,
    required this.own,
    required this.onTap,
    required this.onAction,
  });

  final int position;
  final int total;
  final PlaylistEntry entry;
  final bool current;
  final bool own;
  final VoidCallback onTap;
  final ValueChanged<_EntryAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final seconds = entry.durationSeconds;
    final track = entry.track;
    final teaching = entry.teaching;
    final meta = [
      if (track != null && track.credit.isNotEmpty) track.credit,
      if (teaching != null) teachingKindLabel(t, teaching.effectiveKind),
      if (seconds != null && seconds > 0) formatClock(seconds),
      if (teaching != null && teaching.isLocked) t.learnStatusLocked,
    ].join(' · ');

    return Material(
      color: current ? JcfColors.sky100 : Colors.transparent,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              selected: current,
              label: [
                t.playerSeriesPosition(position, total),
                entry.title,
                if (meta.isNotEmpty) meta,
                if (current) t.playerNowPlaying,
              ].join(', '),
              excludeSemantics: true,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(JcfRadii.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 4, 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 26,
                          child: Text(
                            '$position',
                            textAlign: TextAlign.center,
                            style: JcfText.small.copyWith(
                              fontWeight: FontWeight.w700,
                              color: current
                                  ? JcfColors.blue700
                                  : JcfColors.ink400,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: JcfText.small.copyWith(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: JcfColors.ink900,
                                ),
                              ),
                              if (meta.isNotEmpty)
                                Text(meta, style: JcfText.meta),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (own)
            PopupMenuButton<_EntryAction>(
              key: ValueKey('entry-menu-${entry.id}'),
              tooltip: t.playlistOptions(entry.title),
              icon: const Icon(
                Icons.more_vert_rounded,
                color: JcfColors.ink700,
              ),
              onSelected: onAction,
              itemBuilder: (_) => [
                if (position > 1)
                  PopupMenuItem(
                    key: const ValueKey('entry-up'),
                    value: _EntryAction.up,
                    child: Text(t.playlistMoveUp),
                  ),
                if (position < total)
                  PopupMenuItem(
                    key: const ValueKey('entry-down'),
                    value: _EntryAction.down,
                    child: Text(t.playlistMoveDown),
                  ),
                PopupMenuItem(
                  key: const ValueKey('entry-remove'),
                  value: _EntryAction.remove,
                  child: Text(t.playlistRemoveItem),
                ),
              ],
            )
          else if (track != null)
            IconButton(
              key: ValueKey('entry-add-${entry.id}'),
              tooltip: t.musicAddTrackToPlaylist(track.title),
              constraints: const BoxConstraints.tightFor(
                width: JcfSpacing.minTap,
                height: JcfSpacing.minTap,
              ),
              onPressed: () => showAddToPlaylistSheet(
                context,
                ref,
                kind: 'track',
                objectId: track.id,
              ),
              icon: const Icon(
                Icons.playlist_add_rounded,
                color: JcfColors.blue700,
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaylistDownloadRow extends ConsumerStatefulWidget {
  const _PlaylistDownloadRow({required this.playlist, required this.size});

  final Playlist playlist;
  final int? size;

  @override
  ConsumerState<_PlaylistDownloadRow> createState() =>
      _PlaylistDownloadRowState();
}

class _PlaylistDownloadRowState extends ConsumerState<_PlaylistDownloadRow> {
  bool _busy = false;

  List<Track> get _tracks => [
    for (final e in widget.playlist.entries) ?e.track,
  ];

  Future<void> _download() async {
    setState(() => _busy = true);
    final outcome = await ref
        .read(downloadControllerProvider.notifier)
        .downloadTracks(_tracks);
    if (!mounted) return;
    setState(() => _busy = false);
    showDownloadOutcome(context, outcome, count: _tracks.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final records = ref.watch(downloadControllerProvider).records;
    final tracks = _tracks;
    final states = [for (final tr in tracks) records['track:${tr.id}']];
    final active = states.any((r) => r != null && r.isActive);
    final allDone =
        tracks.isNotEmpty && states.every((r) => r?.isDone ?? false);
    final size = widget.size;
    final label = active
        ? t.downloadDownloading
        : allDone
        ? t.learnDownloaded
        : size == null
        ? t.courseDownloadAll
        : t.playlistDownloadAll(sizeLabel(context, size));
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('playlist-download-all'),
        onTap: _busy || tracks.isEmpty
            ? null
            : active || allDone
            ? () => context.push(active ? downloadManagerRoute : downloadsRoute)
            : _download,
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Row(
            children: [
              _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      allDone
                          ? Icons.download_done_rounded
                          : Icons.download_rounded,
                      size: 20,
                      color: JcfColors.ink900,
                    ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: JcfText.small.copyWith(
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
