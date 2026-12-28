import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_service.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/practice/practice_reminders.dart';
import 'package:jcf_mobile/features/practice/practice_repository.dart';
import 'package:jcf_mobile/features/practice/practice_routes.dart';
import 'package:jcf_mobile/features/practice/practice_screen.dart';
import 'package:jcf_mobile/features/practice/practice_services.dart';
import 'package:jcf_mobile/features/practice/practice_tracking.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  @override
  Future<Member?> build() async => const Member(
    id: '2',
    fullName: 'Ama Mensah',
    email: 'ama@example.com',
    phone: '+233200000001',
    isMember: true,
    isStudent: false,
  );
}

class FakePracticeRepo extends PracticeRepository {
  FakePracticeRepo() : super(Dio());

  final updates = <(String, PracticeMood?, String?)>[];
  final deletes = <String>[];

  @override
  Future<PracticeSummary> summary() async => _summary;

  @override
  Future<List<Practice>> list() async => const [];

  @override
  Future<void> updateLog(String id, {PracticeMood? mood, String? note}) async =>
      updates.add((id, mood, note));

  @override
  Future<void> deleteLog(String id) async => deletes.add(id);
}

class FakeTrackingRepo extends PracticeTrackingRepository {
  FakeTrackingRepo() : super(Dio());

  PracticeToday todayValue = _today();
  PracticeStreak streakValue = _streak();
  final calendarCalls = <DateTime>[];
  final statsCalls = <PracticeStatsRange>[];
  final historyCalls = <(PracticeLogKind?, int, DateTime?)>[];
  final goals = <int>[];
  List<PracticeLogEntry> historyRows = _history;

  @override
  Future<PracticeToday> today() async => todayValue;

  @override
  Future<PracticeCalendarMonth> calendar(DateTime month) async {
    calendarCalls.add(month);
    return PracticeCalendarMonth(
      month: month,
      days: month.month == 12
          ? {
              DateTime(2026, 12, 3): PracticeDayTotal(
                date: DateTime(2026, 12, 3),
                minutes: 40,
                count: 2,
              ),
              DateTime(2026, 12, 2): PracticeDayTotal(
                date: DateTime(2026, 12, 2),
                minutes: 10,
                count: 1,
              ),
            }
          : const {},
      daysPractised: month.month == 12 ? 2 : 0,
      totalMinutes: month.month == 12 ? 50 : 0,
      sessions: month.month == 12 ? 3 : 0,
    );
  }

  @override
  Future<PracticeStreak> streak() async => streakValue;

  @override
  Future<PracticeStats> stats(PracticeStatsRange range) async {
    statsCalls.add(range);
    return _stats(range);
  }

  @override
  Future<PracticeHistoryPage> history({
    PracticeLogKind? kind,
    int page = 1,
    DateTime? date,
  }) async {
    historyCalls.add((kind, page, date));
    final rows = [
      for (final e in historyRows)
        if ((kind == null || e.kind == kind) &&
            (date == null || DateUtils.isSameDay(e.date, date)))
          e,
    ];
    return PracticeHistoryPage(
      results: rows,
      months: const {
        '2026-12': PracticeMonthTotals(days: 3, minutes: 75, sessions: 3),
        '2026-11': PracticeMonthTotals(days: 27, minutes: 540, sessions: 31),
      },
    );
  }

  @override
  Future<int> setWeeklyGoal(int days) async {
    goals.add(days);
    return days;
  }
}

class FakeReminderStore implements PracticeReminderStore {
  List<PracticeReminder> saved = [];

  @override
  Future<List<PracticeReminder>> read() async => saved;

  @override
  Future<void> write(List<PracticeReminder> reminders) async =>
      saved = reminders;
}

class FakeReminderNotifications implements PracticeReminderNotifications {
  final scheduled = <int, DateTime>{};
  final cancelled = <int>[];

  @override
  Future<void> scheduleWeekly({
    required int id,
    required DateTime first,
    required PracticeReminderCopy copy,
  }) async {
    scheduled[id] = first;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }
}

class FakePermission implements NotificationPermissionService {
  FakePermission(this.status, {this.afterRequest});

  NotificationPermissionStatus status;
  final NotificationPermissionStatus? afterRequest;
  int requests = 0;
  int settings = 0;

  @override
  Future<NotificationPermissionStatus> getStatus() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    requests++;
    status = afterRequest ?? status;
    return status;
  }

  @override
  Future<bool> openSystemSettings() async {
    settings++;
    return true;
  }
}

// ---------------------------------------------------------------------------
// Data — "today" is Friday 4 December 2026
// ---------------------------------------------------------------------------

final _now = DateTime(2026, 12, 4, 9, 0);

final _summary = PracticeSummary(
  streakDays: 8,
  week: [
    for (var i = 0; i < 7; i++)
      WeekDay(
        date: DateTime(2026, 11, 30 + i),
        count: i < 4 ? 1 : 0,
        done: i < 4,
      ),
  ],
  weekTotal: 4,
  weekDaysDone: 4,
  weeklyGoal: 5,
  goalPercent: 80,
  doneToday: true,
  todaysPractice: null,
  practices: const [],
);

PracticeToday _today({bool empty = false, int goal = 5, int done = 4}) =>
    PracticeToday(
      date: DateTime(2026, 12, 4),
      minutes: empty ? 0 : 35,
      sessions: empty
          ? const []
          : [
              PracticeLogEntry(
                id: '1',
                kind: PracticeLogKind.guided,
                date: DateTime(2026, 12, 4),
                minutes: 20,
                practiceId: '9',
                practiceTitle: 'Balanced-State Practice',
                startedAt: DateTime(2026, 12, 4, 6, 10),
              ),
              PracticeLogEntry(
                id: '2',
                kind: PracticeLogKind.timer,
                date: DateTime(2026, 12, 4),
                minutes: 15,
                startedAt: DateTime(2026, 12, 4, 7, 40),
              ),
            ],
      streakDays: 8,
      week: [
        for (var i = 0; i < 7; i++)
          PracticeDayTotal(
            date: DateTime(2026, 11, 30 + i),
            minutes: const [20, 0, 40, 10, 35, 0, 0][i],
            count: const [1, 0, 2, 1, 2, 0, 0][i],
          ),
      ],
      weekDaysDone: done,
      weeklyGoal: goal,
    );

PracticeStreak _streak({int current = 8, int total = 64, int longest = 21}) =>
    PracticeStreak(
      current: current,
      longest: longest,
      totalDays: total,
      milestones: [
        StreakMilestone(
          days: 7,
          reached: true,
          reachedOn: DateTime(2026, 1, 7),
        ),
        const StreakMilestone(days: 21, reached: true),
        StreakMilestone(days: 40, reached: false, toGo: 40 - current),
        StreakMilestone(days: 108, reached: false, toGo: 108 - current),
      ],
    );

PracticeStats _stats(PracticeStatsRange range) {
  final series = switch (range) {
    PracticeStatsRange.week => [
      for (var i = 0; i < 7; i++)
        PracticeStatsBar(
          start: DateTime(2026, 11, 30 + i),
          end: DateTime(2026, 11, 30 + i),
          minutes: const [20, 0, 40, 10, 35, 0, 0][i],
        ),
    ],
    PracticeStatsRange.month => [
      for (var i = 0; i < 5; i++)
        PracticeStatsBar(
          start: DateTime(2026, 11, 30 + 7 * i),
          end: DateTime(2026, 11, 36 + 7 * i),
          minutes: const [110, 165, 140, 125, 0][i],
        ),
    ],
    PracticeStatsRange.year => [
      for (var m = 1; m <= 12; m++)
        PracticeStatsBar(
          start: DateTime(2026, m),
          end: DateTime(2026, m + 1, 0),
          minutes: m * 25,
        ),
    ],
  };
  return PracticeStats(
    range: range,
    start: series.first.start,
    end: series.last.end,
    totalMinutes: range == PracticeStatsRange.month ? 540 : 105,
    sessions: range == PracticeStatsRange.month ? 31 : 6,
    days: 4,
    averageMinutes: range == PracticeStatsRange.month ? 17 : 18,
    mostPractised: const [
      PracticeTopRow(
        practiceId: '9',
        title: 'Balanced-State Practice',
        kind: PracticeLogKind.guided,
        count: 14,
      ),
      PracticeTopRow(kind: PracticeLogKind.timer, count: 9),
    ],
    timeOfDay: const {
      PracticeTimeOfDay.earlyMorning: 4,
      PracticeTimeOfDay.morning: 1,
      PracticeTimeOfDay.afternoon: 0,
      PracticeTimeOfDay.evening: 0,
      PracticeTimeOfDay.night: 1,
    },
    peak: PracticeTimeOfDay.earlyMorning,
    series: series,
  );
}

final _history = [
  PracticeLogEntry(
    id: '11',
    kind: PracticeLogKind.guided,
    date: DateTime(2026, 12, 3),
    minutes: 20,
    practiceId: '9',
    practiceTitle: 'Balanced-State Practice',
    startedAt: DateTime(2026, 12, 3, 6, 10),
    mood: PracticeMood.calm,
    note: 'Less wandering.',
  ),
  PracticeLogEntry(
    id: '12',
    kind: PracticeLogKind.timer,
    date: DateTime(2026, 12, 3),
    minutes: 15,
    startedAt: DateTime(2026, 12, 3, 21, 40),
  ),
  PracticeLogEntry(
    id: '13',
    kind: PracticeLogKind.logged,
    date: DateTime(2026, 12, 2),
    minutes: 30,
    practiceTitle: 'Walking practice',
    startedAt: DateTime(2026, 12, 2, 17, 30),
  ),
  PracticeLogEntry(
    id: '14',
    kind: PracticeLogKind.guided,
    date: DateTime(2026, 11, 30),
    minutes: 10,
    practiceTitle: 'Morning Stillness',
    startedAt: DateTime(2026, 11, 30, 6, 5),
  ),
];

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final practice = FakePracticeRepo();
  final tracking = FakeTrackingRepo();
  final store = FakeReminderStore();
  final notifications = FakeReminderNotifications();
  FakePermission permission = FakePermission(
    NotificationPermissionStatus.notDetermined,
    afterRequest: NotificationPermissionStatus.authorized,
  );

  Widget app({String start = '/practice/tracker', double textScale = 1}) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/practice',
          builder: (_, _) => const PracticeScreen(),
          routes: practiceTabRoutes(),
        ),
        GoRoute(
          path: '/practice-log',
          builder: (_, _) => const Text('route:/practice-log'),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        practiceRepositoryProvider.overrideWithValue(practice),
        practiceTrackingRepositoryProvider.overrideWithValue(tracking),
        practiceClockProvider.overrideWithValue(() => _now),
        practiceReminderStoreProvider.overrideWithValue(store),
        practiceReminderNotificationsProvider.overrideWithValue(notifications),
        notificationPermissionServiceProvider.overrideWithValue(permission),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}

void _phone(WidgetTester tester, {double width = 390, double height = 1600}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 10; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

bool _inReminderRange(int id) =>
    id >= practiceReminderIdBase && id <= practiceReminderIdLast;

void main() {
  group('Practice home (D-180)', () {
    testWidgets('the week card opens the tracker', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice'));
      await tester.pumpAndSettle();
      expect(find.text('4/5'), findsOneWidget);
      await tester.tap(find.text('See your tracker'));
      await tester.pumpAndSettle();
      expect(find.text('Practised today'), findsOneWidget);
    });

    testWidgets('the Reminders tile opens reminder setup', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reminders'));
      await tester.pumpAndSettle();
      expect(find.text('Practice reminders'), findsOneWidget);
    });
  });

  group('Daily tracker (6.7)', () {
    testWidgets('today, streak, sessions, week bars and goal', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(find.text('35 min'), findsOneWidget);
      expect(find.text('8 days'), findsOneWidget);
      expect(find.text('Balanced-State Practice'), findsOneWidget);
      expect(find.textContaining('20 min · Guided'), findsOneWidget);
      // A timer with no practice reads as silent sitting.
      expect(find.text('Silent sitting'), findsOneWidget);
      expect(find.textContaining('15 min · Timer'), findsOneWidget);
      expect(find.text('4 of 5 days practised this week'), findsOneWidget);
      expect(find.text('Goal: 5 days a week'), findsOneWidget);
      expect(find.bySemanticsLabel('Monday, 20 minutes'), findsOneWidget);
      expect(find.bySemanticsLabel('Tuesday, no practice'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('nothing logged yet says any practice counts', (tester) async {
      _phone(tester);
      final w = _World()..tracking.todayValue = _today(empty: true);
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.textContaining('Nothing logged yet today'), findsOneWidget);
      await tester.tap(find.text('Log a practice by hand'));
      await tester.pumpAndSettle();
      expect(find.text('route:/practice-log'), findsOneWidget);
    });

    testWidgets('a met goal says so', (tester) async {
      _phone(tester);
      final w = _World()..tracking.todayValue = _today(goal: 3, done: 4);
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.textContaining('You have met your goal'), findsOneWidget);
    });

    testWidgets('weekly goal picker saves 1–7 days (D-164)', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      expect(find.text('Weekly goal'), findsOneWidget);
      for (var d = 1; d <= 7; d++) {
        expect(
          find.bySemanticsLabel(d == 1 ? '1 day a week' : '$d days a week'),
          findsWidgets,
        );
      }
      expect(find.text('8'), findsNothing);
      await tester.tap(find.text('3'));
      await tester.pump();
      expect(find.text('3 days a week'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(w.tracking.goals, [3]);
      expect(find.text('Weekly goal'), findsNothing);
      semantics.dispose();
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Calendar (6.8)', () {
    testWidgets('heatmap days read their minutes; next is off this month', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/calendar'));
      await tester.pumpAndSettle();

      expect(find.text('December 2026'), findsOneWidget);
      expect(find.bySemanticsLabel('December 3, 40 minutes'), findsOneWidget);
      expect(find.bySemanticsLabel('December 1, no practice'), findsOneWidget);
      expect(
        find.textContaining('2 days of practice · 50 min'),
        findsOneWidget,
      );
      expect(find.text('Less'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      // Next month is the future: nothing happens.
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      expect(w.tracking.calendarCalls.last, DateTime(2026, 11));
      expect(find.text('No practice logged this month yet.'), findsOneWidget);

      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('tapping a day opens its sessions', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/calendar'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('December 3, 40 minutes'));
      await tester.pumpAndSettle();
      expect(find.text('Thursday, December 3'), findsOneWidget);
      expect(find.text('2 practices · 35 min'), findsOneWidget);
      expect(find.text('Balanced-State Practice'), findsOneWidget);
      expect(find.text('Silent sitting'), findsOneWidget);
      expect(w.tracking.historyCalls.last.$3, DateTime(2026, 12, 3));
      semantics.dispose();
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/calendar', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Streak (6.9)', () {
    testWidgets('current, longest, total and milestones reached or not', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/streak'));
      await tester.pumpAndSettle();

      expect(find.text('8 days'), findsOneWidget);
      expect(
        find.text('Longest streak: 21 days · 64 days in total'),
        findsOneWidget,
      );
      expect(find.text('MILESTONES'), findsOneWidget);
      expect(
        find.bySemanticsLabel('7-day milestone, reached on January 7, 2026'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('21-day milestone, reached'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          '40-day milestone, not reached yet, 32 days to go',
        ),
        findsOneWidget,
      );
      expect(find.text('Reached'), findsNWidgets(2));
      expect(find.text('100 to go'), findsOneWidget);
      expect(find.text('If you miss a day'), findsOneWidget);
      expect(find.text('A fresh start'), findsNothing);
      semantics.dispose();
    });

    testWidgets('a broken streak gets gentle words, totals stay', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()..tracking.streakValue = _streak(current: 0);
      await tester.pumpWidget(w.app(start: '/practice/streak'));
      await tester.pumpAndSettle();
      expect(find.text('0 days'), findsOneWidget);
      expect(find.text('A fresh start'), findsOneWidget);
      expect(
        find.textContaining('Your 64 days of practice and your milestones'),
        findsOneWidget,
      );
      expect(find.text('If you miss a day'), findsNothing);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/streak', textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Statistics (6.10)', () {
    testWidgets('range switching, totals, chart semantics, top and time', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/stats'));
      await tester.pumpAndSettle();

      expect(w.tracking.statsCalls, [PracticeStatsRange.week]);
      expect(find.text('Minutes per day'), findsOneWidget);
      expect(find.text('1 h 45 min'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Monday, November 30, 20 minutes'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Tuesday, December 1, no practice'),
        findsOneWidget,
      );
      expect(find.text('Most practised'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Balanced-State Practice, 14 times'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Silent sitting, 9 times'), findsOneWidget);
      expect(
        find.text('Most often in the early morning, before 7 AM.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(w.tracking.statsCalls.last, PracticeStatsRange.month);
      expect(find.text('Minutes per week'), findsOneWidget);
      expect(find.text('9 h'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Week of November 30, 110 minutes'),
        findsOneWidget,
      );

      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(w.tracking.statsCalls.last, PracticeStatsRange.year);
      expect(find.text('Minutes per month'), findsOneWidget);
      expect(find.bySemanticsLabel('January, 25 minutes'), findsOneWidget);
      expect(find.bySemanticsLabel('December, 300 minutes'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('fits 320×568 at text scale 1.6 in every range', (
      tester,
    ) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/stats', textScale: 1.6));
      await tester.pumpAndSettle();
      for (final label in ['Month', 'Year']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await _scrollThrough(tester);
    });
  });

  group('Reminders (6.16)', () {
    testWidgets('add schedules each day in its own id range only', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/reminders'));
      await tester.pumpAndSettle();

      expect(find.textContaining('No reminders yet'), findsOneWidget);
      // Never asked yet: the banner offers to turn notifications on.
      expect(find.text('Turn them on'), findsOneWidget);

      await tester.tap(find.text('Add a reminder'));
      await tester.pumpAndSettle();
      expect(find.text('New reminder'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Morning practice');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // The save asked for notifications (an explicit tap).
      expect(w.permission.requests, 1);
      expect(find.text('Turn them on'), findsNothing);
      expect(w.store.saved, hasLength(1));
      expect(w.notifications.scheduled.keys, hasLength(7));
      expect(w.notifications.scheduled.keys.every(_inReminderRange), isTrue);
      expect(w.notifications.cancelled.every(_inReminderRange), isTrue);
      // Never the alarm's 7100–7108 or the timer's 7200–7209.
      expect(w.notifications.cancelled, isNot(contains(7100)));
      expect(w.notifications.cancelled, isNot(contains(7200)));
      // The first Friday ring is 6:00 next week (it is 9:00 now).
      expect(
        w.notifications.scheduled[practiceReminderId(0, DateTime.friday)],
        DateTime(2026, 12, 11, 6),
      );
      expect(find.text('Morning practice'), findsOneWidget);
      expect(find.text('Every day'), findsNothing);
    });

    testWidgets('edit days, switch off, then delete', (tester) async {
      _phone(tester);
      final w = _World()
        ..permission = FakePermission(NotificationPermissionStatus.authorized)
        ..store.saved = [
          const PracticeReminder(
            slot: 0,
            hour: 21,
            minute: 30,
            days: {1, 3, 5},
            label: 'Evening sitting',
          ),
        ];
      await tester.pumpWidget(w.app(start: '/practice/reminders'));
      await tester.pumpAndSettle();
      expect(find.text('Evening sitting'), findsOneWidget);
      expect(find.text('Turn them on'), findsNothing);

      await tester.tap(find.text('Evening sitting'));
      await tester.pumpAndSettle();
      expect(find.text('Edit reminder'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Saturday'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(w.store.saved.single.days, {1, 3, 5, 6});
      expect(w.notifications.scheduled.keys.toSet(), {
        practiceReminderId(0, 1),
        practiceReminderId(0, 3),
        practiceReminderId(0, 5),
        practiceReminderId(0, 6),
      });

      // Off: saved, nothing scheduled.
      await tester.tap(find.byType(JcfSwitch));
      await tester.pumpAndSettle();
      expect(w.store.saved.single.enabled, isFalse);
      expect(w.notifications.scheduled, isEmpty);

      await tester.tap(find.text('Evening sitting'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(w.store.saved, isEmpty);
      expect(find.textContaining('No reminders yet'), findsOneWidget);
      expect(w.notifications.cancelled.every(_inReminderRange), isTrue);
    });

    testWidgets('permission denied for good: banner opens settings', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()
        ..permission = FakePermission(
          NotificationPermissionStatus.permanentlyDenied,
        );
      await tester.pumpWidget(w.app(start: '/practice/reminders'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Notifications are off for this app. Turn them on to receive '
          'reminders.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(w.permission.settings, 1);
      expect(w.permission.requests, 0);

      // A reminder is still saved (and scheduled for when they allow it).
      await tester.tap(find.text('Add a reminder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(w.store.saved, hasLength(1));
      expect(w.permission.requests, 0);
      expect(find.text('Open settings'), findsOneWidget);
    });

    testWidgets('a reminder tap opens the Practice tab', (tester) async {
      expect(routeForNotificationPayload(practiceReminderPayload), '/practice');
      expect(routeForNotificationPayload('wake-alarm'), isNull);
      expect(routeForNotificationPayload('practice-timer'), isNull);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World()
        ..store.saved = [
          const PracticeReminder(slot: 0, label: 'Morning practice'),
          const PracticeReminder(slot: 1, hour: 21, days: {6, 7}),
        ];
      await tester.pumpWidget(
        w.app(start: '/practice/reminders', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
      await tester.scrollUntilVisible(
        find.text('Morning practice'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Morning practice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('History (6.17)', () {
    testWidgets('grouped by month with totals; kind filter', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/history'));
      await tester.pumpAndSettle();

      expect(find.text('DECEMBER 2026'), findsOneWidget);
      expect(find.text('NOVEMBER 2026'), findsOneWidget);
      expect(find.text('3 days · 1 h 15 min'), findsOneWidget);
      expect(find.text('27 days · 9 h'), findsOneWidget);
      expect(find.textContaining('20 min · Calm'), findsOneWidget);
      expect(find.text('Walking practice'), findsOneWidget);

      await tester.tap(find.text('Timer').first);
      await tester.pumpAndSettle();
      expect(w.tracking.historyCalls.last.$1, PracticeLogKind.timer);
      expect(find.text('Silent sitting'), findsOneWidget);
      expect(find.text('Walking practice'), findsNothing);
      expect(find.text('NOVEMBER 2026'), findsNothing);
    });

    testWidgets('edit mood and note', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/history'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Walking practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Steady'));
      await tester.enterText(find.byType(TextField), 'Slow and steady.');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(w.practice.updates, [
        ('13', PracticeMood.steady, 'Slow and steady.'),
      ]);
      expect(find.textContaining('30 min · Steady'), findsOneWidget);
    });

    testWidgets('delete asks, can be undone, else is sent', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/practice/history'));
      await tester.pumpAndSettle();

      Future<void> deleteWalking() async {
        await tester.tap(find.text('Walking practice'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.text('Delete this session?'), findsOneWidget);
        await tester.tap(find.text('Delete').last);
        await tester.pumpAndSettle();
      }

      // Keep: nothing happens.
      await tester.tap(find.text('Walking practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Save'))).pop();
      await tester.pumpAndSettle();

      // Undo brings it back and sends nothing.
      await deleteWalking();
      expect(find.text('Walking practice'), findsNothing);
      expect(find.text('Session deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Walking practice'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(w.practice.deletes, isEmpty);

      // Without Undo the delete is sent when the window closes.
      await deleteWalking();
      expect(find.text('Walking practice'), findsNothing);
      expect(find.text('Session deleted'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 2));
      }
      await tester.pumpAndSettle();
      expect(find.text('Session deleted'), findsNothing);
      expect(w.practice.deletes, ['13']);
      expect(find.text('Walking practice'), findsNothing);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/practice/history', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
      await tester.scrollUntilVisible(
        find.text('Walking practice'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Walking practice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Tracking models', () {
    test('heat levels by minutes', () {
      expect(heatLevel(0), 0);
      expect(heatLevel(5), 1);
      expect(heatLevel(15), 2);
      expect(heatLevel(30), 3);
    });

    test('streak always lists the four milestones (D-166)', () {
      final streak = PracticeStreak.fromJson({
        'current': 9,
        'longest': 9,
        'total_days': 12,
        'milestones': [
          {'days': 7, 'reached': true, 'reached_on': '2026-12-02', 'to_go': 0},
        ],
      });
      expect(streak.milestones.map((m) => m.days), [7, 21, 40, 108]);
      expect(streak.milestones.first.reachedOn, DateTime(2026, 12, 2));
      expect(streak.milestones[1].toGo, 12);
      expect(streak.broken, isFalse);
    });

    test('reminder ids stay in 7300–7399', () {
      for (var slot = 0; slot < practiceReminderMax; slot++) {
        for (var day = 1; day <= 7; day++) {
          expect(_inReminderRange(practiceReminderId(slot, day)), isTrue);
        }
      }
    });

    test('history page reads months and mood', () {
      final page = PracticeHistoryPage.fromJson({
        'results': [
          {
            'id': 4,
            'kind': 'timer',
            'date': '2026-12-03',
            'minutes': 15,
            'mood': 'calm',
            'note': 'x',
            'started_at': '2026-12-03T21:40:00Z',
          },
        ],
        'page': 1,
        'has_next': true,
        'months': {
          '2026-12': {'days': 1, 'minutes': 15, 'sessions': 1},
        },
      });
      expect(page.results.single.kind, PracticeLogKind.timer);
      expect(page.results.single.mood, PracticeMood.calm);
      expect(page.hasNext, isTrue);
      expect(page.months['2026-12']!.minutes, 15);
    });
  });
}
