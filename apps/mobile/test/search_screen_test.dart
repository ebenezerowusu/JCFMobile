import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/search/search_repository.dart';
import 'package:jcf_mobile/features/search/search_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

final _results = [
  const SearchResult(
    kind: 'video',
    title: 'Awareness in Everyday Life',
    subtitle: 'Dr. Baffour Jan',
    description: '',
    audience: 'public',
    slug: 'awareness-everyday',
    durationSeconds: 1440,
  ),
  const SearchResult(
    kind: 'video',
    title: 'Awareness Level 2: The Observer',
    subtitle: 'Dr. Baffour Jan',
    description: '',
    audience: 'students',
    slug: 'observer',
    locked: true,
  ),
  const SearchResult(
    kind: 'practice',
    title: 'Breath Awareness — 10 minutes',
    subtitle: '',
    description: '',
    audience: 'public',
    minutes: 10,
    isFree: true,
  ),
  SearchResult(
    kind: 'event',
    title: 'Awareness Study Circle',
    subtitle: 'Accra Centre',
    description: '',
    audience: 'public',
    id: 'event-7',
    date: DateTime(2026, 12, 9, 17, 30).toIso8601String(),
  ),
  const SearchResult(
    kind: 'centre',
    title: 'Kumasi Awareness Centre',
    subtitle: 'Adum, Kumasi',
    description: 'Open Sundays.',
    audience: 'public',
  ),
];

class FakeSearchRepository extends SearchRepository {
  FakeSearchRepository({this.fail = false}) : super(Dio());

  final bool fail;
  final List<(String, String?)> calls = [];

  @override
  Future<List<SearchResult>> search(String query, {String? kind}) async {
    calls.add((query, kind));
    if (fail) throw Exception('offline');
    if (query == 'nothing') return const [];
    if (kind == 'teachings') {
      return _results.where((r) => r.category == 'teachings').toList();
    }
    return _results;
  }

  @override
  Future<List<String>> popular() async => const [
    'self-awareness',
    'innerspace meditation',
  ];
}

Widget _harness(FakeSearchRepository repository, {double textScale = 1}) {
  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      for (final path in [
        '/home',
        '/practice',
        '/announcements',
        '/activities/:id',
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
    overrides: [searchRepositoryProvider.overrideWithValue(repository)],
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

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'recent_searches': ['Awareness', 'InnerSpace', 'Accra Centre'],
    });
  });

  group('Global search (4.12)', () {
    testWidgets('browse state follows the design', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();

      // The h1 is in the page, not an app bar.
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Search JCF'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('Browse by category'), findsOneWidget);
      expect(find.text('Popular searches'), findsOneWidget);
      // A clock on each recent chip.
      expect(find.byIcon(Icons.schedule_rounded), findsNWidgets(3));
      // Popular terms as numbered rows, never re-cased.
      expect(find.text('self-awareness'), findsOneWidget);
      expect(find.text('Self-Awareness'), findsNothing);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      // No Programmes: JIVA has none to search yet (D-364).
      expect(find.byType(CategoryTile), findsNWidgets(5));
    });

    testWidgets('a category opens its own filtered results', (tester) async {
      _phone(tester);
      final repository = FakeSearchRepository();
      await tester.pumpWidget(_harness(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CategoryTile, 'Teachings'));
      await tester.pumpAndSettle();
      expect(repository.calls.last, ('', 'teachings'));
      expect(find.text('2 results'), findsOneWidget);
      expect(find.text('Teachings 2'), findsOneWidget);
      expect(find.byType(SearchResultCard), findsNWidgets(2));
      // Not another tab.
      expect(find.textContaining('route:'), findsNothing);
    });

    testWidgets('Cancel leaves search', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('route:/home'), findsOneWidget);
    });
  });

  group('Search results (4.13)', () {
    testWidgets('chips carry counts; extra kinds only when found', (
      tester,
    ) async {
      // Wide enough that the sideways chip row builds every chip.
      _phone(tester, width: 800);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');

      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.text('All 5'), findsOneWidget);
      expect(find.text('Teachings 2'), findsOneWidget);
      expect(find.text('Practices 1'), findsOneWidget);
      expect(find.text('Events 1'), findsOneWidget);
      // Centres found something, so it joins; the empty extras do not.
      expect(find.text('Centres 1'), findsOneWidget);
      expect(find.textContaining('Programmes'), findsNothing);
      expect(find.textContaining('Announcements'), findsNothing);
      expect(find.text('5 results for “awareness”'), findsOneWidget);

      await tester.tap(find.text('Teachings 2'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchResultCard), findsNWidgets(2));
      expect(find.text('2 results for “awareness”'), findsOneWidget);
    });

    testWidgets('result cards: eyebrow, one meta line, lock badge', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');

      expect(find.text('TEACHING · VIDEO'), findsOneWidget);
      expect(find.text('24 min · Dr. Baffour Jan'), findsOneWidget);
      expect(find.text('TEACHING · PRIVATE'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      expect(find.text('Students'), findsOneWidget);
      expect(find.text('PRACTICE'), findsOneWidget);
      expect(find.text('10 min · Free'), findsOneWidget);
      expect(find.text('EVENT'), findsOneWidget);
      // Day, time and place (intl puts a narrow space before "PM").
      expect(
        find.textContaining(RegExp(r'^Wed, Dec 9 · 5:30\sPM · Accra Centre$')),
        findsOneWidget,
      );
      expect(find.text('CENTRE'), findsOneWidget);
      expect(find.text('Adum, Kumasi'), findsOneWidget);
    });

    testWidgets("an event opens that event's detail", (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');
      await tester.tap(find.text('Awareness Study Circle'));
      await tester.pumpAndSettle();
      expect(find.text('route:/activities/event-7'), findsOneWidget);
    });

    testWidgets('back returns to browsing', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Browse by category'), findsOneWidget);
    });

    testWidgets('no results keeps its message', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository()));
      await tester.pumpAndSettle();
      await _type(tester, 'nothing');
      expect(
        find.text('No results for “nothing”. Try another word.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed search offers a retry', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(FakeSearchRepository(fail: true)));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('browse and results fit 320×568 at text scale 1.6', (
      tester,
    ) async {
      _phone(tester, width: 320, height: 568);
      await tester.pumpWidget(_harness(FakeSearchRepository(), textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await _type(tester, 'awareness');
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
