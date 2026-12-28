import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../alarm/wake_alarm_screen.dart' show wakeAlarmRoute;
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_widgets.dart';
import '../lessons/learn_widgets.dart' show formatClock;
import '../player/media_controller.dart';
import '../player/media_models.dart';
import '../player/player_widgets.dart';
import '../saved/saved_repository.dart';
import 'music_models.dart';
import 'music_repository.dart';
import 'music_widgets.dart';

/// The chant player (design 5.16): a view of the one media controller,
/// like the audio player, for Music & chants and playlists. Round
/// artwork, title and credit, the scrubber with "Repeat 2 of 3", then
/// repeat count, play / pause and save, and the Words / Meaning sheet.
/// Lock-screen controls come from the background audio service.
///
/// Download keeps the chant on the device (5.20), and "Use as wake-up
/// chant" opens the alarm (5.19) with it.
class ChantPlayerScreen extends ConsumerStatefulWidget {
  const ChantPlayerScreen({super.key});

  @override
  ConsumerState<ChantPlayerScreen> createState() => _ChantPlayerScreenState();
}

enum _Lyrics { words, meaning }

class _ChantPlayerScreenState extends ConsumerState<ChantPlayerScreen> {
  _Lyrics _lyrics = _Lyrics.words;

  /// The member's last save choice per track, ahead of the server.
  final Map<int, bool> _saved = {};
  bool _saving = false;

  static const _ink = JcfColors.ink900;
  static const _warm = Color(0xFF7A3B00);

  void _close() => context.canPop() ? context.pop() : context.go('/lessons');

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _toggleSave(Track track) async {
    final t = AppLocalizations.of(context)!;
    if (!ref.read(isLoggedInProvider)) {
      await showMusicSignInSheet(context);
      return;
    }
    if (_saving) return;
    final next = !(_saved[track.id] ?? track.saved);
    setState(() {
      _saved[track.id] = next;
      _saving = true;
    });
    try {
      final saved = await ref
          .read(savedRepositoryProvider)
          .setSaved('track', '${track.id}', saved: next);
      if (!mounted) return;
      setState(() => _saved[track.id] = saved);
      ref.invalidate(savedListProvider);
      _snack(saved ? t.learnSavedSnack : t.learnUnsavedSnack);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saved[track.id] = !next);
      _snack(t.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _share(Track track) async {
    final t = AppLocalizations.of(context)!;
    await SharePlus.instance.share(
      ShareParams(
        text: track.shareUrl.isEmpty
            ? track.title
            : t.learnShareText(track.title, track.shareUrl),
        subject: track.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(mediaControllerProvider);
    final item = state.item;
    final trackId = item?.trackId;
    final detail = trackId == null
        ? null
        : ref.watch(trackDetailProvider(trackId)).asData?.value;
    final width = MediaQuery.sizeOf(context).width;
    final artwork = math.min(220.0, width - 100);
    final saved = detail == null ? false : (_saved[detail.id] ?? detail.saved);

    final subtitle = item == null
        ? ''
        : [
            if (item.author.isNotEmpty) item.author,
            if (state.length > Duration.zero)
              formatClock(state.length.inSeconds),
          ].join(' · ');

    return Scaffold(
      backgroundColor: const Color(0xFFE4EEFD),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE8CF), Color(0xFFF7D9E8), Color(0xFFE4EEFD)],
            stops: [0, 0.45, 1],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    JcfIconButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      tooltip: t.playerMinimise,
                      onPressed: _close,
                    ),
                    Expanded(
                      child: Text(
                        (item?.isTrack ?? false
                                ? trackKindLabel(t, item!.trackKind)
                                : t.playerNowPlaying)
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.eyebrow.copyWith(color: _warm),
                      ),
                    ),
                    if (detail != null && detail.shareUrl.isNotEmpty)
                      JcfIconButton(
                        key: const ValueKey('chant-share'),
                        icon: Icons.ios_share_rounded,
                        tooltip: t.shareLabel,
                        onPressed: () => _share(detail),
                      ),
                    if (trackId != null)
                      JcfIconButton(
                        key: const ValueKey('chant-add-to-playlist'),
                        icon: Icons.add_rounded,
                        tooltip: t.musicAddToPlaylist,
                        onPressed: () => showAddToPlaylistSheet(
                          context,
                          ref,
                          kind: 'track',
                          objectId: trackId,
                        ),
                      )
                    else
                      const SizedBox(width: JcfSpacing.minTap),
                  ],
                ),
              ),
              Expanded(
                child: item == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                        children: [
                          Center(
                            child: Container(
                              width: artwork,
                              height: artwork,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  width: 6,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x40783C00),
                                    blurRadius: 50,
                                    offset: Offset(0, 24),
                                  ),
                                ],
                              ),
                              child: MusicCover(
                                url: item.artworkUrl,
                                size: artwork,
                                radius: artwork,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Semantics(
                            header: true,
                            child: Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: JcfText.h2.copyWith(color: _ink),
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: JcfText.small,
                            ),
                          ],
                          const SizedBox(height: 8),
                          const PlayerScrubber(onDark: false),
                          _TimeRow(state: state),
                          if (state.hasError) ...[
                            const SizedBox(height: 8),
                            Text(
                              t.musicPlayFailed,
                              textAlign: TextAlign.center,
                              style: JcfText.small,
                            ),
                            Center(
                              child: JcfButton(
                                label: t.learnRetryLoad,
                                size: JcfButtonSize.small,
                                expand: false,
                                onPressed: ref
                                    .read(mediaControllerProvider.notifier)
                                    .retry,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          _Controls(
                            state: state,
                            saved: saved,
                            canSave:
                                detail != null &&
                                SavedRepository.canSave('track'),
                            onSave: detail == null
                                ? null
                                : () => _toggleSave(detail),
                          ),
                          if (trackId != null) ...[
                            const SizedBox(height: 12),
                            _ChantExtras(trackId: trackId, track: detail),
                          ],
                          const SizedBox(height: 18),
                          if (item.isTrack)
                            _LyricsSheet(
                              tab: _lyrics,
                              words: detail?.words ?? '',
                              meaning: detail?.meaning ?? '',
                              loading: detail == null,
                              onTab: (tab) => setState(() => _lyrics = tab),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "1:18 · Repeat 2 of 3 · 4:20".
class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.state});

  final MediaSessionState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final repeat = repeatProgressLabel(t, state);
    final style = JcfText.meta.copyWith(color: JcfColors.ink500);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          ExcludeSemantics(child: Text(clockOf(state.position), style: style)),
          Expanded(
            child: Text(
              repeat,
              key: const ValueKey('chant-repeat-progress'),
              textAlign: TextAlign.center,
              style: style.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          ExcludeSemantics(child: Text(clockOf(state.length), style: style)),
        ],
      ),
    );
  }
}

/// "Repeat 2 of 3", "Repeat 4 · forever", or nothing when it plays once.
String repeatProgressLabel(AppLocalizations t, MediaSessionState state) {
  if (state.repeatTarget == 1) return '';
  if (state.repeatTarget == repeatForever) {
    return t.chantRepeatForeverProgress(state.repeatPass);
  }
  return t.chantRepeatProgress(state.repeatPass, state.repeatTarget);
}

/// "Once", "3 times", "Repeat forever".
String repeatChoiceLabel(AppLocalizations t, int target) =>
    target == repeatForever ? t.chantRepeatForever : t.chantRepeatTimes(target);

class _Controls extends ConsumerWidget {
  const _Controls({
    required this.state,
    required this.saved,
    required this.canSave,
    required this.onSave,
  });

  final MediaSessionState state;
  final bool saved;
  final bool canSave;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final controller = ref.read(mediaControllerProvider.notifier);
    final several = state.tracks.length > 1;
    final target = state.repeatTarget;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        _RoundControl(
          key: const ValueKey('chant-repeat'),
          icon: target == 1 ? Icons.repeat_rounded : Icons.repeat_on_rounded,
          label: t.chantRepeat,
          value: repeatChoiceLabel(t, target),
          badge: target == 1
              ? null
              : target == repeatForever
              ? '∞'
              : '$target',
          onTap: () => showRepeatSheet(context, ref),
        ),
        if (several)
          _RoundControl(
            key: const ValueKey('chant-previous'),
            icon: Icons.skip_previous_rounded,
            label: t.chantPrevious,
            onTap: () => controller.skipTrack(forward: false),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: PlayPauseButton(
            size: 70,
            background: JcfColors.ink900,
            foreground: Colors.white,
          ),
        ),
        if (several)
          _RoundControl(
            key: const ValueKey('chant-next'),
            icon: Icons.skip_next_rounded,
            label: t.chantNext,
            onTap: state.nextTrack == null
                ? null
                : () => controller.skipTrack(forward: true),
          ),
        if (canSave)
          _RoundControl(
            key: const ValueKey('chant-save'),
            icon: saved
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            label: saved ? t.savedLabel : t.saveAction,
            selected: saved,
            onTap: onSave,
          ),
      ],
    );
  }
}

/// A 48 px round control on the warm background (canvas `.ctl-sm`).
class _RoundControl extends StatelessWidget {
  const _RoundControl({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.badge,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String? badge;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: label,
    value: value,
    excludeSemantics: true,
    child: Tooltip(
      message: label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 26,
                color: onTap == null
                    ? JcfColors.ink900.withValues(alpha: 0.35)
                    : JcfColors.ink900,
              ),
              if (badge != null)
                PositionedDirectional(
                  end: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: JcfColors.blue600,
                      borderRadius: BorderRadius.circular(JcfRadii.pill),
                    ),
                    child: Text(
                      badge!,
                      textScaler: TextScaler.noScaling,
                      style: JcfText.meta.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Repeat this chant: once, 2, 3, 5, 7, 10 times or forever.
Future<void> showRepeatSheet(BuildContext context, WidgetRef ref) {
  final t = AppLocalizations.of(context)!;
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Consumer(
          builder: (context, ref, _) {
            final target = ref.watch(
              mediaControllerProvider.select((s) => s.repeatTarget),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(t.chantRepeatTitle, style: JcfText.h3),
                ),
                const SizedBox(height: 8),
                for (final choice in repeatChoices)
                  Semantics(
                    button: true,
                    selected: choice == target,
                    inMutuallyExclusiveGroup: true,
                    label: repeatChoiceLabel(t, choice),
                    excludeSemantics: true,
                    child: InkWell(
                      key: ValueKey('repeat-$choice'),
                      onTap: () {
                        ref
                            .read(mediaControllerProvider.notifier)
                            .setRepeat(choice);
                        Navigator.of(sheetContext).pop();
                      },
                      borderRadius: BorderRadius.circular(JcfRadii.sm),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: JcfSpacing.minTap,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                repeatChoiceLabel(t, choice),
                                style: JcfText.body.copyWith(
                                  color: JcfColors.ink900,
                                  fontWeight: choice == target
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (choice == target)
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
            );
          },
        ),
      ),
    ),
  );
}

/// The white sheet with Words / Meaning (design 5.16).
class _LyricsSheet extends StatelessWidget {
  const _LyricsSheet({
    required this.tab,
    required this.words,
    required this.meaning,
    required this.loading,
    required this.onTab,
  });

  final _Lyrics tab;
  final String words;
  final String meaning;
  final bool loading;
  final ValueChanged<_Lyrics> onTab;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final text = tab == _Lyrics.words ? words : meaning;
    final empty = tab == _Lyrics.words ? t.chantNoWords : t.chantNoMeaning;
    return Container(
      key: const ValueKey('chant-lyrics'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      decoration: const BoxDecoration(
        color: JcfColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: JcfShadows.sheet,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JcfSegmented<_Lyrics>(
            segments: [
              (_Lyrics.words, t.chantWords),
              (_Lyrics.meaning, t.chantMeaning),
            ],
            selected: tab,
            onChanged: onTab,
          ),
          const SizedBox(height: 14),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else
            Text(
              text.isEmpty ? empty : text,
              key: ValueKey('chant-lyrics-${tab.name}'),
              textAlign: TextAlign.center,
              style: text.isEmpty
                  ? JcfText.small
                  : JcfText.h3.copyWith(
                      fontSize: 18,
                      height: 1.6,
                      color: JcfColors.ink900,
                    ),
            ),
        ],
      ),
    );
  }
}

/// Download and "Use as wake-up chant" (designs 5.16, 5.19, 5.20).
class _ChantExtras extends ConsumerStatefulWidget {
  const _ChantExtras({required this.trackId, required this.track});

  final int trackId;

  /// The detail, with its download offer; null while it loads.
  final Track? track;

  @override
  ConsumerState<_ChantExtras> createState() => _ChantExtrasState();
}

class _ChantExtrasState extends ConsumerState<_ChantExtras> {
  bool _busy = false;

  Future<void> _download() async {
    final track = widget.track;
    if (track == null) return;
    final record = ref
        .read(downloadControllerProvider)
        .records['track:${track.id}'];
    if (record != null && record.isActive) {
      await context.push(downloadManagerRoute);
      return;
    }
    setState(() => _busy = true);
    final outcome = await ref
        .read(downloadControllerProvider.notifier)
        .downloadTrack(track);
    if (!mounted) return;
    setState(() => _busy = false);
    showDownloadOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final record = ref
        .watch(downloadControllerProvider)
        .records['track:${widget.trackId}'];
    final done = record?.isDone ?? false;
    final label = done
        ? t.learnDownloaded
        : record != null && record.isActive
        ? t.downloadPercent((record.fraction * 100).round())
        : t.learnDownload;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        JcfButton(
          key: const ValueKey('chant-download'),
          label: label,
          icon: done ? Icons.download_done_rounded : Icons.download_rounded,
          variant: JcfButtonVariant.white,
          size: JcfButtonSize.small,
          expand: false,
          loading: _busy,
          onPressed: done || widget.track == null || _busy ? null : _download,
        ),
        JcfButton(
          key: const ValueKey('chant-wake-up'),
          label: t.chantUseAsWakeUp,
          icon: Icons.alarm_rounded,
          variant: JcfButtonVariant.white,
          size: JcfButtonSize.small,
          expand: false,
          onPressed: () =>
              context.push('$wakeAlarmRoute?track=${widget.trackId}'),
        ),
      ],
    );
  }
}
