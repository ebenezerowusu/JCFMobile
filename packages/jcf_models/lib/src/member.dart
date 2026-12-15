/// The signed-in person, as the JIVA API's `GET /v1/me` describes them.
///
/// Two questions are kept apart:
/// - having an account at all, which is what saving, registering, giving and
///   groups need: anyone who signed in has one ([isSignedInMember]);
/// - Inner Space study, which opens the private teachings
///   ([canOpenPrivate]). It comes from a current INNER_SPACE membership.
///
/// Neither grants anything on its own: the server checks every request and
/// marks locked lessons and items itself. These only shape what the app
/// shows.
class Member {
  const Member({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.isMember,
    required this.isStudent,
    this.centre,
    this.accountId = '',
    this.givenName = '',
    this.familyName = '',
    this.hasPassword = false,
    this.onboarded = false,
    this.memberships = const [],
  });

  /// The person's id (a UUID).
  final String id;
  final String fullName;

  /// The primary email ('' if none).
  final String email;

  /// The primary phone, in international form ('' if none).
  final String phone;

  /// A current Foundation membership.
  final bool isMember;

  /// A current Inner Space membership.
  final bool isStudent;

  /// The person's centre, when the server says (not part of /v1/me yet).
  final String? centre;

  final String accountId;
  final String givenName;
  final String familyName;
  final bool hasPassword;

  /// Whether the welcome tour was finished (`POST /v1/me/onboarding`).
  final bool onboarded;
  final List<Membership> memberships;

  /// Everyone signed in has an account: the gate for registering,
  /// donating, booking, groups and saved progress.
  bool get isSignedInMember => true;

  /// Whether this person may open private, students-only material.
  bool get canOpenPrivate => isStudent;

  /// The current Inner Space membership, if any.
  Membership? get innerSpace => _current(Membership.innerSpace);

  /// The current Foundation membership, if any.
  Membership? get foundation => _current(Membership.foundationProgram);

  Membership? _current(String program) {
    for (final m in memberships) {
      if (m.program == program && m.isCurrent) return m;
    }
    return null;
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    final person = (json['person'] as Map?)?.cast<String, dynamic>() ?? {};
    final points = [
      for (final p in (json['contact_points'] as List? ?? const []))
        if (p is Map) p.cast<String, dynamic>(),
    ];
    final memberships = [
      for (final m in (json['memberships'] as List? ?? const []))
        if (m is Map) Membership.fromJson(m.cast<String, dynamic>()),
    ];
    bool current(String program) =>
        memberships.any((m) => m.program == program && m.isCurrent);
    return Member(
      id: person['id'] as String? ?? '',
      accountId: json['account_id'] as String? ?? '',
      fullName: person['name'] as String? ?? '',
      givenName: person['given_name'] as String? ?? '',
      familyName: person['family_name'] as String? ?? '',
      email: _primary(points, 'EMAIL'),
      phone: _primary(points, 'PHONE'),
      hasPassword: json['has_password'] as bool? ?? false,
      onboarded: json['onboarded'] as bool? ?? false,
      memberships: memberships,
      isMember: current(Membership.foundationProgram),
      isStudent: current(Membership.innerSpace),
      centre: json['centre'] as String?,
    );
  }

  /// The same shape as `GET /v1/me`, so a stored snapshot reads back
  /// through [Member.fromJson].
  Map<String, dynamic> toJson() => {
        'account_id': accountId,
        'has_password': hasPassword,
        'onboarded': onboarded,
        'person': {
          'id': id,
          'name': fullName,
          'given_name': givenName,
          'family_name': familyName,
        },
        'contact_points': [
          if (email.isNotEmpty)
            {'kind': 'EMAIL', 'value': email, 'is_primary': true},
          if (phone.isNotEmpty)
            {'kind': 'PHONE', 'value': phone, 'is_primary': true},
        ],
        'memberships': [
          for (final m in memberships) m.toJson(),
          // Flags set without the membership behind them (tests, older
          // snapshots) still read back the same.
          if (isMember && foundation == null)
            const Membership(
                    program: Membership.foundationProgram,
                    status: 'ACTIVE',
                    isCurrent: true)
                .toJson(),
          if (isStudent && innerSpace == null)
            const Membership(
                    program: Membership.innerSpace,
                    status: 'ACTIVE',
                    isCurrent: true)
                .toJson(),
        ],
        if (centre != null) 'centre': centre,
      };

  /// The primary contact point of [kind], else the first one, else ''.
  static String _primary(List<Map<String, dynamic>> points, String kind) {
    final ofKind = points.where((p) => p['kind'] == kind).toList();
    if (ofKind.isEmpty) return '';
    final primary = ofKind.firstWhere(
      (p) => p['is_primary'] == true,
      orElse: () => ofKind.first,
    );
    return primary['value'] as String? ?? '';
  }
}

/// One programme membership (`memberships[]` in `GET /v1/me`).
class Membership {
  const Membership({
    required this.program,
    required this.status,
    required this.isCurrent,
    this.level = '',
    this.memberNumber = '',
    this.expiresAt,
  });

  static const foundationProgram = 'FOUNDATION';
  static const innerSpace = 'INNER_SPACE';

  /// 'FOUNDATION' or 'INNER_SPACE'.
  final String program;

  /// PENDING, ACTIVE, PAUSED, EXPIRED or CANCELLED.
  final String status;

  /// BEGINNER, INTERMEDIATE or ADVANCED ('' for programmes without levels).
  final String level;
  final String memberNumber;
  final DateTime? expiresAt;

  /// Active and not expired, as the server judged it.
  final bool isCurrent;

  factory Membership.fromJson(Map<String, dynamic> json) => Membership(
        program: json['program'] as String? ?? '',
        status: json['status'] as String? ?? '',
        level: json['level'] as String? ?? '',
        memberNumber: json['member_number'] as String? ?? '',
        expiresAt: DateTime.tryParse(json['expires_at'] as String? ?? ''),
        isCurrent: json['is_current'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'program': program,
        'status': status,
        'level': level,
        'member_number': memberNumber,
        'expires_at': expiresAt?.toIso8601String(),
        'is_current': isCurrent,
      };
}
