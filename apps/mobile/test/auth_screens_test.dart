import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/auth/auth_repository.dart';
import 'package:jcf_mobile/features/auth/resend_help_screen.dart';
import 'package:jcf_mobile/features/auth/sign_up_screen.dart';
import 'package:jcf_mobile/features/auth/signin_identifier_screen.dart';
import 'package:jcf_mobile/features/auth/verify_code_screen.dart';
import 'package:jcf_mobile/features/profile/sign_out_dialog.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Design section 2 — Authentication & Access, against the JIVA API:
/// email codes for signing in, names + email for signing up.

const _signIn = CodeChallenge(
  email: 'ama@example.com',
  purpose: CodePurpose.signIn,
  sessionToken: 'session-1',
);

const _signUp = CodeChallenge(
  email: 'ama@example.com',
  purpose: CodePurpose.signUp,
  sessionToken: 'session-2',
);

const _ama = Member(
  id: 'p-1',
  fullName: 'Ama Mensah',
  email: 'ama@example.com',
  phone: '',
  isMember: false,
  isStudent: false,
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failWith, this.confirmFailWith});

  /// Thrown by requestCode / signUp / resend when set.
  AuthFailure? failWith;

  /// Thrown by confirm when set.
  AuthFailure? confirmFailWith;

  final requests = <String>[];
  final signUps = <(String, String, String)>[];
  final resent = <CodeChallenge>[];
  final confirmed = <(String, String)>[];

  @override
  Future<CodeChallenge> requestCode(String email) async {
    requests.add(email);
    if (failWith != null) throw failWith!;
    return _signIn;
  }

  @override
  Future<CodeChallenge> signUp({
    required String email,
    required String givenName,
    required String familyName,
  }) async {
    signUps.add((email, givenName, familyName));
    if (failWith != null) throw failWith!;
    return _signUp;
  }

  @override
  Future<CodeChallenge> resend(CodeChallenge challenge) async {
    resent.add(challenge);
    if (failWith != null) throw failWith!;
    return CodeChallenge(
      email: challenge.email,
      purpose: challenge.purpose,
      sessionToken: 'fresh',
    );
  }

  @override
  Future<Member> confirm(CodeChallenge challenge, String code) async {
    confirmed.add((challenge.sessionToken, code));
    if (confirmFailWith != null) throw confirmFailWith!;
    return _ama;
  }

  @override
  Future<Member?> currentMember() async => null;

  @override
  Future<void> logout() async {}
}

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
            '/signup',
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

  group('2.3 email entry', () {
    testWidgets('offers no phone route, and a way to create an account',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final visited = <String>[];
      await tester.pumpWidget(harness(const SignInIdentifierScreen(),
          repo: FakeAuthRepository(), visited: visited));
      await tester.pumpAndSettle();
      expect(find.text('Sign in with your email'), findsOneWidget);
      expect(find.text('Use phone instead'), findsNothing);
      expect(find.text('Your email is only used to sign you in.'),
          findsOneWidget);
      await tester.tap(find.byKey(const Key('signin-create-account')));
      await tester.pumpAndSettle();
      expect(visited, ['/signup']);
    });

    testWidgets('Send code waits for a complete address, then shows the code '
        'screen with the no-account note', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
          harness(const SignInIdentifierScreen(), repo: repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ama@example');
      await tester.pump();
      await tester.tap(find.byKey(const Key('signin-send-code')));
      await tester.pump();
      expect(repo.requests, isEmpty);

      await tester.enterText(find.byType(TextField), ' ama@example.com ');
      await tester.pump();
      await tester.tap(find.byKey(const Key('signin-send-code')));
      await tester.pumpAndSettle();
      expect(repo.requests, ['ama@example.com']);
      expect(find.text('Enter verification code'), findsOneWidget);
      expect(find.textContaining('ama@example.com', findRichText: true),
          findsWidgets);
      expect(
          find.text('If this email has no account yet, we’ve emailed you how '
              'to create one instead.'),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('asking again too soon says to wait a minute', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(
          failWith: const AuthFailure(AuthFailureKind.tooSoon));
      await tester.pumpWidget(
          harness(const SignInIdentifierScreen(), repo: repo));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ama@example.com');
      await tester.pump();
      await tester.tap(find.byKey(const Key('signin-send-code')));
      await tester.pumpAndSettle();
      expect(
          find.text('Please wait a minute before asking for another code.'),
          findsOneWidget);
      expect(find.text('Enter verification code'), findsNothing);
    });

    testWidgets('a small phone with large text does not overflow',
        (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness(const SignInIdentifierScreen(),
          repo: FakeAuthRepository(), textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('sign up', () {
    Future<void> fill(WidgetTester tester, String given, String family,
        String email) async {
      await tester.enterText(
          find.byKey(const Key('signup-given-name')), given);
      await tester.enterText(
          find.byKey(const Key('signup-family-name')), family);
      await tester.enterText(find.byKey(const Key('signup-email')), email);
      await tester.pump();
    }

    testWidgets('waits for two-letter names and a full email, then sends '
        'them trimmed and asks for the code', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository();
      await tester.pumpWidget(harness(const SignUpScreen(), repo: repo));
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);

      await fill(tester, 'A', 'Mensah', 'ama@example.com');
      await tester.tap(find.byKey(const Key('signup-create')));
      await tester.pump();
      expect(repo.signUps, isEmpty);

      await fill(tester, ' Ama ', 'Mensah ', 'ama@example.com');
      await tester.ensureVisible(find.byKey(const Key('signup-create')));
      await tester.tap(find.byKey(const Key('signup-create')));
      await tester.pumpAndSettle();
      expect(repo.signUps, [('ama@example.com', 'Ama', 'Mensah')]);
      expect(find.text('Enter verification code'), findsOneWidget);
      // Confirming a new account: no "no account" note.
      expect(find.textContaining('no account yet'), findsNothing);
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('a field the server refuses is marked on that field',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(
        failWith: const AuthFailure(AuthFailureKind.invalidEmail,
            fields: {'email': AuthFailureKind.invalidEmail}),
      );
      await tester.pumpWidget(harness(const SignUpScreen(), repo: repo));
      await tester.pumpAndSettle();
      await fill(tester, 'Ama', 'Mensah', 'ama@example.com');
      await tester.ensureVisible(find.byKey(const Key('signup-create')));
      await tester.tap(find.byKey(const Key('signup-create')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a full email address, like name@example.com.'),
          findsOneWidget);
    });

    testWidgets('a small phone with large text does not overflow',
        (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness(const SignUpScreen(),
          repo: FakeAuthRepository(), textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('2.4 code entry', () {
    testWidgets('names the address and counts down a minute', (tester) async {
      await setSurface(tester, const Size(390, 844));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(challenge: _signIn),
        repo: FakeAuthRepository(),
      ));
      await tester.pump();
      expect(find.textContaining('ama@example.com', findRichText: true),
          findsWidgets);
      expect(find.text('Codes expire after 10 minutes. Paste works too.'),
          findsOneWidget);
      expect(find.textContaining('01:00', findRichText: true), findsOneWidget);
      await tester.pump(const Duration(seconds: 61));
      expect(find.text('Didn’t get the code?'), findsOneWidget);
    });

    testWidgets('takes digits only, confirms at six, and goes on',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository();
      final visited = <String>[];
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(challenge: _signIn),
        repo: repo,
        visited: visited,
      ));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '12a3-456');
      await tester.pumpAndSettle();
      expect(repo.confirmed, [('session-1', '123456')]);
      expect(visited, ['/notification-permission']);
    });

    testWidgets('a wrong code says so and clears the boxes', (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(
          confirmFailWith: const AuthFailure(AuthFailureKind.incorrectCode));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(challenge: _signIn),
        repo: repo,
      ));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump();
      await tester.pump();
      expect(find.text('That code isn’t right. Check it and try again.'),
          findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty);
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('an attempt that is over offers a new code at once',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository(
          confirmFailWith: const AuthFailure(AuthFailureKind.codeExpired));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(challenge: _signIn),
        repo: repo,
      ));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.pump();
      expect(find.text('That code has expired. Ask for a new one.'),
          findsOneWidget);
      expect(find.text('Didn’t get the code?'), findsOneWidget);
    });

    testWidgets('fits a 320-wide phone', (tester) async {
      await setSurface(tester, const Size(320, 568));
      await tester.pumpWidget(harness(
        const VerifyCodeScreen(challenge: _signIn),
        repo: FakeAuthRepository(),
        textScale: 1.4,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 61));
    });
  });

  group('2.5 didn’t get the code', () {
    testWidgets('resends by email only and returns the new challenge',
        (tester) async {
      await setSurface(tester, const Size(390, 844));
      final repo = FakeAuthRepository();
      await tester.pumpWidget(harness(
        pushed(const ResendHelpScreen(challenge: _signUp)),
        repo: repo,
      ));
      await launch(tester);
      expect(find.textContaining('instead'), findsNothing);
      await tester.tap(find.byKey(const Key('resend-code')));
      await tester.pumpAndSettle();
      expect(repo.resent.single.sessionToken, 'session-2');
      expect(find.text('launch'), findsOneWidget);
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
