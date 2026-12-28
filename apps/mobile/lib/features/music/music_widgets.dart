import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../lessons/learn_widgets.dart' show formatClock;
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'music_models.dart';
import 'music_repository.dart';

/// Pieces shared by the Music & chants screens (designs 5.15–5.18).

/// Artwork when a track or playlist has none.
const musicFallbackAsset = 'assets/images/guest_try_practice.webp';

/// The chant player's route.
const chantPlayerRoute = '/player/chant';

/// "Chant", "Song"… — one track's kind.
String trackKindLabel(AppLocalizations t, String kind) => switch (kind) {
  'song' => t.musicTypeSong,
  'instrumental' => t.musicTypeInstrumental,
  'sleep' => t.musicTypeSleep,
  _ => t.musicTypeChant,
};

/// "Chants", "Songs"… — the library's chips.
String trackKindChip(AppLocalizations t, String kind) => switch (kind) {
  'song' => t.musicKindSongs,
  'instrumental' => t.musicKindInstrumental,
  'sleep' => t.musicKindSleep,
  _ => t.musicKindChants,
};

/// "JCF Choir · 4:20", skipping what is missing.
String trackMeta(Track track) => [
  if (track.credit.isNotEmpty) track.credit,
  if ((track.durationSeconds ?? 0) > 0) formatClock(track.durationSeconds!),
].join(' · ');

/// "32 min" or "1 h 12 min"; empty for nothing.
String lengthLabel(AppLocalizations t, int seconds) {
  if (seconds <= 0) return '';
  final minutes = (seconds / 60).ceil();
  if (minutes < 60) return t.minutesShort(minutes);
  return t.courseHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// "8 chants · 32 min": chants when every entry is one, tracks when
/// every entry is a track, else items.
String playlistMeta(AppLocalizations t, Playlist playlist) {
  final count = playlist.itemCount;
  final onlyTracks = count > 0 && playlist.teachingCount == 0;
  final String counted;
  if (onlyTracks && playlist.chantCount == count) {
    counted = t.musicChantCount(count);
  } else if (onlyTracks && playlist.trackCount == count) {
    counted = t.musicTrackCount(count);
  } else {
    counted = t.playlistItemCount(count);
  }
  return [
    counted,
    if (playlist.totalDurationSeconds > 0)
      lengthLabel(t, playlist.totalDurationSeconds),
  ].join(' · ');
}

/// "41 MB" or "1.2 GB", with the reader's decimal separator. The one
/// size formatter: downloads, storage and playlists all use it.
String sizeLabel(BuildContext context, int bytes) {
  final t = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final mb = bytes / (1024 * 1024);
  if (mb >= 1024) {
    final gb = mb / 1024;
    return t.sizeGb(NumberFormat(gb >= 10 ? '0' : '0.#', locale).format(gb));
  }
  final pattern = mb >= 10 ? '0' : '0.#';
  return t.musicSizeMb(NumberFormat(pattern, locale).format(mb));
}

/// Square artwork with rounded corners.
class MusicCover extends StatelessWidget {
  const MusicCover({
    super.key,
    required this.url,
    this.size = 52,
    this.radius = JcfRadii.sm,
  });

  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: RemoteImage(
      url: url,
      asset: musicFallbackAsset,
      width: size,
      height: size,
    ),
  );
}

/// A track row (design 5.15): cover, title, credit and length; a tap
/// plays it, the trailing button adds it to a playlist.
class TrackRow extends ConsumerWidget {
  const TrackRow({
    super.key,
    required this.track,
    required this.onPlay,
    this.current = false,
  });

  final Track track;
  final VoidCallback onPlay;
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final meta = trackMeta(track);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            selected: current,
            label: [
              t.musicPlayTrack(track.title),
              if (meta.isNotEmpty) meta,
              if (current) t.playerNowPlaying,
            ].join('. '),
            excludeSemantics: true,
            child: InkWell(
              key: ValueKey('track-${track.id}'),
              onTap: onPlay,
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      MusicCover(url: track.coverUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: JcfText.title.copyWith(
                                fontSize: 14.5,
                                color: current ? JcfColors.blue700 : null,
                              ),
                            ),
                            if (meta.isNotEmpty)
                              Text(
                                meta,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: JcfText.meta,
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
        ),
        IconButton(
          key: ValueKey('track-add-${track.id}'),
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
    );
  }
}

/// Plays [items] from [index] — or shuffled — and opens the chant player.
Future<void> playMusic(
  BuildContext context,
  WidgetRef ref,
  List<PlayableItem> items, {
  int index = 0,
  bool shuffle = false,
}) async {
  if (items.isEmpty) return;
  // Not awaited: the player shows its own loading state.
  ref
      .read(mediaControllerProvider.notifier)
      .playTracks(items, start: index, shuffle: shuffle)
      .ignore();
  await context.push(chantPlayerRoute);
}

/// Saving and playlists belong to an account (D-124): a guest is asked
/// to sign in.
Future<void> showMusicSignInSheet(BuildContext context) {
  final t = AppLocalizations.of(context)!;
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          key: const ValueKey('music-sign-in-sheet'),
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
                t.musicSignInTitle,
                textAlign: TextAlign.center,
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.musicSignInBody,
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
}

/// Asks for a playlist name: new, or renaming [initial]. Null when
/// cancelled.
Future<String?> showPlaylistNameDialog(
  BuildContext context, {
  String initial = '',
}) {
  final t = AppLocalizations.of(context)!;
  final renaming = initial.isNotEmpty;
  return showDialog<String>(
    context: context,
    builder: (dialogContext) =>
        _PlaylistNameDialog(initial: initial, renaming: renaming, t: t),
  );
}

class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog({
    required this.initial,
    required this.renaming,
    required this.t,
  });

  final String initial;
  final bool renaming;
  final AppLocalizations t;

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = widget.t.playlistNameRequired);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return AlertDialog(
      title: Text(widget.renaming ? t.playlistRenameTitle : t.playlistNew),
      content: SingleChildScrollView(
        child: JcfTextField(
          key: const ValueKey('playlist-name-field'),
          label: t.playlistNameLabel,
          hint: t.playlistNameHint,
          controller: _controller,
          errorText: _error,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.playlistCancel),
        ),
        TextButton(
          key: const ValueKey('playlist-name-save'),
          onPressed: _submit,
          child: Text(widget.renaming ? t.saveAction : t.playlistCreate),
        ),
      ],
    );
  }
}

/// Creates a playlist from a name the member types. Null when cancelled
/// or it failed (a snack says so).
Future<Playlist?> createPlaylist(BuildContext context, WidgetRef ref) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final name = await showPlaylistNameDialog(context);
  if (name == null) return null;
  try {
    final playlist = await ref.read(musicRepositoryProvider).create(name);
    ref.invalidate(myPlaylistsProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.playlistCreated)));
    return playlist;
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.genericError)));
    return null;
  }
}

/// "Add to playlist" (designs 5.15, 5.16, 5.18): the member's playlists
/// and "New playlist". A guest is asked to sign in (D-124).
Future<void> showAddToPlaylistSheet(
  BuildContext context,
  WidgetRef ref, {
  required String kind,
  required String objectId,
}) async {
  if (!ref.read(isLoggedInProvider)) {
    await showMusicSignInSheet(context);
    return;
  }
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);

  Future<void> add(Playlist playlist) async {
    try {
      final added = await ref
          .read(musicRepositoryProvider)
          .addItem(playlist.id, kind: kind, objectId: objectId);
      ref
        ..invalidate(myPlaylistsProvider)
        ..invalidate(playlistDetailProvider(playlist.id));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              added
                  ? t.playlistAdded(playlist.title)
                  : t.playlistAlreadyIn(playlist.title),
            ),
          ),
        );
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.genericError)));
    }
  }

  await showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final mine = ref.watch(myPlaylistsProvider);
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: ListView(
              key: const ValueKey('add-to-playlist-sheet'),
              shrinkWrap: true,
              children: [
                Semantics(
                  header: true,
                  child: Text(t.musicAddToPlaylist, style: JcfText.h3),
                ),
                const SizedBox(height: 8),
                JcfListRow(
                  key: const ValueKey('add-to-new-playlist'),
                  title: t.playlistNew,
                  leading: const JcfIconTile(
                    icon: Icons.add_rounded,
                    size: 44,
                    rounded: true,
                  ),
                  onTap: () async {
                    final created = await createPlaylist(sheetContext, ref);
                    if (created == null) return;
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                    await add(created);
                  },
                ),
                ...mine.when(
                  loading: () => const [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  error: (_, _) => [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(t.genericError, style: JcfText.small),
                    ),
                  ],
                  data: (playlists) => [
                    for (final playlist in playlists)
                      JcfListRow(
                        key: ValueKey('add-to-playlist-${playlist.id}'),
                        title: playlist.title,
                        subtitle: playlistMeta(t, playlist),
                        leading: MusicCover(url: playlist.coverUrl, size: 44),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          add(playlist);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
