import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import 'certificate_api.dart';

/// Certificates (designs 6.19–6.22). The server issues them on its own —
/// one per completed level and one per finished course (D-168) — makes
/// the PDF (D-170) and answers public verification (D-169). These models
/// only read it.

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// JCF-C-YYYY-NNNN, anywhere in [text] — a bare ID, the website's
/// `/verify/<id>` link or the server's own. Upper-cased; null when there is
/// none.
String? findCertificateCode(String text) {
  final match = RegExp(
    r'JCF-C-(\d{4})-(\d{4,})',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  final number = int.parse(match.group(2)!);
  return 'JCF-C-${match.group(1)}-${number.toString().padLeft(4, '0')}';
}

enum CertificateKind {
  level,
  course;

  static CertificateKind parse(Object? value) =>
      value == 'course' ? course : level;
}

/// Valid, or revoked by staff (D-192). Always shown with words, never
/// colour alone.
enum CertificateStatus {
  valid,
  revoked;

  static CertificateStatus parse(Object? value) =>
      value == 'revoked' ? revoked : valid;
}

/// One of the holder's certificates (6.19, 6.20).
@immutable
class Certificate {
  const Certificate({
    required this.code,
    required this.title,
    required this.holderName,
    this.kind = CertificateKind.level,
    this.contextTitle = '',
    this.levelNumber,
    this.moduleId,
    this.seriesSlug,
    this.issuedAt,
    this.status = CertificateStatus.valid,
    this.revokedAt,
    this.verifyUrl = '',
  });

  /// JCF-C-YYYY-NNNN.
  final String code;
  final CertificateKind kind;

  /// "Level 1 · Grounding" or the course title — as printed.
  final String title;

  /// The programme a level belongs to ("InnerSpace Programme"); '' for a
  /// course.
  final String contextTitle;

  /// The legal name on the record when issued (D-168).
  final String holderName;
  final int? levelNumber;
  final int? moduleId;
  final String? seriesSlug;
  final DateTime? issuedAt;
  final CertificateStatus status;
  final DateTime? revokedAt;

  /// The public verification link the QR encodes.
  final String verifyUrl;

  bool get isRevoked => status == CertificateStatus.revoked;

  String get fileName => 'Certificate-$code';

  factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
    code: json['code'] as String? ?? '',
    kind: CertificateKind.parse(json['kind']),
    title: json['title'] as String? ?? '',
    contextTitle: json['context_title'] as String? ?? '',
    holderName: json['holder_name'] as String? ?? '',
    levelNumber: json['level_number'] as int?,
    moduleId: json['module_id'] as int?,
    seriesSlug: json['series_slug'] as String?,
    issuedAt: _date(json['issued_at']),
    status: CertificateStatus.parse(json['status']),
    revokedAt: _date(json['revoked_at']),
    verifyUrl: json['verify_url'] as String? ?? '',
  );
}

/// The level the holder is working on, shown under their certificates.
@immutable
class CertificateNextLevel {
  const CertificateNextLevel({
    required this.id,
    required this.number,
    this.title = '',
    this.percent = 0,
  });

  final int id;
  final int number;
  final String title;
  final int percent;

  factory CertificateNextLevel.fromJson(Map<String, dynamic> json) =>
      CertificateNextLevel(
        id: json['id'] as int? ?? 0,
        number: json['number'] as int? ?? 1,
        title: json['title'] as String? ?? '',
        percent: (json['percent'] as num? ?? 0).round().clamp(0, 100),
      );
}

@immutable
class CertificateList {
  const CertificateList({this.results = const [], this.nextLevel});

  final List<Certificate> results;
  final CertificateNextLevel? nextLevel;

  factory CertificateList.fromJson(Map<String, dynamic> json) {
    final next = json['next_level'] as Map<String, dynamic>?;
    return CertificateList(
      results: [
        for (final row in (json['results'] as List? ?? const []))
          Certificate.fromJson(row as Map<String, dynamic>),
      ],
      nextLevel: next == null ? null : CertificateNextLevel.fromJson(next),
    );
  }
}

/// What the public check answers (6.22, D-169): the name, the
/// achievement, the date and whether it is valid — or not found.
enum VerificationOutcome { valid, revoked, notFound }

@immutable
class CertificateVerification {
  const CertificateVerification({
    required this.code,
    required this.outcome,
    this.holderName = '',
    this.title = '',
    this.contextTitle = '',
    this.issuedAt,
  });

  final String code;
  final VerificationOutcome outcome;
  final String holderName;
  final String title;
  final String contextTitle;
  final DateTime? issuedAt;

  factory CertificateVerification.fromJson(Map<String, dynamic> json) =>
      CertificateVerification(
        code: json['code'] as String? ?? '',
        outcome: switch (json['status']) {
          'valid' => VerificationOutcome.valid,
          'revoked' => VerificationOutcome.revoked,
          _ => VerificationOutcome.notFound,
        },
        holderName: json['holder_name'] as String? ?? '',
        title: json['title'] as String? ?? '',
        contextTitle: json['context_title'] as String? ?? '',
        issuedAt: _date(json['issued_at']),
      );
}

class CertificatesRepository {
  CertificatesRepository(this._dio);

  final Dio _dio;

  Future<CertificateList> list() async {
    final res = await _dio.get<Map<String, dynamic>>('me/certificates');
    return certificateListFromJiva(res.data ?? const {});
  }

  Future<Certificate> detail(String code) async {
    final res = await _dio.get<Map<String, dynamic>>('me/certificates/$code');
    return certificateFromJiva(res.data ?? const {});
  }

  /// The A4 PDF the server makes (D-170).
  Future<Uint8List> pdf(String code) async {
    final res = await _dio.get<List<int>>(
      'me/certificates/$code/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data ?? const []);
  }

  /// Public: anyone can check a certificate, signed in or not. An unknown
  /// ID comes back as [VerificationOutcome.notFound], never an error.
  Future<CertificateVerification> verify(String code) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'certificates/verify/$code',
      );
      return verificationFromJiva(res.data ?? const {});
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return CertificateVerification(
          code: code,
          outcome: VerificationOutcome.notFound,
        );
      }
      rethrow;
    }
  }
}

final certificatesRepositoryProvider = Provider<CertificatesRepository>(
  (ref) => CertificatesRepository(ref.watch(dioProvider)),
);

final certificatesProvider = FutureProvider.autoDispose<CertificateList>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(certificatesRepositoryProvider).list();
});

final certificateProvider = FutureProvider.autoDispose
    .family<Certificate, String>((ref, code) {
      ref.watch(authControllerProvider);
      return ref.watch(certificatesRepositoryProvider).detail(code);
    });

final certificateVerificationProvider = FutureProvider.autoDispose
    .family<CertificateVerification, String>(
      (ref, code) => ref.watch(certificatesRepositoryProvider).verify(code),
    );

/// Routes. The list and a certificate live under the Practice tab; the
/// scanner and a verification result are full screen.
const certificatesRoute = '/practice/certificates';
String certificateRoute(String code) => '/practice/certificates/$code';
const verifyScannerRoute = '/verify-certificate';
String verifyResultRoute(String code) => '/verify/$code';
