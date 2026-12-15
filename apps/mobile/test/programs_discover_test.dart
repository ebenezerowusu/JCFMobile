import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/lessons/learn_widgets.dart';
import 'package:jcf_mobile/features/programs/program_detail_screen.dart';
import 'package:jcf_mobile/features/programs/program_discover_models.dart';
import 'package:jcf_mobile/features/programs/program_routes.dart';
import 'package:jcf_mobile/features/programs/programs_repository.dart';
import 'package:jcf_mobile/features/programs/programs_screen.dart';
import 'package:jcf_mobile/features/programs/registration_models.dart';
import 'package:jcf_mobile/features/programs/registration_routes.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

String _day(int fromToday) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day + fromToday);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _program({
  required int id,
  required String slug,
  required String title,
  String type = 'retreat',
  String audience = 'public',
  String state = 'open',
  int? placesLeft,
  int? capacity,
  String fromPrice = '0.00',
  bool priceVaries = false,
  bool requiresPayment = false,
  bool online = false,
  bool featured = false,
  bool eligible = true,
  int startsIn = 10,
  String? opensAt,
  Map<String, dynamic>? centre,
}) => {
  'id': id,
  'slug': slug,
  'title': title,
  'year': 2026,
  'audience': audience,
  'starts_on': _day(startsIn),
  'ends_on': _day(startsIn + 1),
  'venue': online ? '' : 'Aburi Retreat House',
  'venue_name': online ? '' : 'Aburi Retreat House',
  'venue_address': online ? '' : 'Aburi, Eastern Region',
  'location': online ? '' : 'Aburi',
  'image_url': '',
  'requires_payment': requiresPayment,
  'currency': 'GHS',
  'type': type,
  'summary': 'Two days of guided silence.',
  'centre': centre,
  'is_online': online,
  'is_featured': featured,
  'from_price': fromPrice,
  'price_varies': priceVaries,
  'state': state,
  'places_left': placesLeft,
  'capacity': capacity,
  'registration_opens_at': opensAt,
  'registration_closes_at': null,
  'eligible': eligible,
};

final _harmattan = _program(
  id: 1,
  slug: 'harmattan-2026',
  title: 'Harmattan Silent Retreat',
  placesLeft: 12,
  capacity: 40,
  fromPrice: '950.00',
  priceVaries: true,
  requiresPayment: true,
  featured: true,
  centre: {'id': 1, 'slug': 'accra', 'name': 'Accra Centre', 'city': 'Accra'},
);
final _parenting = _program(
  id: 2,
  slug: 'parenting-2026',
  title: 'Conscious Parenting Workshop',
  type: 'workshop',
  fromPrice: '150.00',
  requiresPayment: true,
  startsIn: 9,
  centre: {
    'id': 2,
    'slug': 'kumasi',
    'name': 'Kumasi Centre',
    'city': 'Kumasi',
  },
);
final _awareness = _program(
  id: 3,
  slug: 'awareness-2027',
  title: 'Awareness in 30 Days',
  type: 'course',
  online: true,
  startsIn: 30,
);
final _annual = _program(
  id: 4,
  slug: 'annual-2027',
  title: '2027 Annual Retreat',
  audience: 'members',
  state: 'opening_soon',
  opensAt: DateTime(DateTime.now().year + 1, 1, 15, 9).toIso8601String(),
  fromPrice: '2400.00',
  priceVaries: true,
  requiresPayment: true,
  startsIn: 120,
);
final _students = _program(
  id: 5,
  slug: 'students-2027',
  title: 'Weekend Retreat for Students',
  audience: 'students',
  eligible: false,
  fromPrice: '600.00',
  requiresPayment: true,
  startsIn: 70,
);
final _fullOne = _program(
  id: 6,
  slug: 'full-2026',
  title: 'Full Moon Gathering',
  type: 'gathering',
  state: 'full',
  placesLeft: 0,
  capacity: 20,
  startsIn: 20,
);
final _mine = _program(
  id: 7,
  slug: 'mine-2026',
  title: 'Silent Morning',
  type: 'gathering',
  state: 'registered',
  startsIn: 25,
);
final _closed = _program(
  id: 8,
  slug: 'closed-2026',
  title: 'Breathing Course',
  type: 'course',
  state: 'closed',
  startsIn: 5,
);

List<Map<String, dynamic>> get _all => [
  _harmattan,
  _parenting,
  _awareness,
  _annual,
  _students,
  _fullOne,
  _mine,
  _closed,
];

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);

  final Member? member;

  @override
  Future<Member?> build() async => member;
}

const _member = Member(
  id: '3',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '+233200000003',
  isMember: true,
  isStudent: false,
);

class FakeProgramsRepo extends ProgramsRepository {
  FakeProgramsRepo() : super(Dio());

  List<Map<String, dynamic>> programs = _all;
  final queries = <ProgramQuery>[];
  final details = <String, Map<String, dynamic>>{};
  Object? detailError;

  List<Map<String, dynamic>> _match(ProgramQuery q) => [
    for (final p in programs)
      if ((q.types.isEmpty || q.types.contains(p['type'])) &&
          (!q.onlineOnly || p['is_online'] == true) &&
          (!q.featured || p['is_featured'] == true) &&
          (!q.eligibleOnly || p['eligible'] == true) &&
          (q.cities.isEmpty ||
              q.cities.contains((p['centre'] as Map?)?['city'])) &&
          (q.search.isEmpty ||
              (p['title'] as String).toLowerCase().contains(
                q.search.toLowerCase(),
              )))
        p,
  ];

  @override
  Future<Paginated<Program>> list([
    ProgramQuery query = const ProgramQuery(),
    int page = 1,
  ]) async {
    queries.add(query);
    final rows = _match(query);
    return Paginated(
      count: rows.length,
      results: rows.map(Program.fromJson).toList(),
    );
  }

  @override
  Future<ProgramFacets> facets() async => ProgramFacets.fromJson({
    'types': [
      {'value': 'retreat', 'count': 3},
      {'value': 'course', 'count': 2},
      {'value': 'workshop', 'count': 1},
      {'value': 'gathering', 'count': 2},
    ],
    'cities': [
      {'value': 'Accra', 'count': 1},
      {'value': 'Kumasi', 'count': 1},
    ],
    'online_count': 1,
    'total': 8,
  });

  @override
  Future<Program> detail(String slug) async {
    if (detailError != null) throw detailError!;
    final base = details[slug] ?? programs.firstWhere((p) => p['slug'] == slug);
    return Program.fromJson({
      ...base,
      'description': 'Guided silence, practice and teaching in the hills.',
      'whats_included': ['Meals', 'Materials'],
      'latitude': base['is_online'] == true ? null : '5.848000',
      'longitude': base['is_online'] == true ? null : '-0.175000',
      'accommodation_tiers': [
        {
          'id': 1,
          'name': 'Dormitory',
          'description': '',
          'price_per_person': '700.00',
          'beds_per_room': 6,
          'rooms_available': 4,
          'is_sold_out': false,
        },
        {
          'id': 2,
          'name': 'Private room',
          'description': '',
          'price_per_person': '1500.00',
          'beds_per_room': 1,
          'rooms_available': 0,
          'is_sold_out': true,
        },
      ],
      'cost_line_items': [
        {
          'id': 1,
          'label': 'Programme fee',
          'amount': '200.00',
          'unit': 'per_person',
        },
        {'id': 2, 'label': 'Booking', 'amount': '50.00', 'unit': 'flat'},
      ],
      'my_registration_reference': base['state'] == 'registered'
          ? 'JCF-2026-00142'
          : null,
    });
  }

  @override
  Future<MyRegistrationsPage> mine(String when) async =>
      MyRegistrationsPage.fromJson({
        'counts': {'upcoming': 1, 'past': 0},
        'results': when == 'past'
            ? <Map<String, dynamic>>[]
            : [
                {
                  'id': 142,
                  'reference': 'JCF-2026-00142',
                  'status': 'confirmed',
                  'program': {
                    'id': 7,
                    'slug': 'mine-2026',
                    'title': 'Silent Morning',
                    'starts_on': _day(25),
                    'ends_on': _day(25),
                    'venue_name': 'Accra Centre',
                    'venue_address': '',
                    'location': 'Accra',
                    'image_url': '',
                  },
                  'quantity': 1,
                  'amount': '0.00',
                  'currency': 'GHS',
                  'tier_name': '',
                  'expires_at': null,
                  'created_at': '2026-12-01T10:00:00Z',
                  'confirmed_at': null,
                  'receipt_number': '',
                  'attended': false,
                },
              ],
      });
}

class FakeDirections implements DirectionsLauncher {
  final calls = <(double?, double?, String)>[];

  @override
  Future<bool> open({
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    calls.add((latitude, longitude, query));
    return true;
  }
}

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _World {
  final repo = FakeProgramsRepo();
  final directions = FakeDirections();

  Widget app({
    String start = '/programs',
    Member? member = _member,
    double textScale = 1,
    TextDirection? direction,
  }) {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/programs',
          builder: (_, _) => const ProgramsScreen(),
          routes: [
            myRegistrationsTabRoute(),
            ...programDiscoverRoutes(),
            GoRoute(
              path: ':slug',
              builder: (_, state) =>
                  ProgramDetailScreen(slug: state.pathParameters['slug']!),
            ),
          ],
        ),
        GoRoute(path: '/more', builder: (_, _) => const Text('route:/more')),
        GoRoute(path: '/login', builder: (_, _) => const Text('route:/login')),
      ],
    );
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuth(member)),
        programsRepositoryProvider.overrideWithValue(repo),
        directionsLauncherProvider.overrideWithValue(directions),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        builder: (context, child) {
          Widget page = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: child!,
          );
          if (direction != null) {
            page = Directionality(textDirection: direction, child: page);
          }
          return page;
        },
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

void _phone(WidgetTester tester, {double width = 390, double height = 1800}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _scrollThrough(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;
  for (var i = 0; i < 8; i++) {
    await tester.drag(scrollables.first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pumpAndSettle();
}

/// intl may join the code with a no-break space.
WidgetPredicate _money(String text) =>
    (widget) =>
        widget is Text && widget.data?.replaceAll('\u00A0', ' ') == text;

String? _buttonLabel(WidgetTester tester, Key key) {
  final texts = find.descendant(
    of: find.byKey(key),
    matching: find.byType(Text),
  );
  return texts.evaluate().isEmpty
      ? null
      : (tester.widget<Text>(texts.first).data);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Query', () {
    test('round-trips through the route', () {
      final q = ProgramQuery(
        types: {'retreat', 'course'},
        cities: {'Accra'},
        includeOnline: true,
        from: DateTime(2027, 1, 1),
        to: DateTime(2027, 3, 31),
        cost: ProgramCost.paid,
        eligibleOnly: true,
      );
      final back = ProgramQuery.fromParams(Uri.parse(q.route).queryParameters);
      expect(back, q);
      expect(q.toParams()['type'], 'course,retreat');
      expect(q.toParams()['include_online'], 'true');
      expect(q.filterCount, 6);
      expect(q.cleared().filterCount, 0);
    });

    test('in person only sends online=false', () {
      const q = ProgramQuery(inPersonOnly: true);
      expect(q.toParams(), {'online': 'false'});
      expect(ProgramQuery.fromParams(q.toParams()).inPersonOnly, isTrue);
    });

    test('the state falls back for an older server', () {
      final p = Program.fromJson({
        'id': 1,
        'slug': 's',
        'title': 'T',
        'is_full': true,
      });
      expect(programStateOf(p), ProgramState.full);
      expect(
        programStateOf(Program.fromJson({..._harmattan, 'state': 'closed'})),
        ProgramState.closed,
      );
    });
  });

  group('Programs home (7.1)', () {
    testWidgets('featured hero, chips, my registrations and sections', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('programs-hero')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('programs-hero')),
          matching: find.text('Harmattan Silent Retreat'),
        ),
        findsOneWidget,
      );
      for (final chip in [
        'All',
        'Retreats',
        'Courses',
        'Workshops',
        'Online',
      ]) {
        expect(find.text(chip), findsWidgets);
      }
      expect(find.text('1 upcoming · Silent Morning'), findsOneWidget);
      expect(find.text('Open for registration'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('program-open-parenting-2026')),
        findsOneWidget,
      );
      expect(find.text('Coming up'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('program-row-annual-2027')),
        findsOneWidget,
      );
    });

    testWidgets('a type chip opens that type\'s list', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('programs-chip-retreat')),
      );
      expect(w.repo.queries.last.types, {'retreat'});
      expect(find.text('3 programmes'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('program-card-harmattan-2026')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('program-card-parenting-2026')),
        findsNothing,
      );
    });

    testWidgets('the strip opens My registrations', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('programs-my-registrations')),
      );
      expect(find.text('Silent Morning'), findsWidgets);
      expect(find.byKey(const ValueKey('next-up')), findsOneWidget);
    });

    testWidgets('a guest is asked to sign in on the strip', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(member: null));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to see yours'), findsOneWidget);
    });

    testWidgets('nothing published shows the empty state', (tester) async {
      _phone(tester);
      final w = _World()..repo.programs = [];
      await tester.pumpWidget(w.app());
      await tester.pumpAndSettle();
      expect(find.text('No programmes yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('programs-hero')), findsNothing);
    });
  });

  group('Finder (7.2)', () {
    testWidgets('what, where, when — the count and the list', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/find'));
      await tester.pumpAndSettle();
      expect(find.text('Show 8 programmes'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('finder-type-retreat')),
      );
      expect(find.text('Show 3 programmes'), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('finder-city-Accra')),
      );
      expect(w.repo.queries.last.cities, {'Accra'});
      expect(w.repo.queries.last.includeOnline, isTrue);
      expect(find.text('Show 1 programme'), findsOneWidget);

      await _tapVisible(tester, find.byKey(const ValueKey('finder-show')));
      expect(find.text('Retreats'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('program-card-harmattan-2026')),
        findsOneWidget,
      );
    });

    testWidgets('next 3 months sends a date range', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/find'));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('finder-when-next3Months')),
      );
      final q = w.repo.queries.last;
      expect(q.from, isNotNull);
      expect(q.to!.isAfter(q.from!.add(const Duration(days: 80))), isTrue);
    });

    testWidgets('online unticked means in person only', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/find'));
      await tester.pumpAndSettle();
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('finder-include-online')),
      );
      expect(w.repo.queries.last.inPersonOnly, isTrue);
    });
  });

  group('Search (7.3)', () {
    testWidgets('results with the match highlighted, and recent', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/search'));
      await tester.pumpAndSettle();
      expect(find.text('Search by name, place or centre.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'retreat');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(w.repo.queries.last.search, 'retreat');
      expect(find.text('3 programmes'), findsOneWidget);
      final highlighted = tester
          .widgetList<HighlightedText>(find.byType(HighlightedText))
          .first;
      expect(highlighted.query, 'retreat');
      expect(
        HighlightedText.split(highlighted.text, 'retreat').where((p) => p.$2),
        isNotEmpty,
      );

      // Clearing shows the recent search.
      await _type(tester, '');
      expect(
        find.byKey(const ValueKey('program-recent-retreat')),
        findsOneWidget,
      );
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-recent-retreat')),
      );
      expect(find.text('3 programmes'), findsOneWidget);
    });

    testWidgets('nothing found offers the finder', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/search'));
      await tester.pumpAndSettle();
      await _type(tester, 'zzzz');
      expect(
        find.byKey(const ValueKey('program-search-empty')),
        findsOneWidget,
      );
      expect(
        find.text('No results for “zzzz”. Try another word.'),
        findsOneWidget,
      );
      await _tapVisible(tester, find.text('Find a programme'));
      expect(find.byKey(const ValueKey('finder-show')), findsOneWidget);
    });
  });

  group('Filters (7.4)', () {
    testWidgets('the button counts the draft; applying filters the list', (
      tester,
    ) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/browse'));
      await tester.pumpAndSettle();
      expect(find.text('All programmes'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('program-list-filters')));
      await tester.pumpAndSettle();
      expect(find.text('Show 8 programmes'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-filter-type-course')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Show 2 programmes'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-filter-can-join')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Show 2 programmes'), findsOneWidget);
      expect(w.repo.queries.last.eligibleOnly, isTrue);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-filter-city-Kumasi')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('No programmes'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-filter-clear')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Show 8 programmes'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-filter-type-workshop')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('program-filter-apply')));
      await tester.pumpAndSettle();
      expect(find.text('1 programme'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('program-card-parenting-2026')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Filters, 1 on'), findsOneWidget);
    });
  });

  group('List (7.5)', () {
    testWidgets('cards carry state, type, audience, place and price', (
      tester,
    ) async {
      _phone(tester, height: 4000);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/browse'));
      await tester.pumpAndSettle();
      expect(find.text('12 places left'), findsOneWidget);
      expect(find.textContaining('Opens '), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Registered'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
      expect(find.byWidgetPredicate(_money('from GHS 950.00')), findsOneWidget);
      expect(find.byWidgetPredicate(_money('GHS 150.00')), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      expect(find.text('Members'), findsOneWidget);
      expect(find.textContaining('Online'), findsWidgets);
      expect(find.textContaining('· Accra'), findsOneWidget);
    });

    testWidgets('an empty result offers to clear the filters', (tester) async {
      _phone(tester);
      final w = _World();
      await tester.pumpWidget(
        w.app(start: '/programs/browse?type=workshop&city=Accra'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nothing matches'), findsOneWidget);
      await _tapVisible(tester, find.text('Clear filters'));
      expect(find.text('8 programmes'), findsOneWidget);
    });
  });

  group('Detail (7.6)', () {
    Future<_World> open(
      WidgetTester tester,
      String slug, {
      Member? member = _member,
    }) async {
      _phone(tester, height: 3000);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/$slug', member: member));
      await tester.pumpAndSettle();
      return w;
    }

    testWidgets('open: facts, included, rooms, costs and Register', (
      tester,
    ) async {
      final w = await open(tester, 'harmattan-2026');
      expect(find.text('Harmattan Silent Retreat'), findsOneWidget);
      expect(find.text('Retreat'), findsOneWidget);
      expect(find.text('Open to everyone'), findsOneWidget);
      expect(find.text('12 of 40 left'), findsOneWidget);
      expect(find.text('Aburi Retreat House'), findsWidgets);
      expect(find.text('Meals'), findsOneWidget);
      expect(find.text('Dormitory'), findsOneWidget);
      expect(find.text('Sold out'), findsOneWidget);
      expect(
        find.byWidgetPredicate(_money('GHS 200.00 per person')),
        findsOneWidget,
      );
      expect(find.text('From'), findsOneWidget);
      expect(find.byWidgetPredicate(_money('GHS 950.00')), findsOneWidget);
      expect(
        _buttonLabel(tester, const ValueKey('program-register')),
        'Register',
      );

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('program-directions')),
      );
      expect(w.directions.calls.single.$1, 5.848);
    });

    testWidgets('open, signed out: Register asks to sign in', (tester) async {
      await open(tester, 'harmattan-2026', member: null);
      await _tapVisible(tester, find.byKey(const ValueKey('program-register')));
      expect(find.text('route:/login'), findsOneWidget);
    });

    testWidgets('registered: view the registration', (tester) async {
      await open(tester, 'mine-2026');
      expect(
        _buttonLabel(tester, const ValueKey('program-my-registration')),
        'Registered — view',
      );
      expect(find.byKey(const ValueKey('program-register')), findsNothing);
    });

    for (final (slug, label) in [
      ('closed-2026', 'Registration closed'),
      ('full-2026', 'Full'),
    ]) {
      testWidgets('$label: no Register', (tester) async {
        await open(tester, slug);
        expect(_buttonLabel(tester, const ValueKey('program-register')), label);
        await tester.tap(find.byKey(const ValueKey('program-register')));
        await tester.pumpAndSettle();
        expect(find.text('Continue to payment'), findsNothing);
        expect(find.text('Register'), findsNothing);
      });
    }

    testWidgets('opening soon: the day it opens', (tester) async {
      await open(tester, 'annual-2027');
      expect(
        _buttonLabel(tester, const ValueKey('program-register')),
        startsWith('Opens '),
      );
    });

    testWidgets('not eligible: the note and a locked button', (tester) async {
      await open(tester, 'students-2027');
      expect(
        find.byKey(const ValueKey('program-not-eligible')),
        findsOneWidget,
      );
      expect(
        _buttonLabel(tester, const ValueKey('program-register')),
        'For students',
      );
    });

    testWidgets('a guest on a gated programme is asked to sign in', (
      tester,
    ) async {
      _phone(tester);
      final w = _World()
        ..repo.detailError = DioException(
          requestOptions: RequestOptions(),
          response: Response(requestOptions: RequestOptions(), statusCode: 403),
        );
      await tester.pumpWidget(
        w.app(start: '/programs/annual-2027', member: null),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('program-members-only')),
        findsOneWidget,
      );
      await _tapVisible(tester, find.text('Sign in'));
      expect(find.text('route:/login'), findsOneWidget);
    });

    testWidgets('online: no venue, the joining-link note', (tester) async {
      await open(tester, 'awareness-2027');
      expect(find.byKey(const ValueKey('program-directions')), findsNothing);
      expect(
        find.text(
          'Held online. The joining link appears here once your place is '
          'confirmed.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Small phone, large text (320×568, 1.6)', () {
    for (final (name, route) in [
      ('home', '/programs'),
      ('finder', '/programs/find'),
      ('list', '/programs/browse'),
      ('detail open', '/programs/harmattan-2026'),
      ('detail registered', '/programs/mine-2026'),
      ('detail not eligible', '/programs/students-2027'),
    ]) {
      testWidgets('$name does not overflow', (tester) async {
        _phone(tester, width: 320, height: 568);
        final w = _World();
        await tester.pumpWidget(w.app(start: route, textScale: 1.6));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });
    }

    testWidgets('search results do not overflow', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/search', textScale: 1.6));
      await tester.pumpAndSettle();
      await _type(tester, 'retreat');
      await _scrollThrough(tester);
    });

    testWidgets('filter sheet does not overflow', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(w.app(start: '/programs/browse', textScale: 1.6));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('program-list-filters')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(tester);
    });

    testWidgets('detail lays out right-to-left', (tester) async {
      _phone(tester, width: 320, height: 568);
      final w = _World();
      await tester.pumpWidget(
        w.app(
          start: '/programs/harmattan-2026',
          textScale: 1.6,
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      await _scrollThrough(tester);
    });
  });
}
