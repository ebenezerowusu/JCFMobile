import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_api_client/jcf_api_client.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';

/// Signing in and up against the JIVA API (django-allauth's app endpoints
/// under `/_allauth/app/v1/`), and reading who is signed in (`/v1/me`).
///
/// Email is the identity. Signing in sends a 6-digit code to the address;
/// signing up takes names and an email and sends a code to confirm it.
/// allauth answers a step that is still waiting for the code with `401`
/// and a session token, which the next step sends back as
/// `X-Session-Token`. The server never says whether an email has an
/// account: an unknown address is emailed a note instead.
class AuthRepository {
  AuthRepository(this._client);

  final JcfApiClient _client;
  Dio get _dio => _client.dio;

  /// Ask for a sign-in code for [email].
  Future<CodeChallenge> requestCode(String email) async {
    final body = await _step('auth/code/request', {'email': email});
    return CodeChallenge(
      email: email,
      purpose: CodePurpose.signIn,
      sessionToken: _sessionToken(body),
    );
  }

  /// Create an account; a code to confirm [email] is sent.
  Future<CodeChallenge> signUp({
    required String email,
    required String givenName,
    required String familyName,
  }) async {
    final body = await _step('auth/signup', {
      'email': email,
      'given_name': givenName,
      'family_name': familyName,
    });
    return CodeChallenge(
      email: email,
      purpose: CodePurpose.signUp,
      sessionToken: _sessionToken(body),
    );
  }

  /// Send another code for [challenge]. Signing in starts over (a new
  /// session token); confirming a new account resends within its session.
  Future<CodeChallenge> resend(CodeChallenge challenge) async {
    if (challenge.purpose == CodePurpose.signIn) {
      return requestCode(challenge.email);
    }
    await _step('auth/email/verify/resend', null,
        sessionToken: challenge.sessionToken);
    return challenge;
  }

  /// Confirm [code]; on success the tokens are stored and the signed-in
  /// member returned.
  Future<Member> confirm(CodeChallenge challenge, String code) async {
    final body = challenge.purpose == CodePurpose.signIn
        ? await _step('auth/code/confirm', {'code': code},
            sessionToken: challenge.sessionToken)
        : await _step('auth/email/verify', {'key': code},
            sessionToken: challenge.sessionToken);
    final meta = body['meta'];
    final access = meta is Map ? meta['access_token'] as String? : null;
    final refresh = meta is Map ? meta['refresh_token'] as String? : null;
    if (access == null || refresh == null) {
      throw const AuthFailure(AuthFailureKind.generic);
    }
    await _client.tokens.save(access: access, refresh: refresh);
    final res = await _dio.get<Map<String, dynamic>>('me');
    final member = Member.fromJson(res.data!);
    await _remember(member);
    return member;
  }

  /// Returns the signed-in member, or null for a guest.
  ///
  /// When the server cannot be asked — offline, timed out, failing — the
  /// stored tokens decide, not the failure: the interceptor clears them
  /// only when the server actually refuses the session, so tokens that
  /// survived mean this person is still signed in, and the last profile
  /// the server returned stands in until it can be asked again.
  Future<Member?> currentMember() async {
    final token = await _client.tokens.accessToken;
    if (token == null || token.isEmpty) {
      // Nothing of the JCFAdmin era may linger: its tokens and profile.
      await _client.tokens.clearLegacy();
      return null;
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>('me');
      final member = Member.fromJson(res.data!);
      await _remember(member);
      return member;
    } on DioException {
      final still = await _client.tokens.accessToken;
      if (still == null || still.isEmpty) return null;
      return _remembered();
    }
  }

  /// Ends the session on the server (both tokens stop working at once),
  /// then forgets it here. allauth answers a successful sign-out with
  /// `401`, so any answer will do; failure to reach it never keeps
  /// anyone signed in.
  Future<void> logout() async {
    try {
      await _dio.delete<dynamic>(
        '${_client.authBaseUrl}auth/session',
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
    } on DioException {
      // Clear locally regardless.
    }
    await _client.tokens.clear();
  }

  /// One sign-in step. Returns the body when the step went through (`200`)
  /// or is waiting for the code (`401`); throws [AuthFailure] otherwise.
  Future<Map<String, dynamic>> _step(
    String path,
    Map<String, dynamic>? data, {
    String? sessionToken,
  }) async {
    final Response<Map<String, dynamic>> res;
    try {
      res = await _dio.post<Map<String, dynamic>>(
        '${_client.authBaseUrl}$path',
        data: data,
        options: Options(
          extra: {AuthInterceptor.signInStep: true},
          headers: {'X-Session-Token': ?sessionToken},
          validateStatus: (s) => s != null && s < 500,
        ),
      );
    } on DioException {
      throw const AuthFailure(AuthFailureKind.network);
    }
    final body = res.data ?? const <String, dynamic>{};
    final status = res.statusCode ?? 0;
    if (status == 200 || status == 401) return body;
    throw AuthFailure.fromResponse(status, body);
  }

  static String _sessionToken(Map<String, dynamic> body) {
    final meta = body['meta'];
    final token = meta is Map ? meta['session_token'] as String? : null;
    if (token == null || token.isEmpty) {
      throw const AuthFailure(AuthFailureKind.generic);
    }
    return token;
  }

  Future<void> _remember(Member member) async {
    try {
      await _client.tokens.saveMemberSnapshot(jsonEncode(member.toJson()));
    } catch (_) {
      // Only the offline fallback depends on it.
    }
  }

  Future<Member?> _remembered() async {
    try {
      final raw = await _client.tokens.memberSnapshot;
      if (raw == null || raw.isEmpty) return null;
      return Member.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

enum CodePurpose { signIn, signUp }

/// A code on its way to [email], and the session token that confirms it.
class CodeChallenge {
  const CodeChallenge({
    required this.email,
    required this.purpose,
    required this.sessionToken,
  });

  final String email;
  final CodePurpose purpose;
  final String sessionToken;

  /// The server allows one code a minute per address.
  int get retryAfter => 60;
}

enum AuthFailureKind {
  /// Not an email address the server accepts.
  invalidEmail,

  /// A name too short or missing (sign-up).
  invalidName,

  /// Asked again too soon: one code a minute per address.
  tooSoon,

  /// The code does not match.
  incorrectCode,

  /// The attempt is over (too many tries, or it timed out): ask for a new
  /// code.
  codeExpired,

  /// The server could not be reached.
  network,

  generic,
}

/// Why a sign-in step failed. The server's messages are English only, so
/// the app shows its own translated text for [kind].
class AuthFailure implements Exception {
  const AuthFailure(this.kind, {this.fields = const {}});

  /// From allauth's `{"status": 400, "errors": [{code, param, message}]}`,
  /// `409` (the flow is over) or `410` (the session token expired).
  factory AuthFailure.fromResponse(int status, Map<String, dynamic> body) {
    if (status == 409 || status == 410) {
      return const AuthFailure(AuthFailureKind.codeExpired);
    }
    if (status == 429) return const AuthFailure(AuthFailureKind.tooSoon);
    final fields = <String, AuthFailureKind>{};
    AuthFailureKind? first;
    for (final e in (body['errors'] as List? ?? const [])) {
      if (e is! Map) continue;
      final code = e['code'] as String? ?? '';
      final param = e['param'] as String? ?? '';
      final kind = switch ((code, param)) {
        ('too_many_login_attempts', _) => AuthFailureKind.tooSoon,
        ('incorrect_code', _) => AuthFailureKind.incorrectCode,
        (_, 'email') => AuthFailureKind.invalidEmail,
        (_, 'given_name' || 'family_name') => AuthFailureKind.invalidName,
        _ => AuthFailureKind.generic,
      };
      first ??= kind;
      if (param.isNotEmpty) fields[param] = kind;
    }
    return AuthFailure(first ?? AuthFailureKind.generic, fields: fields);
  }

  final AuthFailureKind kind;

  /// Per field (`email`, `given_name`, `family_name`), for forms.
  final Map<String, AuthFailureKind> fields;

  @override
  String toString() => 'AuthFailure($kind)';
}
