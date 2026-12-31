import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/practice/practice_repository.dart';
import 'package:jcf_mobile/features/practice/practice_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000000',
  isMember: true,
  isStudent: true,
);

const _free = Practice(
  id: '1',
  title: 'Morning Stillness',
  description: 'Settle into the morning.',
  category: 'morning',
  minutes: 10,
  audience: 'public',
  isFree: true,
);
const _members = Practice(
  id: '2',
  title: 'Body Awareness Scan',
  description: '',
  category: 'general',
  minutes: 15,
  audience: 'members',
);
const _student = Practice(
  id: '3',
  title: 'InnerSpace Level 2 Sitting',
  description: '',
  category: 'general',
  minutes: 25,
  audience: 'students',
);
const _extra = Practice(
  id: '4',
  title: 'Evening Reflection',
  description: '',
  category: 'reflection',
  minutes: 12,
  audience: 'members',
);
const _fifth = Practice(
  id: '5',
  title: 'Breath Counting',
  description: '',
  category: 'breathing',
  minutes: 8,
  audience: 'signed_in',
);

PracticeSummary _summary({bool doneToday = false, int failSafeGoal = 7}) {
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  const done = [true, true, false, true, true, true, false];
  return PracticeSummary(
    streakDays: 7,
    week: [
      for (var i = 0; i < 7; i++)
        WeekDay(
          date: DateTime(monday.year, monday.month, monday.day + i),
          count: done[i] ? 1 : 0,
          done: done[i],
        ),
    ],
    weekTotal: 5,
    weekDaysDone: 5,
    weeklyGoal: failSafeGoal,
    goalPercent: 71,
    doneToday: doneToday,
    todaysPractice: const Practice(
      id: '9',
      title: 'Balanced-State Practice',
      description: '',
      category: 'general',
      minutes: 20,
      audience: 'members',
    ),
    practices: const [_free, _members, _student, _extra, _fifth],
  );
}

Widget _harness({
  Member? member = _member,
  Future<PracticeSummary?> Function()? summary,
  List<Practice> library = const [_free, _members, _student, _extra, _fifth],
  String start = '/practice',
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/practice',
        builder: (_, _) => const PracticeScreen(),
        routes: [
          GoRoute(
            path: 'library',
            builder: (_, _) => const PracticeLibraryScreen(),
          ),
        ],
      ),
      GoRoute(path: '/login', builder: (_, _) => const Text('route:/login')),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      practiceSummaryProvider.overrideWith(
        (ref) => summary == null ? Future.value(_summary()) : summary(),
      ),
      practiceListProvider.overrideWith((ref) async => library),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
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

void main() {
  group('Practice tab (4.9)', () {
    testWidgets('a member sees the title, one progress card and the week', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      expect(find.text('Practice'), findsOneWidget);
      expect(find.text('Continue Practice'), findsNothing);
      expect(find.byType(PracticeProgressCard), findsOneWidget);
      expect(find.text('5/7'), findsOneWidget);
      expect(find.text('this week'), findsOneWidget);
      expect(find.text('7-day streak'), findsOneWidget);
      // Five practised days carry a tick.
      expect(
        find.descendant(
          of: find.byType(PracticeProgressCard),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsNWidgets(5),
      );
      expect(
        find.bySemanticsLabel('5 of 7 days practised this week'),
        findsOneWidget,
      );
      // The old sections are gone.
      expect(find.text('This Week'), findsNothing);
      expect(find.text('Your Progress'), findsNothing);
      expect(find.text('Weekly Goal'), findsNothing);
      semantics.dispose();
    });

    testWidgets("today's practice is the dark card with Begin", (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();
      expect(find.byType(TodaysPracticeCard), findsOneWidget);
      expect(find.text("TODAY'S PRACTICE"), findsOneWidget);
      expect(find.text('Balanced-State Practice'), findsOneWidget);
      // An old "general" category reads as Meditation (D-162).
      expect(find.text('20 min · Meditation'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Begin Balanced-State Practice'),
        findsOneWidget,
      );
      // The old mark-done sheet is gone: sessions log themselves.
      expect(find.text('Mark as done'), findsNothing);
      semantics.dispose();
    });

    testWidgets('once logged, the card says done for today', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(summary: () async => _summary(doneToday: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Done for today'), findsOneWidget);
      expect(find.text('Start'), findsNothing);
    });

    testWidgets('the tab offers practices for you', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();
      expect(find.text('For you'), findsOneWidget);
      expect(find.byType(PracticeForYouRow), findsOneWidget);
      expect(find.text('Morning Stillness'), findsOneWidget);
      expect(find.text('Breath Counting'), findsOneWidget);
    });

    testWidgets('the library shows access badges and meta', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(start: '/practice/library'));
      await tester.pumpAndSettle();
      expect(find.text('Morning Stillness'), findsOneWidget);
      expect(find.text('Meditation · 10 min'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Members'), findsWidgets);
      // Open to anyone signed in: not labelled as members-only.
      expect(find.text('Signed in'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Meditation · 25 min'), findsOneWidget);
      expect(find.text('Breath · 8 min'), findsOneWidget);
    });

    testWidgets('See All opens the full library', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();
      await tester.tap(find.text('See All'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeLibraryScreen), findsOneWidget);
      expect(find.byType(PracticeRow), findsNWidgets(5));
      expect(find.text('Breath Counting'), findsOneWidget);
    });

    testWidgets('a failed summary offers a retry, not a raw button', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(summary: () => Future.error(Exception('offline'))),
      );
      await tester.pumpAndSettle();
      expect(find.text("We couldn't load your practice"), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a guest sees the library and the sign-in banner', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_harness(member: null, library: const [_free]));
      await tester.pumpAndSettle();
      expect(find.text('Practice'), findsOneWidget);
      expect(find.byType(PracticeProgressCard), findsNothing);
      expect(find.text('Morning Stillness'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(_harness(textScale: 1.6));
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });

    testWidgets('the library fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        _harness(start: '/practice/library', textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });

  group('Practice model', () {
    test('reads the access fields the library badges need', () {
      final practice = Practice.fromJson({
        'id': 1,
        'title': 'Morning Stillness',
        'minutes': 10,
        'audience': 'students',
        'is_free': false,
        'image_url': 'https://cdn.example.com/p.jpg',
      });
      expect(practice.access, PracticeAccess.student);
      expect(practice.imageUrl, 'https://cdn.example.com/p.jpg');
      expect(
        Practice.fromJson({
          'id': 2,
          'title': 'Free',
          'audience': 'public',
        }).access,
        PracticeAccess.free,
      );
      // An older server without the fields reads as members-only.
      expect(
        Practice.fromJson({'id': 3, 'title': 'Old'}).access,
        PracticeAccess.members,
      );
    });
  });
}
