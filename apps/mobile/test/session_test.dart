import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/settings_fakes.dart';
import 'package:jcf_api_client/jcf_api_client.dart';
import 'package:jcf_mobile/features/activities/activities_repository.dart';
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/auth/auth_repository.dart';
import 'package:jcf_mobile/features/learning/learning_repository.dart';
import 'package:jcf_mobile/features/lessons/premium_gate.dart';
import 'package:jcf_mobile/features/notifications/push_registration_service.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';
import 'package:jcf_models/jcf_models.dart';

const _base = 'https://api.test/v1/';

/// `GET /v1/me`, as the JIVA API answers it.
const _memberJson = {
  'account_id': 'a-7',
  'has_password': false,
  'must_change_password': false,
  'onboarded': true,
  'person': {
    'id': 'p-7',
    'name': 'Ama Mensah',
    'given_name': 'Ama',
    'family_name': 'Mensah',
    'country': 'GH',
  },
  'contact_points': [
    {'kind': 'EMAIL', 'value': 'ama@example.com', 'is_primary': true},
    {'kind': 'PHONE', 'value': '+233200000000', 'is_primary': true},
  ],
  'memberships': [
    {'program': 'FOUNDATION', 'status': 'ACTIVE', 'level': null, 'is_current': true},
  ],
  'roles': [],
};

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handle);
  Future<ResponseBody> Function(RequestOptions options) handle;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handle(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Future<ResponseBody> _offline(RequestOptions options) async =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'offline',
    );

class _FakeLearning extends Fake implements LearningRepository {
  _FakeLearning(this.log);
  final List<String> log;
  @override
  Future<void> clearCache() async => log.add('learning cache');
}

class _FakeActivities extends Fake implements ActivitiesRepository {
  _FakeActivities(this.log);
  final List<String> log;
  @override
  Future<void> clearCache() async => log.add('activities cache');
}

class _FakePush extends Fake implements PushRegistrationService {
  _FakePush(this.log);
  final List<String> log;
  @override
  Future<void> unregisterDevice() async => log.add('unregister device');
}

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository(this.log);
  final List<String> log;
  @override
  Future<Member?> currentMember() async => Member.fromJson(_memberJson);
  @override
  Future<void> logout() async => log.add('revoke session');
}

Widget _localized(Widget child, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      home: child,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );

void main() {
  group('signed-in state survives a bad network', () {
    late TokenStore tokens;
    late _FakeAdapter adapter;
    late AuthRepository repository;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      tokens = TokenStore();
      await tokens.save(access: 'access', refresh: 'refresh');
      final client = JcfApiClient(baseUrl: _base, tokenStore: tokens);
      adapter = _FakeAdapter((o) async => _json(200, _memberJson));
      client.dio.httpClientAdapter = adapter;
      repository = AuthRepository(client);
    });

    test('an offline launch is still the signed-in member', () async {
      // Online once, which is what leaves the snapshot behind.
      expect((await repository.currentMember())?.fullName, 'Ama Mensah');

      adapter.handle = _offline;
      final offline = await repository.currentMember();
      expect(offline, isNotNull);
      expect(offline!.id, 'p-7');
      expect(await tokens.accessToken, 'access');
    });

    test('a server that ends the session leaves a guest', () async {
      await repository.currentMember();

      adapter.handle = (o) async => o.path.endsWith('tokens/refresh')
          ? _json(400, {'status': 400})
          : _json(401, {'detail': 'Token expired or revoked.'});
      expect(await repository.currentMember(), isNull);
      expect(await tokens.accessToken, isNull);
      expect(await tokens.memberSnapshot, isNull);
    });

    test('no stored session is a guest without asking the server', () async {
      await tokens.clear();
      var asked = false;
      adapter.handle = (o) async {
        asked = true;
        return _json(200, _memberJson);
      };
      expect(await repository.currentMember(), isNull);
      expect(asked, isFalse);
    });
  });

  test('sign-out clears what the session left before revoking it', () async {
    final log = <String>[];
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository(log)),
        learningRepositoryProvider.overrideWithValue(_FakeLearning(log)),
        activitiesRepositoryProvider.overrideWithValue(_FakeActivities(log)),
        pushRegistrationServiceProvider.overrideWithValue(_FakePush(log)),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authControllerProvider.future);
    await container.read(authControllerProvider.notifier).logout();

    expect(log.toSet(), {
      'unregister device',
      'learning cache',
      'activities cache',
      'revoke session',
    });
    // Unregistering may still need the session, so it must come first.
    expect(log.last, 'revoke session');
    expect(container.read(authControllerProvider).value, isNull);
  });

  group('premium gate', () {
    Future<void> pumpGate(WidgetTester tester, {required bool signedIn}) =>
        tester.pumpWidget(
          ProviderScope(
            overrides: [isLoggedInProvider.overrideWith((ref) => signedIn)],
            child: _localized(Scaffold(body: PremiumGate(onSignedIn: () {}))),
          ),
        );

    testWidgets('a guest is invited to sign in', (tester) async {
      await pumpGate(tester, signedIn: false);
      expect(find.text('Sign in to continue'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('a signed-in member is not told to sign in again', (
      tester,
    ) async {
      await pumpGate(tester, signedIn: true);
      expect(find.text('Sign in to continue'), findsNothing);
      expect(find.text('For JCF students'), findsOneWidget);
      expect(find.textContaining('ask your centre'), findsOneWidget);
      expect(find.text('Return to Public Teachings'), findsOneWidget);
    });
  });

  group('settings', () {
    // The settings home (design 21.1) is one grouped list; its full tests
    // are in settings_test.dart.
    setUp(resetSettings);

    testWidgets('language is reachable after the first run', (tester) async {
      await tester.pumpWidget(settingsApp('/settings'));
      await tester.pumpAndSettle();
      expect(find.text('App language'), findsOneWidget);
      expect(find.text('English'), findsWidgets);

      await tester.tap(find.text('App language'));
      await tester.pumpAndSettle();
      expect(find.text('stub /settings/language'), findsOneWidget);
    });

    testWidgets('notifications are reachable too', (tester) async {
      await tester.pumpWidget(settingsApp('/settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('st-notifications')));
      await tester.pumpAndSettle();
      expect(find.text('stub /settings/notifications'), findsOneWidget);
    });

    testWidgets('the current language is named in itself', (tester) async {
      await tester.pumpWidget(
        settingsApp('/settings', locale: const Locale('fr')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Langue'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
    });
  });
}
