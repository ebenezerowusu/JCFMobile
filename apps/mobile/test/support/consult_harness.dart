import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/consultations/consultation_routes.dart';
import 'package:jcf_mobile/features/guidance/guidance_routes.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

import 'consult_fakes.dart';
import 'events_fakes.dart';

/// The harness of the consultation and guidance tests (designs 11–12).

/// Thursday 3 December 2026, 9:00.
final now = DateTime(2026, 12, 3, 9);

late FakeConsultationsRepository repo;
late FakeGuidanceRepository guidance;
late MemoryGuidanceDraftStore drafts;
late EventDevice device;

Widget app(
  String location, {
  bool loggedIn = true,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...consultationRoutes,
      ...guidanceRoutes,
      for (final path in ['/home', '/login', '/lessons/:slug'])
        GoRoute(path: path, builder: (_, s) => Text('stub ${s.uri}')),
    ],
  );
  return ProviderScope(
    overrides: [
      ...device.overrides,
      ...consultOverrides(repo, guidance, drafts),
      isLoggedInProvider.overrideWith((ref) => loggedIn),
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

void phone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> open(
  WidgetTester tester,
  String location, {
  bool loggedIn = true,
}) async {
  phone(tester);
  await tester.pumpWidget(app(location, loggedIn: loggedIn));
  await tester.pumpAndSettle();
}

/// Scrolls the page until [finder] is built and on screen.
Future<void> see(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await see(tester, f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}
