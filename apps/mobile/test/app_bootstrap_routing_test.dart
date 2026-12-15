import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_models/jcf_models.dart';

import 'package:jcf_mobile/features/language_selection/language_selection_controller.dart';
import 'package:jcf_mobile/features/onboarding/onboarding_prefs.dart';
import 'package:jcf_mobile/features/splash/app_bootstrap_service.dart';
import 'package:jcf_mobile/features/splash/splash_state.dart';
import 'package:jcf_mobile/features/welcome/welcome_prefs.dart';

/// Where the splash sends each kind of launch (design 1, first run:
/// language -> introduction -> onboarding -> notifications -> access
/// choice).

class _Onboarding extends OnboardingPrefs {
  _Onboarding(this.seen);
  final bool seen;
  @override
  Future<bool> isSeen() async => seen;
}

class _Language extends LanguageSelectionPrefs {
  _Language(this.done);
  final bool done;
  @override
  Future<bool> isCompleted() async => done;
}

class _Welcome extends WelcomePrefs {
  _Welcome(this.guest);
  final bool guest;
  @override
  Future<bool> guestChosen() async => guest;
}

/// Answers bootstrap/ with [body], or fails like a phone with no signal.
class _Server implements HttpClientAdapter {
  _Server({this.offline = false, this.status = 200});
  final bool offline;

  /// 404: a server without a bootstrap endpoint (the JIVA API today);
  /// 503: a server that is failing.
  final int status;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    if (offline) {
      throw DioException.connectionError(
          requestOptions: options, reason: 'no signal');
    }
    if (status != 200) {
      return ResponseBody.fromString('{"detail": "Not Found"}', status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          });
    }
    return ResponseBody.fromString(
      '{"maintenance": {"enabled": false}, '
      '"version": {"update_required": false, "latest": "1.0.0"}}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _member = Member(
  id: '1',
  fullName: 'Ama Owusu',
  email: 'ama@example.com',
  phone: '+233200000000',
  isMember: true,
  isStudent: false,
);

Future<BootstrapResult> launch({
  bool language = true,
  bool onboarding = false,
  bool guest = false,
  Member? member,
  bool offline = false,
  int status = 200,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example/'))
    ..httpClientAdapter = _Server(offline: offline, status: status);
  return AppBootstrapService(
    dio,
    _Onboarding(onboarding),
    _Welcome(guest),
    _Language(language),
    () async => member,
  ).run();
}

void main() {
  test('no language yet: the language screen comes first', () async {
    expect((await launch(language: false)).destination,
        '/language-selection');
  });

  test('language chosen, nothing else: the introduction', () async {
    expect((await launch()).destination, '/welcome');
  });

  test('onboarding seen but no way in chosen: the access choice', () async {
    expect((await launch(onboarding: true)).destination, '/access-choice');
  });

  test('a guest who chose already goes home', () async {
    expect((await launch(onboarding: true, guest: true)).destination,
        '/home');
  });

  test('a member who signed in from the introduction goes home', () async {
    // They skipped onboarding by signing in; it must not come back.
    expect((await launch(member: _member)).destination, '/home');
  });

  test('a first launch with no signal still reaches the introduction',
      () async {
    final result = await launch(offline: true);
    expect(result.stage, SplashStage.ready);
    expect(result.destination, '/welcome');
  });

  test('a returning reader with no signal gets the offline screen',
      () async {
    final result =
        await launch(onboarding: true, guest: true, offline: true);
    expect(result.stage, SplashStage.recoverableError);
    expect(result.error, isA<DioException>());
    expect(result.offlineEligible, isTrue);
  });

  test('a server with no bootstrap endpoint is reachable, not offline',
      () async {
    final result =
        await launch(onboarding: true, guest: true, status: 404);
    expect(result.stage, SplashStage.ready);
    expect(result.destination, '/home');
    expect(result.version.updateRequired, isFalse);
    expect(result.maintenance.enabled, isFalse);
  });

  test('a failing server still gets the recoverable screen', () async {
    final result =
        await launch(onboarding: true, guest: true, status: 503);
    expect(result.stage, SplashStage.recoverableError);
  });

  test('the access choice is a route the splash may open', () {
    expect(allowedRoute('/access-choice'), '/access-choice');
  });
}
