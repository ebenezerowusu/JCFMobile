import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_api_client/jcf_api_client.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';

class AuthRepository {
  AuthRepository(this._client);

  final JcfApiClient _client;
  Dio get _dio => _client.dio;

  /// Ask the backend to send a one-time code (SMS for phone identifiers,
  /// email otherwise). Returns masked-destination/cooldown info when known.
  /// [channel] ('sms' or 'email') asks for the contact's other route
  /// when a code does not arrive (design 2.5).
  Future<RequestCodeResult> requestCode(String identifier,
      {String? channel}) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/request-code/',
      data: {'identifier': identifier, 'channel': ?channel},
    );
    return RequestCodeResult.fromJson(res.data ?? const {});
  }

  /// Verify the code; on success tokens are persisted and the member returned.
  Future<Member> verifyCode(String identifier, String code) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'auth/verify-code/',
      data: {'identifier': identifier, 'code': code},
    );
    final session = AuthSession.fromJson(res.data!);
    await _client.tokens.save(access: session.access, refresh: session.refresh);
    await _remember(session.member);
    return session.member;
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
    if (token == null || token.isEmpty) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>('auth/me/');
      final member = Member.fromJson(res.data!);
      await _remember(member);
      return member;
    } on DioException {
      final still = await _client.tokens.accessToken;
      if (still == null || still.isEmpty) return null;
      return _remembered();
    }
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

  Future<void> logout() async {
    try {
      await _dio.delete('auth/me/');
    } on DioException {
      // ignore — clear locally regardless
    }
    await _client.tokens.clear();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);


/// What request-code reported back (used by the verify screen).
class RequestCodeResult {
  const RequestCodeResult({
    required this.status,
    this.maskedDestination,
    this.channel,
    this.retryAfter = 30,
    this.alternateChannel,
    this.alternateMaskedDestination,
  });

  factory RequestCodeResult.fromJson(Map<String, dynamic> data) {
    final alternate = data['alternate'];
    return RequestCodeResult(
      status: (data['status'] as String?) ?? 'sent',
      maskedDestination: data['masked_destination'] as String?,
      channel: data['channel'] as String?,
      retryAfter: (data['retry_after'] as num?)?.toInt() ?? 30,
      alternateChannel:
          alternate is Map ? alternate['channel'] as String? : null,
      alternateMaskedDestination:
          alternate is Map ? alternate['masked_destination'] as String? : null,
    );
  }

  /// 'sent' | 'not_found' | 'pending' (designs 2.6, 2.7).
  final String status;
  final String? maskedDestination;

  /// 'sms' or 'email': where the code went.
  final String? channel;
  final int retryAfter;

  /// The contact's other route, masked, when they have one (design 2.5).
  final String? alternateChannel;
  final String? alternateMaskedDestination;
}
