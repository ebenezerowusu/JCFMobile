import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/features/activities/home_feed.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/events/event_reminders.dart';
import 'package:jcf_mobile/features/live/live_api.dart';
import 'package:jcf_mobile/features/live/live_catalog.dart';
import 'package:jcf_mobile/features/live/live_hub_screen.dart';
import 'package:jcf_mobile/features/live/live_models.dart';
import 'package:jcf_mobile/features/live/live_playback_controller.dart';
import 'package:jcf_mobile/features/live/live_player_screen.dart';
import 'package:jcf_mobile/features/live/replay_progress.dart';
import 'package:jcf_mobile/features/live/replay_screens.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'support/events_fakes.dart';
import 'support/live_fakes.dart';

const _chat = LiveChatConfig(
  enabled: true,
  visibleToGuests: true,
  authRequiredToPost: true,
  slowModeSeconds: 0,
  maxMessageLength: 300,
  readOnly: false,
);

const _stream = LiveStream(
  playbackUrl: 'https://stream.example.com/live.m3u8',
  playbackType: 'hls',
  dvrEnabled: false,
  lowLatency: false,
  captionsUrl: '',
  pipAllowed: true,
);

const _cause = LiveGiving(
  enabled: true,
  cause: LiveCause(
    id: 'aburi-retreat-house',
    title: 'Aburi Retreat House',
    goalAmount: 100000,
    raisedAmount: 64200,
    progressPercent: 64,
  ),
  sessionGiftCount: 38,
  sessionTotal: 4200,
);

const _chapters = [
  ReplayChapter(at: Duration.zero, title: 'Opening sitting'),
  ReplayChapter(
    at: Duration(seconds: 965),
    title: 'Teaching: awareness at work',
  ),
  ReplayChapter(at: Duration(seconds: 2790), title: 'Questions from the chat'),
];

LiveEventDetail detail({
  int id = 7,
  String title = 'Sunday Satsang',
  LiveStatus status = LiveStatus.live,
  DateTime? startsAt,
  LiveStream? stream = _stream,
  ReplayMedia? replay,
  LiveAccess access = const LiveAccess(
    allowed: true,
    requiredTier: 'public',
    signInRequired: false,
  ),
  LiveChatConfig chat = _chat,
  LiveGiving? giving,
  int joinedCount = 0,
}) {
  final start = startsAt ?? DateTime.now().subtract(const Duration(minutes: 5));
  return LiveEventDetail(
    id: '$id',
    title: title,
    shortDescription: 'Awareness in everyday life.',
    fullDescription: 'Real conversations on bringing awareness into work.',
    posterUrl: '',
    status: status,
    startsAt: start,
    endsAt: start.add(const Duration(minutes: 90)),
    language: 'English',
    category: 'Satsang',
    venue: '',
    viewerCount: 1284,
    viewerCountVisible: true,
    chat: chat,
    access: access,
    reminderEnabled: false,
    saved: false,
    sharingAllowed: true,
    canonicalUrl: 'https://www.jancosmicfoundation.org/live/$id',
    facilitator: const LiveFacilitator(
      displayName: 'Efua Asante',
      role: 'Facilitator · Accra Centre',
      avatarUrl: '',
      verified: true,
    ),
    stream: stream,
    replay: replay,
    giving: giving,
    joinedCount: joinedCount,
  );
}

ReplayMedia readyReplay({int progress = 0, String captions = ''}) =>
    ReplayMedia(
      playbackUrl: 'https://cdn.example.com/replay.m3u8',
      processingStatus: 'available',
      thumbnailUrl: '',
      durationSeconds: 4360,
      chapters: _chapters,
      progressSeconds: progress,
      captionsUrl: captions,
    );

/// A chat repository that answers without the network.
class QuietLiveRepository extends LiveRepository {
  QuietLiveRepository({this.history = const []}) : super(Dio());

  final List<LiveChatMessage> history;
  final chatCursors = <String?>[];

  @override
  Future<LiveChatPage> chat(String eventId, {String? after}) async {
    chatCursors.add(after);
    return LiveChatPage(
      enabled: true,
      messages: after == null ? history : const [],
    );
  }

  @override
  Future<int> heartbeat(String eventId, String key) async => 1;

  @override
  Future<void> endViewerSession(String eventId, String key) async {}

  @override
  Future<bool> setSaved(String eventId, {required bool saved}) async => saved;
}

class LiveWorld {
  LiveWorld({DateTime? now}) : device = EventDevice(now: now);

  final EventDevice device;
  FakeLiveCatalogRepository catalog = FakeLiveCatalogRepository();
  QuietLiveRepository live = QuietLiveRepository();
  final progressStore = MemoryReplayProgressStore();
  final checkout = FakeLiveCheckout();
  final events = <int, LiveEventDetail>{};
  bool loggedIn = true;

  Widget app(
    String initial, {
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) {
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(path: '/live', builder: (_, _) => const LiveHubScreen()),
        GoRoute(
          path: '/live/upcoming',
          builder: (_, _) => const UpcomingStreamsScreen(),
        ),
        GoRoute(
          path: '/live/replays',
          builder: (_, _) => const ReplayLibraryScreen(),
        ),
        GoRoute(
          path: '/live/replays/:id',
          builder: (_, s) =>
              ReplayDetailScreen(eventId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/live/replays/:id/play',
          builder: (_, s) {
            final t = int.tryParse(s.uri.queryParameters['t'] ?? '');
            return ReplayPlayerScreen(
              eventId: s.pathParameters['id']!,
              startAt: t == null ? null : Duration(seconds: t),
            );
          },
        ),
        GoRoute(
          path: '/live/:eventId',
          builder: (_, s) =>
              LivePlayerScreen(eventId: s.pathParameters['eventId']!),
        ),
        for (final path in ['/home', '/login', '/give', '/path'])
          GoRoute(path: path, builder: (_, _) => Text('route:$path')),
      ],
    );
    return ProviderScope(
      overrides: [
        ...device.overrides,
        isLoggedInProvider.overrideWith((ref) => loggedIn),
        liveCatalogRepositoryProvider.overrideWithValue(catalog),
        liveRepositoryProvider.overrideWithValue(live),
        replayProgressStoreProvider.overrideWithValue(progressStore),
        livePlaybackControllerFactoryProvider.overrideWithValue(
          InertPlaybackController.new,
        ),
        checkoutBrowserProvider.overrideWithValue(checkout),
        paymentClockProvider.overrideWithValue(InstantPaymentClock()),
        paymentPollPolicyProvider.overrideWithValue(
          const PaymentPollPolicy(
            delays: [Duration(seconds: 1)],
            timeout: Duration(seconds: 3),
          ),
        ),
        liveEventProvider.overrideWith((ref, id) async {
          final e = events[int.tryParse(id)];
          if (e == null) throw const LiveEventNotFound();
          return e;
        }),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) => Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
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

void usePhone(WidgetTester tester, {double width = 390, double height = 1000}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void useSmallPhone(WidgetTester tester) =>
    usePhone(tester, width: 320, height: 568);

/// Lets futures and sheets finish without waiting on periodic timers.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Unmounts so periodic timers stop before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

LiveHub sampleHub() => LiveHub(
  liveNow: [
    liveCard(
      id: 7,
      title: 'Sunday Satsang',
      status: LiveStatus.live,
      startsAt: DateTime.now().subtract(const Duration(minutes: 18)),
      viewerCount: 1284,
      facilitator: 'Dr. Baffour Jan',
    ),
  ],
  upcoming: [
    liveCard(id: 11, title: 'Community Circle Live'),
    liveCard(
      id: 12,
      title: 'Live Q&A with Dr. Jan',
      tier: 'members',
      startsAt: DateTime.now().add(const Duration(days: 2)),
    ),
  ],
  replays: [
    liveCard(
      id: 21,
      title: 'Satsang — 23 Nov',
      status: LiveStatus.replayAvailable,
      startsAt: DateTime.now().subtract(const Duration(days: 12)),
      replayDurationSeconds: 4360,
    ),
  ],
);

void main() {
  group('models', () {
    test('the JIVA player payload maps states, chapters and progress', () {
      final e = liveDetailFromJiva({
        'id': '019b6a10-1c2d-7e3f-8a9b-0c1d2e3f4a5b',
        'title': 'Sunday Satsang',
        'status': 'REPLAY_AVAILABLE',
        'starts_at': '2026-11-23T10:00:00Z',
        'ends_at': '2026-11-23T11:30:00Z',
        'joined_count': 1431,
        'access': {
          'allowed': true,
          'visibility': 'PROGRAM_MEMBERS',
          'program': 'INNER_SPACE',
          'sign_in_required': false,
        },
        'host': {'name': 'Dr. Baffour Jan', 'role': 'Founder'},
        'chat': {'enabled': true, 'muted': true},
        'giving': {
          'enabled': true,
          'campaign': {'slug': 'new-temple', 'title': 'The new temple'},
        },
        'share_url': 'https://www.jancosmicfoundation.org/live/sunday',
        'replay_detail': {
          'url': 'https://files.example.com/r.mp4',
          'status': 'AVAILABLE',
          'duration_sec': 4360,
          'position_sec': 2230,
          'chapters': [
            {'at_sec': 965, 'title': 'Teaching'},
            {'at_sec': 0, 'title': 'Opening'},
            {'title': 'No time'},
          ],
        },
      });
      expect(e.id, '019b6a10-1c2d-7e3f-8a9b-0c1d2e3f4a5b');
      expect(e.status, LiveStatus.replayAvailable);
      expect(e.joinedCount, 1431);
      expect(e.access.requiredTier, 'students');
      expect(e.facilitator!.displayName, 'Dr. Baffour Jan');
      expect(e.chat.readOnly, isTrue);
      expect(e.canonicalUrl, endsWith('/live/sunday'));
      expect(e.replay!.ready, isTrue);
      expect(e.playableUrl, 'https://files.example.com/r.mp4');
      expect(e.replay!.chapters.map((c) => c.title), ['Opening', 'Teaching']);
      expect(e.replay!.progressSeconds, 2230);
      // Gifts are not linked to a stream on JIVA yet (D-421): Give opens
      // the stream's cause.
      expect(e.canGiveHere, isFalse);
      expect(e.giveCauseSlug, 'new-temple');
    });

    test('a JIVA chat message hides its author key on my own', () {
      final mine = chatMessageFromJiva({
        'id': 'm1',
        'display_name': 'Ama',
        'role': 'MODERATOR',
        'text': '',
        'hidden': true,
        'mine': true,
        'author_key': 'abc',
        'created_at': '2026-11-23T10:00:00Z',
      });
      expect(
        (mine.role, mine.deleted, mine.contactId),
        ('moderator', true, null),
      );
    });

    test('an older payload without giving falls back to the causes list', () {
      final e = detail();
      expect(e.giving, isNull);
      expect(e.canGiveHere, isFalse);
    });

    test('pre-live until the 15-minute join window', () {
      final now = DateTime(2026, 12, 5, 16);
      final later = detail(
        status: LiveStatus.scheduled,
        startsAt: now.add(const Duration(hours: 2)),
      );
      final soon = detail(
        status: LiveStatus.startingSoon,
        startsAt: now.add(const Duration(minutes: 10)),
      );
      expect(later.isPreLive(now), isTrue);
      expect(soon.isPreLive(now), isFalse);
      expect(detail().isPreLive(now), isFalse);
    });

    test('a hub card parses access, viewers and replay progress', () {
      final card = liveCardFromJiva({
        'id': '019b5f02-0000-7000-8000-000000000004',
        'title': 'Level 2 class',
        'status': 'REPLAY_AVAILABLE',
        'starts_at': '2026-11-10T18:00:00Z',
        'ends_at': '2026-11-10T19:00:00Z',
        'host_name': 'Dr. Baffour Jan',
        'access': {
          'allowed': false,
          'visibility': 'SIGNED_IN',
          'program': null,
          'sign_in_required': true,
        },
        'replay': {'duration_sec': 2720, 'position_sec': 100},
      });
      expect(card.access.requiredTier, 'public');
      expect(card.access.allowed, isFalse);
      expect(card.access.signInRequired, isTrue);
      expect(card.durationMinutes, 60);
      expect(card.replayDurationSeconds, 2720);
      expect(card.progressSeconds, 100);
      expect(card.facilitatorName, 'Dr. Baffour Jan');
    });

    test('completion, chapters and clock', () {
      const d = Duration(minutes: 60);
      expect(isReplayComplete(const Duration(minutes: 30), d), isFalse);
      expect(
        isReplayComplete(const Duration(minutes: 59, seconds: 40), d),
        isTrue,
      );
      expect(chapterAt(_chapters, const Duration(seconds: 10)), 0);
      expect(chapterAt(_chapters, const Duration(seconds: 1000)), 1);
      expect(formatClock(const Duration(seconds: 4360)), '1:12:40');
      expect(formatClock(const Duration(seconds: 3490)), '58:10');
    });
  });

  group('9.1 Live hub and 9.5 upcoming', () {
    testWidgets('live now, up next with bells, recent replays', (tester) async {
      usePhone(tester);
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      await tester.pumpWidget(world.app('/live'));
      await settle(tester);

      expect(find.text('Live'), findsWidgets);
      expect(find.text('Sunday Satsang'), findsOneWidget);
      expect(find.text('1284 watching'), findsOneWidget);
      expect(find.textContaining('min ago'), findsOneWidget);
      expect(find.text('Up next'), findsOneWidget);
      expect(find.text('Community Circle Live'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);
      expect(find.byTooltip('Set reminder'), findsNWidgets(2));
      expect(find.text('Recent replays'), findsOneWidget);
      expect(find.text('1:12:40'), findsOneWidget);

      await tester.tap(find.text('See All'));
      await settle(tester);
      expect(find.text('Upcoming streams'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('nothing on air says so', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      await tester.pumpWidget(world.app('/live'));
      await settle(tester);
      expect(find.text('Nothing is live right now'), findsOneWidget);
      expect(find.text('No streams scheduled yet.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('upcoming streams group by day and filter by chip', (
      tester,
    ) async {
      usePhone(tester);
      final now = DateTime.now();
      final world = LiveWorld();
      world.catalog.upcomingValue = LiveCardPage(
        results: [
          liveCard(
            id: 11,
            title: 'Community Circle Live',
            category: 'Q&A',
            startsAt: now.add(const Duration(minutes: 90)),
          ),
          liveCard(
            id: 13,
            title: 'Guided Evening Practice',
            category: 'Practice',
            tier: 'members',
            startsAt: now.add(const Duration(days: 4)),
          ),
        ],
        categories: const ['Q&A', 'Practice'],
      );
      await tester.pumpWidget(world.app('/live/upcoming'));
      await settle(tester);
      expect(find.textContaining('TODAY ·'), findsWidgets);
      expect(find.text('Guided Evening Practice'), findsOneWidget);

      await tester.tap(find.text('Practice'));
      await settle(tester);
      expect(world.catalog.upcomingAsked, contains('Practice'));
      expect(find.text('Community Circle Live'), findsNothing);
      expect(find.text('Guided Evening Practice'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.6 reminder confirmation', () {
    testWidgets('the bell schedules a device reminder in 7400–7799', (
      tester,
    ) async {
      usePhone(tester);
      final now = DateTime(2026, 12, 5, 14);
      final world = LiveWorld(now: now);
      final start = DateTime(2026, 12, 5, 17);
      world.catalog.upcomingValue = LiveCardPage(
        results: [liveCard(id: 11, startsAt: start)],
      );
      await tester.pumpWidget(world.app('/live/upcoming'));
      await settle(tester);

      await tester.tap(find.byKey(const ValueKey('stream-bell-11')));
      await settle(tester);

      expect(find.text('We’ll remind you'), findsOneWidget);
      final scheduled = world.device.notifications.scheduled;
      expect(scheduled, hasLength(1));
      final id = scheduled.keys.single;
      expect(id, inInclusiveRange(eventReminderIdBase, eventReminderIdLast));
      expect(scheduled[id], DateTime(2026, 12, 5, 16, 45));
      expect(world.device.notifications.payloads[id], 'event:/live/11');
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('stream-reminder-body')))
            .data,
        contains('4:45'),
      );

      // A second lead time.
      await tester.tap(find.byKey(const ValueKey('stream-reminder-lead-1h')));
      await settle(tester);
      expect(scheduled.values, contains(DateTime(2026, 12, 5, 16)));
      expect(
        scheduled.keys.every(
          (k) => k >= eventReminderIdBase && k <= eventReminderIdLast,
        ),
        isTrue,
      );

      // Calendar offer.
      await tester.tap(find.byKey(const ValueKey('stream-reminder-calendar')));
      await settle(tester);
      expect(world.device.calendar.added.single.title, 'Community Circle Live');

      // Turning it off cancels this stream's ids only.
      await tester.ensureVisible(
        find.byKey(const ValueKey('stream-reminder-off')),
      );
      await tester.tap(find.byKey(const ValueKey('stream-reminder-off')));
      await settle(tester);
      expect(scheduled, isEmpty);
      expect(find.byTooltip('Set reminder'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('9.2 stream detail: Remind me and Add to calendar', (
      tester,
    ) async {
      usePhone(tester);
      final now = DateTime.now();
      final world = LiveWorld(now: now);
      world.events[7] = detail(
        status: LiveStatus.scheduled,
        stream: null,
        startsAt: now.add(const Duration(hours: 3)),
      );
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);

      expect(find.byKey(const ValueKey('stream-detail')), findsOneWidget);
      expect(find.text('Efua Asante'), findsOneWidget);
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);

      await tester.tap(find.byKey(const ValueKey('stream-detail-calendar')));
      await settle(tester);
      expect(
        world.device.calendar.added.single.start,
        world.events[7]!.startsAt,
      );

      await tester.tap(find.byKey(const ValueKey('stream-detail-remind')));
      await settle(tester);
      expect(world.device.notifications.scheduled, hasLength(1));
      await tester.tap(find.byKey(const ValueKey('stream-reminder-done')));
      await settle(tester);
      expect(find.text('Reminder on'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.14 waiting room', () {
    testWidgets('inside the join window: tips and chat open', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[7] = detail(
        status: LiveStatus.startingSoon,
        stream: null,
        startsAt: DateTime.now().add(const Duration(minutes: 8)),
      );
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);
      expect(find.byKey(const ValueKey('waiting-room-tips')), findsOneWidget);
      expect(find.text('Chat is already open — say hello'), findsOneWidget);
      expect(find.text('STARTING SOON'), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.7 live chat', () {
    testWidgets('slow mode is announced and messages can be copied', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld();
      world.live = QuietLiveRepository(
        history: [
          LiveChatMessage(
            id: '1',
            displayName: 'Yaw',
            role: 'participant',
            text: 'Is there a recording later?',
            deleted: false,
            pinned: false,
            createdAt: DateTime.now(),
            contactId: 'a1b2c3',
          ),
        ],
      );
      world.events[7] = detail(
        chat: const LiveChatConfig(
          enabled: true,
          visibleToGuests: true,
          authRequiredToPost: true,
          slowModeSeconds: 10,
          maxMessageLength: 300,
          readOnly: false,
        ),
      );
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);
      expect(
        find.text('Slow mode is on: one message every 10 seconds.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Report message'));
      await settle(tester);
      expect(find.text('Hide messages from Yaw'), findsOneWidget);
      await tester.tap(find.text('Copy text'));
      await settle(tester);
      expect(copied, ['Is there a recording later?']);
      await unmount(tester);
    });
  });

  group('9.8 live giving', () {
    testWidgets('give sheet → shared checkout → confirmed', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[7] = detail(giving: _cause);
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);

      await tester.tap(find.byKey(const ValueKey('live-give')));
      await settle(tester);
      expect(find.text('Giving during Sunday Satsang'), findsOneWidget);
      expect(find.text('Aburi Retreat House'), findsOneWidget);
      expect(
        find.textContaining('38 gifts during this session'),
        findsOneWidget,
      );
      expect(find.textContaining('Give GHS'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('live-give-amount-2')));
      await tester.tap(find.byKey(const ValueKey('live-give-anonymous')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give-submit')));
      await settle(tester);

      // The shared method step, then Paystack's page (faked), then the
      // server's answer.
      expect(find.text('Continue to secure checkout'), findsOneWidget);
      await tester.tap(find.text('Continue to secure checkout'));
      await settle(tester);

      final (eventId, gift, channel) = world.catalog.gifts.single;
      expect(eventId, '7');
      expect(gift.amount, 100);
      expect(gift.anonymous, isTrue);
      expect(gift.email, isEmpty);
      expect(channel, PaymentChannel.mobileMoney);
      expect(world.checkout.opened.single, contains('paystack'));
      expect(find.text('Payment received'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('live-give-back')));
      await settle(tester);
      expect(find.text('Sunday Satsang'), findsWidgets);
      expect(find.byType(TabBar), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a guest gives an email; Other takes an amount', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld()..loggedIn = false;
      world.events[7] = detail(giving: const LiveGiving(enabled: true));
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give')));
      await settle(tester);
      expect(find.text('Support JCF’s work'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('live-give-amount-3')));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('live-give-other')),
        '0',
      );
      await tester.tap(find.byKey(const ValueKey('live-give-submit')));
      await settle(tester);
      expect(find.text('Enter a valid email.'), findsOneWidget);
      expect(find.textContaining('Enter an amount from'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('live-give-other')),
        '35',
      );
      await tester.enterText(
        find.byKey(const ValueKey('live-give-email')),
        'guest@example.com',
      );
      await tester.tap(find.byKey(const ValueKey('live-give-submit')));
      await settle(tester);
      await tester.tap(find.text('Continue to secure checkout'));
      await settle(tester);
      final (_, gift, _) = world.catalog.gifts.single;
      expect(gift.amount, 35);
      expect(gift.email, 'guest@example.com');
      await unmount(tester);
    });

    testWidgets('giving closed shows the expired outcome', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.catalog.givingClosed = true;
      world.events[7] = detail(giving: _cause);
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give-submit')));
      await settle(tester);
      await tester.tap(find.text('Continue to secure checkout'));
      await settle(tester);
      expect(
        find.text('Giving has closed for this stream. Nothing was charged.'),
        findsOneWidget,
      );
      await unmount(tester);
    });

    testWidgets('a failed payment can be tried again', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.catalog.statuses = const [
        PaymentStatus(
          state: PaymentState.failed,
          channel: 'card',
          failureMessage: 'Declined',
          noMoneyTaken: true,
        ),
      ];
      world.events[7] = detail(giving: _cause);
      await tester.pumpWidget(world.app('/live/7'));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('live-give-submit')));
      await settle(tester);
      await tester.tap(find.text('Continue to secure checkout'));
      await settle(tester);
      expect(find.byKey(const ValueKey('pay-failed')), findsOneWidget);
      expect(find.byKey(const ValueKey('pay-try-again')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.9 stream ended', () {
    testWidgets('thanks, stats, replay coming, give and next', (tester) async {
      usePhone(tester);
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      world.events[9] = detail(
        id: 9,
        title: 'Evening Satsang',
        status: LiveStatus.replayProcessing,
        stream: null,
        startsAt: DateTime.now().subtract(const Duration(hours: 3)),
        replay: const ReplayMedia(
          playbackUrl: '',
          processingStatus: 'processing',
          thumbnailUrl: '',
        ),
        giving: _cause,
        joinedCount: 1431,
      );
      await tester.pumpWidget(world.app('/live/9'));
      await settle(tester);

      expect(find.byKey(const ValueKey('stream-ended')), findsOneWidget);
      expect(find.text('1.43K'), findsOneWidget);
      expect(find.textContaining('4,200.00'), findsOneWidget);
      expect(find.text('Joined live'), findsOneWidget);
      expect(find.text('Given'), findsOneWidget);
      expect(find.text('Replay is being prepared'), findsOneWidget);
      expect(find.text('Give to Aburi Retreat House'), findsOneWidget);
      expect(find.text('NEXT LIVE'), findsOneWidget);
      expect(find.text('Community Circle Live'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      await unmount(tester);
    });

    testWidgets('ended without a replay thanks the viewer', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[9] = detail(
        id: 9,
        status: LiveStatus.ended,
        stream: null,
        startsAt: DateTime.now().subtract(const Duration(hours: 3)),
      );
      await tester.pumpWidget(world.app('/live/9'));
      await settle(tester);
      expect(find.text('Session ended'), findsOneWidget);
      expect(find.text('Thank you for joining'), findsOneWidget);
      expect(find.text('No replay yet'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.13 restricted stream', () {
    testWidgets('a member opening a students-only class', (tester) async {
      usePhone(tester);
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      world.events[30] = detail(
        id: 30,
        title: 'Level 2 Live Class · Week 7',
        stream: null,
        access: const LiveAccess(
          allowed: false,
          requiredTier: 'students',
          signInRequired: false,
        ),
      );
      await tester.pumpWidget(world.app('/live/30'));
      await settle(tester);
      expect(find.byKey(const ValueKey('live-restricted')), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      expect(
        find.text('This session is for enrolled students.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('live-restricted-path')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('live-restricted-sign-in')),
        findsNothing,
      );
      // Something open to them right now.
      expect(find.text('Open to you right now'), findsOneWidget);
      await tester.tap(find.text('Watch Sunday Satsang'));
      world.events[7] = detail();
      await settle(tester);
      expect(find.text('LIVE'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a guest at a members stream is asked to sign in', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld()..loggedIn = false;
      world.events[31] = detail(
        id: 31,
        stream: null,
        access: const LiveAccess(
          allowed: false,
          requiredTier: 'members',
          signInRequired: true,
        ),
      );
      await tester.pumpWidget(world.app('/live/31'));
      await settle(tester);
      expect(
        find.text('This session is for members and students.'),
        findsOneWidget,
      );
      expect(
        find.text('Already a member or student? Sign in and it opens for you.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('live-restricted-sign-in')));
      await settle(tester);
      expect(find.text('route:/login'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a locked replay explains itself too', (tester) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[32] = detail(
        id: 32,
        status: LiveStatus.replayAvailable,
        stream: null,
        access: const LiveAccess(
          allowed: false,
          requiredTier: 'students',
          signInRequired: false,
        ),
      );
      await tester.pumpWidget(world.app('/live/replays/32'));
      await settle(tester);
      expect(find.byKey(const ValueKey('live-restricted')), findsOneWidget);
      await unmount(tester);
    });
  });

  group('9.10–9.12 replays', () {
    testWidgets('library: lengths, access badges, progress and paging', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld();
      world.catalog.replayPages = [
        LiveCardPage(
          results: [
            liveCard(
              id: 21,
              title: 'Sunday Satsang — 23 Nov',
              status: LiveStatus.replayAvailable,
              replayDurationSeconds: 4360,
              progressSeconds: 2230,
            ),
            liveCard(
              id: 22,
              title: 'Level 2 Live Class · Week 6',
              status: LiveStatus.replayAvailable,
              tier: 'students',
              allowed: false,
              replayDurationSeconds: 2720,
            ),
          ],
          categories: const ['Satsang', 'Classes'],
          nextPage: 2,
        ),
        LiveCardPage(
          results: [
            liveCard(
              id: 23,
              title: 'Retreat opening talk',
              status: LiveStatus.replayAvailable,
            ),
          ],
        ),
      ];
      await tester.pumpWidget(world.app('/live/replays'));
      await settle(tester);
      expect(find.text('Replays'), findsOneWidget);
      expect(find.text('1:12:40'), findsOneWidget);
      expect(find.text('45:20'), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('replays-load-more')));
      await settle(tester);
      expect(find.text('Retreat opening talk'), findsOneWidget);
      expect(world.catalog.replaysAsked.last, ('', 2));

      await tester.tap(find.text('Classes'));
      await settle(tester);
      expect(world.catalog.replaysAsked.last, ('Classes', 1));
      await unmount(tester);
    });

    testWidgets('detail: where you stopped and chapters to jump to', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[21] = detail(
        id: 21,
        title: 'Sunday Satsang — 23 November',
        status: LiveStatus.replayAvailable,
        stream: null,
        replay: readyReplay(progress: 2230),
      );
      await tester.pumpWidget(world.app('/live/replays/21'));
      await settle(tester);
      expect(find.textContaining('1 h 13 min'), findsOneWidget);
      expect(find.textContaining('You stopped at 37:10'), findsOneWidget);
      expect(find.bySemanticsLabel('Resume replay'), findsOneWidget);
      expect(find.text('Teaching: awareness at work'), findsOneWidget);

      await tester.tap(find.text('Teaching: awareness at work'));
      await settle(tester);
      // The player opens at the chapter.
      expect(find.text('16:05 / 1:12:40'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('player resumes, saves progress and moves by chapter', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld();
      world.events[21] = detail(
        id: 21,
        title: 'Sunday Satsang — 23 November',
        status: LiveStatus.replayAvailable,
        stream: null,
        replay: readyReplay(progress: 2230),
      );
      await tester.pumpWidget(world.app('/live/replays/21/play'));
      await settle(tester);

      // Resumed where the server says the member stopped.
      expect(find.text('37:10 / 1:12:40'), findsOneWidget);
      expect(find.text('Chat replay'), findsOneWidget);

      // A pause records the place on the phone and on the server.
      await tester.tap(find.byTooltip('Pause'));
      await settle(tester);
      expect(world.progressStore.saved['21']!.seconds, 2230);
      expect(world.catalog.progress.last, ('21', 2230, false));

      // Next chapter jumps to the questions; previous goes back.
      await tester.tap(find.byKey(const ValueKey('replay-next-chapter')));
      await settle(tester);
      expect(find.text('46:30 / 1:12:40'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('replay-prev-chapter')));
      await settle(tester);
      expect(find.text('16:05 / 1:12:40'), findsOneWidget);

      // Speed cycles.
      expect(find.text('1.0×'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('replay-speed')));
      await settle(tester);
      expect(find.text('1.25×'), findsOneWidget);
      await unmount(tester);
      // Leaving saves too.
      expect(world.progressStore.saved['21']!.seconds, 965);
    });

    testWidgets('a guest resumes from this phone; nothing is sent', (
      tester,
    ) async {
      usePhone(tester);
      final world = LiveWorld()..loggedIn = false;
      world.progressStore.saved = {
        '21': const ReplayPosition(seconds: 600, durationSeconds: 4360),
      };
      world.events[21] = detail(
        id: 21,
        status: LiveStatus.replayAvailable,
        stream: null,
        replay: readyReplay(),
      );
      await tester.pumpWidget(world.app('/live/replays/21/play'));
      await settle(tester);
      expect(find.text('10:00 / 1:12:40'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await settle(tester);
      expect(world.catalog.progress, isEmpty);
      await unmount(tester);
    });

    testWidgets('chat replay shows what was said up to this point', (
      tester,
    ) async {
      usePhone(tester);
      final start = DateTime.now().subtract(const Duration(days: 10));
      final world = LiveWorld();
      LiveChatMessage msg(int id, String name, String text, int at) =>
          LiveChatMessage(
            id: '$id',
            displayName: name,
            role: 'participant',
            text: text,
            deleted: false,
            pinned: false,
            createdAt: start.add(Duration(seconds: at)),
          );
      world.live = QuietLiveRepository(
        history: [
          msg(1, 'Abena', 'This is exactly what I needed today.', 2212),
          msg(2, 'Marie', 'Merci, from Lyon.', 3000),
        ],
      );
      world.events[21] = detail(
        id: 21,
        status: LiveStatus.replayAvailable,
        stream: null,
        startsAt: start,
        replay: readyReplay(progress: 2230),
      );
      await tester.pumpWidget(world.app('/live/replays/21/play'));
      await settle(tester);
      expect(
        find.textContaining('This is exactly what I needed'),
        findsOneWidget,
      );
      expect(find.textContaining('Merci, from Lyon.'), findsNothing);
      expect(world.live.chatCursors.first, isNull);

      await tester.tap(find.byKey(const ValueKey('replay-chat-toggle')));
      await settle(tester);
      expect(find.text('Chat replay is off.'), findsOneWidget);
      await unmount(tester);
    });
  });

  test('home cards open a live stream in its player', () {
    ActivityItem item({String? live, String? slug}) => ActivityItem(
      kind: 'live',
      title: 'Sunday Satsang',
      description: '',
      startsAt: DateTime(2026, 12, 7, 10),
      allDay: false,
      venue: '',
      audience: 'public',
      liveSoon: false,
      reminderSet: false,
      liveEventId: live,
      programSlug: slug,
    );
    expect(homeItemRoute(item(live: '7')), '/live/7');
    expect(homeItemRoute(item(slug: 'retreat')), '/programs/retreat');
    expect(homeItemRoute(item()), '/activities');
  });

  group('accessibility at 320×568, text 1.6', () {
    Future<void> fits(
      WidgetTester tester,
      LiveWorld world,
      String route, {
      Future<void> Function()? then,
    }) async {
      useSmallPhone(tester);
      await tester.pumpWidget(world.app(route, textScale: 1.6));
      await settle(tester);
      expect(tester.takeException(), isNull);
      if (then != null) {
        await then();
        await settle(tester);
        expect(tester.takeException(), isNull);
      }
      await unmount(tester);
    }

    testWidgets('hub', (tester) async {
      await fits(tester, LiveWorld()..catalog.hubValue = sampleHub(), '/live');
    });

    testWidgets('upcoming and the reminder sheet', (tester) async {
      final world = LiveWorld();
      world.catalog.upcomingValue = LiveCardPage(results: [liveCard()]);
      await fits(
        tester,
        world,
        '/live/upcoming',
        then: () => tester.tap(find.byKey(const ValueKey('stream-bell-11'))),
      );
    });

    testWidgets('stream detail', (tester) async {
      final world = LiveWorld();
      world.events[7] = detail(
        status: LiveStatus.scheduled,
        stream: null,
        startsAt: DateTime.now().add(const Duration(hours: 5)),
      );
      await fits(tester, world, '/live/7');
    });

    testWidgets('give sheet', (tester) async {
      final world = LiveWorld()..loggedIn = const bool.fromEnvironment('L');
      world.events[7] = detail(giving: _cause);
      await fits(
        tester,
        world,
        '/live/7',
        then: () async {
          await tester.ensureVisible(find.byKey(const ValueKey('live-give')));
          await tester.tap(find.byKey(const ValueKey('live-give')));
        },
      );
    });

    testWidgets('stream ended', (tester) async {
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      world.events[9] = detail(
        id: 9,
        status: LiveStatus.replayProcessing,
        stream: null,
        startsAt: DateTime.now().subtract(const Duration(hours: 3)),
        giving: _cause,
        joinedCount: 1431,
      );
      await fits(tester, world, '/live/9');
    });

    testWidgets('restricted', (tester) async {
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      world.events[30] = detail(
        id: 30,
        stream: null,
        access: const LiveAccess(
          allowed: false,
          requiredTier: 'students',
          signInRequired: true,
        ),
      );
      await fits(tester, world, '/live/30');
    });

    LiveWorld replayWorld() {
      final world = LiveWorld();
      world.catalog.replayPages = [
        LiveCardPage(
          results: [
            liveCard(
              id: 21,
              title: 'Sunday Satsang — 23 Nov',
              status: LiveStatus.replayAvailable,
              replayDurationSeconds: 4360,
            ),
          ],
          categories: const ['Satsang'],
        ),
      ];
      world.events[21] = detail(
        id: 21,
        status: LiveStatus.replayAvailable,
        stream: null,
        replay: readyReplay(progress: 120, captions: 'https://c.example/x.vtt'),
      );
      return world;
    }

    testWidgets('replay library', (tester) async {
      await fits(tester, replayWorld(), '/live/replays');
    });

    testWidgets('replay detail', (tester) async {
      await fits(tester, replayWorld(), '/live/replays/21');
    });

    testWidgets('replay player', (tester) async {
      await fits(tester, replayWorld(), '/live/replays/21/play');
    });

    testWidgets('right to left', (tester) async {
      usePhone(tester);
      final world = LiveWorld()..catalog.hubValue = sampleHub();
      await tester.pumpWidget(world.app('/live', direction: TextDirection.rtl));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });

  test('a pending poll subject answers pending before it starts', () async {
    final subject = LiveGiftSubject(
      FakeLiveCatalogRepository(),
      '7',
      const LiveGiftRequest(amount: 20),
    );
    expect((await subject.status()).state, PaymentState.pending);
    await subject.start(PaymentChannel.card);
    expect(subject.reference, 'G1');
    expect((await subject.status()).state, PaymentState.confirmed);
  });

  test('progress controller keeps the furthest place', () async {
    final container = ProviderContainer(
      overrides: [
        replayProgressStoreProvider.overrideWithValue(
          MemoryReplayProgressStore()
            ..saved = {'5': const ReplayPosition(seconds: 300)},
        ),
        isLoggedInProvider.overrideWith((ref) => false),
      ],
    );
    addTearDown(container.dispose);
    final c = container.read(replayProgressProvider.notifier);
    await c.ensureLoaded();
    expect(c.resumeAt('5', serverSeconds: 120), 300);
    expect(c.resumeAt('5', serverSeconds: 900), 900);
    await c.record(
      '5',
      const Duration(minutes: 59, seconds: 50),
      const Duration(hours: 1),
    );
    expect(c.resumeAt('5', serverSeconds: 900), 0); // watched: from the start
  });
}
