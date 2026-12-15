import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:add_2_calendar/add_2_calendar.dart' show Frequency;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/core/device_calendar.dart';
import 'package:jcf_mobile/features/activities/activities_repository.dart';
import 'package:jcf_mobile/features/activities/activities_screen.dart';
import 'package:jcf_mobile/features/activities/activity_models.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/events/centre_events_screen.dart';
import 'package:jcf_mobile/features/events/event_detail_screen.dart';
import 'package:jcf_mobile/features/events/event_format.dart';
import 'package:jcf_mobile/features/events/event_reminders.dart';
import 'package:jcf_mobile/features/events/special_days_screen.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/practice/practice_reminders.dart'
    show routeForNotificationPayload;
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'support/events_fakes.dart';
import 'upcoming_activities_test.dart'
    show FakeActivitiesRepository, activityJson, pageJson;

// --------------------------------------------------------------------------
// fixtures
// --------------------------------------------------------------------------

DateTime inDays(int days, [int hour = 16]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour);
}

const accra = {
  'id': 3,
  'name': 'Accra Centre',
  'location': 'Accra',
  'address': 'East Legon',
  'country': 'Ghana',
  'latitude': 5.636,
  'longitude': -0.161,
  'leader_name': 'Brother Yaw Darko',
  'leader_title': 'Centre leader',
};

/// An event row as the events API sends it.
Map<String, dynamic> eventJson({
  int id = 1,
  String title = 'December Thanksgiving Gathering',
  String category = 'centre',
  String format = 'in_person',
  DateTime? startsAt,
  int durationMinutes = 180,
  bool allDay = false,
  Map<String, dynamic>? centre = accra,
  Map<String, dynamic>? recurrence,
  Map<String, dynamic>? onlineJoin,
  String audience = 'members',
  String summary = 'An evening of gratitude.',
  Map<String, dynamic>? destination,
}) {
  final start = startsAt ?? inDays(3);
  return {
    ...activityJson(
      id: id,
      title: title,
      kind: 'gathering',
      activityType: 'community',
      format: format,
      startsAt: start,
      durationMinutes: durationMinutes,
      allDay: allDay,
      locationLine: 'Main hall, Accra',
      destination: destination,
      access: {
        'allowed': true,
        'required_audience': audience,
        'sign_in_required': false,
        'reason': '',
      },
    ),
    'summary': summary,
    'occurrence_key': '$id:${start.toIso8601String().substring(0, 10)}',
    'category': category,
    'venue': 'Main hall',
    'city': 'Accra',
    'online_platform': format == 'in_person' ? '' : 'Zoom',
    'centre': centre,
    'recurrence': recurrence,
    'online_join':
        onlineJoin ??
        {'available': false, 'url': '', 'platform': '', 'reason': 'not_online'},
    'audience': audience,
  };
}

const weeklySunday = {
  'frequency': 'weekly',
  'weekday': 7,
  'time': '08:00',
  'until': null,
  'text': 'Every Sunday · 08:00',
};

Widget app(
  FakeActivitiesRepository repository, {
  required EventDevice device,
  String initial = '/activities',
  bool loggedIn = true,
  double textScale = 1,
}) => ProviderScope(
  overrides: [
    activitiesRepositoryProvider.overrideWithValue(repository),
    isLoggedInProvider.overrideWith((ref) => loggedIn),
    ...device.overrides,
  ],
  child: MaterialApp.router(
    locale: const Locale('en'),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    routerConfig: GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/activities',
          builder: (_, _) => const ActivitiesScreen(),
        ),
        GoRoute(
          path: '/activities/:id',
          builder: (_, state) => EventDetailScreen(
            activityId: int.parse(state.pathParameters['id']!),
            initial: state.extra as Activity?,
            on: DateTime.tryParse(state.uri.queryParameters['on'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/centres/:id/events',
          builder: (_, state) => CentreEventsScreen(
            centreId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/events/special-days',
          builder: (_, _) => const SpecialDaysScreen(),
        ),
        for (final path in ['/login', '/home', '/programs/:slug'])
          GoRoute(path: path, builder: (_, _) => const Placeholder()),
      ],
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

/// intl puts a narrow no-break space before AM/PM; compare without it.
String _plain(String? s) => (s ?? '').replaceAll('\u202f', ' ');

Finder textN(String text) =>
    find.byWidgetPredicate((w) => w is Text && _plain(w.data) == text);

Finder textContainingN(String text) =>
    find.byWidgetPredicate((w) => w is Text && _plain(w.data).contains(text));

Future<void> scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      120,
      // The page's vertical scroller, not the chip row.
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );

void main() {
  // ------------------------------------------------------------------------
  // models and helpers
  // ------------------------------------------------------------------------

  group('models', () {
    test('a calendar day carries counts by category, in legend order', () {
      final day = CalendarDay.fromJson({
        'date': '2026-12-03',
        'count': 3,
        'has_live': false,
        'categories': {
          'special_day': 1,
          'centre': 1,
          'online': 1,
          'programme': 0,
        },
      });
      expect(day.present, [
        EventCategory.centre,
        EventCategory.online,
        EventCategory.specialDay,
      ]);
      expect(day.categories[EventCategory.programme], isNull);
    });

    test('an event row reads category, centre, recurrence and join', () {
      final a = Activity.fromJson(
        eventJson(
          category: 'online',
          recurrence: weeklySunday,
          onlineJoin: {
            'available': true,
            'url': 'https://meet.example.com/x',
            'platform': 'Zoom',
            'reason': '',
          },
        ),
      );
      expect(a.category, EventCategory.online);
      expect(a.centre?.leaderName, 'Brother Yaw Darko');
      expect(a.centre?.latitude, 5.636);
      expect(a.recurrence?.weekday, 7);
      expect(a.recurrence?.hour, 8);
      expect(a.onlineJoin.available, isTrue);
      expect(a.rowKey, startsWith('1:'));
    });

    test('a programme entry opens the programme page', () {
      final a = Activity.fromJson(
        eventJson(
          id: -4,
          category: 'programme',
          destination: {
            'type': 'programme',
            'event_id': -4,
            'program_slug': 'harmattan-2026',
          },
        ),
      );
      expect(a.isProgrammeEntry, isTrue);
      expect(eventRoute(a), '/programs/harmattan-2026');
    });

    test('the chips send the events scope', () {
      expect(const ActivityQuery(primary: PrimaryFilter.myCentre).toParams(), {
        'centre': 'mine',
      });
      expect(
        const ActivityQuery(primary: PrimaryFilter.specialDays).toParams(),
        {'category': 'special_day'},
      );
      expect(
        const ActivityQuery(primary: PrimaryFilter.programmes).toParams(),
        {'category': 'programme'},
      );
      expect(const ActivityQuery(primary: PrimaryFilter.live).toParams(), {
        'filter': 'live',
      });
    });

    test('every reminder id stays inside 7400–7799', () {
      final ids = [
        for (var slot = 0; slot < eventReminderSlots; slot++)
          for (final lead in ReminderLead.values) eventReminderId(slot, lead),
      ];
      expect(ids.toSet().length, ids.length);
      expect(ids.reduce((a, b) => a < b ? a : b), eventReminderIdBase);
      expect(ids.reduce((a, b) => a > b ? a : b), eventReminderIdLast);
      expect(() => checkEventReminderId(7300), throwsArgumentError);
      expect(() => checkEventReminderId(7800), throwsArgumentError);
    });

    test('an all-day reminder fires at 9:00 on the day or the day before', () {
      final day = DateTime(2026, 12, 24);
      expect(
        reminderFireTime(day, ReminderLead.atStart, allDay: true),
        DateTime(2026, 12, 24, 9),
      );
      expect(
        reminderFireTime(day, ReminderLead.oneDay, allDay: true),
        DateTime(2026, 12, 23, 9),
      );
      expect(
        reminderFireTime(
          DateTime(2026, 12, 20, 16),
          ReminderLead.fifteenMinutes,
          allDay: false,
        ),
        DateTime(2026, 12, 20, 15, 45),
      );
    });

    test('an event reminder tap opens its route; others are untouched', () {
      expect(
        routeForNotificationPayload('event:/activities/5'),
        '/activities/5',
      );
      expect(routeForNotificationPayload('practice-reminder'), '/practice');
      expect(routeForNotificationPayload('event:javascript'), isNull);
      expect(routeForNotificationPayload('wake-alarm'), isNull);
    });

    test('a weekly entry repeats every week with no end', () {
      final weekly = DeviceCalendarAdder.eventFor(
        CalendarEntry(
          title: 'Sunday Sitting · Accra Centre',
          start: DateTime(2026, 12, 13, 8),
          end: DateTime(2026, 12, 13, 9, 30),
          allDay: false,
          repeatsWeekly: true,
        ),
      );
      expect(weekly.recurrence?.frequency, Frequency.weekly);
      expect(weekly.recurrence?.endDate, isNull);
      final once = DeviceCalendarAdder.eventFor(
        CalendarEntry(
          title: 'Gathering',
          start: DateTime(2026, 12, 20, 16),
          end: DateTime(2026, 12, 20, 19),
          allDay: false,
        ),
      );
      expect(once.recurrence, isNull);
    });

    test('the device calendar gets times, place, notes and the link', () {
      final timed = DeviceCalendarAdder.eventFor(
        CalendarEntry(
          title: 'Gathering',
          start: DateTime(2026, 12, 20, 16),
          end: DateTime(2026, 12, 20, 19),
          allDay: false,
          location: 'Accra Centre',
          url: 'https://meet.example.com/x',
          alert: const Duration(hours: 1),
        ),
      );
      expect(timed.allDay, isFalse);
      expect(timed.startDate, DateTime(2026, 12, 20, 16));
      expect(timed.endDate, DateTime(2026, 12, 20, 19));
      expect(timed.iosParams.reminder, const Duration(hours: 1));
      expect(timed.iosParams.url, 'https://meet.example.com/x');
      final allDay = DeviceCalendarAdder.eventFor(
        CalendarEntry(
          title: 'Retreat',
          start: DateTime(2026, 12, 6, 10),
          end: DateTime(2026, 12, 7),
        ),
      );
      expect(allDay.allDay, isTrue);
      expect(allDay.startDate, DateTime(2026, 12, 6));
      expect(allDay.endDate, DateTime(2026, 12, 7, 23, 59));
    });
  });

  group('recurrence text', () {
    testWidgets('weekly, until and yearly read in the reader’s language', (
      tester,
    ) async {
      late String weekly, until, yearly, french;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final t = AppLocalizations.of(context)!;
              weekly = recurrenceText(
                t,
                'en',
                Activity.fromJson(eventJson(recurrence: weeklySunday)),
              );
              until = recurrenceText(
                t,
                'en',
                Activity.fromJson(
                  eventJson(
                    recurrence: {...weeklySunday, 'until': '2027-03-28'},
                  ),
                ),
              );
              yearly = recurrenceText(
                t,
                'en',
                Activity.fromJson(
                  eventJson(
                    startsAt: DateTime(2026, 12, 24),
                    allDay: true,
                    recurrence: {
                      'frequency': 'yearly',
                      'weekday': 4,
                      'time': null,
                    },
                  ),
                ),
              );
              return const SizedBox();
            },
          ),
        ),
      );
      final fr = await AppLocalizations.delegate.load(const Locale('fr'));
      french = recurrenceText(
        fr,
        'fr',
        Activity.fromJson(eventJson(recurrence: weeklySunday)),
      );
      expect(_plain(weekly), 'Every Sunday · 8:00 AM');
      expect(_plain(until), 'Every Sunday · 8:00 AM, until 28 Mar 2027');
      expect(yearly, 'Every year on 24 December');
      expect(french, startsWith('Chaque dimanche'));
    });
  });

  // ------------------------------------------------------------------------
  // 8.1 calendar
  // ------------------------------------------------------------------------

  group('8.1 events calendar', () {
    testWidgets('days carry a dot per category, a legend, and spoken counts', (
      tester,
    ) async {
      final today = DateTime.now();
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(results: [eventJson(startsAt: inDays(0, 23))]),
        ],
        calendarDays: [
          CalendarDay(
            date: DateTime(today.year, today.month, today.day),
            count: 3,
            hasLive: false,
            categories: const {
              EventCategory.centre: 1,
              EventCategory.online: 2,
            },
          ),
        ],
      );
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month_rounded));
      await tester.pumpAndSettle();

      final cell = find.byKey(ValueKey('calendar-day-${today.day}'));
      final dotFinder = find.descendant(
        of: cell,
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('calendar-dot-'),
        ),
      );
      expect(dotFinder, findsNWidgets(2));
      final dots = tester
          .widgetList<Container>(dotFinder)
          .map((c) => (c.decoration! as BoxDecoration).color)
          .toList();
      expect(dots, [EventCategory.centre.color, EventCategory.online.color]);

      await scrollTo(tester, find.byKey(const ValueKey('events-legend')));
      expect(find.byKey(const ValueKey('events-legend')), findsOneWidget);
      for (final label in ['Centre', 'Online', 'Programme', 'Special day']) {
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('events-legend')),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      expect(
        find.bySemanticsLabel(RegExp('1 centre gathering, 2 online sessions')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Nothing on')), findsWidgets);
    });

    testWidgets('the calendar opens on today, with its events below', (
      tester,
    ) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(results: [eventJson(startsAt: inDays(0, 23))]),
        ],
      );
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month_rounded));
      await tester.pumpAndSettle();
      expect(repository.queries.last.from, isNotNull);
      await scrollTo(tester, find.text('December Thanksgiving Gathering'));
      expect(find.text('December Thanksgiving Gathering'), findsOneWidget);
    });
  });

  // ------------------------------------------------------------------------
  // 8.2 list
  // ------------------------------------------------------------------------

  group('8.2 events list', () {
    testWidgets('My centre asks for the signed-in reader’s centre', (
      tester,
    ) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(results: [eventJson()]),
        ],
      );
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My centre'));
      await tester.pumpAndSettle();
      expect(repository.queries.last.primary, PrimaryFilter.myCentre);
      expect(repository.queries.last.toParams()['centre'], 'mine');
    });

    testWidgets('a guest has no My centre chip', (tester) async {
      await tester.pumpWidget(
        app(FakeActivitiesRepository(), device: EventDevice(), loggedIn: false),
      );
      await tester.pumpAndSettle();
      expect(find.text('My centre'), findsNothing);
      expect(find.text('Special days'), findsOneWidget);
    });

    testWidgets('My centre without a centre explains why it is empty', (
      tester,
    ) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(),
          {...pageJson(results: []), 'my_centre': null},
        ],
      );
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My centre'));
      await tester.pumpAndSettle();
      expect(find.text('No centre linked yet'), findsOneWidget);
    });

    testWidgets('Special days filters and links to the observances page', (
      tester,
    ) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(),
          pageJson(
            results: [
              eventJson(
                id: 9,
                title: 'Christmas Eve Reflection',
                category: 'special_day',
                allDay: true,
                centre: null,
                audience: 'public',
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Special days'));
      await tester.pumpAndSettle();
      expect(repository.queries.last.toParams()['category'], 'special_day');
      expect(find.text('Christmas Eve Reflection'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('activity-category-specialDay')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('activities-special-days-link')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SpecialDaysScreen), findsOneWidget);
    });

    testWidgets('Programmes asks for programme entries', (tester) async {
      final repository = FakeActivitiesRepository();
      await tester.pumpWidget(app(repository, device: EventDevice()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Programmes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Programmes'));
      await tester.pumpAndSettle();
      expect(repository.queries.last.toParams()['category'], 'programme');
    });

    testWidgets('a weekly event shows its recurring badge, once per week', (
      tester,
    ) async {
      final first = inDays(1, 8);
      final second = first.add(const Duration(days: 7));
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    title: 'Sunday Sitting',
                    startsAt: first,
                    recurrence: weeklySunday,
                  ),
                  eventJson(
                    title: 'Sunday Sitting',
                    startsAt: second,
                    recurrence: weeklySunday,
                  ),
                ],
              ),
            ],
          ),
          device: EventDevice(),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('activity-recurring')),
        findsNWidgets(2),
      );
      expect(textN('Every Sunday · 8:00 AM'), findsNWidgets(2));
    });

    testWidgets('a programme entry opens the programme page', (tester) async {
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    id: -4,
                    title: 'Harmattan Silent Retreat',
                    category: 'programme',
                    allDay: true,
                    destination: {
                      'type': 'programme',
                      'event_id': -4,
                      'program_slug': 'harmattan-2026',
                    },
                  ),
                ],
              ),
            ],
          ),
          device: EventDevice(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Harmattan Silent Retreat'));
      await tester.pumpAndSettle();
      expect(find.byType(Placeholder), findsOneWidget);
      expect(find.byType(EventDetailScreen), findsNothing);
    });
  });

  // ------------------------------------------------------------------------
  // 8.3 detail
  // ------------------------------------------------------------------------

  group('8.3 event detail', () {
    Map<String, dynamic> hybrid() => eventJson(
      format: 'hybrid',
      recurrence: weeklySunday,
      onlineJoin: {
        'available': true,
        'url': 'https://meet.example.com/x',
        'platform': 'Zoom',
        'reason': '',
      },
    );

    testWidgets('a full page with badges, when, where, online and leader', (
      tester,
    ) async {
      final device = EventDevice();
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(results: [hybrid()]),
        ],
      );
      await tester.pumpWidget(
        app(repository, device: device, initial: '/activities/1'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EventDetailScreen), findsOneWidget);
      expect(repository.detailIds, [1]);
      expect(find.text('Centre gathering'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);
      expect(find.text('December Thanksgiving Gathering'), findsOneWidget);
      final when = find.byKey(const ValueKey('event-detail-when'));
      expect(
        find.descendant(of: when, matching: textN('Every Sunday · 8:00 AM')),
        findsOneWidget,
      );
      final where = find.byKey(const ValueKey('event-detail-where'));
      expect(
        find.descendant(of: where, matching: find.text('Accra Centre')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: where,
          matching: find.textContaining('also streamed online'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('event-detail-online')), findsOneWidget);
      expect(find.text('Joining link ready'), findsOneWidget);
      expect(find.text('Brother Yaw Darko'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('event-detail-map')));
      await tester.pump();
      expect(device.directions.calls.single.$1, 5.636);
      expect(device.directions.calls.single.$2, -0.161);

      await scrollTo(tester, find.byKey(const ValueKey('event-detail-join')));
      await tester.tap(find.byKey(const ValueKey('event-detail-join')));
      await tester.pump();
      expect(device.links.opened, ['https://meet.example.com/x']);
    });

    testWidgets('the joining link waits for a registration', (tester) async {
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    format: 'online',
                    category: 'online',
                    onlineJoin: {
                      'available': false,
                      'url': '',
                      'platform': 'Zoom',
                      'reason': 'register',
                    },
                  ),
                ],
              ),
            ],
          ),
          device: EventDevice(),
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Register to get the joining link'), findsOneWidget);
      expect(find.byKey(const ValueKey('event-detail-join')), findsNothing);
      expect(find.byKey(const ValueKey('event-detail-where')), findsNothing);
    });

    testWidgets('share sends the title, date and place', (tester) async {
      final device = EventDevice();
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(results: [hybrid()]),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-share')));
      await tester.pump();
      expect(device.sharer.texts.single, contains('December Thanksgiving'));
      expect(device.sharer.texts.single, contains('Accra Centre'));
    });

    testWidgets('the centre row opens the centre’s events', (tester) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(results: [hybrid()]),
        ],
      )..centre = CentreEvents.fromJson({'centre': accra});
      await tester.pumpWidget(
        app(repository, device: EventDevice(), initial: '/activities/1'),
      );
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('event-detail-centre-events'));
      await scrollTo(tester, row);
      // Clear of the page's footer (the online session link sits above it).
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(CentreEventsScreen), findsOneWidget);
    });
  });

  // ------------------------------------------------------------------------
  // 8.4 reminders
  // ------------------------------------------------------------------------

  group('8.4 reminder setup', () {
    testWidgets('several lead times schedule only 7400–7799 ids; off cancels', (
      tester,
    ) async {
      final device = EventDevice();
      final start = inDays(3);
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(results: [eventJson(id: 7, startsAt: start)]),
            ],
          ),
          device: device,
          initial: '/activities/7',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();

      expect(find.text('When it starts'), findsOneWidget);
      expect(find.text('1 hour before'), findsOneWidget);
      await tester.tap(find.text('15 minutes before'));
      await tester.tap(find.text('1 day before'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('event-reminder-save')));
      await tester.pumpAndSettle();

      final scheduled = device.notifications.scheduled;
      expect(scheduled.keys.toSet(), {
        eventReminderId(7, ReminderLead.fifteenMinutes),
        eventReminderId(7, ReminderLead.oneDay),
      });
      expect(
        scheduled[eventReminderId(7, ReminderLead.fifteenMinutes)],
        start.subtract(const Duration(minutes: 15)),
      );
      expect(
        scheduled[eventReminderId(7, ReminderLead.oneDay)],
        start.subtract(const Duration(days: 1)),
      );
      expect(
        device.notifications.payloads.values,
        everyElement('event:/activities/7'),
      );
      expect(device.store.saved.single.leads, {
        ReminderLead.fifteenMinutes,
        ReminderLead.oneDay,
      });
      expect(find.text('Reminder on'), findsOneWidget);
      expect(find.text('2 reminders set'), findsOneWidget);
      // Let the snack bar go before reaching the footer again.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-reminder-off')));
      await tester.pumpAndSettle();
      expect(device.notifications.scheduled, isEmpty);
      expect(
        device.notifications.cancelled,
        everyElement(
          inInclusiveRange(eventReminderIdBase, eventReminderIdLast),
        ),
      );
      expect(
        device.notifications.cancelled,
        containsAll([
          for (final lead in ReminderLead.values) eventReminderId(7, lead),
        ]),
      );
      expect(device.store.saved, isEmpty);
      expect(find.text('Remind me'), findsOneWidget);
    });

    testWidgets('a lead time already gone cannot be chosen', (tester) async {
      final device = EventDevice();
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    startsAt: DateTime.now().add(const Duration(minutes: 30)),
                  ),
                ],
              ),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();
      expect(find.text('Already passed'), findsNWidgets(2));
    });

    testWidgets('notifications off: saved, and the snack offers Settings', (
      tester,
    ) async {
      final device = EventDevice(
        permission: NotificationPermissionStatus.permanentlyDenied,
      );
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(results: [eventJson()]),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('When it starts'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('event-reminder-save')));
      await tester.pumpAndSettle();
      expect(
        find.text('Reminders are saved, but notifications are off for JCF.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Open settings'));
      await tester.pump();
      expect(device.permissions.settingsOpened, 1);
      expect(device.store.saved, hasLength(1));
    });

    testWidgets('the first save asks for notifications', (tester) async {
      final device = EventDevice(
        permission: NotificationPermissionStatus.notDetermined,
      );
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(results: [eventJson()]),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 hour before'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('event-reminder-save')));
      await tester.pumpAndSettle();
      expect(device.permissions.requests, 1);
    });

    test('colliding ids get different slots; a full phone refuses', () async {
      final device = EventDevice();
      final container = ProviderContainer(overrides: device.overrides);
      addTearDown(container.dispose);
      final controller = container.read(eventRemindersProvider.notifier);
      final a = Activity.fromJson(eventJson(id: 5));
      final b = Activity.fromJson(eventJson(id: 105));
      await controller.save(a, {ReminderLead.atStart});
      await controller.save(b, {ReminderLead.atStart});
      final state = container.read(eventRemindersProvider);
      expect(state.reminders[5]!.slot, 5);
      expect(state.reminders[105]!.slot, 6);
      for (var id = 1000; id < 1098; id++) {
        await controller.save(Activity.fromJson(eventJson(id: id)), {
          ReminderLead.atStart,
        });
      }
      final outcome = await controller.save(
        Activity.fromJson(eventJson(id: 5000)),
        {ReminderLead.atStart},
      );
      expect(outcome, EventReminderOutcome.full);
      expect(
        device.notifications.scheduled.keys,
        everyElement(
          inInclusiveRange(eventReminderIdBase, eventReminderIdLast),
        ),
      );
    });
  });

  // ------------------------------------------------------------------------
  // 8.5 add to calendar
  // ------------------------------------------------------------------------

  group('8.5 add to device calendar', () {
    testWidgets('the sheet hands the entry to the calendar helper', (
      tester,
    ) async {
      final device = EventDevice();
      final start = inDays(3);
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    format: 'hybrid',
                    startsAt: start,
                    onlineJoin: {
                      'available': true,
                      'url': 'https://meet.example.com/x',
                      'platform': 'Zoom',
                      'reason': '',
                    },
                  ),
                ],
              ),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-calendar')));
      await tester.pumpAndSettle();
      expect(find.text('Add to your calendar'), findsOneWidget);
      expect(find.text('1 hour before'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('event-calendar-add')));
      await tester.pumpAndSettle();

      final entry = device.calendar.added.single;
      expect(entry.title, 'December Thanksgiving Gathering');
      expect(entry.start, start);
      expect(entry.end, start.add(const Duration(minutes: 180)));
      expect(entry.allDay, isFalse);
      expect(entry.location, contains('Main hall'));
      expect(entry.location, contains('East Legon'));
      expect(entry.notes, contains('Directions: https://'));
      expect(entry.notes, contains('Join online: https://meet.example.com/x'));
      expect(entry.url, 'https://meet.example.com/x');
      expect(entry.alert, const Duration(hours: 1));
      expect(find.text('Add to your calendar'), findsNothing);
    });

    testWidgets('a refused calendar says so and keeps the sheet', (
      tester,
    ) async {
      final device = EventDevice()..calendar.works = false;
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(results: [eventJson()]),
            ],
          ),
          device: device,
          initial: '/activities/1',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-calendar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-calendar-add')));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t open your calendar.'), findsOneWidget);
      expect(find.text('Add to your calendar'), findsOneWidget);
    });
  });

  // ------------------------------------------------------------------------
  // 8.6 centre events
  // ------------------------------------------------------------------------

  CentreEvents centre() => CentreEvents.fromJson({
    'centre': accra,
    'is_my_centre': true,
    'weekly': [
      eventJson(
        id: 11,
        title: 'Sunday Sitting',
        startsAt: inDays(2, 8),
        durationMinutes: 90,
        recurrence: weeklySunday,
      ),
    ],
    'upcoming': [
      eventJson(id: 12, title: 'Thanksgiving', startsAt: inDays(15)),
    ],
  });

  group('8.6 centre events', () {
    testWidgets('weekly gatherings and what is coming up', (tester) async {
      final repository = FakeActivitiesRepository(
        pages: [
          pageJson(
            results: [
              eventJson(id: 12, title: 'Thanksgiving', startsAt: inDays(15)),
            ],
          ),
        ],
      )..centre = centre();
      await tester.pumpWidget(
        app(repository, device: EventDevice(), initial: '/centres/3/events'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Accra Centre'), findsOneWidget);
      expect(find.byKey(const ValueKey('centre-my-centre')), findsOneWidget);
      expect(find.textContaining('Leader: Brother Yaw Darko'), findsOneWidget);
      expect(find.text('EVERY WEEK'), findsOneWidget);
      expect(find.text('Sunday Sitting'), findsOneWidget);
      expect(textContainingN('Every Sunday · 8:00 AM'), findsOneWidget);
      expect(find.text('COMING UP'), findsOneWidget);
      expect(find.text('Thanksgiving'), findsOneWidget);
      expect(find.textContaining('Members'), findsWidgets);

      await tester.tap(find.text('Thanksgiving'));
      await tester.pumpAndSettle();
      expect(find.byType(EventDetailScreen), findsOneWidget);
    });

    testWidgets('a centre with nothing on says so', (tester) async {
      final repository = FakeActivitiesRepository()
        ..centre = CentreEvents.fromJson({'centre': accra});
      await tester.pumpWidget(
        app(repository, device: EventDevice(), initial: '/centres/3/events'),
      );
      await tester.pumpAndSettle();
      expect(find.text('No events at this centre yet'), findsOneWidget);
    });
  });

  // ------------------------------------------------------------------------
  // 8.7 special days
  // ------------------------------------------------------------------------

  List<Map<String, dynamic>> specialDays() => [
    eventJson(
      id: 21,
      title: 'World Meditation Day',
      category: 'special_day',
      allDay: true,
      centre: null,
      audience: 'public',
      startsAt: inDays(18, 0),
      durationMinutes: 1440,
      summary: 'A shared sitting across all centres at 7:00 PM',
    ),
    eventJson(
      id: 22,
      title: 'Christmas Eve Reflection',
      category: 'special_day',
      allDay: true,
      centre: null,
      audience: 'public',
      startsAt: inDays(21, 0),
      durationMinutes: 1440,
      summary: 'Evening chants, all centres',
    ),
    eventJson(
      id: 23,
      title: 'Foundation Anniversary',
      category: 'special_day',
      allDay: true,
      centre: null,
      audience: 'public',
      startsAt: inDays(70, 0),
      durationMinutes: 1440,
      summary: '',
    ),
  ];

  group('8.7 observances & special days', () {
    testWidgets('next one first, the rest by month, with descriptions', (
      tester,
    ) async {
      final repository = FakeActivitiesRepository(
        pages: [pageJson(results: specialDays())],
      );
      await tester.pumpWidget(
        app(
          repository,
          device: EventDevice(),
          initial: '/events/special-days',
          loggedIn: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.queries.single.primary, PrimaryFilter.specialDays);
      expect(find.text('NEXT · IN 18 DAYS'), findsOneWidget);
      expect(find.text('World Meditation Day'), findsOneWidget);
      expect(
        find.textContaining('A shared sitting across all centres'),
        findsOneWidget,
      );
      expect(find.text('Christmas Eve Reflection'), findsOneWidget);
      expect(
        find.textContaining('Evening chants, all centres'),
        findsOneWidget,
      );
      await scrollTo(tester, find.text('Foundation Anniversary'));
      expect(
        find.text(
          'Special days are set by the foundation and appear in everyone’s calendar.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Remind me schedules an all-day reminder at 9:00', (
      tester,
    ) async {
      final device = EventDevice();
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(pages: [pageJson(results: specialDays())]),
          device: device,
          initial: '/events/special-days',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('special-days-hero-remind')));
      await tester.pumpAndSettle();

      final day = inDays(18, 0);
      expect(device.notifications.scheduled, {
        eventReminderId(21, ReminderLead.atStart): DateTime(
          day.year,
          day.month,
          day.day,
          9,
        ),
      });
      expect(find.text('We’ll remind you on the day.'), findsOneWidget);
      expect(find.text('Reminder on'), findsOneWidget);

      // A row's bell sets its own.
      await tester.tap(find.byKey(const ValueKey('special-day-remind-22')));
      await tester.pumpAndSettle();
      expect(device.notifications.scheduled, hasLength(2));
      expect(device.notifications.bodies.values, everyElement('Today'));
    });
  });

  // ------------------------------------------------------------------------
  // small phone, large text
  // ------------------------------------------------------------------------

  group('320×568 at text scale 1.6', () {
    void smallPhone(WidgetTester tester) {
      tester.view.physicalSize = const Size(320 * 3, 568 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    testWidgets('detail, reminder sheet and calendar sheet fit', (
      tester,
    ) async {
      smallPhone(tester);
      await tester.pumpWidget(
        app(
          FakeActivitiesRepository(
            pages: [
              pageJson(
                results: [
                  eventJson(
                    format: 'hybrid',
                    recurrence: weeklySunday,
                    onlineJoin: {
                      'available': true,
                      'url': 'https://meet.example.com/x',
                      'platform': 'Zoom',
                      'reason': '',
                    },
                  ),
                ],
              ),
            ],
          ),
          device: EventDevice(),
          initial: '/activities/1',
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('event-detail-remind')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.text('Remind me').first)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('event-detail-calendar')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('calendar with legend, centre events and special days fit', (
      tester,
    ) async {
      smallPhone(tester);
      final today = DateTime.now();
      final repository = FakeActivitiesRepository(
        pages: [pageJson(results: specialDays())],
        calendarDays: [
          CalendarDay(
            date: DateTime(today.year, today.month, today.day),
            count: 4,
            hasLive: false,
            categories: const {
              EventCategory.centre: 1,
              EventCategory.online: 1,
              EventCategory.programme: 1,
              EventCategory.specialDay: 1,
            },
          ),
        ],
      )..centre = centre();
      await tester.pumpWidget(
        app(repository, device: EventDevice(), textScale: 1.6),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        app(
          repository,
          device: EventDevice(),
          initial: '/centres/3/events',
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        app(
          repository,
          device: EventDevice(),
          initial: '/events/special-days',
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
