import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/engagement/announcement_detail_screen.dart';
import 'package:jcf_mobile/features/engagement/announcements_screen.dart';
import 'package:jcf_mobile/features/engagement/engagement_repository.dart';
import 'package:jcf_mobile/features/engagement/notification_detail_screen.dart';
import 'package:jcf_mobile/features/engagement/notification_preferences_screen.dart';
import 'package:jcf_mobile/features/engagement/notification_routes.dart';
import 'package:jcf_mobile/features/engagement/notifications_controller.dart';
import 'package:jcf_mobile/features/engagement/notifications_screen.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_service.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/practice/practice_reminders.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Design section 13: the inbox, tap routing (D-271), detail, preferences,
/// pinned announcements.

final _now = DateTime(2026, 12, 3, 15, 0); // a Thursday

String _at(DateTime d) => d.toUtc().toIso8601String();

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _ama = Member(
  id: '1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000000',
  isMember: true,
  isStudent: false,
  centre: 'Accra Centre',
);

List<AppNotification> _inbox() => [
  AppNotification(
    id: '0190a000-0000-7000-8000-000000000001',
    title: 'The master has replied',
    body: 'Your guidance request has an answer.',
    isRead: false,
    createdAt: _at(DateTime(2026, 12, 3, 9, 12)),
    data: const {'type': 'guidance', 'id': 6, 'route': '/guidance/6'},
  ),
  AppNotification(
    id: '0190a000-0000-7000-8000-000000000002',
    title: 'Consultation confirmed',
    body: 'Tue 15 Dec at 10:30 AM',
    isRead: false,
    createdAt: _at(DateTime(2026, 12, 3, 8, 40)),
    data: const {'type': 'consultation', 'id': '5'},
  ),
  AppNotification(
    id: '0190a000-0000-7000-8000-000000000003',
    title: 'Level 2 is open',
    body: 'Breath is ready for you.',
    isRead: false,
    createdAt: _at(DateTime(2026, 12, 1, 7, 0)),
    data: const {'type': 'level_open', 'module_id': 9},
  ),
  AppNotification(
    id: '0190a000-0000-7000-8000-000000000004',
    title: 'A word from the office',
    body: 'The Accra office is closed on Friday.',
    isRead: true,
    createdAt: _at(DateTime(2026, 11, 20, 10, 0)),
    data: const {'type': 'message'},
  ),
];

class FakeEngagementRepository extends EngagementRepository {
  FakeEngagementRepository({
    List<AppNotification>? inbox,
    this.prefs = const NotificationPreferences(),
    this.failPrefsSave = false,
    this.pinned = const [],
  }) : inbox = inbox ?? _inbox(),
       super(Dio());

  List<AppNotification> inbox;
  NotificationPreferences prefs;
  final bool failPrefsSave;
  final List<Announcement> pinned;
  final List<String> readIds = [];
  final List<List<String>> unreadCalls = [];
  final List<String> deleted = [];
  final List<Map<String, Object>> prefChanges = [];
  int markAllCalls = 0;

  @override
  Future<Paginated<AppNotification>> notifications({int page = 1}) async =>
      Paginated(count: inbox.length, results: inbox);

  @override
  Future<AppNotification> notification(String id) async =>
      inbox.firstWhere((n) => n.id == id);

  @override
  Future<int> unreadCount() async => inbox.where((n) => !n.isRead).length;

  @override
  Future<void> markRead(String id) async => readIds.add(id);

  @override
  Future<List<String>> markAllNotificationsRead() async {
    markAllCalls++;
    return [
      for (final n in inbox)
        if (!n.isRead) n.id,
    ];
  }

  @override
  Future<void> markNotificationsUnread(List<String> ids) async =>
      unreadCalls.add(ids);

  @override
  Future<void> deleteNotification(String id) async => deleted.add(id);

  @override
  Future<NotificationPreferences> notificationPreferences() async => prefs;

  @override
  Future<NotificationPreferences> updateNotificationPreferences(
    Map<String, Object> changes,
  ) async {
    prefChanges.add(changes);
    if (failPrefsSave) throw Exception('offline');
    prefs = prefs.apply(changes);
    return prefs;
  }

  @override
  Future<List<Announcement>> pinnedAnnouncements() async => pinned;

  @override
  Future<Paginated<Announcement>> announcements({
    String? audience,
    int page = 1,
  }) async => Paginated(count: pinned.length, results: pinned);

  @override
  Future<void> markAnnouncementRead(String id) async {}
}

class _FakePermission implements NotificationPermissionService {
  _FakePermission(this.status);
  final NotificationPermissionStatus status;

  @override
  Future<NotificationPermissionStatus> getStatus() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermission() async => status;

  @override
  Future<bool> openSystemSettings() async => true;
}

/// Every route a notification may open, plus the screens under test.
Widget _harness(
  FakeEngagementRepository repo, {
  String initial = '/notifications',
  Member? member = _ama,
  double textScale = 1,
  List<String>? visited,
  NotificationPermissionStatus permission =
      NotificationPermissionStatus.authorized,
}) {
  Widget stub(GoRouterState state) {
    visited?.add(state.uri.toString());
    return Scaffold(body: Text('route:${state.uri}'));
  }

  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (_, _) => NotificationsScreen(now: _now),
      ),
      GoRoute(
        path: '/notifications/preferences',
        builder: (_, _) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: '/notifications/:id',
        builder: (_, state) => NotificationDetailScreen(
          id: state.pathParameters['id']!,
          initial: state.extra as AppNotification?,
        ),
      ),
      GoRoute(
        path: '/announcements',
        builder: (_, _) => const AnnouncementsScreen(),
      ),
      GoRoute(
        path: '/announcements/pinned',
        builder: (_, _) => const PinnedAnnouncementsScreen(),
      ),
      GoRoute(
        path: '/announcements/:id',
        builder: (_, state) => AnnouncementDetailScreen(
          id: state.pathParameters['id']!,
          initial: state.extra as Announcement?,
        ),
      ),
      for (final path in [
        '/home',
        '/login',
        '/settings/notifications',
        '/guidance/:id',
        '/consultations/:id',
        '/practice/journey/levels/:id',
      ])
        GoRoute(path: path, builder: (_, state) => stub(state)),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      engagementRepositoryProvider.overrideWithValue(repo),
      notificationPermissionServiceProvider.overrideWithValue(
        _FakePermission(permission),
      ),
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

void _phone(WidgetTester tester, {double width = 390, double height = 1200}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

class _FakeTapSource implements NotificationTapSource {
  _FakeTapSource({this.initial});
  final Map<String, dynamic>? initial;
  final controller = StreamController<Map<String, dynamic>>();
  int initialCalls = 0;

  @override
  Stream<Map<String, dynamic>> get taps => controller.stream;

  @override
  Future<Map<String, dynamic>?> initialTap() async {
    initialCalls++;
    return initial;
  }
}

void main() {
  setUpAll(() => initializeDateFormatting());

  group('tap routing (D-271)', () {
    test('every type opens its own screen', () {
      final cases = <Map<String, dynamic>, String?>{
        {'type': 'announcement', 'id': '0190a000-0000-7000-8000-000000000004'}:
            '/announcements/0190a000-0000-7000-8000-000000000004',
        {
          'type': 'event_reminder',
          'event_id': '0190a000-0000-7000-8000-000000000005',
        }: '/activities/0190a000-0000-7000-8000-000000000005',
        {
          'type': 'centre_update',
          'centre_id': '0190a000-0000-7000-8000-000000000006',
        }: '/centres/0190a000-0000-7000-8000-000000000006',
        {'type': 'level_open', 'module_id': 9, 'level': 2}:
            '/practice/journey/levels/9',
        {'type': 'certificate_issued', 'code': 'JCF-C-2026-0007'}:
            '/practice/certificates/JCF-C-2026-0007',
        {'type': 'program_registration_confirmed', 'reference': 'JCF-R-AB12'}:
            '/programs/registrations/JCF-R-AB12',
        {'type': 'program_payment', 'reference': 'JCF-R-AB12'}:
            '/programs/registrations/JCF-R-AB12/receipt',
        {'type': 'program_waitlist', 'program_slug': 'retreat-2027'}:
            '/programs/retreat-2027',
        {'type': 'consultation', 'id': 5, 'event': 'proposed'}:
            '/consultations/5',
        {'type': 'guidance', 'id': 6}: '/guidance/6',
        {'type': 'session_question', 'id': 7, 'session_id': 3}:
            '/sessions/questions/7',
        {'type': 'group', 'group_id': 3}: '/groups/3',
        {'type': 'volunteer_shift', 'signup_id': 8}: '/volunteer/shifts/8',
        {'type': 'volunteer_hours'}: '/volunteer/hours',
        {'type': 'testimony', 'id': 12}: '/testimonies/mine/12',
        {'type': 'donation_receipt', 'donation_id': 31}:
            '/give/mine/gifts/31/receipt',
        {'type': 'monthly_gift_charged', 'donation_id': '32'}:
            '/give/mine/gifts/32',
        {'type': 'monthly_gift_failed'}: '/give/monthly/manage',
        {'type': 'order_paid', 'reference': 'JCF-SHOP-2026-0042'}:
            '/shop/orders/JCF-SHOP-2026-0042',
        {'type': 'order_ready_for_pickup', 'reference': 'JCF-SHOP-2026-0038'}:
            '/shop/orders/JCF-SHOP-2026-0038',
        {'type': 'order_out_for_delivery', 'reference': 'JCF-SHOP-2026-0042'}:
            '/shop/orders/JCF-SHOP-2026-0042/track',
        {'type': 'order_delivered', 'reference': 'JCF-SHOP-2026-0031'}:
            '/shop/orders/JCF-SHOP-2026-0031',
        {'type': 'order_refund', 'reference': 'JCF-SHOP-2026-0027'}:
            '/shop/orders/JCF-SHOP-2026-0027',
        {'type': 'profile_change_approved', 'request_id': 4}:
            '/profile/changes',
        {'type': 'profile_change_declined', 'request_id': '4'}:
            '/profile/changes',
        {'type': 'membership_number_issued'}: '/profile/card',
        // Settings and help (sections 21–22, D-331).
        {'type': 'data_export_ready'}: '/settings/privacy',
        {'type': 'account_deletion_update'}: '/settings/privacy',
        {'type': 'problem_report_reply', 'report_id': '12'}:
            '/settings/help/reports',
        {'type': 'message'}: null,
      };
      expect(cases.length, notificationTypes.length);
      // Announcement ids are JIVA's UUIDs; an old numeric id opens nothing.
      expect(routeForNotificationData({'type': 'announcement', 'id': 4}), null);
      for (final MapEntry(key: data, value: route) in cases.entries) {
        expect(routeForNotificationData(data), route, reason: '$data');
      }
      // Groups, guidance, volunteering and testimonies are JIVA's: UUIDs.
      const id = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';
      expect(
        routeForNotificationData({'type': 'group', 'group_id': id}),
        '/groups/$id',
      );
      expect(
        routeForNotificationData({'type': 'volunteer_shift', 'signup_id': id}),
        '/volunteer/shifts/$id',
      );
      expect(
        routeForNotificationData({'type': 'guidance', 'id': '$id/../x'}),
        isNull,
      );
    });

    test('push payloads carry ids as strings', () {
      expect(
        routeForNotificationData({'type': 'guidance', 'id': '12'}),
        '/guidance/12',
      );
    });

    test('an unknown or malicious payload is refused', () {
      for (final data in <Map<String, dynamic>>[
        {'type': 'admin', 'route': '/admin'},
        {'type': 'open_url', 'route': 'https://evil.example'},
        {'route': '/home'},
        {'type': 'guidance', 'route': '/guidance/6'}, // no id
        {'type': 'guidance', 'id': '../admin'},
        {'type': 'guidance', 'id': -3},
        {'type': 'guidance', 'id': 0},
        {'type': 'program_waitlist', 'program_slug': '../../admin'},
        {'type': 'program_waitlist', 'program_slug': 'a/b'},
        {'type': 'program_registration_confirmed', 'reference': 'X/../y'},
        {'type': 'certificate_issued', 'code': 'https://evil'},
        {'type': 'problem_report_reply'}, // no report id
        {'type': 'problem_report_reply', 'report_id': '../x'},
        {'type': 'group'}, // no id
        {'type': 'group', 'group_id': '3/../admin'},
        {'type': 'volunteer_shift', 'signup_id': -1},
        {'type': 'volunteer_shift', 'id': 8}, // wrong key
        {'type': 'testimony', 'id': 'abc'},
        {'type': 'testimony', 'id': 0},
        {'type': 'donation_receipt'}, // no id
        {'type': 'donation_receipt', 'donation_id': '../admin'},
        {'type': 'monthly_gift_charged', 'id': 3}, // wrong key
        {'type': 'order_paid'}, // no reference
        {'type': 'order_paid', 'reference': '../admin'},
        {'type': 'order_ready_for_pickup', 'reference': 'JCF-R-AB12'},
        {'type': 'order_out_for_delivery', 'reference': 'JCF-SHOP-2026-0042/x'},
        {'type': 'order_refund', 'id': 'JCF-SHOP-2026-0027'}, // wrong key
        {'type': 42},
      ]) {
        expect(routeForNotificationData(data), isNull, reason: '$data');
      }
      expect(routeForNotificationData(null), isNull);
      // The server's own route string is never used as given.
      expect(
        routeForNotificationData({
          'type': 'guidance',
          'id': 6,
          'route': 'https://evil.example',
        }),
        '/guidance/6',
      );
    });

    test('a local notification payload goes through the same router', () {
      final payload =
          '$notificationPayloadPrefix${jsonEncode({'type': 'guidance', 'id': 6})}';
      expect(routeForNotificationPayload(payload), '/guidance/6');
      expect(
        routeForNotificationPayload(
          '$notificationPayloadPrefix${jsonEncode({'type': 'x', 'route': '/admin'})}',
        ),
        '/notifications',
      );
      expect(
        routeForNotificationPayload('${notificationPayloadPrefix}not json'),
        isNull,
      );
      // Practice and event reminders are untouched.
      expect(routeForNotificationPayload(practiceReminderPayload), '/practice');
      expect(
        routeForNotificationPayload('event:/activities/3'),
        '/activities/3',
      );
    });

    test('a cold-start tap opens its target once', () async {
      final source = _FakeTapSource(
        initial: {'type': 'consultation', 'id': '5'},
      );
      final opened = <String>[];
      final router = NotificationTapRouter(source, opened.add);
      await router.start();
      expect(opened, ['/consultations/5']);
      expect(source.initialCalls, 1);

      source.controller.add({
        'type': 'announcement',
        'id': '0190a000-0000-7000-8000-000000000004',
      });
      source.controller.add({'type': 'evil', 'route': 'https://evil'});
      await Future<void>.delayed(Duration.zero);
      expect(opened, [
        '/consultations/5',
        '/announcements/0190a000-0000-7000-8000-000000000004',
        '/notifications',
      ]);
      await router.dispose();
    });

    test('without a push provider there is nothing to route', () async {
      final opened = <String>[];
      final router = NotificationTapRouter(
        const NoPushNotificationTapSource(),
        opened.add,
      );
      await router.start();
      expect(opened, isEmpty);
      await router.dispose();
    });
  });

  group('grouping', () {
    test('today, yesterday, this week, earlier', () {
      expect(inboxDayOf(DateTime(2026, 12, 3, 1), _now), InboxDay.today);
      expect(inboxDayOf(DateTime(2026, 12, 2, 23), _now), InboxDay.yesterday);
      expect(inboxDayOf(DateTime(2026, 11, 28), _now), InboxDay.thisWeek);
      expect(inboxDayOf(DateTime(2026, 11, 26), _now), InboxDay.earlier);
      final groups = groupByDay(_inbox(), _now);
      expect(groups.map((g) => g.$1), [
        InboxDay.today,
        InboxDay.thisWeek,
        InboxDay.earlier,
      ]);
      expect(groups.first.$2.map((n) => n.id), [
        '0190a000-0000-7000-8000-000000000001',
        '0190a000-0000-7000-8000-000000000002',
      ]);
    });

    test('types map to topics and tiles', () {
      expect(notificationTopic('guidance'), 'replies');
      expect(notificationTopic('session_question'), 'replies');
      expect(notificationTopic('level_open'), 'reminders');
      expect(notificationTopic('announcement'), 'announcements');
      expect(
        notificationLook('guidance').$1,
        Icons.chat_bubble_outline_rounded,
      );
      expect(notificationLook('consultation').$1, Icons.check_rounded);
      expect(notificationLook('something-new').$1, Icons.mail_outline_rounded);
    });
  });

  group('inbox (13.3, 13.6)', () {
    testWidgets('groups by day with type tiles and unread dots', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeEngagementRepository()));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('THIS WEEK'), findsOneWidget);
      expect(find.text('EARLIER'), findsOneWidget);
      expect(find.text('Unread (3)'), findsOneWidget);
      expect(find.byKey(const ValueKey('inbox-unread-dot')), findsNWidgets(3));
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.self_improvement_rounded), findsOneWidget);
      expect(find.textContaining('9:12'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);
    });

    testWidgets('chips filter unread and replies', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeEngagementRepository()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replies'));
      await tester.pumpAndSettle();
      expect(find.text('The master has replied'), findsOneWidget);
      expect(find.text('Level 2 is open'), findsNothing);
      await tester.ensureVisible(find.text('Reminders'));
      await tester.tap(find.text('Reminders'));
      await tester.pumpAndSettle();
      expect(find.text('Level 2 is open'), findsOneWidget);
      expect(find.text('Consultation confirmed'), findsNothing);
      await tester.ensureVisible(find.text('Unread (3)'));
      await tester.tap(find.text('Unread (3)'));
      await tester.pumpAndSettle();
      expect(find.text('A word from the office'), findsNothing);
    });

    testWidgets('mark all as read at once, then Undo', (tester) async {
      _phone(tester);
      final repo = FakeEngagementRepository();
      await tester.pumpWidget(_harness(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('inbox-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Notification preferences'), findsOneWidget);
      await tester.tap(find.text('Mark all as read'));
      await tester.pumpAndSettle();
      expect(repo.markAllCalls, 1);
      expect(find.byKey(const ValueKey('inbox-unread-dot')), findsNothing);
      expect(find.text('3 notifications marked as read'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(repo.unreadCalls.single.toSet(), {
        '0190a000-0000-7000-8000-000000000001',
        '0190a000-0000-7000-8000-000000000002',
        '0190a000-0000-7000-8000-000000000003',
      });
      expect(find.byKey(const ValueKey('inbox-unread-dot')), findsNWidgets(3));
    });

    testWidgets('a tap opens what it is about and marks it read', (
      tester,
    ) async {
      _phone(tester);
      final repo = FakeEngagementRepository();
      final visited = <String>[];
      await tester.pumpWidget(_harness(repo, visited: visited));
      await tester.pumpAndSettle();

      await tester.tap(find.text('The master has replied'));
      await tester.pumpAndSettle();
      expect(visited.last, '/guidance/6');
      expect(repo.readIds, ['0190a000-0000-7000-8000-000000000001']);
      Navigator.of(tester.element(find.text('route:/guidance/6'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Level 2 is open'));
      await tester.pumpAndSettle();
      expect(visited.last, '/practice/journey/levels/9');
    });

    testWidgets('a message with no home opens the detail; Delete removes it', (
      tester,
    ) async {
      _phone(tester);
      final repo = FakeEngagementRepository();
      await tester.pumpWidget(_harness(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('A word from the office'));
      await tester.pumpAndSettle();
      expect(
        find.text('The Accra office is closed on Friday.'),
        findsOneWidget,
      );
      expect(find.text('Change in preferences'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notification-delete')));
      await tester.pumpAndSettle();
      expect(repo.deleted, ['0190a000-0000-7000-8000-000000000004']);
      expect(find.text('Notification deleted'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
    });

    testWidgets('an empty inbox says so', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeEngagementRepository(inbox: [])));
      await tester.pumpAndSettle();
      expect(find.text('No notifications yet'), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(FakeEngagementRepository(), member: null),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see your notifications'), findsOneWidget);
      expect(find.byKey(const ValueKey('inbox-menu')), findsNothing);
    });
  });

  group('preferences (13.7)', () {
    testWidgets('switches save to the server; a failure puts it back', (
      tester,
    ) async {
      _phone(tester);
      final repo = FakeEngagementRepository();
      await tester.pumpWidget(
        _harness(repo, initial: '/notifications/preferences'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Daily inspiration'), findsOneWidget);
      expect(
        find.text(
          'Sign-in codes, receipts and changes to your bookings are always sent.',
        ),
        findsOneWidget,
      );
      expect(find.text('Phone notifications are off for JCF.'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('pref-giving')));
      await tester.pumpAndSettle();
      expect(repo.prefChanges.last, {'giving': true});
      expect(repo.prefs.giving, isTrue);

      await tester.tap(find.byKey(const ValueKey('pref-email')));
      await tester.pumpAndSettle();
      expect(repo.prefChanges.last, {'email': true});
    });

    testWidgets('a refused save reverts the switch', (tester) async {
      _phone(tester);
      final repo = FakeEngagementRepository(failPrefsSave: true);
      await tester.pumpWidget(
        _harness(repo, initial: '/notifications/preferences'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pref-replies')));
      await tester.pumpAndSettle();
      expect(
        find.text('We couldn’t save that change. Please try again.'),
        findsOneWidget,
      );
      final sw = tester.widget<JcfSwitch>(
        find.byKey(const ValueKey('pref-replies')),
      );
      expect(sw.value, isTrue);
    });

    testWidgets('the phone’s own permission shows on top', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          FakeEngagementRepository(),
          initial: '/notifications/preferences',
          permission: NotificationPermissionStatus.permanentlyDenied,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Phone notifications are off for JCF.'), findsOneWidget);
      expect(find.text('Turn on'), findsOneWidget);
    });
  });

  group('pinned announcements (13.5, 13.2)', () {
    List<Announcement> pins() => [
      Announcement(
        id: '0190a000-0000-7000-8000-000000000001',
        title: 'Retreat 2027 registration opens 1 February',
        body:
            'This year, registration happens in the app.\n\nRooms are limited.',
        audience: 'members',
        pinned: true,
        pinnedUntil: _at(DateTime(2027, 2, 1, 12)),
        createdAt: _at(DateTime(2026, 12, 1)),
      ),
      Announcement(
        id: '0190a000-0000-7000-8000-000000000002',
        title: 'World Meditation Day',
        body: 'A shared sitting.',
        audience: 'public',
        pinned: true,
        createdAt: _at(DateTime(2026, 11, 30)),
      ),
    ];

    testWidgets('the list shows one pinned card and All pinned (n)', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          FakeEngagementRepository(pinned: pins()),
          initial: '/announcements',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PinnedAnnouncementCard), findsOneWidget);
      await tester.tap(find.text('All pinned (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Pinned until Feb 1'), findsOneWidget);
      expect(find.text('World Meditation Day'), findsOneWidget);

      await tester.tap(find.text('Retreat 2027 registration opens 1 February'));
      await tester.pumpAndSettle();
      expect(find.text('Rooms are limited.'), findsOneWidget);
      expect(find.text('Pinned'), findsOneWidget);
      expect(find.textContaining('From the JCF office'), findsOneWidget);
    });
  });

  group('layout', () {
    for (final route in [
      '/notifications',
      '/notifications/0190a000-0000-7000-8000-000000000004',
      '/notifications/preferences',
      '/announcements/pinned',
    ]) {
      testWidgets('no overflow at 320×568, text ×1.6: $route', (tester) async {
        _phone(tester, width: 320, height: 568);
        await tester.pumpWidget(
          _harness(
            FakeEngagementRepository(
              pinned: [
                Announcement(
                  id: '0190a000-0000-7000-8000-000000000001',
                  title: 'A long pinned announcement title that wraps',
                  body: 'b',
                  audience: 'members',
                  pinned: true,
                  pinnedUntil: _at(DateTime(2027, 2, 1)),
                ),
              ],
            ),
            initial: route,
            textScale: 1.6,
            permission: NotificationPermissionStatus.denied,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
