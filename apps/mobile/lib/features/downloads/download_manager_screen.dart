import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SignInBanner, homeGutter;
import '../lessons/learn_widgets.dart' show LearnAppBar, teachingFallbackAsset;
import '../music/music_widgets.dart' show sizeLabel;
import 'download_controller.dart';
import 'download_models.dart';
import 'download_widgets.dart';

/// Manage downloads (design 5.21): storage by kind against the cap, the
/// queue with pause / resume / cancel and retry, and the settings —
/// Wi-Fi only, video quality, the storage limit — and Remove all.
class DownloadManagerScreen extends ConsumerStatefulWidget {
  const DownloadManagerScreen({super.key});

  @override
  ConsumerState<DownloadManagerScreen> createState() =>
      _DownloadManagerScreenState();
}

class _DownloadManagerScreenState extends ConsumerState<DownloadManagerScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(downloadControllerProvider.notifier).ensureLoaded(),
    );
  }

  DownloadController get _downloads =>
      ref.read(downloadControllerProvider.notifier);

  Future<void> _resume(DownloadRecord record) async {
    final outcome = await _downloads.resume(record.key);
    if (!mounted || outcome == DownloadOutcome.queued) return;
    showDownloadOutcome(context, outcome);
  }

  Future<void> _removeAll() async {
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmRemoveAll(context)) return;
    await _downloads.deleteAll();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.downloadsRemovedAll)));
  }

  Future<void> _pickQuality(DownloadQuality current) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showJcfSheet<DownloadQuality>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.downloadsQuality, style: JcfText.h3),
              const SizedBox(height: 4),
              Text(t.downloadsQualityNote, style: JcfText.small),
              const SizedBox(height: 8),
              for (final q in DownloadQuality.values)
                _ChoiceRow(
                  key: ValueKey('quality-${q.name}'),
                  label: qualityLabel(t, q),
                  selected: q == current,
                  onTap: () => Navigator.of(sheetContext).pop(q),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await _downloads.setQuality(picked);
  }

  Future<void> _pickCap(int current) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showJcfSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.downloadsLimit, style: JcfText.h3),
              const SizedBox(height: 4),
              Text(t.downloadsLimitNote, style: JcfText.small),
              const SizedBox(height: 8),
              for (final cap in storageCapChoices)
                _ChoiceRow(
                  key: ValueKey('cap-$cap'),
                  label: sizeLabel(sheetContext, cap),
                  selected: cap == current,
                  onTap: () => Navigator.of(sheetContext).pop(cap),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await _downloads.setCap(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final signedIn = ref.watch(isLoggedInProvider);
    final state = ref.watch(downloadControllerProvider);
    final active = state.active;
    final settings = state.settings;

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.downloadsManageTitle,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(downloadsRoute),
            ),
            Expanded(
              child: ListView(
                key: const ValueKey('download-manager'),
                padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 28),
                children: [
                  if (!signedIn)
                    SignInBanner(
                      title: t.downloadsSignInTitle,
                      sub: t.downloadsSignInBody,
                      cta: t.signIn,
                    )
                  else ...[
                    StorageCard(state: state),
                    if (active.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: Text(
                          t
                              .downloadsInProgressHeader(active.length)
                              .toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.ink500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final r in active)
                        _QueueRow(
                          key: ValueKey('queue-${r.key}'),
                          record: r,
                          onPause: () => _downloads.pause(r.key),
                          onResume: () => _resume(r),
                          onCancel: () => _downloads.cancel(r.key),
                        ),
                    ],
                    const SizedBox(height: 16),
                    JcfCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _SettingRow(
                            key: const ValueKey('setting-wifi'),
                            title: t.downloadsWifiOnly,
                            subtitle: t.downloadsWifiOnlyNote,
                            onTap: () =>
                                _downloads.setWifiOnly(!settings.wifiOnly),
                            trailing: JcfSwitch(
                              value: settings.wifiOnly,
                              semanticsLabel: t.downloadsWifiOnly,
                              onChanged: _downloads.setWifiOnly,
                            ),
                          ),
                          const Divider(height: 1, color: JcfColors.line),
                          _SettingRow(
                            key: const ValueKey('setting-quality'),
                            title: t.downloadsQuality,
                            value: qualityLabel(t, settings.quality),
                            onTap: () => _pickQuality(settings.quality),
                          ),
                          const Divider(height: 1, color: JcfColors.line),
                          _SettingRow(
                            key: const ValueKey('setting-cap'),
                            title: t.downloadsLimit,
                            value: sizeLabel(context, settings.capBytes),
                            onTap: () => _pickCap(settings.capBytes),
                          ),
                          const Divider(height: 1, color: JcfColors.line),
                          _SettingRow(
                            key: const ValueKey('setting-remove-all'),
                            title: t.downloadsRemoveAll,
                            danger: true,
                            onTap: state.records.isEmpty ? null : _removeAll,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t.downloadsExpiryNote(defaultExpiryDays),
                      style: JcfText.meta,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String qualityLabel(AppLocalizations t, DownloadQuality quality) =>
    switch (quality) {
      DownloadQuality.standard => t.downloadsQualityStandard,
      DownloadQuality.high => t.downloadsQualityHigh,
    };

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    super.key,
    required this.record,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  final DownloadRecord record;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final failed = record.status == DownloadStatus.failed;
    final paused = record.status == DownloadStatus.paused;
    final queued = record.status == DownloadStatus.queued;
    final percent = (record.fraction * 100).round();
    final status = failed
        ? t.downloadFailed
        : paused
        ? t.downloadPausedAt(progressLabel(context, record))
        : queued
        ? t.downloadWaiting
        : progressLabel(context, record);
    final (IconData icon, String tooltip, VoidCallback action) = failed
        ? (Icons.refresh_rounded, t.downloadRetry(record.title), onResume)
        : paused
        ? (Icons.play_arrow_rounded, t.downloadResume(record.title), onResume)
        : (Icons.pause_rounded, t.downloadPause(record.title), onPause);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: JcfCard(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 2, 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: RemoteImage(
                url: record.imageUrl,
                asset: teachingFallbackAsset,
                width: 48,
                height: 48,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              // The progress is read out as it changes.
              child: Semantics(
                liveRegion: true,
                label: t.downloadProgressSemantics(record.title, percent),
                value: status,
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      record.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.title.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 5),
                    failed
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(JcfRadii.pill),
                            child: LinearProgressIndicator(
                              value: record.fraction,
                              minHeight: 5,
                              backgroundColor: JcfColors.rose50,
                              color: JcfColors.rose,
                            ),
                          )
                        : JcfProgressBar(value: record.fraction, height: 5),
                    const SizedBox(height: 5),
                    Text(
                      status,
                      style: JcfText.meta.copyWith(
                        color: failed
                            ? const Color(0xFFB4232F)
                            : JcfColors.blue700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              key: ValueKey('queue-action-${record.key}'),
              tooltip: tooltip,
              constraints: const BoxConstraints.tightFor(
                width: JcfSpacing.minTap,
                height: JcfSpacing.minTap,
              ),
              onPressed: action,
              icon: Icon(icon, color: JcfColors.ink700),
            ),
            IconButton(
              key: ValueKey('queue-cancel-${record.key}'),
              tooltip: t.downloadCancel(record.title),
              constraints: const BoxConstraints.tightFor(
                width: JcfSpacing.minTap,
                height: JcfSpacing.minTap,
              ),
              onPressed: onCancel,
              icon: const Icon(Icons.close_rounded, color: JcfColors.ink400),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.value,
    this.trailing,
    this.danger = false,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final titleStyle = JcfText.body.copyWith(
      fontWeight: FontWeight.w600,
      color: danger ? const Color(0xFFB4232F) : JcfColors.ink900,
    );
    return Semantics(
      button: trailing == null,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: titleStyle),
                      if (subtitle != null)
                        Text(subtitle!, style: JcfText.meta),
                      if (value != null) Text(value!, style: JcfText.small),
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (!danger)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: JcfColors.ink400,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: JcfText.body.copyWith(
                  color: JcfColors.ink900,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, color: JcfColors.blue600),
          ],
        ),
      ),
    ),
  );
}
