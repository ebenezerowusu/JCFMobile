// Certificates from the JIVA API (`me/certificates`, `certificates/verify`),
// read into the app's models. JIVA sends kinds and statuses in capitals
// (COURSE, LEVEL; VALID, REVOKED), a course by its slug and a level by name
// (BEGINNER…) with its number.

import 'certificate_models.dart';

String _s(Object? raw) => raw is String ? raw : '';

Map<String, dynamic> _lower(Map<String, dynamic> json) => {
  ...json,
  'kind': _s(json['kind']).toLowerCase(),
  'status': _s(json['status']).toLowerCase(),
  'series_slug': json['course_slug'],
};

Certificate certificateFromJiva(Map<String, dynamic> json) =>
    Certificate.fromJson(_lower(json));

CertificateList certificateListFromJiva(Map<String, dynamic> json) {
  final next = json['next_level'];
  return CertificateList(
    results: [
      for (final row in (json['results'] as List? ?? const []))
        if (row is Map<String, dynamic>) certificateFromJiva(row),
    ],
    nextLevel: next is Map<String, dynamic>
        // JIVA's levels have no id of their own: the number stands in.
        ? CertificateNextLevel.fromJson({...next, 'id': next['number']})
        : null,
  );
}

CertificateVerification verificationFromJiva(Map<String, dynamic> json) =>
    CertificateVerification.fromJson(_lower(json));
