import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../music/music_widgets.dart' show playMusic, sizeLabel;
import '../player/media_controller.dart';
import '../player/media_models.dart';
import 'download_models.dart';

/// Pieces shared by the downloads screens and the buttons that start a
/// download (designs 5.20, 5.21).

const downloadsRoute = '/lessons/downloads';
const downloadManagerRoute = '/lessons/downloads/manage';

/// Tells the reader what a download request came to, with a way on when
/// there is one (sign in, Manage downloads).
void showDownloadOutcome(
  BuildContext context,
  DownloadOutcome outcome, {
  int count = 1,
}) {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  final (String message, SnackBarAction? action) = switch (outcome) {
    DownloadOutcome.queued => (
      t.downloadQueued(count < 1 ? 1 : count),
      router == null
          ? null
          : SnackBarAction(
              label: t.downloadsView,
              onPressed: () => router.push(downloadsRoute),
            ),
    ),
    DownloadOutcome.already => (t.downloadAlready, null),
    DownloadOutcome.signInRequired => (
      t.downloadSignIn,
      router == null
          ? null
          : SnackBarAction(
              label: t.signIn,
              onPressed: () => router.push('/login'),
            ),
    ),
    DownloadOutcome.unavailable => (t.downloadUnavailable, null),
    DownloadOutcome.offline => (t.downloadOffline, null),
    DownloadOutcome.wifiRequired => (
      t.downloadWifiRequired,
      router == null
          ? null
          : SnackBarAction(
              label: t.downloadsManage,
              onPressed: () => router.push(downloadManagerRoute),
            ),
    ),
    DownloadOutcome.overCap => (
      t.downloadOverCap,
      router == null
          ? null
          : SnackBarAction(
              label: t.downloadsManage,
              onPressed: () => router.push(downloadManagerRoute),
            ),
    ),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}

/// "Expires in 12 days", "Expires today".
String expiryLabel(AppLocalizations t, int days) =>
    days <= 0 ? t.downloadExpiresToday : t.downloadExpiresIn(days);

/// "38 of 59 MB" while downloading.
String progressLabel(BuildContext context, DownloadRecord record) {
  final t = AppLocalizations.of(context)!;
  final total = record.totalBytes;
  if (total == null || total <= 0) return t.downloadDownloading;
  return t.downloadProgressOf(
    sizeLabel(context, record.receivedBytes),
    sizeLabel(context, total),
  );
}

/// What the player plays for a downloaded record; the media controller
/// swaps in the file.
PlayableItem playableFor(DownloadRecord record) => PlayableItem(
  id: record.key,
  teachingId: record.isTrack ? null : record.objectId,
  trackId: record.isTrack ? record.objectId : null,
  trackKind: record.trackKind,
  slug: record.slug.isEmpty ? null : record.slug,
  title: record.title,
  author: record.subtitle,
  artworkUrl: record.imageUrl,
  mediaUrl: record.url,
  kind: record.mediaKind == 'video' ? MediaKind.video : MediaKind.audio,
  durationSeconds: record.durationSeconds,
);

/// Plays a download in its player.
Future<void> playDownload(
  BuildContext context,
  WidgetRef ref,
  DownloadRecord record,
) async {
  final item = playableFor(record);
  if (record.isTrack) {
    await playMusic(context, ref, [item]);
    return;
  }
  ref.read(mediaControllerProvider.notifier).open(item).ignore();
  await context.push(
    item.kind == MediaKind.video ? '/player/video' : '/player/audio',
  );
}

/// Asks before removing everything.
Future<bool> confirmRemoveAll(BuildContext context) async {
  final t = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t.downloadsRemoveAllTitle),
      content: Text(t.downloadsRemoveAllBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(t.playlistCancel),
        ),
        TextButton(
          key: const ValueKey('downloads-remove-all-confirm'),
          style: TextButton.styleFrom(foregroundColor: JcfColors.rose),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(t.downloadsRemoveAllConfirm),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// The storage bar: used against the cap, by group (design 5.21).
class StorageCard extends StatelessWidget {
  const StorageCard({super.key, required this.state, this.legend = true});

  final DownloadsState state;
  final bool legend;

  static const groupColors = {
    DownloadGroup.teachings: JcfColors.blue600,
    DownloadGroup.music: JcfColors.orange,
    DownloadGroup.courses: JcfColors.purple,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cap = state.settings.capBytes;
    final used = state.usedBytes;
    final summary = t.downloadsStorageOf(
      sizeLabel(context, used),
      sizeLabel(context, cap),
    );
    return JcfCard(
      key: const ValueKey('downloads-storage'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                t.downloadsStorage,
                style: JcfText.h3.copyWith(fontSize: 15),
              ),
              Text(
                summary,
                style: JcfText.small.copyWith(color: JcfColors.ink900),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: t.downloadsStorage,
            value: summary,
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 12,
                color: JcfColors.sky100,
                child: Row(
                  children: [
                    for (final group in DownloadGroup.values)
                      if (state.usedBytesIn(group) > 0)
                        Expanded(
                          flex: (state.usedBytesIn(group) * 1000 ~/ cap).clamp(
                            1,
                            1000,
                          ),
                          child: ColoredBox(color: groupColors[group]!),
                        ),
                    Expanded(
                      flex: ((cap - used).clamp(0, cap) * 1000 ~/ cap).clamp(
                        1,
                        1000,
                      ),
                      child: const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final group in [
                  DownloadGroup.teachings,
                  DownloadGroup.music,
                  DownloadGroup.courses,
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: groupColors[group],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        downloadGroupLabel(t, group),
                        style: JcfText.meta.copyWith(color: JcfColors.ink500),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String downloadGroupLabel(AppLocalizations t, DownloadGroup group) =>
    switch (group) {
      DownloadGroup.teachings => t.learnTabTeachings,
      DownloadGroup.courses => t.downloadsGroupCourses,
      DownloadGroup.music => t.downloadsGroupMusic,
    };
