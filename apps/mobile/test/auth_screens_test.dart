import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_outcome_screens.dart';
import 'package:jcf_mobile/features/auth/auth_repository.dart';
import 'package:jcf_mobile/features/auth/resend_help_screen.dart';
import 'package:jcf_mobile/features/auth/signin_identifier_screen.dart';
import 'package:jcf_mobile/features/auth/verify_code_screen.dart';
import 'package:jcf_mobile/features/profile/sign_out_dialog.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Design section 2 — Authentication & Access.

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.next = const RequestCodeResult(status: 'sent')});

  RequestCodeResult next;
  final requests = <(String, String?)>[];
  final verified = <String>[];

  @override
  Future<RequestCodeResult> requestCode(String identifier,
      {String? channel}) async {
    requests.add((identifier, channel));
    return next;
  }

  @override
  Future<Member> verifyCode(String identifier, String code) async {
    verified.add(code);
    throw StateError('not under test');
  }

  @override
  Future<Member?> currentMember() async => null;

  @override
  Future<void> logout() async {}
}

const _sent = RequestCodeResult(
  status: 'sent',
  channel: 'sms',
  maskedDestination: '+233 ••• ••• 824',
  retryAfter: 30,
  alternateChannel: 'email',
  alternateMaskedDestination: 'a•••@example.com',
);

Future<void> setSurface(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Widget harness(
  Widget home, {
  FakeAuthRepository? repo,
  List<String>? visited,
  double textScale = 1,
}) {
  return ProviderScope(
    overrides: [
      if (repo != null) authRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(
      theme: JcfTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      routerConfig: GoRouter(
        initialLocation: '/screen',
        routes: [
          GoRoute(path: '/screen', builder: (_, _) => home),
          for (final path in [
            '/home',
            '/notification-permission',
            '/login/phone',
            '/login/email',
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
    ),
  );
}

/// Opens [screen] above a launcher page, as the app does, so the screen
/// can close itself.
Widget pushed(Widget screen) => Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => screen)),
            child: const Text('launch'),
          ),
        ),
      ),
    );

Future<void> launch(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.text('launch'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('email-only sign-in (owner decision, Dec 2026)', () {
    testWidgets('the email screen offers no phone route', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
          const SignInIdentifierScreen(isPhone: false),
          repo: FakeAuthRepository()));
      await tester.pumpAndSettle();
      expect(find.text('Sign in with your email'), findsOneWidget);
      expect(find.text('Use phone instead'), findsNothing);
      expect(find.text('Your email is only used to sign you in.'),
          findsOneWidget);
    });

    testWidgets('a refused phone number reads as not found', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(
          next: const RequestCodeResult(status: 'email_required'));
      await tester.pumpWidget(harness(
          const SignInIdentifierScreen(isPhone: false),
          repo: repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ama@example.com');
      await tester.pump();
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(find.text('No match found'), findsOneWidget);
      expect(find.text('Try a different email'), findsOneWidget);
    });

    testWidgets('a small phone with large text does not overflow',
        (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness(
          const SignInIdentifierScreen(isPhone: false),
          repo: FakeAuthRepository(),
          textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('2.2 / 2.3 phone and email entry', () {
    testWidgets('email: Send code waits for a complete address',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
          const SignInIdentifierScreen(isPhone: false),
          repo: FakeAuthRepository()));
      await tester.pumpAndSettle();

      JcfButton send() => tester.widget<JcfButton>(
          find.widgetWithText(JcfButton, 'Send code'));
      expect(send().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'ama@exam');
      await tester.pump();
      expect(send().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'ama@example.com');
      await tester.pump();
      expect(send().onPressed, isNotNull);
    });

    testWidgets('phone: shows the dial code and the local-format hint',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
          const SignInIdentifierScreen(isPhone: true),
          repo: FakeAuthRepository()));
      await tester.pumpAndSettle();
      expect(find.text('GH +233'), findsOneWidget);
      expect(find.text('Local format works too — 024 412 3824.'),
          findsOneWidget);
      expect(find.text('Your number is only used to sign you in.'),
          findsOneWidget);
    });

    testWidgets('phone: a local number is sent in full international form',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(next: _sent);
      await tester.pumpWidget(
          harness(const SignInIdentifierScreen(isPhone: true), repo: repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '024 412 3824');
      await tester.pump();
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(repo.requests.single.$1, '+233244123824');
      // On to code entry (2.4).
      expect(find.text('Enter verification code'), findsOneWidget);
    });

    testWidgets('not found echoes what was typed (2.6)', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo =
          FakeAuthRepository(next: const RequestCodeResult(status: 'not_found'));
      await tester.pumpWidget(
          harness(const SignInIdentifierScreen(isPhone: true), repo: repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '024 412 3824');
      await tester.pump();
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(find.text('No match found'), findsOneWidget);
      expect(find.textContaining('024 412 3824', findRichText: true),
          findsOneWidget);
      expect(find.text('Find a centre to become a member'), findsOneWidget);
      expect(find.text('Try a different email'), findsOneWidget);
    });
  });

  group('2.4 code entry', () {
    testWidgets('names where the code went and counts down', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(
            identifier: '+233244123824', isPhone: true, result: _sent),
        repo: FakeAuthRepository(),
      ));
      await tester.pump();
      expect(find.textContaining('+233 ••• ••• 824', findRichText: true),
          findsOneWidget);
      expect(find.text('Codes expire after 10 minutes. Paste works too.'),
          findsOneWidget);
      expect(find.textContaining('00:30', findRichText: true), findsOneWidget);
      await tester.pump(const Duration(seconds: 31));
      expect(find.text('Didn’t get the code?'), findsOneWidget);
    });

    testWidgets('takes digits only and verifies at six', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository();
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(
            identifier: '+233244123824', isPhone: true, result: _sent),
        repo: repo,
      ));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '12a3-456');
      await tester.pump();
      expect(repo.verified, ['123456']);
      await tester.pump(const Duration(seconds: 31));
    });

    testWidgets('fits a 320-wide phone', (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(
            identifier: '+233244123824', isPhone: true, result: _sent),
        repo: FakeAuthRepository(),
        textScale: 1.4,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 31));
    });
  });

  group('2.5 didn’t get the code', () {
    testWidgets('offers the other route only when there is one',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
        const ResendHelpScreen(
            identifier: '+233244123824', isPhone: true, previous: _sent),
        repo: FakeAuthRepository(),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Send to a•••@example.com instead'), findsOneWidget);

      await tester.pumpWidget(harness(
        const ResendHelpScreen(
            identifier: '+233244123824',
            isPhone: true,
            previous: RequestCodeResult(status: 'sent')),
        repo: FakeAuthRepository(),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('instead'), findsNothing);
    });

    testWidgets('the other route asks the server for it', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(next: _sent);
      await tester.pumpWidget(harness(
        pushed(const ResendHelpScreen(
            identifier: '+233244123824', isPhone: true, previous: _sent)),
        repo: repo,
      ));
      await launch(tester);
      await tester.tap(find.text('Send to a•••@example.com instead'));
      await tester.pumpAndSettle();
      expect(repo.requests.single, ('+233244123824', 'email'));
      // Back on the launcher: the result went back to code entry.
      expect(find.text('launch'), findsOneWidget);
    });
  });

  group('2.7 awaiting approval', () {
    testWidgets('explains, and Check Again moves on once approved',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(next: _sent);
      await tester.pumpWidget(harness(
        pushed(const ApprovalPendingScreen(
            identifier: 'a@example.com', isPhone: false)),
        repo: repo,
      ));
      await launch(tester);
      expect(find.text('Your access is being reviewed'), findsOneWidget);
      expect(find.text('Contact your centre'), findsOneWidget);
      await tester.tap(find.text('Check Again'));
      await tester.pumpAndSettle();
      expect(find.text('Enter verification code'), findsOneWidget);
    });
  });

  group('2.10 sign out', () {
    testWidgets('the safe choice comes first and says what is cleared',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
        Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showSignOutDialog(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        repo: FakeAuthRepository(),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      expect(
          find.text('Your progress stays with your account. Personal data '
              'saved on this phone is cleared.'),
          findsOneWidget);
      final stay = tester.getTopLeft(find.text('Stay Signed In'));
      final out = tester.getTopLeft(find.text('Sign Out'));
      expect(stay.dy, lessThan(out.dy));
    });
  });
}
