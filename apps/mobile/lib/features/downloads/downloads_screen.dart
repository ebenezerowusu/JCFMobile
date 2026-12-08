import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../alarm/alarm_controller.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show SignInBanner, homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../lessons/learn_widgets.dart' show LearnAppBar, teachingFallbackAsset;
import '../music/music_widgets.dart' show sizeLabel, trackKindLabel;
import 'download_controller.dart';
import 'download_models.dart';
import 'download_platform.dart';
import 'download_widgets.dart';

/// Downloads (design 5.20): what is on the device, grouped as
/// Teachings, Courses and Music, with sizes, expiry and the storage used
/// against the cap. Swipe or tap the bin to remove one. Signed-in only
/// (D-124).
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  /// Swiped away, ahead of the controller removing the file.
  final Set<String> _hidden = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final downloads = ref.read(downloadControllerProvider.notifier);
      await downloads.ensureLoaded();
      await ref.read(alarmControllerProvider.notifier).ensureLoaded();
      if (mounted) await downloads.refreshExpired();
    });
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _remove(String key) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _hidden.add(key));
    await ref.read(downloadControllerProvider.notifier).delete(key);
    if (mounted) _snack(t.downloadRemoved);
  }

  Future<void> _removeCourse(String slug) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _hidden.add('course:$slug'));
    await ref.read(downloadControllerProvider.notifier).deleteCourse(slug);
    if (mounted) _snack(t.downloadRemoved);
  }

  Future<void> _open(DownloadRecord record) async {
    final t = AppLocalizations.of(context)!;
    final now = ref.read(downloadClockProvider)();
    if (record.isExpired(now)) {
      // An expired download plays only once the server has said the
      // reader may keep it (D-123).
      await ref.read(downloadControllerProvider.notifier).refreshExpired();
      if (!mounted) return;
      final current = ref.read(downloadControllerProvider).records[record.key];
      if (current == null) {
        _snack(t.downloadAccessEnded);
        return;
      }
      if (current.isExpired(ref.read(downloadClockProvider)())) {
        _snack(t.downloadExpiredOffline);
        return;
      }
    }
    await playDownload(context, ref, record);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final signedIn = ref.watch(isLoggedInProvider);
    final state = ref.watch(downloadControllerProvider);

    Widget body;
    if (!signedIn) {
      body = ListView(
        padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 28),
        children: [
          SignInBanner(
            title: t.downloadsSignInTitle,
            sub: t.downloadsSignInBody,
            cta: t.signIn,
          ),
        ],
      );
    } else if (!state.loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _list(context, t, gutter, state);
    }

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearnAppBar(
              title: t.downloadsTitle,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/lessons'),
              actions: [
                if (signedIn)
                  JcfIconButton(
                    key: const ValueKey('downloads-manage'),
                    icon: Icons.tune_rounded,
                    tooltip: t.downloadsManage,
                    onPressed: () => context.push(downloadManagerRoute),
                  ),
              ],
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
    DownloadsState state,
  ) {
    final now = ref.watch(downloadClockProvider)();
    final alarmTrack = ref.watch(alarmControllerProvider).alarm?.trackId;
    final done = [
      for (final r in state.done)
        if (!_hidden.contains(r.key) &&
            !_hidden.contains('course:${r.courseSlug}'))
          r,
    ]..sort((a, b) => (b.downloadedAt ?? now).compareTo(a.downloadedAt ?? now));
    final active = state.active;
    final teachings = [
      for (final r in done)
        if (r.group == DownloadGroup.teachings) r,
    ];
    final music = [
      for (final r in done)
        if (r.group == DownloadGroup.music) r,
    ];
    final courses = <String, List<DownloadRecord>>{};
    for (final r in done.where((r) => r.group == DownloadGroup.courses)) {
      courses.putIfAbsent(r.courseSlug!, () => []).add(r);
    }

    if (done.isEmpty && active.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 28),
        children: [
          LearningPlaceholder(
            key: const ValueKey('downloads-empty'),
            icon: Icons.download_rounded,
            title: t.downloadsEmptyTitle,
            body: t.downloadsEmptyBody,
            actionLabel: t.downloadsBrowse,
            onAction: () => context.go('/lessons'),
          ),
        ],
      );
    }

    int sum(Iterable<DownloadRecord> rs) =>
        rs.fold(0, (s, r) => s + r.sizeBytes);

    Widget header(String name, int count, int bytes) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              name.toUpperCase(),
              style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
            ),
          ),
          Text(
            t.downloadsGroupSummary(count, sizeLabel(context, bytes)),
            style: JcfText.meta,
          ),
        ],
      ),
    );

    String expiry(DownloadRecord r) => r.isExpired(now)
        ? t.downloadExpiredRenew
        : expiryLabel(t, r.daysLeft(now));

    return ListView(
      key: const ValueKey('downloads-list'),
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 28),
      children: [
        if (done.isNotEmpty)
          JcfNote(
            key: const ValueKey('downloads-ready'),
            tone: JcfTone.green,
            icon: Icons.check_rounded,
            child: Text(
              t.downloadsReady(done.length, sizeLabel(context, sum(done))),
              style: JcfText.small.copyWith(
                color: JcfColors.greenInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (active.isNotEmpty) ...[
          const SizedBox(height: 10),
          JcfCard(
            key: const ValueKey('downloads-active'),
            onTap: () => context.push(downloadManagerRoute),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.downloading_rounded, color: JcfColors.blue700),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t.downloadsInProgressCount(active.length),
                    style: JcfText.title.copyWith(fontSize: 14),
                  ),
                ),
                Text(t.downloadsManage, style: JcfText.link),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        StorageCard(state: state, legend: false),
        if (teachings.isNotEmpty) ...[
          header(t.learnTabTeachings, teachings.length, sum(teachings)),
          for (final r in teachings)
            _DownloadRow(
              key: ValueKey('download-${r.key}'),
              dismissKey: r.key,
              title: r.title,
              imageUrl: r.imageUrl,
              meta: [
                r.mediaKind == 'video' ? t.learnTypeVideo : t.learnTypeAudio,
                sizeLabel(context, r.sizeBytes),
                expiry(r),
              ].join(' · '),
              warn: r.isExpired(now),
              onOpen: () => _open(r),
              onRemove: () => _remove(r.key),
            ),
        ],
        if (courses.isNotEmpty) ...[
          header(
            t.downloadsGroupCourses,
            courses.length,
            sum(courses.values.expand((rs) => rs)),
          ),
          for (final entry in courses.entries)
            _DownloadRow(
              key: ValueKey('download-course-${entry.key}'),
              dismissKey: 'course:${entry.key}',
              title: entry.value.first.courseTitle,
              imageUrl: entry.value.first.courseImageUrl.isEmpty
                  ? entry.value.first.imageUrl
                  : entry.value.first.courseImageUrl,
              meta: [
                t.downloadsCourseLessons(
                  entry.value.length,
                  entry.value.first.courseLessonCount ?? entry.value.length,
                ),
                sizeLabel(context, sum(entry.value)),
                expiryLabel(
                  t,
                  entry.value
                      .map((r) => r.daysLeft(now))
                      .reduce((a, b) => a < b ? a : b),
                ),
              ].join(' · '),
              onOpen: () => context.push('/lessons/series/${entry.key}'),
              onRemove: () => _removeCourse(entry.key),
            ),
        ],
        if (music.isNotEmpty) ...[
          header(t.downloadsGroupMusic, music.length, sum(music)),
          for (final r in music)
            _DownloadRow(
              key: ValueKey('download-${r.key}'),
              dismissKey: r.key,
              title: r.title,
              imageUrl: r.imageUrl,
              square: true,
              meta: [
                trackKindLabel(t, r.trackKind),
                sizeLabel(context, r.sizeBytes),
                if (r.objectId == alarmTrack) t.downloadsUsedByAlarm,
                if (r.isExpired(now)) t.downloadExpiredRenew,
              ].join(' · '),
              warn: r.isExpired(now),
              onOpen: () => _open(r),
              onRemove: () => _remove(r.key),
            ),
        ],
      ],
    );
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({
    super.key,
    required this.dismissKey,
    required this.title,
    required this.imageUrl,
    required this.meta,
    required this.onOpen,
    required this.onRemove,
    this.square = false,
    this.warn = false,
  });

  final String dismissKey;
  final String title;
  final String imageUrl;
  final String meta;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final bool square;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('dismiss-$dismissKey'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(),
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 20),
          decoration: BoxDecoration(
            color: JcfColors.rose50,
            borderRadius: BorderRadius.circular(JcfRadii.lg),
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: JcfColors.rose,
          ),
        ),
        child: JcfCard(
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
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: JcfSpacing.minTap,
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: RemoteImage(
                              url: imageUrl,
                              asset: teachingFallbackAsset,
                              width: square ? 44 : 64,
                              height: 44,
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
                                Text(
                                  meta,
                                  style: JcfText.meta.copyWith(
                                    color: warn ? JcfColors.warnInk : null,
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
              IconButton(
                key: ValueKey('download-remove-$dismissKey'),
                tooltip: t.downloadRemove(title),
                constraints: const BoxConstraints.tightFor(
                  width: JcfSpacing.minTap,
                  height: JcfSpacing.minTap,
                ),
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: JcfColors.ink400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
