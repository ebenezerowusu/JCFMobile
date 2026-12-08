import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_api_client/jcf_api_client.dart';

const _base = 'https://api.test/api/mobile/v1/';

/// Answers each request from [handle]; records every path it saw.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handle);

  final Future<ResponseBody> Function(RequestOptions options) handle;
  final List<String> seen = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    seen.add('${options.method} ${options.uri.path}');
    return handle(options);
  }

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStore tokens;
  late int expiredCalls;

  JcfApiClient client(_FakeAdapter adapter) {
    final c = JcfApiClient(
      baseUrl: _base,
      tokenStore: tokens,
      onSessionExpired: () => expiredCalls++,
    );
    c.dio.httpClientAdapter = adapter;
    return c;
  }

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tokens = TokenStore();
    await tokens.save(access: 'old-access', refresh: 'refresh-1');
    await tokens.saveMemberSnapshot('{"id": 1}');
    expiredCalls = 0;
  });

  test('a refreshed token retries the request with the new one', () async {
    final adapter = _FakeAdapter((o) async {
      if (o.path.endsWith('auth/refresh/')) {
        return _json(200, {'access': 'new-access'});
      }
      final auth = o.headers['Authorization'];
      return auth == 'Bearer new-access'
          ? _json(200, {'ok': true})
          : _json(401, {'detail': 'expired'});
    });

    final res = await client(adapter).dio.get<Map<String, dynamic>>('auth/me/');

    expect(res.data, {'ok': true});
    expect(await tokens.accessToken, 'new-access');
    expect(await tokens.refreshToken, 'refresh-1');
    expect(expiredCalls, 0);
  });

  test('a refresh the server rejects ends the session', () async {
    final adapter = _FakeAdapter(
      (o) async => o.path.endsWith('auth/refresh/')
          ? _json(401, {'detail': 'Invalid or expired refresh token.'})
          : _json(401, {'detail': 'expired'}),
    );

    await expectLater(
      client(adapter).dio.get<dynamic>('auth/me/'),
      throwsA(isA<DioException>()),
    );

    expect(expiredCalls, 1);
    expect(await tokens.accessToken, isNull);
    expect(await tokens.refreshToken, isNull);
    expect(await tokens.memberSnapshot, isNull);
  });

  test('a refresh that cannot reach the server keeps the session', () async {
    final adapter = _FakeAdapter(
      (o) async => o.path.endsWith('auth/refresh/')
          ? await _offline(o)
          : _json(401, {'detail': 'expired'}),
    );

    await expectLater(
      client(adapter).dio.get<dynamic>('auth/me/'),
      throwsA(isA<DioException>()),
    );

    expect(expiredCalls, 0);
    expect(await tokens.accessToken, 'old-access');
    expect(await tokens.refreshToken, 'refresh-1');
    expect(await tokens.memberSnapshot, '{"id": 1}');
  });

  test('a server error during refresh keeps the session', () async {
    final adapter = _FakeAdapter(
      (o) async => o.path.endsWith('auth/refresh/')
          ? _json(503, {'detail': 'down'})
          : _json(401, {'detail': 'expired'}),
    );

    await expectLater(
      client(adapter).dio.get<dynamic>('auth/me/'),
      throwsA(isA<DioException>()),
    );

    expect(expiredCalls, 0);
    expect(await tokens.refreshToken, 'refresh-1');
  });

  test('only refusals of the token count as a rejection', () {
    expect(isRefreshRejection(400), isTrue);
    expect(isRefreshRejection(401), isTrue);
    expect(isRefreshRejection(403), isTrue);
    expect(isRefreshRejection(null), isFalse);
    expect(isRefreshRejection(429), isFalse);
    expect(isRefreshRejection(500), isFalse);
    expect(isRefreshRejection(503), isFalse);
  });
}
