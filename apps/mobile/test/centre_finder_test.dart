import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/core/device_calendar.dart';
import 'package:jcf_mobile/features/auth/auth_outcome_screens.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/auth/auth_repository.dart';
import 'package:jcf_mobile/features/auth/resend_help_screen.dart';
import 'package:jcf_mobile/features/centres/centre_detail_screen.dart';
import 'package:jcf_mobile/features/centres/centre_finder_screen.dart';
import 'package:jcf_mobile/features/centres/centre_models.dart';
import 'package:jcf_mobile/features/centres/centre_services.dart';
import 'package:jcf_mobile/features/centres/centre_sheets.dart';
import 'package:jcf_mobile/features/welcome/access_choice_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Design section 14: the centre finder, a centre's page, directions,
/// calling, contact, following, and "Find a centre" now opening it.

const _member = Member(
  id: 1,
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000000',
  isMember: true,
  isStudent: false,
  centre: 'Accra Centre',
);

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);
  final Member? member;

  @override
  Future<Member?> build() async => member;
}

ServiceTime _time(
  int weekday,
  String time,
  String title, {
  int inDays = 3,
  String note = '',
}) => ServiceTime(
  activityId: weekday * 100 + int.parse(time.split(':').first),
  title: title,
  weekday: weekday,
  time: time,
  durationMinutes: 90,
  nextStartsAt: DateTime.now().add(Duration(days: inDays)),
  noteForNext: note,
);

class FakeCalendar implements CalendarAdder {
  FakeCalendar({this.ok = true});
  final bool ok;
  final added = <CalendarEntry>[];

  @override
  Future<bool> add(CalendarEntry entry) async {
    added.add(entry);
    return ok;
  }
}

Centre _accra({
  bool officeOpen = true,
  bool following = false,
  bool signedIn = true,
}) => Centre(
  id: 1,
  name: 'Accra Centre',
  city: 'Accra',
  area: 'East Legon',
  country: 'Ghana',
  latitude: 5.636,
  longitude: -0.161,
  isMyCentre: true,
  isFollowing: following,
  wheelchairAccess: true,
  serviceTimes: [
    _time(3, '17:30', 'Awareness Study Circle', inDays: 6),
    _time(7, '08:00', 'Sunday Sitting'),
  ],
  address: '12 Lagos Avenue',
  description: 'A quiet hall off the main road.',
  directionsNote: 'Ask for the meditation centre.',
  firstVisitNote: 'Arrive 15 minutes early and someone will show you around.',
  leaderName: 'Brother Yaw Darko',
  leaderTitle: 'Centre Director',
  phone: '+233 30 000 0147',
  email: 'accra@jcf.example',
  whatsappLink: signedIn ? 'https://chat.whatsapp.com/abc' : '',
  telegramLink: signedIn ? 'https://evil.example/join' : '',
  hasGroupLinks: true,
  office: OfficeHours(
    days: const [2, 3, 4, 5, 6],
    opens: '09:00',
    closes: '16:00',
    openNow: officeOpen,
    nextOpen: officeOpen ? null : DateTime(2026, 12, 8, 9),
  ),
  nextSitting: _time(7, '08:00', 'Sunday Sitting'),
  upcomingEventsCount: 4,
);

List<Centre> _all({bool withDistance = false}) => [
  Centre(
    id: 1,
    name: 'Accra Centre',
    city: 'Accra',
    area: 'East Legon',
    country: 'Ghana',
    latitude: 5.636,
    longitude: -0.161,
    isMyCentre: true,
    wheelchairAccess: true,
    distanceKm: withDistance ? 2.4 : null,
    serviceTimes: [_time(7, '08:00', 'Sunday Sitting')],
  ),
  Centre(
    id: 2,
    name: 'Kumasi Centre',
    city: 'Kumasi',
    area: 'Adum',
    country: 'Ghana',
    latitude: 6.688,
    longitude: -1.624,
    childrensProgramme: true,
    distanceKm: withDistance ? 248 : null,
    serviceTimes: [_time(5, '18:00', 'Friday Sitting')],
  ),
  Centre(
    id: 3,
    name: 'Suame Circle',
    kind: 'home_circle',
    city: 'Kumasi',
    country: 'Ghana',
    serviceTimes: [_time(6, '10:00', 'Circle')],
  ),
  const Centre(
    id: 4,
    name: 'London Centre',
    city: 'London',
    country: 'United Kingdom',
    latitude: 51.5,
    longitude: -0.12,
  ),
];

class FakeCentreRepository extends CentreRepository {
  FakeCentreRepository({this.detail, this.fail = false}) : super(Dio());

  Centre? detail;
  final bool fail;
  final List<LatLng?> origins = [];
  final List<(int, bool)> follows = [];

  @override
  Future<CentreList> centres({LatLng? origin}) async {
    origins.add(origin);
    if (fail) throw Exception('offline');
    return CentreList(
      centres: _all(withDistance: origin != null),
      countries: const ['Ghana', 'United Kingdom'],
      cities: const [
        CityCount('Accra', 'Ghana', 1),
        CityCount('Kumasi', 'Ghana', 2),
        CityCount('London', 'United Kingdom', 1),
      ],
      sortedByDistance: origin != null,
    );
  }

  @override
  Future<Centre> centre(int id, {LatLng? origin}) async {
    if (fail) throw Exception('offline');
    return detail ?? _accra();
  }

  @override
  Future<bool> setFollowing(int id, bool follow) async {
    follows.add((id, follow));
    detail = (detail ?? _accra()).copyWith(isFollowing: follow);
    return follow;
  }
}

class FakeLocation implements LocationService {
  FakeLocation(this.result);
  final LocationResult result;
  int calls = 0;

  @override
  Future<LocationResult> currentPosition() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openSettings() async => true;
}

class FakeLauncher implements CentreLauncher {
  final List<String> calls = [];

  @override
  Future<bool> call(String phone) async {
    calls.add('call:${dialable(phone)}');
    return true;
  }

  @override
  Future<bool> email(String address, {String subject = ''}) async {
    calls.add('email:$address');
    return true;
  }

  @override
  Future<bool> openLink(String url) async {
    calls.add('link:$url');
    return true;
  }

  @override
  Future<bool> directions(
    MapApp app, {
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    calls.add('directions:${app.name}:$latitude,$longitude');
    return true;
  }

  @override
  Future<void> copy(String text) async => calls.add('copy:$text');
}

class FakePrefs implements CentrePrefs {
  MapApp? app;
  final List<String> recent = [];

  @override
  Future<MapApp?> preferredMapApp() async => app;

  @override
  Future<void> setPreferredMapApp(MapApp? value) async => app = value;

  @override
  Future<List<String>> recentSearches() async => List.of(recent);

  @override
  Future<void> addRecentSearch(String query) async => recent.insert(0, query);
}

Widget _harness({
  required FakeCentreRepository repo,
  FakeLocation? location,
  FakeLauncher? launcher,
  FakePrefs? prefs,
  FakeCalendar? calendar,
  String initial = '/centres',
  Member? member = _member,
  double textScale = 1,
  List<String>? visited,
}) {
  Widget stub(GoRouterState state) {
    visited?.add(state.uri.toString());
    return Scaffold(body: Text('route:${state.uri}'));
  }

  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/centres', builder: (_, _) => const CentreFinderScreen()),
      GoRoute(
        path: '/centres/:id',
        builder: (_, state) => CentreDetailScreen(
          id: int.parse(state.pathParameters['id']!),
          fromList: state.extra as Centre?,
        ),
        routes: [
          GoRoute(
            path: 'times',
            builder: (_, state) =>
                CentreTimesScreen(id: int.parse(state.pathParameters['id']!)),
          ),
          GoRoute(
            path: 'contact',
            builder: (_, state) =>
                CentreContactScreen(id: int.parse(state.pathParameters['id']!)),
          ),
          GoRoute(path: 'events', builder: (_, state) => stub(state)),
        ],
      ),
      GoRoute(path: '/home', builder: (_, state) => stub(state)),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
      centreRepositoryProvider.overrideWithValue(repo),
      locationServiceProvider.overrideWithValue(
        location ?? FakeLocation(const LocationResult(LocationOutcome.denied)),
      ),
      centreLauncherProvider.overrideWithValue(launcher ?? FakeLauncher()),
      centrePrefsProvider.overrideWithValue(prefs ?? FakePrefs()),
      calendarAdderProvider.overrideWithValue(calendar ?? FakeCalendar()),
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

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('models and links', () {
    test('filters use only recorded facts', () {
      final all = _all();
      List<String> names(CentreFilters f) => [
        for (final c in all)
          if (f.matches(c)) c.name,
      ];
      expect(names(const CentreFilters(country: 'United Kingdom')), [
        'London Centre',
      ]);
      expect(names(const CentreFilters(kind: 'home_circle')), ['Suame Circle']);
      expect(names(const CentreFilters(meets: 'sunday')), ['Accra Centre']);
      expect(names(const CentreFilters(meets: 'weekdays')), ['Kumasi Centre']);
      expect(names(const CentreFilters(wheelchair: true)), ['Accra Centre']);
      expect(names(const CentreFilters(children: true)), ['Kumasi Centre']);
      expect(const CentreFilters(country: 'Ghana', wheelchair: true).count, 2);
      expect(centreMatches(all[1], 'kum'), isTrue);
      expect(centreMatches(all[0], 'legon'), isTrue);
    });

    test('directions links use the pin, else the address', () {
      expect(
        directionsLink(
          MapApp.google,
          latitude: 5.6,
          longitude: -0.1,
        ).toString(),
        'https://www.google.com/maps/dir/?api=1&destination=5.6%2C-0.1',
      );
      expect(
        directionsLink(MapApp.apple, latitude: 5.6, longitude: -0.1).host,
        'maps.apple.com',
      );
      expect(
        directionsLink(MapApp.waze, query: '12 Lagos Avenue').queryParameters,
        {'q': '12 Lagos Avenue'},
      );
      expect(mapAppsFor(TargetPlatform.android), [MapApp.google, MapApp.waze]);
      expect(mapAppsFor(TargetPlatform.iOS), contains(MapApp.apple));
    });

    test('phone numbers and group links are sanitised', () {
      expect(dialable('+233 30 000 0147'), '+233300000147');
      expect(dialable('030;evil'), '030');
      expect(isSafeGroupLink('https://chat.whatsapp.com/abc'), isTrue);
      expect(isSafeGroupLink('https://t.me/jcf'), isTrue);
      expect(isSafeGroupLink('http://chat.whatsapp.com/abc'), isFalse);
      expect(isSafeGroupLink('https://evil.example/join'), isFalse);
    });

    test('parses the API', () {
      final list = CentreList.fromJson({
        'sorted_by': 'distance',
        'results': [
          {
            'id': 1,
            'name': 'Accra Centre',
            'distance_km': 2.4,
            'latitude': 5.6,
            'longitude': -0.2,
            'service_times': [
              {
                'activity_id': 9,
                'title': 'Sitting',
                'weekday': 7,
                'time': '08:00',
              },
            ],
          },
        ],
        'countries': ['Ghana'],
        'cities': [
          {'city': 'Accra', 'country': 'Ghana', 'count': 1},
        ],
      });
      expect(list.sortedByDistance, isTrue);
      expect(list.centres.single.distanceKm, 2.4);
      expect(list.centres.single.meetingDays, {7});
      final detail = Centre.fromJson({
        'id': 1,
        'name': 'A',
        'leader': {'name': 'Yaw', 'title': 'Director'},
        'office': {
          'days': [2, 3],
          'opens': '09:00',
          'closes': '16:00',
          'open_now': false,
          'next_open': '2026-12-08T09:00:00+00:00',
        },
      });
      expect(detail.leaderName, 'Yaw');
      expect(detail.office!.openNow, isFalse);
    });
  });

  group('finder (14.1–14.4)', () {
    testWidgets('lists centres by place, with my centre and their week', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_harness(repo: FakeCentreRepository()));
      await tester.pumpAndSettle();
      expect(find.text('Centres'), findsOneWidget);
      expect(find.text('Sorted by country and city'), findsOneWidget);
      expect(find.byType(CentreRow), findsNWidgets(4));
      expect(find.text('My centre'), findsOneWidget);
      expect(find.text('East Legon, Accra'), findsOneWidget);
      expect(find.textContaining('Sun 8:00'), findsOneWidget);
      expect(find.text('2.4 km'), findsNothing);
    });

    testWidgets('Near me asks first, then sorts by distance', (tester) async {
      _phone(tester);
      final repo = FakeCentreRepository();
      final location = FakeLocation(
        const LocationResult(LocationOutcome.found, LatLng(5.6, -0.2)),
      );
      await tester.pumpWidget(_harness(repo: repo, location: location));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('near-me')));
      await tester.pumpAndSettle();
      expect(find.text('Find centres near you'), findsOneWidget);
      expect(location.calls, 0);
      await tester.tap(find.byKey(const ValueKey('location-allow')));
      await tester.pumpAndSettle();
      expect(location.calls, 1);
      expect(repo.origins.last?.latitude, 5.6);
      expect(find.text('Sorted by distance from you'), findsOneWidget);
      expect(find.text('2.4 km'), findsOneWidget);
      expect(find.text('248 km'), findsOneWidget);
    });

    testWidgets('a refused location keeps the place order and says so', (
      tester,
    ) async {
      _phone(tester);
      final repo = FakeCentreRepository();
      await tester.pumpWidget(_harness(repo: repo));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('near-me')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('location-allow')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Location is off for JCF. Centres stay sorted by country and city.',
        ),
        findsOneWidget,
      );
      expect(repo.origins.every((o) => o == null), isTrue);
    });

    testWidgets('search shows centres and cities, then filters the list', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_harness(repo: FakeCentreRepository()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-search')));
      await tester.enterText(
        find.byKey(const ValueKey('centre-search')),
        'kum',
      );
      await tester.pumpAndSettle();
      expect(find.text('CENTRES'), findsOneWidget);
      expect(find.text('CITIES'), findsOneWidget);
      expect(find.text('Kumasi, Ghana'), findsOneWidget);
      expect(find.text('2 centres'), findsOneWidget);
      expect(find.text('No centre near you?'), findsOneWidget);

      await tester.tap(find.text('Kumasi, Ghana'));
      await tester.pumpAndSettle();
      expect(find.byType(CentreRow), findsNWidgets(2));
      expect(find.text('Accra Centre'), findsNothing);
    });

    testWidgets('the filter sheet counts before it closes', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(repo: FakeCentreRepository()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-filters')));
      await tester.pumpAndSettle();
      expect(find.text('Show 4 centres'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filter-wheelchair')));
      await tester.pumpAndSettle();
      expect(find.text('Show 1 centre'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filters-apply')));
      await tester.pumpAndSettle();
      expect(find.byType(CentreRow), findsOneWidget);
      expect(find.text('Filters · 1'), findsOneWidget);
    });

    testWidgets('the map places pinned centres and opens the chosen one', (
      tester,
    ) async {
      _phone(tester);
      final visited = <String>[];
      await tester.pumpWidget(
        _harness(repo: FakeCentreRepository(), visited: visited),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('view-map')));
      await tester.pumpAndSettle();
      // The home circle has no pin (D-45).
      expect(find.byKey(const ValueKey('map-pin-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('map-pin-3')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('map-pin-2')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('map-selected')),
          matching: find.text('Kumasi Centre'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Brother Yaw Darko'), findsOneWidget);
    });

    testWidgets('a failed load offers the website as the fallback', (
      tester,
    ) async {
      _phone(tester);
      final launcher = FakeLauncher();
      await tester.pumpWidget(
        _harness(repo: FakeCentreRepository(fail: true), launcher: launcher),
      );
      await tester.pumpAndSettle();
      expect(find.text('We couldn’t load the centres'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('centres-website')));
      expect(launcher.calls.single, startsWith('link:https://'));
    });
  });

  group('a centre (14.5–14.10)', () {
    testWidgets('shows when to come, how to get there and who to ask', (
      tester,
    ) async {
      _phone(tester);
      final visited = <String>[];
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(),
          initial: '/centres/1',
          visited: visited,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Accra Centre'), findsOneWidget);
      expect(find.text('My centre'), findsOneWidget);
      expect(find.text('NEXT SITTING'), findsOneWidget);
      expect(find.textContaining('Sunday Sitting ·'), findsOneWidget);
      expect(find.text('Your first visit'), findsOneWidget);
      expect(find.text('Brother Yaw Darko'), findsOneWidget);
      expect(find.text('4 upcoming events'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('centre-events-row')));
      await tester.pumpAndSettle();
      expect(visited.last, '/centres/1/events');
    });

    testWidgets('directions open the chosen map app and can remember it', (
      tester,
    ) async {
      _phone(tester);
      final launcher = FakeLauncher();
      final prefs = FakePrefs();
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(),
          initial: '/centres/1',
          launcher: launcher,
          prefs: prefs,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-directions')));
      await tester.pumpAndSettle();
      expect(find.text('Directions to Accra Centre'), findsOneWidget);
      expect(find.text('Google Maps'), findsOneWidget);
      expect(find.text('Waze'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('always-use-app')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('map-app-waze')));
      await tester.pumpAndSettle();
      expect(launcher.calls, ['directions:waze:5.636,-0.161']);
      expect(prefs.app, MapApp.waze);

      // Remembered: straight to the app, no sheet.
      await tester.tap(find.byKey(const ValueKey('centre-directions')));
      await tester.pumpAndSettle();
      expect(find.text('Directions to Accra Centre'), findsNothing);
      expect(launcher.calls.last, 'directions:waze:5.636,-0.161');
    });

    testWidgets('inside office hours Call dials at once', (tester) async {
      _phone(tester);
      final launcher = FakeLauncher();
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(),
          initial: '/centres/1',
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-call')));
      await tester.pumpAndSettle();
      expect(launcher.calls, ['call:+233300000147']);
    });

    testWidgets('outside office hours Call warns and offers an email', (
      tester,
    ) async {
      _phone(tester);
      final launcher = FakeLauncher();
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(detail: _accra(officeOpen: false)),
          initial: '/centres/1',
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-call')));
      await tester.pumpAndSettle();
      expect(find.text('Call Accra Centre?'), findsOneWidget);
      expect(find.textContaining('The office is closed now.'), findsOneWidget);
      expect(find.textContaining('Tuesday'), findsOneWidget);
      expect(launcher.calls, isEmpty);
      await tester.tap(find.byKey(const ValueKey('call-email-instead')));
      await tester.pumpAndSettle();
      expect(launcher.calls, ['email:accra@jcf.example']);

      await tester.tap(find.byKey(const ValueKey('centre-call')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('call-anyway')));
      await tester.pumpAndSettle();
      expect(launcher.calls.last, 'call:+233300000147');
    });

    testWidgets('follow: a member follows, a guest is asked to sign in', (
      tester,
    ) async {
      _phone(tester);
      final repo = FakeCentreRepository();
      await tester.pumpWidget(_harness(repo: repo, initial: '/centres/1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-follow')));
      await tester.pumpAndSettle();
      expect(repo.follows, [(1, true)]);
      expect(find.text('You follow Accra Centre'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);
    });

    testWidgets('a guest who taps Follow is asked to sign in', (tester) async {
      _phone(tester);
      final repo = FakeCentreRepository();
      await tester.pumpWidget(
        _harness(repo: repo, initial: '/centres/1', member: null),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('centre-follow')));
      await tester.pumpAndSettle();
      expect(repo.follows, isEmpty);
      expect(find.text('Sign in to follow centres.'), findsOneWidget);
    });

    testWidgets('service times show today’s state', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(repo: FakeCentreRepository(), initial: '/centres/1/times'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Service times'), findsOneWidget);
      expect(find.text('Sunday Sitting'), findsOneWidget);
      expect(find.text('Next in 3 days'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
      expect(find.text('SUN'), findsOneWidget);
      // No one-date note this week.
      expect(find.textContaining('only:'), findsNothing);
    });

    testWidgets('a one-date note shows as "This Sunday only"', (tester) async {
      _phone(tester);
      final repo = FakeCentreRepository(
        detail: _accra().copyWith(
          serviceTimes: [
            _time(
              7,
              '08:00',
              'Sunday Sitting',
              note: 'The sitting moves to the upper hall.',
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        _harness(repo: repo, initial: '/centres/1/times'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'This Sunday only: The sitting moves to the upper hall.',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('one weekday: "Add Sundays" adds a weekly entry at once', (
      tester,
    ) async {
      _phone(tester);
      final calendar = FakeCalendar();
      final repo = FakeCentreRepository(
        detail: _accra().copyWith(
          serviceTimes: [_time(7, '08:00', 'Sunday Sitting')],
        ),
      );
      await tester.pumpWidget(
        _harness(repo: repo, calendar: calendar, initial: '/centres/1/times'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Sundays to my calendar'));
      await tester.pumpAndSettle();
      expect(calendar.added, hasLength(1));
      final entry = calendar.added.single;
      expect(entry.title, 'Sunday Sitting · Accra Centre');
      expect(entry.repeatsWeekly, isTrue);
      expect(entry.allDay, isFalse);
      expect(entry.end.difference(entry.start), const Duration(minutes: 90));
      expect(entry.location, contains('12 Lagos Avenue'));
    });

    testWidgets('several days: a sheet asks which gathering', (tester) async {
      _phone(tester);
      final calendar = FakeCalendar();
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(),
          calendar: calendar,
          initial: '/centres/1/times',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to my calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Which gathering?'), findsOneWidget);
      expect(calendar.added, isEmpty);
      await tester.tap(find.byKey(const ValueKey('calendar-pick-317')));
      await tester.pumpAndSettle();
      expect(
        calendar.added.single.title,
        'Awareness Study Circle · Accra Centre',
      );
      expect(calendar.added.single.repeatsWeekly, isTrue);
    });

    testWidgets('a calendar that will not open says so', (tester) async {
      _phone(tester);
      final repo = FakeCentreRepository(
        detail: _accra().copyWith(
          serviceTimes: [_time(7, '08:00', 'Sunday Sitting')],
        ),
      );
      await tester.pumpWidget(
        _harness(
          repo: repo,
          calendar: FakeCalendar(ok: false),
          initial: '/centres/1/times',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Sundays to my calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t open your calendar.'), findsOneWidget);
    });

    testWidgets('contact: call, email, copy and only safe group links', (
      tester,
    ) async {
      _phone(tester);
      final launcher = FakeLauncher();
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(),
          initial: '/centres/1/contact',
          launcher: launcher,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('contact-email')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('contact-copy')));
      await tester.pumpAndSettle();
      expect(find.text('Address copied'), findsOneWidget);
      expect(find.text('Ask for the meditation centre.'), findsOneWidget);
      // The Telegram link is not on Telegram's host, so it is not shown.
      expect(find.byKey(const ValueKey('group-telegram')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('group-whatsapp')));
      await tester.pumpAndSettle();
      expect(launcher.calls, [
        'email:accra@jcf.example',
        'copy:12 Lagos Avenue, East Legon, Accra, Ghana',
        'link:https://chat.whatsapp.com/abc',
      ]);
      expect(find.textContaining('Office hours:'), findsOneWidget);
    });

    testWidgets('a guest sees no group links (D-48)', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(detail: _accra(signedIn: false)),
          initial: '/centres/1/contact',
          member: null,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Sign in to see the centre’s community groups.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('group-whatsapp')), findsNothing);
    });
  });

  group('"Find a centre" opens the finder (D-95)', () {
    Widget linkHarness(Widget screen, List<String> visited) => ProviderScope(
      overrides: [authControllerProvider.overrideWith(() => _FakeAuth(null))],
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/screen',
          routes: [
            GoRoute(path: '/screen', builder: (_, _) => screen),
            GoRoute(
              path: '/centres',
              builder: (_, _) {
                visited.add('/centres');
                return const Scaffold(body: Text('route:/centres'));
              },
            ),
          ],
        ),
      ),
    );

    for (final (name, screen, label) in [
      ('access choice', const AccessChoiceScreen(), 'Find a centre near you'),
      (
        'record not found',
        const RecordNotFoundScreen(identifier: 'ama@example.com'),
        'Find a centre to become a member',
      ),
      (
        'approval pending',
        const ApprovalPendingScreen(
          identifier: 'ama@example.com',
          isPhone: false,
        ),
        'Contact your centre',
      ),
      (
        'resend help',
        const ResendHelpScreen(
          identifier: 'ama@example.com',
          isPhone: false,
          previous: RequestCodeResult(status: 'sent'),
        ),
        'Contact your centre',
      ),
    ]) {
      testWidgets(name, (tester) async {
        _phone(tester, height: 1600);
        final visited = <String>[];
        await tester.pumpWidget(linkHarness(screen, visited));
        await tester.pumpAndSettle();
        final link = find.text(label);
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(visited, ['/centres']);
      });
    }
  });

  group('layout', () {
    for (final route in [
      '/centres',
      '/centres/1',
      '/centres/1/times',
      '/centres/1/contact',
    ]) {
      testWidgets('no overflow at 320×568, text ×1.6: $route', (tester) async {
        _phone(tester, width: 320, height: 568);
        await tester.pumpWidget(
          _harness(
            repo: FakeCentreRepository(detail: _accra(officeOpen: false)),
            initial: route,
            textScale: 1.6,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the map fits at 320×568, text ×1.6', (tester) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(
        _harness(
          repo: FakeCentreRepository(detail: _accra(officeOpen: false)),
          textScale: 1.6,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('view-map')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
