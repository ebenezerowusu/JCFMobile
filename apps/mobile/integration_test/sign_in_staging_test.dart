// End-to-end sign-in against a real JIVA API (staging), on a simulator or
// device. Not part of `flutter test`: run it on purpose, with a helper that
// hands over the emailed codes (staging logs emails instead of sending
// them):
//
//   flutter test integration_test/sign_in_staging_test.dart \
//     -d <device> \
//     --dart-define=API_BASE_URL=https://jiva-api-staging-ac9cdc84.up.railway.app/v1/ \
//     --dart-define=CODE_HELPER=http://127.0.0.1:8765/code
//
// It creates a real account on that server each run.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:jcf_mobile/app/router.dart';
import 'package:jcf_mobile/core/providers.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/auth/auth_repository.dart';
import 'package:jcf_mobile/main.dart' as app;

const _codeHelper = String.fromEnvironment('CODE_HELPER');

Future<String> _codeFor(String email) async {
  final client = HttpClient();
  try {
    for (var attempt = 0; attempt < 10; attempt++) {
      final req = await client
          .getUrl(Uri.parse('$_codeHelper?email=${Uri.encodeComponent(email)}'));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      final code = (jsonDecode(body) as Map)['code'] as String?;
      if (code != null) return code;
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  } finally {
    client.close();
  }
  throw StateError('no code arrived for $email');
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder,
    {Duration timeout = const Duration(seconds: 40)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('timed out waiting for $finder');
}

Future<void> _enterCode(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField).last, code);
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up, sign out, sign in, and refresh against the API',
      (tester) async {
    expect(_codeHelper, isNotEmpty, reason: 'pass --dart-define=CODE_HELPER');
    final email =
        'qa+${DateTime.now().millisecondsSinceEpoch}@jancosmicfoundation.org';

    await app.main();
    await _pumpUntil(tester, find.byType(app.JcfApp));
    final container =
        ProviderScope.containerOf(tester.element(find.byType(app.JcfApp)));
    // A session left by an earlier run: start from a guest.
    if (await container.read(authControllerProvider.future) != null) {
      await container.read(authControllerProvider.notifier).logout();
    }
    appRouter.go('/home');
    await _pumpUntil(tester, find.text('Sign In'));

    // Sign up from the home banner.
    await tester.tap(find.text('Sign In').first);
    await _pumpUntil(tester, find.byKey(const Key('signin-create-account')));
    await tester.tap(find.byKey(const Key('signin-create-account')));
    await _pumpUntil(tester, find.byKey(const Key('signup-create')));
    await tester.enterText(
        find.byKey(const Key('signup-given-name')), 'Kwame');
    await tester.enterText(
        find.byKey(const Key('signup-family-name')), 'Tester');
    await tester.enterText(find.byKey(const Key('signup-email')), email);
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('signup-create')));
    await tester.tap(find.byKey(const Key('signup-create')));
    await _pumpUntil(tester, find.text('Enter verification code'));

    await _enterCode(tester, await _codeFor(email));
    await _pumpUntil(
      tester,
      find.byWidgetPredicate((_) =>
          container.read(authControllerProvider).value != null),
    );
    final member = container.read(authControllerProvider).value!;
    expect(member.fullName, 'Kwame Tester');
    expect(member.email, email);
    expect(member.id, isNotEmpty);
    expect(member.isSignedInMember, isTrue);
    expect(member.canOpenPrivate, isFalse);

    // Sign out ends the session on the server and here.
    final tokens = container.read(apiClientProvider).tokens;
    final oldRefresh = await tokens.refreshToken;
    await container.read(authControllerProvider.notifier).logout();
    expect(await tokens.accessToken, isNull);
    expect(container.read(authControllerProvider).value, isNull);

    // Sign in again with an emailed code; a wrong one first.
    appRouter.go('/login');
    await _pumpUntil(tester, find.byKey(const Key('signin-send-code')));
    await tester.enterText(find.byType(TextField).first, email);
    await tester.pump();
    await tester.tap(find.byKey(const Key('signin-send-code')));
    await _pumpUntil(tester, find.text('Enter verification code'));
    await _enterCode(tester, '000000');
    await _pumpUntil(tester,
        find.text('That code isn’t right. Check it and try again.'));

    await _enterCode(tester, await _codeFor(email));
    await _pumpUntil(
      tester,
      find.byWidgetPredicate((_) =>
          container.read(authControllerProvider).value != null),
    );
    expect(container.read(authControllerProvider).value!.fullName,
        'Kwame Tester');

    // The refresh token from before sign-out no longer works on the server.
    expect(await tokens.refreshToken, isNot(oldRefresh));

    // An expired access token is refreshed (and the refresh token rotated)
    // without signing anyone out.
    final refreshBefore = await tokens.refreshToken;
    await tokens.save(access: 'expired', refresh: refreshBefore!);
    final again = await container.read(authRepositoryProvider).currentMember();
    expect(again?.fullName, 'Kwame Tester');
    final rotated = await tokens.refreshToken;
    expect(rotated, isNot(refreshBefore));
    expect(await tokens.accessToken, isNot('expired'));

    await container.read(authControllerProvider.notifier).logout();
  });
}
