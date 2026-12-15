import 'package:dio/dio.dart';

import 'token_store.dart';

/// Builds the bare [Dio] used for the refresh call and the retried request.
/// Bare so neither passes back through this interceptor.
typedef RawDioFactory = Dio Function();

/// Injects the access token as a Bearer header, and transparently refreshes it
/// once on a 401 using the stored refresh token.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(
    this._tokens, {
    required this.authBaseUrl,
    this.onSessionExpired,
    RawDioFactory? rawDio,
  }) : _rawDio = rawDio ?? Dio.new;

  /// `RequestOptions.extra` flag for sign-in steps: sent without the
  /// stored token, and their 401 — allauth's "a step is still pending",
  /// not an expired session — never triggers a refresh.
  static const signInStep = 'jiva_sign_in_step';

  final TokenStore _tokens;

  /// The sign-in endpoints' root; the refresh call goes there.
  final String authBaseUrl;
  final RawDioFactory _rawDio;

  /// Fired when the server rejected the refresh token — the signed-in
  /// session is over and the UI should say so (design/17). Never fired for
  /// a refresh that merely could not reach the server.
  final void Function()? onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[signInStep] == true) return handler.next(options);
    final token = await _tokens.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final alreadyRetried = err.requestOptions.extra['__retried'] == true;
    final signInStep = err.requestOptions.extra[AuthInterceptor.signInStep] == true;
    if (err.response?.statusCode != 401 || alreadyRetried || signInStep) {
      return handler.next(err);
    }

    final refresh = await _tokens.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      return handler.next(err);
    }

    final outcome = await _refresh(refresh);
    switch (outcome) {
      case _Refreshed(:final access):
        final opts = err.requestOptions;
        opts.extra['__retried'] = true;
        opts.headers['Authorization'] = 'Bearer $access';
        try {
          final retried = await _rawDio().fetch<dynamic>(opts);
          return handler.resolve(retried);
        } on DioException catch (e) {
          return handler.next(e);
        }
      case _Rejected():
        // The server said no: the session is genuinely over.
        await _tokens.clear();
        onSessionExpired?.call();
        return handler.next(err);
      case _Unreachable():
        // Offline, timed out, or the server failed. None of that says the
        // session ended, so the tokens stay and the next request tries
        // again. Signing someone out because a train went into a tunnel
        // would cost them a fresh code for nothing.
        return handler.next(err);
    }
  }

  /// Calls the refresh endpoint with a bare Dio (no interceptor → no loop).
  ///
  /// The server rotates refresh tokens: the answer carries a new one and
  /// the old one stops working, so the new one is stored at once.
  Future<_RefreshOutcome> _refresh(String refresh) async {
    try {
      final res = await _rawDio().post<Map<String, dynamic>>(
        '${authBaseUrl}tokens/refresh',
        data: {'refresh_token': refresh},
      );
      final data = res.data?['data'];
      final access = data is Map ? data['access_token'] as String? : null;
      if (access != null && access.isNotEmpty) {
        final next = data!['refresh_token'] as String?;
        await _tokens.save(
          access: access,
          refresh: next != null && next.isNotEmpty ? next : refresh,
        );
        return _Refreshed(access);
      }
      // A 2xx without a token is a broken server, not a verdict.
      return const _Unreachable();
    } on DioException catch (e) {
      return isRefreshRejection(e.response?.statusCode)
          ? const _Rejected()
          : const _Unreachable();
    }
  }
}

/// Whether a refresh response means the refresh token itself was refused.
///
/// The backend answers 400 for an invalid, expired, revoked or already
/// rotated refresh token (401 and 403 are treated the same). Everything else — no response at all,
/// 429, 5xx — is the network or the server failing, not the session.
bool isRefreshRejection(int? statusCode) =>
    statusCode == 400 || statusCode == 401 || statusCode == 403;

sealed class _RefreshOutcome {
  const _RefreshOutcome();
}

class _Refreshed extends _RefreshOutcome {
  const _Refreshed(this.access);
  final String access;
}

class _Rejected extends _RefreshOutcome {
  const _Rejected();
}

class _Unreachable extends _RefreshOutcome {
  const _Unreachable();
}
