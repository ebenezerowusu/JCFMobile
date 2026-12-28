import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/core/relative_time.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/engagement/announcement_detail_screen.dart';
import 'package:jcf_mobile/features/engagement/announcements_screen.dart';
import 'package:jcf_mobile/features/engagement/engagement_repository.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

Member _person({bool isStudent = false, String? centre = 'Accra Centre'}) =>
    Member(
      id: '1',
      fullName: 'Ama Mensah',
      email: 'ama@example.com',
      phone: '+233200000000',
      isMember: true,
      isStudent: isStudent,
      centre: centre,
    );

String _ago(Duration d) => DateTime.now().subtract(d).toUtc().toIso8601String();

List<Announcement> _items() => [
  Announcement(
    id: '0190a000-0000-7000-8000-000000000001',
    title: '2027 Annual Retreat — registration opens 15 January',
    body: 'Registration will happen in the app for the first time.',
    summary: 'Here is what to prepare.',
    audience: 'public',
    pinned: true,
    isRead: false,
    createdAt: _ago(const Duration(days: 3)),
  ),
  Announcement(
    id: '0190a000-0000-7000-8000-000000000002',
    title: 'December Gathering — online',
    body: 'Join us on Saturday 20 December.',
    audience: 'members',
    isRead: false,
    createdAt: _ago(const Duration(minutes: 1)),
  ),
  Announcement(
    id: '0190a000-0000-7000-8000-000000000003',
    title: 'Centre closed on 25 December',
    body: 'Sunday sittings resume on 28 December.',
    summary: 'Sunday sittings resume on 28 December at the usual time.',
    audience: 'members',
    centreName: 'Accra Centre',
    isRead: true,
    createdAt: _ago(const Duration(days: 30)),
  ),
];

class FakeEngagementRepository extends EngagementRepository {
  FakeEngagementRepository({this.fail = false, List<Announcement>? items})
    : items = items ?? _items(),
      super(Dio());

  final bool fail;
  List<Announcement> items;
  final List<String?> audiences = [];
  final List<int> pages = [];
  int markAllCalls = 0;
  final List<String> readIds = [];

  @override
  Future<Paginated<Announcement>> announcements({
    String? audience,
    int page = 1,
  }) async {
    audiences.add(audience);
    pages.add(page);
    if (fail) throw Exception('offline');
    final rows = switch (audience) {
      'everyone' => items.where(
        (a) => a.audience == 'public' && a.centreName.isEmpty,
      ),
      'members' => items.where(
        (a) => a.audience == 'members' && a.centreName.isEmpty,
      ),
      'centre' => items.where((a) => a.centreName.isNotEmpty),
      _ => items,
    }.toList();
    return Paginated(count: rows.length, results: rows);
  }

  @override
  Future<void> markAllAnnouncementsRead() async {
    markAllCalls++;
  }

  @override
  Future<void> markAnnouncementRead(String id) async {
    readIds.add(id);
  }
}

Widget _harness(
  FakeEngagementRepository repository, {
  Member? member,
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: '/announcements',
    routes: [
      GoRoute(
        path: '/announcements',
        builder: (_, _) => const AnnouncementsScreen(),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Text('route:/home')),
      GoRoute(
        path: '/announcements/:id',
        builder: (_, state) => AnnouncementDetailScreen(
          id: state.pathParameters['id']!,
          initial: state.extra as Announcement?,
        ),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      engagementRepositoryProvider.overrideWithValue(repository),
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

void _phone(WidgetTester tester, {double width = 390, double height = 1400}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<AppLocalizations> _strings(String locale) =>
    AppLocalizations.delegate.load(Locale(locale));

void main() {
  setUpAll(() => initializeDateFormatting());

  group('relative time', () {
    final now = DateTime(2026, 12, 3, 15, 0); // a Thursday

    test('minutes and hours today', () async {
      final t = await _strings('en');
      expect(relativeTime(t, 'en', now, now: now), 'Just now');
      expect(
        relativeTime(
          t,
          'en',
          now.subtract(const Duration(minutes: 12)),
          now: now,
        ),
        '12 min ago',
      );
      expect(
        relativeTime(t, 'en', DateTime(2026, 12, 3, 13, 0), now: now),
        '2 h ago',
      );
    });

    test('yesterday by the calendar, then weekdays, then dates', () async {
      final t = await _strings('en');
      expect(
        relativeTime(t, 'en', DateTime(2026, 12, 2, 23, 0), now: now),
        'Yesterday',
      );
      expect(
        relativeTime(t, 'en', DateTime(2026, 11, 30, 9, 0), now: now),
        'Mon',
      );
      expect(
        relativeTime(t, 'en', DateTime(2026, 11, 20, 9, 0), now: now),
        'Nov 20',
      );
      expect(
        relativeTime(t, 'en', DateTime(2025, 11, 20, 9, 0), now: now),
        'Nov 20, 2025',
      );
    });

    test('is translated', () async {
      final fr = await _strings('fr');
      expect(
        relativeTime(fr, 'fr', DateTime(2026, 12, 3, 13, 0), now: now),
        'Il y a 2 h',
      );
      expect(
        relativeTime(fr, 'fr', DateTime(2026, 12, 2, 9, 0), now: now),
        'Hier',
      );
      expect(
        relativeTime(fr, 'fr', DateTime(2026, 11, 30, 9, 0), now: now),
        'lun.',
      );
      final de = await _strings('de');
      expect(
        relativeTime(de, 'de', DateTime(2026, 12, 3, 14, 50), now: now),
        'Vor 10 Min.',
      );
    });
  });

  group('Announcements (4.10)', () {
    testWidgets('renders the design: pinned card, dots, badges, times', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(FakeEngagementRepository(), member: _person()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Announcements'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      // The pinned item is the dark card.
      expect(find.byType(PinnedAnnouncementCard), findsOneWidget);
      expect(find.text('PINNED · FROM JCF'), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_rounded), findsOneWidget);
      expect(find.text('Here is what to prepare.'), findsOneWidget);
      // Badge, time, title and summary on each item.
      expect(find.byType(AnnouncementTile), findsNWidgets(2));
      expect(find.text('Members'), findsWidgets);
      expect(find.text('Accra Centre'), findsOneWidget);
      expect(find.text('1 min ago'), findsOneWidget);
      expect(
        find.text('Sunday sittings resume on 28 December at the usual time.'),
        findsOneWidget,
      );
      // Two unread (the pinned one and the gathering); the centre one is read.
      expect(find.byKey(const ValueKey('unread-dot')), findsNWidgets(2));
      // The old "Today" / "d MMM" labels and FilledButton error are gone.
      expect(find.text('Today'), findsNothing);
    });

    testWidgets('Mark all read clears every dot', (tester) async {
      _phone(tester);
      final repository = FakeEngagementRepository();
      await tester.pumpWidget(_harness(repository, member: _person()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(repository.markAllCalls, 1);
      expect(find.byKey(const ValueKey('unread-dot')), findsNothing);
      expect(find.text('All announcements marked as read'), findsOneWidget);
      // Nothing left unread, so the action goes away.
      expect(find.text('Mark all read'), findsNothing);
    });

    testWidgets('a guest has no Mark all read', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeEngagementRepository()));
      await tester.pumpAndSettle();
      expect(find.text('Mark all read'), findsNothing);
    });

    testWidgets('chips filter on the server', (tester) async {
      _phone(tester);
      final repository = FakeEngagementRepository();
      await tester.pumpWidget(_harness(repository, member: _person()));
      await tester.pumpAndSettle();

      for (final label in ['All', 'Everyone', 'Members', 'Centre']) {
        expect(find.widgetWithText(InkWell, label), findsWidgets);
      }
      // Students only for a student.
      expect(find.text('Students'), findsNothing);
      expect(find.text('General'), findsNothing);

      // The chip row scrolls sideways on a narrow screen.
      await tester.ensureVisible(find.text('Centre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Centre'));
      await tester.pumpAndSettle();
      expect(repository.audiences.last, 'centre');
      expect(find.text('Centre closed on 25 December'), findsOneWidget);
      expect(find.text('December Gathering — online'), findsNothing);

      await tester.ensureVisible(find.text('Everyone'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Everyone'));
      await tester.pumpAndSettle();
      expect(repository.audiences.last, 'everyone');
      expect(find.byType(PinnedAnnouncementCard), findsOneWidget);
      expect(find.byType(AnnouncementTile), findsNothing);
    });

    testWidgets('a student gets a Students chip; no centre, no Centre chip', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          FakeEngagementRepository(),
          member: _person(isStudent: true, centre: null),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Students'), findsOneWidget);
      expect(find.text('Centre'), findsNothing);
    });

    testWidgets('opening an item clears its dot and shows the body', (
      tester,
    ) async {
      _phone(tester);
      final repository = FakeEngagementRepository();
      await tester.pumpWidget(_harness(repository, member: _person()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('December Gathering — online'));
      await tester.pumpAndSettle();
      expect(repository.readIds, ['0190a000-0000-7000-8000-000000000002']);
      expect(find.text('Join us on Saturday 20 December.'), findsWidgets);
    });

    testWidgets('a failed load shows a proper error state', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(FakeEngagementRepository(fail: true), member: _person()),
      );
      await tester.pumpAndSettle();
      expect(find.text("We couldn't load announcements"), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('an empty filter says so', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(FakeEngagementRepository(items: []), member: _person()),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('No announcements yet. Check back soon.'),
        findsOneWidget,
      );
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        _harness(
          FakeEngagementRepository(),
          member: _person(isStudent: true),
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final list = find.byType(Scrollable).last;
      for (var i = 0; i < 6; i++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Announcement model', () {
    test('reads the summary and centre, falling back to the body', () {
      final a = Announcement.fromJson({
        'id': '0190a000-0000-7000-8000-000000000001',
        'title': 'T',
        'body': 'Body',
        'summary': 'Short',
        'centre_name': 'Accra Centre',
      });
      expect(a.listSummary, 'Short');
      expect(a.centreName, 'Accra Centre');
      expect(
        Announcement.fromJson({
          'id': '0190a000-0000-7000-8000-000000000002',
          'title': 'T',
          'body': 'Body',
        }).listSummary,
        'Body',
      );
    });
  });
}
