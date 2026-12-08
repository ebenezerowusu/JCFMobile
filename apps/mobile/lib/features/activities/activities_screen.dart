import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../events/centre_events_screen.dart' show openEvent;
import '../events/event_reminder_sheet.dart';
import '../events/event_reminders.dart';
import 'activities_controller.dart';
import 'activities_filter_sheet.dart';
import 'activity_models.dart';
import 'activity_widgets.dart';

/// Upcoming activities and the events calendar (designs 4.7, 8.1, 8.2).
///
/// A week strip and the chips (All, My centre, Online, Programmes,
/// Special days, Live, In person) above a dated, infinitely scrolling list
/// of compact cards, with a month calendar behind a toggle whose dots are
/// coloured by category. Everything about an event's state — whether it
/// is live, whether registration is open, whether the reader may attend —
/// comes from the server; this screen renders it. Reminders are kept on
/// the device (D-202). An event opens its own page (`/activities/<id>`).
class ActivitiesScreen extends ConsumerStatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  ConsumerState<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends ConsumerState<ActivitiesScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  bool _searching = false;
  DateTime? _weekStart;
  late DateTime _calendarMonth = _firstOfThisMonth();

  static DateTime _firstOfThisMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    ref.read(eventRemindersProvider.notifier).ensureLoaded();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Fetch a screenful early so the list rarely shows its own spinner.
    if (position.pixels >= position.maxScrollExtent - 600) {
      ref.read(activitiesControllerProvider.notifier).loadMore();
    }
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(activitiesControllerProvider);
    final view = ref.watch(activitiesViewProvider);
    _weekStart ??= WeekSelector.startOfWeek(context, _today);

    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(t, view),
            if (view == ActivitiesView.list)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: WeekSelector(
                  weekStart: _weekStart!,
                  selected: state.query.from,
                  today: _today,
                  days: _weekDays(),
                  onSelect: _selectDay,
                  onPreviousWeek: () => setState(
                    () => _weekStart = DateTime(
                      _weekStart!.year,
                      _weekStart!.month,
                      _weekStart!.day - 7,
                    ),
                  ),
                  onNextWeek: () => setState(
                    () => _weekStart = DateTime(
                      _weekStart!.year,
                      _weekStart!.month,
                      _weekStart!.day + 7,
                    ),
                  ),
                ),
              ),
            _chipRow(t, state),
            if (state.fromCache) _cacheNotice(t, state),
            Expanded(
              child: view == ActivitiesView.calendar
                  ? _calendarView(t, state)
                  : _listView(t, state),
            ),
          ],
        ),
      ),
    );
  }

  // --- chrome ----------------------------------------------------------

  Widget _header(AppLocalizations t, ActivitiesView view) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
    child: Row(
      children: [
        JcfIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: t.back,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _searching
              ? _searchField(t)
              : Semantics(
                  header: true,
                  child: Text(t.upcomingActivitiesTitle, style: JcfText.h2),
                ),
        ),
        JcfIconButton(
          icon: _searching ? Icons.close_rounded : Icons.search_rounded,
          tooltip: _searching ? t.closeLabel : t.activitiesSearchHint,
          flat: true,
          onPressed: _toggleSearch,
        ),
        JcfIconButton(
          icon: view == ActivitiesView.list
              ? Icons.calendar_month_rounded
              : Icons.view_agenda_rounded,
          tooltip: view == ActivitiesView.list
              ? t.activitiesCalendarView
              : t.activitiesListView,
          flat: true,
          onPressed: () {
            final toCalendar = view == ActivitiesView.list;
            ref
                .read(activitiesViewProvider.notifier)
                .set(
                  toCalendar ? ActivitiesView.calendar : ActivitiesView.list,
                );
            // The list under the month always shows a chosen day
            // (design 8.1), so nobody taps through empty dates.
            if (toCalendar &&
                ref.read(activitiesControllerProvider).query.from == null) {
              ref.read(activitiesControllerProvider.notifier).selectDay(_today);
            }
          },
        ),
      ],
    ),
  );

  Widget _searchField(AppLocalizations t) => TextField(
    controller: _searchController,
    autofocus: true,
    textInputAction: TextInputAction.search,
    onChanged: (value) =>
        ref.read(activitiesControllerProvider.notifier).search(value),
    style: JcfText.body.copyWith(color: JcfColors.ink900),
    decoration: InputDecoration(
      hintText: t.activitiesSearchHint,
      isDense: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintStyle: JcfText.body.copyWith(color: JcfColors.ink400),
    ),
  );

  /// The calendar's day counts for the week on show, which can span two
  /// months.
  Map<DateTime, CalendarDay> _weekDays() {
    final start = _weekStart!;
    final end = DateTime(start.year, start.month, start.day + 6);
    final months = {
      DateTime(start.year, start.month, 1),
      DateTime(end.year, end.month, 1),
    };
    return {
      for (final month in months)
        for (final day
            in ref.watch(activityCalendarProvider(month)).asData?.value ??
                const <CalendarDay>[])
          DateTime(day.date.year, day.date.month, day.date.day): day,
    };
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _searchController.clear();
      ref.read(activitiesControllerProvider.notifier).search('');
    }
  }

  Widget _chipRow(AppLocalizations t, ActivitiesState state) {
    final chips = <(PrimaryFilter, String)>[
      (PrimaryFilter.all, t.activitiesChipAll),
      // "My centre" means the signed-in reader's centre.
      if (ref.watch(isLoggedInProvider))
        (PrimaryFilter.myCentre, t.eventsChipMyCentre),
      (PrimaryFilter.online, t.activitiesChipOnline),
      (PrimaryFilter.live, t.activitiesChipLive),
      (PrimaryFilter.specialDays, t.eventsChipSpecialDays),
      (PrimaryFilter.programmes, t.eventsChipProgrammes),
      (PrimaryFilter.inPerson, t.activitiesChipInPerson),
    ];
    // The four chips scroll; the filter button is pinned beside them.
    // Letting it scroll off the edge hides the only way into the advanced
    // filters behind a gesture nothing suggests.
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(14) * 1.2 + 34,
      child: Row(
        children: [
          // Seven short chips: built together (not lazily), so each is
          // reachable by a screen reader's swipe without scrolling first.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: Row(
                children: [
                  for (final chip in chips) ...[
                    JcfChip(
                      label: chip.$2,
                      selected: state.query.primary == chip.$1,
                      dotColor: chip.$1 == PrimaryFilter.live
                          ? JcfColors.live
                          : null,
                      onTap: () => ref
                          .read(activitiesControllerProvider.notifier)
                          .setPrimaryFilter(chip.$1),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 16),
            child: KeyedSubtree(
              key: const ValueKey('activities-filter-button'),
              child: _filterChip(
                label: state.query.advancedCount > 0
                    ? '${state.query.advancedCount}'
                    : '',
                selected: state.query.advancedCount > 0,
                icon: Icons.tune_rounded,
                tooltip: t.activitiesFilterCount(state.query.advancedCount),
                onTap: () => _openFilters(state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    String? tooltip,
  }) => Center(
    child: Semantics(
      selected: selected,
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip ?? label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(JcfRadii.pill),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: 36,
              minWidth: JcfSpacing.minTap,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: label.isEmpty ? 10 : 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: selected ? JcfColors.blue600 : JcfColors.white,
              borderRadius: BorderRadius.circular(JcfRadii.pill),
              border: Border.all(
                color: selected ? JcfColors.blue600 : JcfColors.line,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? Colors.white : JcfColors.ink700,
                  ),
                if (icon != null && label.isNotEmpty) const SizedBox(width: 5),
                if (label.isNotEmpty)
                  Text(
                    label,
                    style: JcfText.small.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : JcfColors.ink700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _openFilters(ActivitiesState state) async {
    final chosen = await ActivitiesFilterSheet.show(
      context,
      initial: state.query,
      available: state.availableFilters,
    );
    if (chosen == null || !mounted) return;
    ref.read(activitiesControllerProvider.notifier).setAdvancedFilters(chosen);
  }

  Widget _cacheNotice(AppLocalizations t, ActivitiesState state) {
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: JcfNote(
        tone: JcfTone.orange,
        icon: Icons.cloud_off_rounded,
        child: Text(t.activitiesOfflineNotice(_savedAt(locale, state))),
      ),
    );
  }

  /// When the copy on screen was saved, written as a time if that was
  /// today and as a date otherwise.
  String _savedAt(String locale, ActivitiesState state) {
    final saved = state.cachedAt ?? DateTime.now();
    return _sameDay(saved, _today)
        ? DateFormat.jm(locale).format(saved)
        : DateFormat('d MMM', locale).add_jm().format(saved);
  }

  void _selectDay(DateTime day) {
    final controller = ref.read(activitiesControllerProvider.notifier);
    final current = ref.read(activitiesControllerProvider).query.from;
    // Tapping the chosen day again clears it, which is the only way back
    // to the full schedule without hunting for a "show all" control.
    if (current != null && _sameDay(current, day)) {
      controller.selectDay(null);
    } else {
      controller.selectDay(day);
    }
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // --- list ------------------------------------------------------------

  Widget _listView(AppLocalizations t, ActivitiesState state) {
    if (state.loading && state.items.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const ActivitySkeleton(),
      );
    }
    if (state.isFatalError) {
      return ListView(
        children: [
          ActivityPlaceholder(
            icon: Icons.wifi_off_rounded,
            title: t.activitiesLoadFailed,
            body: t.activitiesLoadFailedBody,
            actionLabel: t.activitiesRetry,
            onAction: () =>
                ref.read(activitiesControllerProvider.notifier).load(),
          ),
        ],
      );
    }
    if (state.isEmpty && state.myCentreMissing) {
      return ListView(
        children: [
          ActivityPlaceholder(
            icon: Icons.location_city_rounded,
            title: t.eventsNoCentreTitle,
            body: t.eventsNoCentreBody,
            actionLabel: t.activitiesChipAll,
            onAction: () => ref
                .read(activitiesControllerProvider.notifier)
                .setPrimaryFilter(PrimaryFilter.all),
          ),
        ],
      );
    }
    if (state.isEmpty) {
      final filtered = state.query.hasAnyFilter;
      return RefreshIndicator(
        onRefresh: () =>
            ref.read(activitiesControllerProvider.notifier).load(refresh: true),
        child: ListView(
          children: [
            ActivityPlaceholder(
              icon: filtered
                  ? Icons.filter_alt_off_rounded
                  : Icons.event_available_rounded,
              title: filtered
                  ? t.activitiesNoMatches
                  : t.activitiesNothingScheduled,
              body: filtered
                  ? t.activitiesNoMatchesBody
                  : t.activitiesNothingScheduledBody,
              actionLabel: filtered ? t.activitiesFilterClearAll : null,
              onAction: filtered
                  ? () {
                      _searchController.clear();
                      ref
                          .read(activitiesControllerProvider.notifier)
                          .clearAllFilters();
                    }
                  : null,
            ),
          ],
        ),
      );
    }

    final rows = _buildRows(t, state);
    return RefreshIndicator(
      onRefresh: () =>
          ref.read(activitiesControllerProvider.notifier).load(refresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        itemCount: rows.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= rows.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            );
          }
          return rows[index];
        },
      ),
    );
  }

  /// Flattens the page into featured card, day headings and cards.
  List<Widget> _buildRows(AppLocalizations t, ActivitiesState state) {
    final locale = Localizations.localeOf(context).toString();
    final reminders = ref.watch(eventRemindersProvider);
    final rows = <Widget>[];
    if (state.query.primary == PrimaryFilter.specialDays) {
      rows
        ..add(_specialDaysLink(t))
        ..add(const SizedBox(height: 12));
    }
    if (state.featured != null) {
      rows
        ..add(
          FeaturedActivityCard(
            activity: state.featured!,
            onOpen: () => _open(state.featured!),
          ),
        )
        ..add(const SizedBox(height: 16));
    }
    DateTime? currentDay;
    for (final activity in state.items) {
      if (currentDay == null || !_sameDay(currentDay, activity.localDay)) {
        currentDay = activity.localDay;
        rows.add(
          Padding(
            padding: EdgeInsets.only(top: rows.isEmpty ? 0 : 14, bottom: 10),
            child: Semantics(
              header: true,
              child: Text(
                dayEyebrow(t, locale, currentDay, DateTime.now()).toUpperCase(),
                style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
              ),
            ),
          ),
        );
      } else {
        rows.add(const SizedBox(height: 12));
      }
      rows.add(
        ActivityCard(
          key: ValueKey('activity-${activity.rowKey}'),
          activity: activity,
          reminderOn: reminders.isOn(activity.id),
          onOpen: () => _open(activity),
          onReminder: () => _remind(activity),
        ),
      );
    }
    return rows;
  }

  Widget _specialDaysLink(AppLocalizations t) => JcfListRow(
    key: const ValueKey('activities-special-days-link'),
    title: t.eventsSeeSpecialDays,
    leading: const JcfIconTile(
      icon: Icons.star_rounded,
      tone: JcfTone.purple,
      size: 40,
    ),
    showChevron: true,
    onTap: () => context.push('/events/special-days'),
  );

  // --- calendar --------------------------------------------------------

  Widget _calendarView(AppLocalizations t, ActivitiesState state) {
    final locale = Localizations.localeOf(context).toString();
    final days = ref.watch(activityCalendarProvider(_calendarMonth));
    final selected = state.query.from;
    final onDay = selected == null
        ? const <Activity>[]
        : [
            for (final activity in state.items)
              if (_sameDay(activity.localDay, selected)) activity,
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        JcfCard(
          flat: true,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(
                      () => _calendarMonth = DateTime(
                        _calendarMonth.year,
                        _calendarMonth.month - 1,
                        1,
                      ),
                    ),
                    tooltip: t.activitiesPreviousMonth,
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: JcfColors.ink500,
                  ),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy', locale).format(_calendarMonth),
                      textAlign: TextAlign.center,
                      style: JcfText.title,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _calendarMonth = DateTime(
                        _calendarMonth.year,
                        _calendarMonth.month + 1,
                        1,
                      ),
                    ),
                    tooltip: t.activitiesNextMonth,
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: JcfColors.ink500,
                  ),
                ],
              ),
              ActivityCalendarGrid(
                month: _calendarMonth,
                days: days.asData?.value ?? const [],
                selected: selected,
                today: _today,
                onSelect: _selectDay,
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: EventCategoryLegend(),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('calendar-special-days-link'),
            onPressed: () => context.push('/events/special-days'),
            icon: const Icon(Icons.star_rounded, size: 18),
            label: Text(t.eventsSeeSpecialDays),
            style: TextButton.styleFrom(
              minimumSize: const Size(JcfSpacing.minTap, JcfSpacing.minTap),
            ),
          ),
        ),
        const SizedBox(height: 4),
        if (selected == null)
          ActivityPlaceholder(
            icon: Icons.touch_app_rounded,
            title: t.activitiesCalendarView,
            body: t.activitiesNothingScheduledBody,
          )
        else if (state.loading)
          const ActivitySkeleton()
        else if (onDay.isEmpty)
          ActivityPlaceholder(
            icon: Icons.event_available_rounded,
            title: t.activitiesNothingScheduled,
            body: t.activitiesNothingScheduledBody,
            actionLabel: t.activitiesClearDay,
            onAction: () =>
                ref.read(activitiesControllerProvider.notifier).selectDay(null),
          )
        else
          for (final activity in onDay) ...[
            ActivityCard(
              key: ValueKey('calendar-activity-${activity.rowKey}'),
              activity: activity,
              reminderOn: ref.watch(
                eventRemindersProvider.select((s) => s.isOn(activity.id)),
              ),
              onOpen: () => _open(activity),
              onReminder: () => _remind(activity),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  // --- actions ---------------------------------------------------------

  void _open(Activity activity) {
    final t = AppLocalizations.of(context)!;
    if (!activity.access.allowed) {
      if (activity.access.signInRequired) {
        context.push('/login');
      } else {
        _snack(
          activity.access.reason == 'students_only'
              ? t.activitiesStudentsOnly
              : t.activitiesStudentsOnly,
        );
      }
      return;
    }
    // The server names a destination; the app owns the route: the player
    // for a live session, the programme's page for a programme's dates,
    // the event page (design 8.3) otherwise.
    openEvent(context, activity);
  }

  /// The reminder sheet (design 8.4); reminders live on this phone.
  void _remind(Activity activity) {
    if (activity.cancelled) {
      _snack(AppLocalizations.of(context)!.activitiesCancelled);
      return;
    }
    EventReminderSheet.show(context, activity);
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}
