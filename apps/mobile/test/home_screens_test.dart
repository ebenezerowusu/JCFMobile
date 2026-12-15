import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/activities/home_feed.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/engagement/engagement_repository.dart';
import 'package:jcf_mobile/features/home/home_screen.dart';
import 'package:jcf_mobile/features/home/member_home_screen.dart';
import 'package:jcf_mobile/features/home/student_home_repository.dart';
import 'package:jcf_mobile/features/home/student_home_screen.dart';
import 'package:jcf_mobile/features/inspiration/inspiration_repository.dart';
import 'package:jcf_mobile/features/lessons/lessons_repository.dart';
import 'package:jcf_mobile/features/more/quick_actions_screen.dart';
import 'package:jcf_mobile/features/practice/practice_repository.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// --- fakes -----------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

Member person({
  bool isMember = true,
  bool isStudent = false,
  String name = 'Ama Mensah',
  String? centre = 'Accra Centre',
}) => Member(
  id: '1',
  fullName: name,
  email: 'ama@example.com',
  phone: '+233200000000',
  isMember: isMember,
  isStudent: isStudent,
  centre: centre,
);

final _inspiration = Inspiration(
  id: 3,
  date: DateTime(2026, 12, 3),
  quote: 'A calmer mind creates a kinder world.',
  author: 'Dr. Baffour Jan',
  reflection: '',
);

const _teaching = Teaching(
  id: 9,
  slug: 'a-more-conscious-tomorrow',
  topic: 'A More Conscious Tomorrow',
  author: 'Jan Cosmic Foundation',
  format: 'lecture',
  language: 'en',
  tier: 'general',
  mediaKind: 'video',
  isLocked: false,
  durationSeconds: 1476,
);

ActivityItem _activity({bool liveSoon = true}) => ActivityItem(
  kind: 'live',
  title: 'Community Sitting',
  description: 'Live online with the JCF community',
  startsAt: DateTime.now().add(const Duration(days: 2)),
  allDay: false,
  venue: '',
  audience: 'members',
  liveSoon: liveSoon,
  reminderSet: false,
  durationMinutes: 60,
  activityId: 4,
);

const _learning = ContinueLearning(
  activeSeries: 1,
  lessonsCompleted: 3,
  series: [
    SeriesProgress(
      slug: 'understanding-the-mind',
      title: 'Understanding the Mind',
      author: '',
      percent: 42,
      lessonsTotal: 10,
      currentLesson: 4,
      resumeSlug: 'lesson-4',
    ),
  ],
  recentlyViewed: [],
);

const _announcement = Announcement(
  id: 1,
  title: 'December Gathering',
  body: 'An online gathering to reflect and give thanks',
  audience: 'members',
);

StudentHomePayload _studentPayload() => StudentHomePayload(
  summary: const StudentSummary(
    preferredName: 'Kwame',
    firstName: 'Kwame',
    studentStatus: 'active',
  ),
  activeEnrolments: const [],
  assignedPractices: const [],
  progress: const ProgressSummary(
    programPercentage: 0,
    completedLessons: 0,
    totalLessons: 0,
    completedPractices: 0,
    requiredPractices: 0,
    currentStreak: 0,
  ),
  inspirations: const [],
  updates: const [],
  quickActions: const [],
  unreadNotificationCount: 3,
  fetchedAt: DateTime(2026, 12, 3),
);

// --- harness -----------------------------------------------------------------

Widget harness({
  Member? member,
  String start = '/',
  Widget? screen,
  ContinueLearning? learning = _learning,
  List<ActivityItem>? activities,
  List<Announcement> announcements = const [_announcement],
  int unread = 2,
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen ?? const HomeScreen()),
      for (final path in [
        '/search',
        '/notifications',
        '/login',
        '/activities',
        '/lessons',
        '/practice',
        '/programs',
        '/appointments',
        '/consultations',
        '/guidance',
        '/groups/mine',
        '/volunteer',
        '/testimonies',
        '/give',
        '/shop',
        '/learning',
        '/announcements',
        '/profile',
        '/profile/card',
        '/profile/activity',
        '/settings',
        '/inspirations/:id',
        '/lessons/:slug',
        '/programs/:slug',
      ])
        GoRoute(
          path: path,
          builder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
        ),
    ],
  );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      lessonsListProvider.overrideWith(
        (ref) async => const Paginated(count: 1, results: [_teaching]),
      ),
      inspirationRecentProvider.overrideWith((ref) async => [_inspiration]),
      upcomingActivitiesProvider.overrideWith(
        (ref) async => activities ?? [_activity()],
      ),
      announcementsProvider.overrideWith(
        (ref) async =>
            Paginated(count: announcements.length, results: announcements),
      ),
      continueLearningProvider.overrideWith((ref) async => learning),
      unreadNotificationCountProvider.overrideWith((ref) async => unread),
      practiceSummaryProvider.overrideWith((ref) async => null),
      studentHomeProvider.overrideWith((ref) async => _studentPayload()),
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

void usePhone(WidgetTester tester, {double width = 390, double height = 1800}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Scrolls the screen's main list end to end, so every section is laid
/// out at least once, and fails on the first layout error.
Future<void> expectNoOverflowWhileScrolling(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 12; i++) {
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('home tier', () {
    test('mirrors tiers.py: guest, member, student', () {
      expect(homeTierOf(null), HomeTier.guest);
      expect(homeTierOf(person()), HomeTier.member);
      expect(homeTierOf(person(isStudent: true)), HomeTier.student);
      // is_student opens the student home on its own, without is_member.
      expect(
        homeTierOf(person(isMember: false, isStudent: true)),
        HomeTier.student,
      );
      // Signed in with neither flag is still a signed-in person.
      expect(homeTierOf(person(isMember: false)), HomeTier.member);
    });

    testWidgets('a guest gets the guest home', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      expect(find.byType(GuestHome), findsOneWidget);
      expect(find.byType(MemberHomeBody), findsNothing);
      expect(find.byType(StudentHomeBody), findsNothing);
    });

    testWidgets('a member gets the member home', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      expect(find.byType(MemberHomeBody), findsOneWidget);
      expect(find.byType(GuestHome), findsNothing);
      expect(find.byType(StudentHomeBody), findsNothing);
    });

    testWidgets('a student gets the student home', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person(isStudent: true)));
      await tester.pumpAndSettle();
      expect(find.byType(StudentHomeBody), findsOneWidget);
      expect(find.byType(MemberHomeBody), findsNothing);
      expect(find.text('Kwame'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.byTooltip('Notifications, 3 unread'), findsOneWidget);
    });
  });

  group('guest home (4.1)', () {
    testWidgets('renders the design sections', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      expect(find.text('JAN COSMIC'), findsOneWidget);
      expect(find.text('FOUNDATION'), findsOneWidget);
      // The old tagline under the wordmark is gone.
      expect(find.text('Awareness for a Better Tomorrow'), findsNothing);
      expect(find.text('DAILY INSPIRATION'), findsOneWidget);
      expect(find.textContaining('A calmer mind'), findsOneWidget);
      expect(find.text('Read Reflection'), findsOneWidget);
      expect(find.text('Begin your journey'), findsOneWidget);
      expect(find.text('Watch a teaching'), findsOneWidget);
      expect(find.text('Try a practice'), findsOneWidget);
      expect(find.text('Find a programme'), findsOneWidget);
      expect(find.text('Insights for a brighter tomorrow'), findsOneWidget);
      expect(find.text('Live & upcoming'), findsOneWidget);
      expect(find.text('Community Sitting'), findsOneWidget);
      expect(find.text('Starting soon'), findsOneWidget);
      expect(find.text('Latest public teachings'), findsOneWidget);
      expect(find.text('A More Conscious Tomorrow'), findsOneWidget);
      expect(find.text('24:36'), findsOneWidget);
      expect(find.text('Video · Jan Cosmic Foundation'), findsOneWidget);
      // "Begin your journey" and the two feeds each have See All.
      expect(find.text('See All'), findsNWidgets(3));
    });

    testWidgets('shows the floating sign-in bar', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      expect(find.text('Member or student?'), findsOneWidget);
      expect(
        find.text('Sign in for practices, programmes and more.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('route:/login'), findsOneWidget);
    });

    testWidgets('signed-in homes have no sign-in bar', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      expect(find.text('Member or student?'), findsNothing);
    });

    testWidgets('the bell asks a guest to sign in', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Notifications — sign in to see yours'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see your notifications'), findsOneWidget);
      expect(find.text('route:/notifications'), findsNothing);
    });

    testWidgets('no overflow at 320×568 with large text', (tester) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(harness(textScale: 1.6));
      await tester.pumpAndSettle();
      await expectNoOverflowWhileScrolling(tester);
    });
  });

  group('member home (4.2)', () {
    testWidgets('renders every section', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      expect(find.text('Member'), findsOneWidget);
      expect(find.byTooltip('Notifications, 2 unread'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.textContaining(', Ama'), findsOneWidget);
      expect(
        find.text('A more conscious you creates a brighter tomorrow.'),
        findsOneWidget,
      );
      expect(find.textContaining('A calmer mind'), findsOneWidget);
      expect(find.text('CONTINUE LEARNING'), findsOneWidget);
      expect(find.text('Understanding the Mind'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('UPCOMING'), findsOneWidget);
      expect(find.text('Community Sitting'), findsOneWidget);
      expect(find.textContaining('Online · Members'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
      expect(find.text('My Card'), findsOneWidget);
      expect(find.text('Consultation'), findsOneWidget);
      expect(find.text('Give'), findsOneWidget);
      expect(find.text('My groups'), findsOneWidget);
      expect(find.text('December Gathering'), findsOneWidget);
    });

    testWidgets('the Consultation shortcut opens consultations', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Consultation'));
      await tester.tap(find.text('Consultation'));
      await tester.pumpAndSettle();
      expect(find.text('route:/consultations'), findsOneWidget);
    });

    testWidgets('the My groups shortcut opens my groups', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('My groups'));
      await tester.tap(find.text('My groups'));
      await tester.pumpAndSettle();
      expect(find.text('route:/groups/mine'), findsOneWidget);
      expect(find.text('Coming soon'), findsNothing);
    });

    testWidgets('Resume opens the lesson', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(find.text('route:/lessons/lesson-4'), findsOneWidget);
    });

    testWidgets('empty states are explained, not zeroed', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        harness(
          member: person(),
          learning: null,
          activities: const [],
          announcements: const [],
          unread: 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nothing in progress yet'), findsOneWidget);
      expect(find.text('Browse courses'), findsOneWidget);
      expect(find.text('Nothing scheduled yet'), findsOneWidget);
      expect(find.text('Browse activities'), findsOneWidget);
      expect(find.text('0%'), findsNothing);
      expect(find.text('December Gathering'), findsNothing);
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a member with no name is welcomed without one', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(member: person(name: '')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('no overflow at 320×568 with large text', (tester) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(harness(member: person(), textScale: 1.6));
      await tester.pumpAndSettle();
      await expectNoOverflowWhileScrolling(tester);
    });

    testWidgets('no overflow at 320×568 with large text when empty', (
      tester,
    ) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        harness(
          member: person(),
          learning: null,
          activities: const [],
          announcements: const [],
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      await expectNoOverflowWhileScrolling(tester);
    });

    testWidgets('lays out right-to-left', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: harness(member: person()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('More (3 / 4.11)', () {
    Widget more({Member? member, double textScale = 1}) => harness(
      member: member,
      screen: const QuickActionsScreen(),
      textScale: textScale,
    );

    testWidgets('shows the three groups and their tiles', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      expect(find.text('More'), findsOneWidget);
      expect(find.text('Everything you need, close at hand.'), findsOneWidget);
      expect(find.text('ME'), findsOneWidget);
      expect(find.text('CONNECT'), findsOneWidget);
      expect(find.text('GIVE & SHOP'), findsOneWidget);
      for (final label in [
        'Membership card', 'My activity', 'Settings', 'Consultations',
        'Guidance', 'Find a centre', 'My groups', 'Volunteer', 'Testimonies',
        'Give', 'Monthly partner', 'JCF Organic',
        // Kept reachable although the design leaves them out.
        'My registrations', 'Downloads',
        // Certificates (6.19), signed in.
        'Certificates',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('a member sees their profile card', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      expect(find.text('AM'), findsOneWidget);
      expect(find.text('Ama Mensah'), findsOneWidget);
      expect(find.text('Member'), findsOneWidget);
      expect(find.text('Accra Centre'), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('route:/profile'), findsOneWidget);
    });

    testWidgets('a student is named as one', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person(isStudent: true)));
      await tester.pumpAndSettle();
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Member'), findsNothing);
    });

    testWidgets('a guest gets a sign-in card instead', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more());
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsNothing);
      expect(find.text('Certificates'), findsNothing);
      expect(find.text('Member or student?'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('a tile without a screen opens Coming soon', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find a centre'));
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsOneWidget);
    });

    testWidgets('JCF Organic opens the shop (19.1)', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('JCF Organic'));
      await tester.pumpAndSettle();
      expect(find.text('route:/shop'), findsOneWidget);
      expect(find.text('Coming soon'), findsNothing);
    });

    testWidgets('Consultations opens the consultations home', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Consultations'));
      await tester.pumpAndSettle();
      expect(find.text('route:/consultations'), findsOneWidget);
    });

    testWidgets('Guidance opens the guidance home, not Coming soon', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(more(member: person()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guidance'));
      await tester.pumpAndSettle();
      expect(find.text('route:/guidance'), findsOneWidget);
      expect(find.text('Coming soon'), findsNothing);
    });

    for (final (label, route) in [
      ('My groups', '/groups/mine'),
      ('Volunteer', '/volunteer'),
      ('Testimonies', '/testimonies'),
      // Design 20: the card and My activity (replacing D-105's stand-in).
      ('Membership card', '/profile/card'),
      ('My activity', '/profile/activity'),
    ]) {
      testWidgets('$label opens its screen, not Coming soon', (tester) async {
        usePhone(tester);
        await tester.pumpWidget(more(member: person()));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text('route:$route'), findsOneWidget);
        expect(find.text('Coming soon'), findsNothing);
      });
    }

    testWidgets('no overflow at 320×568 with large text', (tester) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(more(member: person(), textScale: 1.6));
      await tester.pumpAndSettle();
      await expectNoOverflowWhileScrolling(tester);
    });

    testWidgets('no overflow for a guest at 320×568 with large text', (
      tester,
    ) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(more(textScale: 1.6));
      await tester.pumpAndSettle();
      await expectNoOverflowWhileScrolling(tester);
    });
  });
}
