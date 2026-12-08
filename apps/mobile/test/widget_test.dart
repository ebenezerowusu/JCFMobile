import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jcf_mobile/features/notifications/notification_permission_service.dart';
import 'package:jcf_mobile/features/notifications/notification_permission_state.dart';
import 'package:jcf_mobile/features/onboarding/onboarding_widgets.dart';
import 'package:jcf_mobile/features/splash/app_bootstrap_service.dart';
import 'package:jcf_mobile/features/splash/splash_state.dart';
import 'package:jcf_mobile/features/splash/startup_splash_screen.dart';
import 'package:jcf_mobile/main.dart';

/// Bootstrap without the network, so this test stays about the first-run
/// flow rather than about how long a refused connection takes to fail.
/// A first-time reader who has already chosen a language starts at the
/// introduction.
class _FirstRunBootstrap implements AppBootstrapService {
  @override
  Future<BootstrapResult> run() async => const BootstrapResult(
        stage: SplashStage.ready,
        destination: '/welcome',
      );
}

/// The operating system is never asked in this test: the reader says
/// Not now.
class _QuietPermissions implements NotificationPermissionService {
  @override
  Future<NotificationPermissionStatus> getStatus() async =>
      NotificationPermissionStatus.notDetermined;

  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      NotificationPermissionStatus.notDetermined;

  @override
  Future<bool> openSystemSettings() async => false;
}

void main() {
  testWidgets(
      'first run (design 1): introduction -> onboarding -> notifications '
      '-> access choice -> sign in', (tester) async {
    SharedPreferences.setMockInitialValues({}); // nothing answered yet

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appBootstrapServiceProvider.overrideWithValue(_FirstRunBootstrap()),
        notificationPermissionServiceProvider
            .overrideWithValue(_QuietPermissions()),
      ],
      child: const JcfApp(),
    ));

    // Splash is visible first.
    expect(find.byType(StartupSplashScreen), findsOneWidget);

    // Explicit pumps, not pumpAndSettle: the loading dots repeat forever
    // by design, so nothing would ever settle while the splash is up.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();

    // 1.2 Introduction.
    expect(find.text('Begin your journey within'), findsOneWidget);
    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();

    // 1.3 Learn: Skip, no Back.
    expect(find.text('LEARN · TEACHINGS'), findsOneWidget);
    expect(find.text('Discover timeless teachings'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byType(OnboardingBackButton), findsNothing);

    // 1.4 Practice, which can go back.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Go deeper within'), findsOneWidget);
    expect(find.byType(OnboardingBackButton), findsOneWidget);

    // 1.5 Connect & Give: no Skip, and the action becomes Get started.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('CONNECT & GIVE'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    // 1.7 Notifications.
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Never miss what matters to you'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    // 1.8 Access choice.
    expect(find.text('How would you like to begin?'), findsOneWidget);
    await tester.tap(find.text('I’m a member or student'));
    await tester.pumpAndSettle();

    // Sign-in is by email only: straight to the email screen. What happens
    // inside authentication is the auth tests' subject, not this one's.
    expect(find.text('Sign in with your email'), findsOneWidget);
  });
}
