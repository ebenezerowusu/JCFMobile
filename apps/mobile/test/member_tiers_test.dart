import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_models/jcf_models.dart';

/// Who the signed-in person is, read from the JIVA API's `GET /v1/me`.
Map<String, dynamic> me({List<Map<String, dynamic>> memberships = const []}) =>
    {
      'account_id': 'a-1',
      'has_password': false,
      'must_change_password': false,
      'onboarded': false,
      'person': {
        'id': 'p-1',
        'name': 'Ama Mensah',
        'given_name': 'Ama',
        'family_name': 'Mensah',
        'country': '',
      },
      'contact_points': [
        {'kind': 'PHONE', 'value': '+233200000000', 'is_primary': false},
        {'kind': 'EMAIL', 'value': 'old@example.com', 'is_primary': false},
        {'kind': 'EMAIL', 'value': 'ama@example.com', 'is_primary': true},
      ],
      'memberships': memberships,
      'roles': [],
    };

Map<String, dynamic> membership(String program,
        {String status = 'ACTIVE', bool current = true, String? level}) =>
    {
      'program': program,
      'status': status,
      'level': level,
      'started_at': '2026-12-01T10:00:00Z',
      'expires_at': null,
      'is_current': current,
    };

void main() {
  group('reading /v1/me', () {
    test('names, ids and the primary contact points', () {
      final m = Member.fromJson(me());
      expect(m.id, 'p-1');
      expect(m.accountId, 'a-1');
      expect(m.fullName, 'Ama Mensah');
      expect(m.givenName, 'Ama');
      expect(m.email, 'ama@example.com');
      expect(m.phone, '+233200000000');
    });

    test('anyone signed in has an account, without any membership', () {
      // Saving, registering and giving need an account, not a membership.
      final m = Member.fromJson(me());
      expect(m.isSignedInMember, isTrue);
      expect(m.isMember, isFalse);
      expect(m.canOpenPrivate, isFalse);
    });

    test('a current Foundation membership makes a member, not a student', () {
      final m = Member.fromJson(me(memberships: [membership('FOUNDATION')]));
      expect(m.isMember, isTrue);
      expect(m.canOpenPrivate, isFalse);
    });

    test('a current Inner Space membership opens private material', () {
      final m = Member.fromJson(me(memberships: [
        membership('INNER_SPACE', level: 'INTERMEDIATE'),
      ]));
      expect(m.isStudent, isTrue);
      expect(m.canOpenPrivate, isTrue);
      expect(m.innerSpace!.level, 'INTERMEDIATE');
    });

    test('an expired or pending membership opens nothing', () {
      final m = Member.fromJson(me(memberships: [
        membership('INNER_SPACE', status: 'EXPIRED', current: false),
        membership('FOUNDATION', status: 'PENDING', current: false),
      ]));
      expect(m.isStudent, isFalse);
      expect(m.isMember, isFalse);
      expect(m.innerSpace, isNull);
    });

    test('the stored snapshot reads back the same', () {
      final m = Member.fromJson(me(memberships: [
        membership('FOUNDATION'),
        membership('INNER_SPACE', level: 'BEGINNER'),
      ]));
      final back = Member.fromJson(m.toJson());
      expect(back.id, m.id);
      expect(back.fullName, m.fullName);
      expect(back.email, m.email);
      expect(back.phone, m.phone);
      expect(back.isMember, isTrue);
      expect(back.isStudent, isTrue);
      expect(back.innerSpace!.level, 'BEGINNER');
    });

    test('flags set directly survive a round trip too', () {
      const s = Member(
        id: '1',
        fullName: 'Ama Mensah',
        email: 'ama@example.com',
        phone: '',
        isMember: true,
        isStudent: true,
      );
      final back = Member.fromJson(s.toJson());
      expect(back.isMember, isTrue);
      expect(back.isStudent, isTrue);
    });

    test('a JCFAdmin-era snapshot does not read as anyone', () {
      final back = Member.fromJson({
        'id': 2,
        'full_name': 'Kofi',
        'is_member': true,
        'is_student': true,
      });
      expect(back.fullName, isEmpty);
      expect(back.canOpenPrivate, isFalse);
    });
  });
}
