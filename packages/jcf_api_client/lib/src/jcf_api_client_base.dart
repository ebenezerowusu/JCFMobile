import 'package:dio/dio.dart';

import 'auth_interceptor.dart';
import 'token_store.dart';

/// Thin wrapper around [Dio] configured for the JIVA API.
///
/// [baseUrl] is the API's `v1/` root (e.g. `https://<host>/v1/`): every
/// feature path is relative to it. Sign-in lives beside it, at
/// [authBaseUrl] (`https://<host>/_allauth/app/v1/`, django-allauth's
/// app endpoints). All DB access is server-side — the client never talks
/// to Postgres directly (product doc §2, critical rule).
class JcfApiClient {
  JcfApiClient({
    required String baseUrl,
    String? authBaseUrl,
    TokenStore? tokenStore,
    Dio? dio,
    void Function()? onSessionExpired,
  })  : authBaseUrl = authBaseUrl ?? authBaseFor(baseUrl),
        tokens = tokenStore ?? TokenStore(),
        dio = dio ?? Dio() {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 20)
      ..headers['Accept'] = 'application/json';
    this.dio.interceptors.add(AuthInterceptor(
      tokens,
      authBaseUrl: this.authBaseUrl,
      onSessionExpired: onSessionExpired,
      // The refresh call and the retry share this client's transport, so
      // whatever adapter it uses (a test double included) is honoured.
      rawDio: () => Dio()..httpClientAdapter = this.dio.httpClientAdapter,
    ));
  }

  final Dio dio;
  final TokenStore tokens;

  /// Where sign-in, sign-up, token refresh and sign-out live.
  final String authBaseUrl;

  /// `https://host/v1/` → `https://host/_allauth/app/v1/`: the sign-in
  /// endpoints sit at the server root, beside the API.
  static String authBaseFor(String baseUrl) =>
      Uri.parse(baseUrl).resolve('/_allauth/app/v1/').toString();
}
