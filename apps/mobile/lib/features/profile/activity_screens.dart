import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'profile_models.dart';
import 'profile_widgets.dart';

/// My activity (20.12, 20.13): one timeline built from the records the
/// server already keeps, plus downloads from this phone. Practice and
/// learning entries can be removed from the list; the record stays (D-85).

(IconData, JcfTone) activityLook(ActivityKind kind) => switch (kind) {
  ActivityKind.registration => (Icons.event_available_rounded, JcfTone.purple),
  ActivityKind.event => (Icons.groups_rounded, JcfTone.purple),
  ActivityKind.order => (Icons.shopping_bag_outlined, JcfTone.orange),
  ActivityKind.giving => (Icons.favorite_border_rounded, JcfTone.rose),
  ActivityKind.download => (Icons.download_rounded, JcfTone.blue),
  ActivityKind.learning => (Icons.menu_book_rounded, JcfTone.gold),
  ActivityKind.practice => (Icons.self_improvement_rounded, JcfTone.green),
  ActivityKind.volunteering => (
    Icons.volunteer_activism_outlined,
    JcfTone.teal,
  ),
};

String activityKindLabel(AppLocalizations t, ActivityKind kind) =>
    switch (kind) {
      ActivityKind.registration => t.pfKindRegistrations,
      ActivityKind.event => t.pfKindEvents,
      ActivityKind.order => t.pfKindOrders,
      ActivityKind.giving => t.pfKindGiving,
      ActivityKind.download => t.pfKindDownloads,
      ActivityKind.learning => t.pfKindLearning,
      ActivityKind.practice => t.pfKindPractice,
      ActivityKind.volunteering => t.pfKindVolunteering,
    };

String _money(ActivityItem a) => a.amount == null
    ? ''
    : '${a.currency} ${a.amount!.replaceAll(RegExp(r'\.00$'), '')}'.trim();

String activityTitle(AppLocalizations t, ActivityItem a) => switch (a.kind) {
  ActivityKind.registration => t.pfActRegistered(a.title),
  ActivityKind.event => t.pfActSignedUp(a.title),
  ActivityKind.order => t.pfActOrder,
  ActivityKind.giving =>
    a.title.isEmpty ? t.pfActGiftGeneral : t.pfActGift(a.title),
  ActivityKind.download => t.pfActDownloaded(a.title),
  ActivityKind.learning =>
    a.learningKind == 'level'
        ? t.pfActLevelDone(a.title)
        : t.pfActLessonDone(a.title),
  ActivityKind.practice => a.title.isEmpty ? t.pfActPracticeSession : a.title,
  ActivityKind.volunteering => a.title,
};

String activityMeta(AppLocalizations t, ActivityItem a) {
  final time = DateFormat.jm(t.localeName).format(a.occurredAt);
  final parts = switch (a.kind) {
    ActivityKind.registration => [_status(t, a.status)],
    ActivityKind.event => [
      if (a.startsAt != null)
        DateFormat.MMMEd(t.localeName).format(a.startsAt!),
    ],
    ActivityKind.order => [a.reference, _money(a), time],
    ActivityKind.giving => [_money(a), time],
    ActivityKind.download => [
      a.mediaKind == 'video' ? t.pfMediaVideo : t.pfMediaAudio,
      if (a.sizeBytes != null) t.pfSizeMb((a.sizeBytes! / 1000000).round()),
    ],
    ActivityKind.learning => [time],
    ActivityKind.practice => [
      if (a.minutes != null) t.pfMinutes(a.minutes!),
      time,
    ],
    ActivityKind.volunteering => [
      if (a.hours != null) t.pfHoursLogged(a.hours!),
    ],
  };
  return parts.where((p) => p.isNotEmpty).join(' · ');
}

String _status(AppLocalizations t, String status) => switch (status) {
  'confirmed' || 'registered' => t.pfStatusConfirmed,
  'pending' => t.pfStatusPending,
  'cancelled' => t.pfStatusCancelled,
  'waitlisted' => t.pfStatusWaitlisted,
  _ => '',
};

/// "Today · Thu 3 Dec", "Yesterday", else "Wed 2 Dec".
String dayHeading(AppLocalizations t, DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(day.year, day.month, day.day);
  final label = DateFormat.MMMEd(t.localeName).format(d);
  final diff = today.difference(d).inDays;
  if (diff == 0) return t.pfTodayDate(label);
  if (diff == 1) return t.pfYesterday;
  return label;
}

class MyActivityScreen extends ConsumerStatefulWidget {
  const MyActivityScreen({super.key});

  @override
  ConsumerState<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends ConsumerState<MyActivityScreen> {
  ActivityKind? _kind;
  final List<ActivityItem> _older = [];
  String? _nextBefore;
  bool _loadingMore = false;
  bool _moreLoaded = false;

  void _select(ActivityKind? kind) => setState(() {
    _kind = kind;
    _older.clear();
    _nextBefore = null;
    _moreLoaded = false;
  });

  Future<void> _loadMore(String before) async {
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(profileRepositoryProvider)
          .activity(kind: _kind, before: before);
      setState(() {
        _older.addAll(page.items);
        _nextBefore = page.nextBefore;
        _moreLoaded = true;
      });
    } catch (error) {
      if (mounted) {
        profileSnack(
          context,
          profileError(AppLocalizations.of(context)!, error),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider);
    final value = ref.watch(activityPageProvider(_kind));
    final downloads = ref.watch(activityDownloadsProvider);
    final now = ref.watch(profileClockProvider)();
    final kinds = <ActivityKind?>[
      null,
      ActivityKind.registration,
      ActivityKind.order,
      ActivityKind.giving,
      ActivityKind.learning,
      ActivityKind.practice,
      ActivityKind.volunteering,
      ActivityKind.event,
      ActivityKind.download,
    ];
    return ProfileScaffold(
      title: t.myActivity,
      body: profile.asData != null && profile.asData!.value == null
          ? const ProfileSignIn()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    children: [
                      for (final k in kinds) ...[
                        JcfChip(
                          key: ValueKey('pf-kind-${k?.name ?? 'all'}'),
                          label: k == null ? t.pfAll : activityKindLabel(t, k),
                          selected: _kind == k,
                          onTap: () => _select(k),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ProfileAsync<ActivityPage>(
                    value: value,
                    onRetry: () => ref.invalidate(activityPageProvider(_kind)),
                    builder: (page) {
                      final items = [
                        ...page.items,
                        ..._older,
                        if (_kind == null || _kind == ActivityKind.download)
                          for (final d in downloads)
                            ActivityItem.fromDownload(d),
                      ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
                      final next = _moreLoaded ? _nextBefore : page.nextBefore;
                      if (items.isEmpty) {
                        return ProfileMessage(
                          icon: Icons.timeline_rounded,
                          title: t.pfActivityEmptyTitle,
                          body: t.pfActivityEmptyBody,
                        );
                      }
                      final groups = <DateTime, List<ActivityItem>>{};
                      for (final a in items) {
                        final local = a.occurredAt.toLocal();
                        groups
                            .putIfAbsent(
                              DateTime(local.year, local.month, local.day),
                              () => [],
                            )
                            .add(a);
                      }
                      return RefreshIndicator(
                        onRefresh: () async => _select(_kind),
                        child: ListView(
                          padding: profilePadding(context),
                          children: [
                            for (final MapEntry(key: day, value: list)
                                in groups.entries) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 8,
                                  bottom: 8,
                                ),
                                child: ProfileEyebrow(dayHeading(t, day, now)),
                              ),
                              for (final a in list) ...[
                                _ActivityRow(item: a),
                                const SizedBox(height: 8),
                              ],
                            ],
                            if (next != null) ...[
                              const SizedBox(height: 8),
                              JcfButton(
                                key: const ValueKey('pf-activity-more'),
                                label: t.pfShowOlder,
                                variant: JcfButtonVariant.soft,
                                loading: _loadingMore,
                                onPressed: _loadingMore
                                    ? null
                                    : () => _loadMore(next),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});
  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (icon, tone) = activityLook(item.kind);
    final title = activityTitle(t, item);
    final meta = activityMeta(t, item);
    return Semantics(
      button: true,
      label: [
        activityKindLabel(t, item.kind),
        title,
        meta,
      ].where((s) => s.isNotEmpty).join('. '),
      excludeSemantics: true,
      child: JcfCard(
        key: ValueKey('pf-act-${item.id}'),
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: () => context.push(
          '/profile/activity/${item.source}/${item.source == 'download' ? '0' : item.pk}',
          extra: item,
        ),
        child: Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 38),
            const SizedBox(width: 12),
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
                  if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A97B8)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 20.13 Activity details
// ---------------------------------------------------------------------------

class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({
    super.key,
    required this.source,
    required this.id,
    this.initial,
  });

  final String source;
  final String id;
  final ActivityItem? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final local = source == 'download';
    final AsyncValue<ActivityItem> value = local
        ? (initial == null
              ? AsyncValue.error(const ProfileNotFound(), StackTrace.empty)
              : AsyncValue.data(initial!))
        : ref.watch(activityDetailProvider((source, id)));
    return ProfileScaffold(
      title: t.pfActivity,
      fallback: '/profile/activity',
      body: value.when(
        loading: () => initial == null
            ? const Center(child: CircularProgressIndicator())
            : _ActivityDetailBody(item: initial!),
        error: (error, _) => error is ProfileNotFound
            ? ProfileMessage(
                icon: Icons.search_off_rounded,
                title: t.pfActivityGoneTitle,
                body: t.pfActivityGoneBody,
              )
            : ProfileMessage(
                icon: Icons.wifi_off_rounded,
                title: t.pfLoadError,
                body: t.pfLoadErrorBody,
                actionLabel: t.pfTryAgain,
                onAction: () =>
                    ref.invalidate(activityDetailProvider((source, id))),
              ),
        data: (item) => _ActivityDetailBody(item: item),
      ),
    );
  }
}

class _ActivityDetailBody extends ConsumerWidget {
  const _ActivityDetailBody({required this.item});
  final ActivityItem item;

  Future<void> _hide(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.pfRemoveActivityTitle),
        content: Text(t.pfRemoveActivityBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.pfCancel),
          ),
          TextButton(
            key: const ValueKey('pf-hide-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.pfRemove),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    final repo = ref.read(profileRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    // The Undo runs after this screen has closed: use the scope's
    // container, not this widget's ref.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await repo.hideActivity(item.source, item.pk);
      container.invalidate(activityPageProvider);
      if (!context.mounted) return;
      context.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            content: Text(t.pfRemovedFromActivity),
            action: SnackBarAction(
              label: t.pfUndo,
              onPressed: () async {
                await repo
                    .unhideActivity(item.source, item.pk)
                    .catchError((_) {});
                container.invalidate(activityPageProvider);
              },
            ),
          ),
        );
    } catch (error) {
      if (context.mounted) profileSnack(context, profileError(t, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final (icon, tone) = activityLook(item.kind);
    final when =
        '${DateFormat.MMMEd(t.localeName).format(item.occurredAt)}, ${DateFormat.jm(t.localeName).format(item.occurredAt)}';
    final rows = <(String, String)>[
      (t.pfWhen, when),
      if (item.minutes != null) (t.pfLength, t.pfMinutes(item.minutes!)),
      if (item.kind == ActivityKind.practice)
        (
          t.pfKindPractice,
          [
            item.title.isEmpty ? t.pfActPracticeSession : item.title,
            item.levelTitle,
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
      if (item.kind == ActivityKind.practice) (t.pfRecorded, t.pfRecordedInApp),
      if (item.reference.isNotEmpty) (t.pfReference, item.reference),
      if (item.amount != null) (t.pfAmount, _money(item)),
      if (_status(t, item.status).isNotEmpty)
        (t.pfStatus, _status(t, item.status)),
      if (item.hours != null) (t.pfHours, t.pfHoursLogged(item.hours!)),
      if (item.startsAt != null)
        (t.pfStarts, DateFormat.yMMMEd(t.localeName).format(item.startsAt!)),
    ];
    final route = safeActivityRoute(item.route);
    return ListView(
      padding: profilePadding(context),
      children: [
        Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileEyebrow(
                    activityKindLabel(t, item.kind),
                    color: tone.accent,
                  ),
                  const SizedBox(height: 2),
                  Text(activityTitle(t, item), style: JcfText.h2),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        JcfCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                ProfileInfoRow(
                  label: rows[i].$1,
                  value: rows[i].$2,
                  last: i == rows.length - 1,
                ),
            ],
          ),
        ),
        if (item.weekSessions != null || item.streakDays != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              if (item.weekSessions != null)
                Expanded(
                  child: _Stat(
                    label: t.pfThisWeek,
                    value: t.pfSessions(item.weekSessions!),
                  ),
                ),
              if (item.weekSessions != null && item.streakDays != null)
                const SizedBox(width: 10),
              if (item.streakDays != null)
                Expanded(
                  child: _Stat(
                    label: t.pfInARow,
                    value: t.pfDays(item.streakDays!),
                  ),
                ),
            ],
          ),
        ],
        if (item.note.isNotEmpty) ...[
          const SizedBox(height: 12),
          JcfNote(child: Text(t.pfYourNote(item.note))),
        ],
        const SizedBox(height: 18),
        if (route != null)
          JcfButton(
            key: const ValueKey('pf-open-original'),
            label: t.pfOpenOriginal,
            variant: JcfButtonVariant.soft,
            onPressed: () => context.push(route),
          ),
        if (item.hideable) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('pf-hide'),
            label: t.pfRemoveFromActivity,
            variant: JcfButtonVariant.ghost,
            onPressed: () => _hide(context, ref),
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => JcfCard(
    padding: const EdgeInsets.all(14),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: JcfText.meta),
          const SizedBox(height: 2),
          Text(value, style: JcfText.h2.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    ),
  );
}
