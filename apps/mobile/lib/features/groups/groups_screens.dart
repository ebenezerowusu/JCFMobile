import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart';
import 'group_models.dart';
import 'group_widgets.dart';

/// A guest's page for every group screen (D-49: signed-in only).
class GroupsSignIn extends StatelessWidget {
  const GroupsSignIn({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ConsultSignInFirst(
      title: title,
      message: t.grpSignInTitle,
      body: t.grpSignInBody,
    );
  }
}

Widget _loadingOrError(
  AppLocalizations t,
  AsyncValue<Object?> async,
  VoidCallback retry,
) => async.hasError
    ? SessionMessage(
        icon: Icons.wifi_off_rounded,
        title: t.grpLoadError,
        actionLabel: t.learnRetryLoad,
        onAction: retry,
      )
    : const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );

// ---------------------------------------------------------------------------
// 15.1 Groups directory · 15.2 search and filters
// ---------------------------------------------------------------------------

class GroupsDirectoryScreen extends ConsumerStatefulWidget {
  const GroupsDirectoryScreen({super.key});

  @override
  ConsumerState<GroupsDirectoryScreen> createState() =>
      _GroupsDirectoryScreenState();
}

class _GroupsDirectoryScreenState extends ConsumerState<GroupsDirectoryScreen> {
  GroupFilters _filters = const GroupFilters();
  bool _searching = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set(GroupFilters f) => setState(() => _filters = f);

  Future<void> _openFilters(List<Group> all) async {
    final result = await showModalBottomSheet<GroupFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: JcfColors.white,
      builder: (_) => GroupFilterSheet(all: all, initial: _filters),
    );
    if (result != null && mounted) _set(result);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return GroupsSignIn(title: t.grpTitle);
    }
    final async = ref.watch(groupsListProvider);
    final mine = ref.watch(myGroupsProvider).asData?.value;
    final all = async.asData?.value;
    final shown = all == null ? null : _filters.apply(all);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () {
                      if (_searching) {
                        _search.clear();
                        setState(() {
                          _searching = false;
                          _filters = _filters.copyWith(query: '');
                        });
                      } else if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _searching
                        ? TextField(
                            key: const ValueKey('groups-search'),
                            controller: _search,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: t.grpSearchHint,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  JcfRadii.pill,
                                ),
                              ),
                              isDense: true,
                            ),
                            onChanged: (q) => _set(_filters.copyWith(query: q)),
                          )
                        : Semantics(
                            header: true,
                            child: Text(t.grpTitle, style: JcfText.appBar),
                          ),
                  ),
                  if (!_searching)
                    JcfIconButton(
                      key: const ValueKey('groups-search-open'),
                      icon: Icons.search_rounded,
                      tooltip: t.grpSearchHint,
                      flat: true,
                      onPressed: () => setState(() => _searching = true),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(groupsListProvider);
                  ref.invalidate(myGroupsProvider);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        JcfChip(
                          key: const ValueKey('kind-all'),
                          label: t.grpKindAll,
                          selected: _filters.kind == null,
                          onTap: () => _set(_filters.copyWith(clearKind: true)),
                        ),
                        for (final kind in const [
                          GroupKind.study,
                          GroupKind.service,
                          GroupKind.music,
                          GroupKind.prayer,
                        ])
                          JcfChip(
                            key: ValueKey('kind-${kind.name}'),
                            label: groupKindLabel(t, kind),
                            selected: _filters.kind == kind,
                            onTap: () => _set(
                              _filters.kind == kind
                                  ? _filters.copyWith(clearKind: true)
                                  : _filters.copyWith(kind: kind),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _ActiveFilters(
                      filters: _filters,
                      onChanged: _set,
                      onMore: all == null ? null : () => _openFilters(all),
                    ),
                    const SizedBox(height: 10),
                    if (!_searching && mine != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: JcfCard(
                          key: const ValueKey('groups-mine-card'),
                          flat: true,
                          color: JcfColors.sky50,
                          padding: const EdgeInsets.all(14),
                          onTap: () => context.push('/groups/mine'),
                          child: Row(
                            children: [
                              const JcfIconTile(
                                icon: Icons.groups_rounded,
                                size: 40,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.grpMineCount(mine.groups.length),
                                      style: JcfText.title.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                    if (mine.waiting > 0)
                                      Text(
                                        t.grpRequestsWaiting(mine.waiting),
                                        style: JcfText.meta,
                                      ),
                                  ],
                                ),
                              ),
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  color: JcfColors.ink400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (shown == null)
                      _loadingOrError(
                        t,
                        async,
                        () => ref.invalidate(groupsListProvider),
                      )
                    else ...[
                      if (_searching || _filters.hasSheetFilters)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            t.grpResultCount(shown.length),
                            style: JcfText.meta,
                          ),
                        ),
                      if (shown.isEmpty)
                        SessionMessage(
                          icon: Icons.groups_outlined,
                          title: all!.isEmpty ? t.grpEmpty : t.grpNoMatch,
                        )
                      else
                        for (final g in shown) ...[
                          GroupCard(group: g),
                          const SizedBox(height: 10),
                        ],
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

/// The filters in force, each removable, and "+ Filter" (15.2).
class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.filters,
    required this.onChanged,
    required this.onMore,
  });

  final GroupFilters filters;
  final ValueChanged<GroupFilters> onChanged;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = filters;
    Widget active(String key, String label, GroupFilters next) => Semantics(
      hint: t.grpRemoveFilter,
      child: JcfChip(
        key: ValueKey(key),
        label: '$label ×',
        selected: true,
        onTap: () => onChanged(next),
      ),
    );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (f.centre != null)
          active('filter-centre', f.centre!, f.copyWith(clearCentre: true)),
        if (f.online)
          active('filter-online', t.grpOnline, f.copyWith(online: false)),
        if (f.meets != null)
          active(
            'filter-meets',
            f.meets == GroupMeets.weekends ? t.grpWeekends : t.grpWeekdays,
            f.copyWith(clearMeets: true),
          ),
        if (f.withPlaces)
          active(
            'filter-places',
            t.grpHasPlaces,
            f.copyWith(withPlaces: false),
          ),
        JcfChip(
          key: const ValueKey('groups-filter'),
          label: t.grpAddFilter,
          icon: Icons.tune_rounded,
          onTap: onMore,
        ),
      ],
    );
  }
}

/// The filter sheet (15.2): centre, when it meets, only with places, and
/// a button saying how many groups it will show.
class GroupFilterSheet extends StatefulWidget {
  const GroupFilterSheet({super.key, required this.all, required this.initial});

  final List<Group> all;
  final GroupFilters initial;

  @override
  State<GroupFilterSheet> createState() => _GroupFilterSheetState();
}

class _GroupFilterSheetState extends State<GroupFilterSheet> {
  late GroupFilters _f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final centres = {
      for (final g in widget.all)
        if (g.centreName.isNotEmpty) g.centreName,
    }.toList()..sort();
    final count = _f.apply(widget.all).length;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(t.grpFiltersTitle, style: JcfText.h3),
            ),
            const SizedBox(height: 12),
            Text(t.grpFilterCentre, style: JcfText.eyebrow),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in centres)
                  JcfChip(
                    key: ValueKey('sheet-centre-$c'),
                    label: c,
                    selected: _f.centre == c,
                    onTap: () => setState(
                      () => _f = _f.centre == c
                          ? _f.copyWith(clearCentre: true)
                          : _f.copyWith(centre: c, online: false),
                    ),
                  ),
                JcfChip(
                  key: const ValueKey('sheet-online'),
                  label: t.grpOnline,
                  selected: _f.online,
                  onTap: () => setState(
                    () => _f = _f.copyWith(
                      online: !_f.online,
                      clearCentre: !_f.online,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(t.grpFilterMeets, style: JcfText.eyebrow),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (m, label) in [
                  (GroupMeets.weekdays, t.grpWeekdays),
                  (GroupMeets.weekends, t.grpWeekends),
                ])
                  JcfChip(
                    key: ValueKey('sheet-${m.name}'),
                    label: label,
                    selected: _f.meets == m,
                    onTap: () => setState(
                      () => _f = _f.meets == m
                          ? _f.copyWith(clearMeets: true)
                          : _f.copyWith(meets: m),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            MergeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.grpOnlyWithPlaces,
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                    ),
                    JcfSwitch(
                      key: const ValueKey('sheet-places'),
                      value: _f.withPlaces,
                      semanticsLabel: t.grpOnlyWithPlaces,
                      onChanged: (v) =>
                          setState(() => _f = _f.copyWith(withPlaces: v)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            JcfButton(
              key: const ValueKey('sheet-apply'),
              label: t.grpShowCount(count),
              onPressed: () => Navigator.of(context).pop(_f),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 15.8 My groups
// ---------------------------------------------------------------------------

class MyGroupsScreen extends ConsumerWidget {
  const MyGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return GroupsSignIn(title: t.grpMineTitle);
    }
    final locale = localeOf(context);
    final async = ref.watch(myGroupsProvider);
    final mine = async.asData?.value;
    return SessionScaffold(
      title: t.grpMineTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myGroupsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            if (mine == null)
              _loadingOrError(t, async, () => ref.invalidate(myGroupsProvider))
            else ...[
              Text(t.grpMemberOf.toUpperCase(), style: JcfText.eyebrow),
              const SizedBox(height: 8),
              if (mine.groups.isEmpty)
                SessionMessage(
                  icon: Icons.groups_outlined,
                  title: t.grpMineEmpty,
                  body: t.grpMineEmptyBody,
                )
              else
                for (final g in mine.groups) ...[
                  GroupCard(
                    group: g,
                    onTap: () => context.push('/groups/${g.id}'),
                  ),
                  const SizedBox(height: 10),
                ],
              if (mine.requests.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(t.grpRequests.toUpperCase(), style: JcfText.eyebrow),
                const SizedBox(height: 8),
                for (final g in mine.requests) ...[
                  GroupRow(
                    group: g,
                    subtitle: groupPlace(t, g),
                    badge: g.status == GroupStatus.pending
                        ? (
                            g.request?.requestedAt == null
                                ? t.grpStatusWaiting
                                : t.grpWaitingSent(
                                    DateFormat.MMMd(
                                      locale,
                                    ).format(g.request!.requestedAt!),
                                  ),
                            JcfTone.orange,
                          )
                        : (t.grpStatusNotAccepted, JcfTone.dark),
                    onTap: () => context.push('/groups/${g.id}/request'),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
            const SizedBox(height: 10),
            JcfButton(
              key: const ValueKey('groups-find-more'),
              label: t.grpFindMore,
              variant: JcfButtonVariant.outline,
              onPressed: () => context.push('/groups'),
            ),
          ],
        ),
      ),
    );
  }
}
