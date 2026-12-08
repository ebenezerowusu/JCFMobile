import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/core/locale_prefs.dart';
import 'package:jcf_mobile/features/welcome/access_choice_screen.dart';
import 'package:jcf_mobile/features/welcome/welcome_prefs.dart';
import 'package:jcf_mobile/features/welcome/welcome_screen.dart';
import 'package:jcf_mobile/features/language_selection/supported_languages.dart';
import 'package:jcf_mobile/features/welcome/welcome_widgets.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

class FakeWelcomePrefs implements WelcomePrefs {
  FakeWelcomePrefs({this.chosen = false, this.failOnWrite = false});

  bool chosen;
  final bool failOnWrite;
  int writes = 0;

  @override
  Future<bool> guestChosen() async => chosen;

  @override
  Future<void> chooseGuest() async {
    writes++;
    if (failOnWrite) throw StateError('disk full');
    chosen = true;
  }

  @override
  Future<void> clear() async => chosen = false;
}

Future<void> setSurface(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Widget harness({
  WelcomePrefs? prefs,
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  List<String>? visited,
  String initialLocation = '/welcome',
}) => ProviderScope(
  overrides: [if (prefs != null) welcomePrefsProvider.overrideWithValue(prefs)],
  child: Consumer(
    builder: (context, ref, _) => MaterialApp.router(
      locale: ref.watch(appLocaleProvider) ?? locale,
      routerConfig: GoRouter(
        initialLocation: initialLocation,
        routes: [
          GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
          GoRoute(
            path: '/access-choice',
            builder: (_, _) => const AccessChoiceScreen(),
          ),
          for (final path in [
            '/home',
            '/login',
            '/onboarding',
            '/legal/terms',
            '/legal/privacy',
          ])
            GoRoute(
              path: path,
              builder: (_, _) {
                visited?.add(path);
                return Scaffold(body: Text('at $path'));
              },
            ),
        ],
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(textDirection: direction, child: child!),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('languages', () {
    test('every shipped locale has a language entry', () {
      for (final locale in supportedAppLocales) {
        expect(
          selectableLanguages.any((l) => l.code == locale.languageCode),
          isTrue,
          reason: 'no AppLanguage for ${locale.languageCode}',
        );
      }
    });

    test('an unknown locale falls back to the first language', () {
      expect(languageFor(const Locale('xx')).code, 'en');
      expect(languageFor(null).code, 'en');
    });

    test('a known locale resolves to its own entry', () {
      expect(languageFor(const Locale('pt')).nativeName, 'Português');
    });
  });

  group('layout', () {
    testWidgets('renders the whole invitation', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      expect(find.text('WELCOME'), findsOneWidget);
      expect(find.text('Begin your journey within'), findsOneWidget);
      expect(find.text('Begin'), findsOneWidget);
      expect(find.text('Already a member or student?'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      // How to enter is asked later, on the access choice (design 1.8).
      expect(find.text('Explore as a guest'), findsNothing);
      expect(find.byType(WelcomeLegalAgreement), findsNothing);
      expect(find.byType(WelcomeBrandLogo), findsOneWidget);
      expect(find.byType(WelcomeLanguageButton), findsOneWidget);
    });

    testWidgets('a short device does not overflow', (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Begin'), findsOneWidget);
    });

    testWidgets('the default test surface does not overflow', (tester) async {
      // 800x600 is what a plain widget test gets; the screen has to cope.
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text does not clip the actions', (tester) async {
      await setSurface(tester, const Size(360, 640));
      await tester.pumpWidget(harness(textScale: 1.8));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tablet keeps the panel to a readable measure', (
      tester,
    ) async {
      await setSurface(tester, const Size(1024, 1366));
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();
      final button = tester.getSize(
        find.widgetWithText(FilledButton, 'Begin'),
      );
      // Constrained, not stretched across the whole tablet.
      expect(button.width, lessThanOrEqualTo(480));
    });

    testWidgets('renders right-to-left without overflow', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(direction: TextDirection.rtl));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion still renders everything', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(reduceMotion: true));
      await tester.pump();
      // No entrance to sit through: the content is there immediately.
      expect(find.text('Begin your journey within'), findsOneWidget);
    });
  });

  group('the introduction actions', () {
    testWidgets('Begin opens onboarding', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final visited = <String>[];
      await tester.pumpWidget(harness(visited: visited));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Begin'));
      await tester.pumpAndSettle();

      expect(visited, contains('/onboarding'));
    });

    testWidgets('Sign in opens authentication without choosing guest',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final prefs = FakeWelcomePrefs();
      final visited = <String>[];
      await tester.pumpWidget(harness(prefs: prefs, visited: visited));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(visited, contains('/login'));
      // Choosing to sign in is not choosing to be a guest.
      expect(prefs.writes, 0);
      expect(prefs.chosen, isFalse);
    });
  });

  group('access choice (design 1.8)', () {
    Future<void> open(WidgetTester tester,
        {FakeWelcomePrefs? prefs, List<String>? visited}) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
          prefs: prefs, visited: visited, initialLocation: '/access-choice'));
      await tester.pumpAndSettle();
    }

    testWidgets('offers both ways in, the centre note and the legal line',
        (tester) async {
      await open(tester);
      expect(find.text('How would you like to begin?'), findsOneWidget);
      expect(find.text('I’m a member or student'), findsOneWidget);
      expect(find.text('Explore as a guest'), findsOneWidget);
      expect(find.text('Find a centre near you'), findsOneWidget);
      expect(find.byType(WelcomeLegalAgreement), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the member card opens sign-in without choosing guest',
        (tester) async {
      final prefs = FakeWelcomePrefs();
      final visited = <String>[];
      await open(tester, prefs: prefs, visited: visited);

      await tester.tap(find.text('I’m a member or student'));
      await tester.pumpAndSettle();

      expect(visited, contains('/login'));
      expect(prefs.writes, 0);
    });

    testWidgets('guest records the choice and goes home', (tester) async {
      final prefs = FakeWelcomePrefs();
      final visited = <String>[];
      await open(tester, prefs: prefs, visited: visited);

      await tester.tap(find.text('Explore as a guest'));
      await tester.pumpAndSettle();

      expect(prefs.chosen, isTrue);
      // The notification question was asked before this screen.
      expect(visited, ['/home']);
    });

    testWidgets('a guest failure explains itself and offers a retry',
        (tester) async {
      final prefs = FakeWelcomePrefs(failOnWrite: true);
      final visited = <String>[];
      await open(tester, prefs: prefs, visited: visited);

      await tester.tap(find.text('Explore as a guest'));
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeErrorMessage), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      // It did not pretend to succeed.
      expect(visited, isNot(contains('/home')));
    });

    testWidgets('a second tap does not start a second journey', (tester) async {
      final prefs = FakeWelcomePrefs();
      await open(tester, prefs: prefs);

      final guest = find.text('Explore as a guest');
      await tester.tap(guest, warnIfMissed: false);
      await tester.tap(guest, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(prefs.writes, 1);
    });

    testWidgets('a wide screen does not overflow', (tester) async {
      // Caught by the first-run test at 800x600: the width limit was
      // inside the measured area, so text was measured at full width
      // and drawn narrower.
      await tester.pumpWidget(harness(initialLocation: '/access-choice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a short phone with large text does not overflow',
        (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(
          harness(initialLocation: '/access-choice', textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('German renders without overflow', (tester) async {
      await setSurface(tester, const Size(360, 640));
      await tester.pumpWidget(harness(
          locale: const Locale('de'), initialLocation: '/access-choice'));
      await tester.pumpAndSettle();
      expect(find.text('Als Gast entdecken'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the language selector', () {
    testWidgets('lists every shipped language in its own script', (
      tester,
    ) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(WelcomeLanguageButton));
      await tester.pumpAndSettle();

      expect(find.text('Choose a language'), findsOneWidget);
      for (final language in selectableLanguages) {
        expect(
          find.text(language.nativeName),
          findsWidgets,
          reason: language.code,
        );
      }
    });

    testWidgets('choosing one changes the language immediately', (
      tester,
    ) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(WelcomeLanguageButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français').last);
      await tester.pumpAndSettle();

      expect(find.text('Commencez votre voyage intérieur'), findsOneWidget);
      expect(find.text('Commencer'), findsOneWidget);
    });
  });

  group('localization', () {
    testWidgets('Portuguese renders without overflow', (tester) async {
      await setSurface(tester, const Size(360, 640));
      await tester.pumpWidget(harness(locale: const Locale('pt')));
      await tester.pumpAndSettle();
      expect(find.text('Começar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('German renders without overflow', (tester) async {
      await setSurface(tester, const Size(360, 640));
      await tester.pumpWidget(harness(locale: const Locale('de')));
      await tester.pumpAndSettle();
      expect(find.text('Beginnen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
