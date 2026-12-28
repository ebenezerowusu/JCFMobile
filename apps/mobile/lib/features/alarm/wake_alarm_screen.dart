import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_models.dart';
import '../downloads/download_platform.dart';
import '../downloads/download_widgets.dart';
import '../music/music_models.dart';
import '../music/music_repository.dart';
import '../music/music_widgets.dart' show MusicCover, trackKindLabel;
import 'alarm_controller.dart';
import 'alarm_models.dart';

const wakeAlarmRoute = '/alarm';

/// The wake-up chant alarm (design 5.19): the time, the repeat days, a
/// downloaded chant — so it rings with no signal — "Rise gently", snooze
/// and an on/off switch. On iPhone it is a notification that starts the
/// chant when opened; the screen says so (D-09, D-156).
class WakeAlarmScreen extends ConsumerStatefulWidget {
  const WakeAlarmScreen({super.key, this.trackId, this.now});

  /// A chant to start with ("Use as wake-up chant").
  final String? trackId;

  /// Injectable for tests.
  final DateTime? now;

  @override
  ConsumerState<WakeAlarmScreen> createState() => _WakeAlarmScreenState();
}

class _WakeAlarmScreenState extends ConsumerState<WakeAlarmScreen> {
  WakeAlarm? _draft;
  bool _saving = false;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    await ref.read(alarmControllerProvider.notifier).ensureLoaded();
    await ref.read(downloadControllerProvider.notifier).ensureLoaded();
    if (!mounted) return;
    var draft = ref.read(alarmControllerProvider).alarm ?? const WakeAlarm();
    final trackId = widget.trackId;
    if (trackId != null) {
      final record = ref
          .read(downloadControllerProvider)
          .records['track:$trackId'];
      draft = draft.copyWith(
        enabled: true,
        trackId: trackId,
        trackTitle: record?.title ?? '',
        trackCoverUrl: record?.imageUrl ?? '',
      );
      if (record == null) {
        try {
          final track = await ref.read(trackDetailProvider(trackId).future);
          draft = draft.copyWith(
            trackTitle: track.title,
            trackCoverUrl: track.coverUrl,
          );
        } catch (_) {}
      }
    }
    if (mounted) setState(() => _draft = draft);
  }

  void _update(WakeAlarm Function(WakeAlarm) change) =>
      setState(() => _draft = change(_draft ?? const WakeAlarm()));

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _close() => context.canPop() ? context.pop() : context.go('/lessons');

  Future<void> _pickTime(WakeAlarm draft) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: draft.hour, minute: draft.minute),
    );
    if (picked == null) return;
    _update((a) => a.copyWith(hour: picked.hour, minute: picked.minute));
  }

  Future<void> _pickChant() async {
    final t = AppLocalizations.of(context)!;
    final chants =
        [
          for (final r in ref.read(downloadControllerProvider).done)
            if (r.isTrack) r,
        ]..sort((a, b) {
          final ac = a.trackKind == 'chant' ? 0 : 1;
          final bc = b.trackKind == 'chant' ? 0 : 1;
          return ac != bc ? ac - bc : a.title.compareTo(b.title);
        });
    final picked = await showJcfSheet<DownloadRecord>(
      context: context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.alarmChooseChant, style: JcfText.h3),
              const SizedBox(height: 4),
              Text(t.alarmChooseChantNote, style: JcfText.small),
              const SizedBox(height: 10),
              if (chants.isEmpty) ...[
                Text(t.alarmNoChants, style: JcfText.body),
                const SizedBox(height: 12),
                JcfButton(
                  key: const ValueKey('alarm-browse-chants'),
                  label: t.alarmBrowseChants,
                  variant: JcfButtonVariant.soft,
                  icon: Icons.music_note_rounded,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.push('/lessons/music');
                  },
                ),
              ] else
                for (final r in chants)
                  Semantics(
                    button: true,
                    selected: r.trackId == _draft?.trackId,
                    label: r.title,
                    excludeSemantics: true,
                    child: InkWell(
                      key: ValueKey('alarm-chant-${r.trackId}'),
                      onTap: () => Navigator.of(sheetContext).pop(r),
                      borderRadius: BorderRadius.circular(JcfRadii.sm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            MusicCover(url: r.imageUrl, size: 44),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.title,
                                    style: JcfText.title.copyWith(fontSize: 14),
                                  ),
                                  Text(
                                    trackKindLabel(t, r.trackKind),
                                    style: JcfText.meta,
                                  ),
                                ],
                              ),
                            ),
                            if (r.trackId == _draft?.trackId)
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
          ),
        ),
      ),
    );
    if (picked == null) return;
    _update(
      (a) => a.copyWith(
        trackId: picked.trackId,
        trackTitle: picked.title,
        trackCoverUrl: picked.imageUrl,
      ),
    );
  }

  Future<void> _downloadChant(String trackId) async {
    setState(() => _downloading = true);
    try {
      final Track track = await ref.read(trackDetailProvider(trackId).future);
      final outcome = await ref
          .read(downloadControllerProvider.notifier)
          .downloadTrack(track);
      if (mounted) showDownloadOutcome(context, outcome);
    } catch (_) {
      if (mounted) {
        _snack(AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _save(WakeAlarm draft) async {
    final t = AppLocalizations.of(context)!;
    final time = _timeLabel(context, draft);
    setState(() => _saving = true);
    final result = await ref.read(alarmControllerProvider.notifier).save(draft);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case AlarmSaveResult.saved:
        _snack(t.alarmSaved(time));
        _close();
      case AlarmSaveResult.turnedOff:
        _snack(t.alarmTurnedOff);
        _close();
      case AlarmSaveResult.chantRequired:
        _snack(t.alarmChooseChantFirst);
      case AlarmSaveResult.chantNotDownloaded:
        _snack(t.alarmNeedsDownload);
      case AlarmSaveResult.permissionDenied:
        _snack(t.alarmPermissionDenied);
    }
  }

  static String _timeLabel(BuildContext context, WakeAlarm a) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: a.hour, minute: a.minute),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final draft = _draft;
    final downloads = ref.watch(downloadControllerProvider);
    final now = widget.now ?? ref.watch(downloadClockProvider)();

    return Scaffold(
      backgroundColor: JcfColors.cosmic800,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
          ),
          Opacity(
            opacity: 0.4,
            child: Image.asset(
              'assets/images/splash/splash_cosmic_background.webp',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            bottom: false,
            child: draft == null
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _header(t, draft),
                            _time(t, draft, now),
                            const SizedBox(height: 20),
                            _days(t, draft),
                            const SizedBox(height: 24),
                            const Spacer(),
                            _sheet(t, draft, downloads),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations t, WakeAlarm draft) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
    child: Row(
      children: [
        JcfIconButton(
          icon: Icons.close_rounded,
          tooltip: t.closeLabel,
          onDark: true,
          onPressed: _close,
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              t.alarmTitle,
              textAlign: TextAlign.center,
              style: JcfText.title.copyWith(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
        JcfSwitch(
          key: const ValueKey('alarm-enabled'),
          value: draft.enabled,
          semanticsLabel: t.alarmOn,
          onChanged: (on) => _update((a) => a.copyWith(enabled: on)),
        ),
      ],
    ),
  );

  Widget _time(AppLocalizations t, WakeAlarm draft, DateTime now) {
    final ring = nextRing(draft, now);
    final minutes = ring.difference(now).inMinutes;
    final until = t.alarmIn(minutes ~/ 60, minutes % 60);
    final time = _timeLabel(context, draft);
    return Semantics(
      button: true,
      label: t.alarmTimeSemantics(time),
      value: draft.enabled ? until : t.alarmOff,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('alarm-time'),
        onTap: () => _pickTime(draft),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  style: JcfText.display.copyWith(
                    color: Colors.white,
                    fontSize: 72,
                    height: 1.05,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                draft.enabled ? until : t.alarmOff,
                textAlign: TextAlign.center,
                style: JcfText.body.copyWith(
                  color: const Color(0xFFC9D8FF),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _days(AppLocalizations t, WakeAlarm draft) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    // The locale's first day of the week leads (0 = Sunday).
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final order = [
      for (var i = 0; i < 7; i++) ((first + i) % 7 == 0 ? 7 : (first + i) % 7),
    ];
    // 2024-01-01 was a Monday.
    DateTime dayDate(int weekday) => DateTime(2024, 1, weekday);
    final narrow = DateFormat.EEEEE(locale);
    final full = DateFormat.EEEE(locale);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 2,
          children: [
            for (final day in order)
              Semantics(
                button: true,
                selected: draft.days.contains(day),
                label: full.format(dayDate(day)),
                excludeSemantics: true,
                child: InkResponse(
                  key: ValueKey('alarm-day-$day'),
                  radius: 26,
                  onTap: () => _update((a) {
                    final days = {...a.days};
                    days.contains(day) ? days.remove(day) : days.add(day);
                    return a.copyWith(days: days);
                  }),
                  child: SizedBox(
                    width: JcfSpacing.minTap,
                    height: JcfSpacing.minTap,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: draft.days.contains(day)
                              ? Colors.white
                              : Colors.transparent,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          narrow.format(dayDate(day)),
                          style: JcfText.body.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: draft.days.contains(day)
                                ? JcfColors.blue800
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          draft.days.isEmpty
              ? t.alarmRepeatOnce
              : draft.days.length == 7
              ? t.alarmRepeatDaily
              : t.alarmRepeatDays(draft.days.length),
          style: JcfText.meta.copyWith(color: const Color(0xFFC9D8FF)),
        ),
      ],
    );
  }

  Widget _sheet(AppLocalizations t, WakeAlarm draft, DownloadsState downloads) {
    final trackId = draft.trackId;
    final onDevice =
        trackId != null && downloads.isDownloaded('track:$trackId');
    final downloading =
        trackId != null &&
        (downloads.records['track:$trackId']?.isActive ?? false);
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;
    final signedIn = ref.watch(isLoggedInProvider);

    Widget switchRow({
      required Key key,
      required String title,
      required String note,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) => Semantics(
      container: true,
      child: InkWell(
        key: key,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: JcfText.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: JcfColors.ink900,
                      ),
                    ),
                    Text(note, style: JcfText.meta),
                  ],
                ),
              ),
              JcfSwitch(
                value: value,
                semanticsLabel: title,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        18,
        18,
        18 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(JcfRadii.xl)),
        boxShadow: JcfShadows.sheet,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: trackId == null
                ? t.alarmChooseChant
                : t.alarmChantSemantics(draft.trackTitle),
            excludeSemantics: true,
            child: InkWell(
              key: const ValueKey('alarm-chant'),
              onTap: _pickChant,
              borderRadius: BorderRadius.circular(JcfRadii.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(
                  children: [
                    MusicCover(url: draft.trackCoverUrl, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trackId == null
                                ? t.alarmNoChantChosen
                                : onDevice
                                ? t.musicTypeChant
                                : t.alarmChantNotDownloaded,
                            style: JcfText.meta.copyWith(
                              color: trackId != null && !onDevice
                                  ? JcfColors.warnInk
                                  : null,
                            ),
                          ),
                          Text(
                            trackId == null
                                ? t.alarmChooseChant
                                : draft.trackTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: JcfText.title,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      trackId == null ? t.alarmChoose : t.alarmChange,
                      style: JcfText.link.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (trackId != null && !onDevice) ...[
            const SizedBox(height: 6),
            JcfButton(
              key: const ValueKey('alarm-download-chant'),
              label: downloading ? t.downloadDownloading : t.alarmDownloadChant,
              icon: Icons.download_rounded,
              variant: JcfButtonVariant.soft,
              size: JcfButtonSize.small,
              loading: _downloading,
              onPressed: downloading || !signedIn
                  ? (signedIn ? null : () => context.push('/login'))
                  : () => _downloadChant(trackId),
            ),
          ],
          const Divider(height: 16, color: JcfColors.line),
          switchRow(
            key: const ValueKey('alarm-rise'),
            title: t.alarmRiseGently,
            note: t.alarmRiseGentlyNote,
            value: draft.riseGently,
            onChanged: (v) => _update((a) => a.copyWith(riseGently: v)),
          ),
          const Divider(height: 16, color: JcfColors.line),
          switchRow(
            key: const ValueKey('alarm-snooze'),
            title: t.alarmSnooze,
            note: t.alarmSnoozeNote,
            value: draft.snooze,
            onChanged: (v) => _update((a) => a.copyWith(snooze: v)),
          ),
          if (isIos) ...[
            const SizedBox(height: 10),
            JcfNote(
              key: const ValueKey('alarm-ios-note'),
              icon: Icons.info_outline_rounded,
              child: Text(t.alarmIosNote, style: JcfText.small),
            ),
          ],
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('alarm-save'),
            label: t.alarmSave,
            loading: _saving,
            onPressed: _saving ? null : () => _save(draft),
          ),
        ],
      ),
    );
  }
}
