import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/profile/profile_models.dart';

/// The profile reads the JIVA API (`me/profile`, `me/preferences`,
/// `me/changes`): the paths called, what is sent, and how JIVA's answers
/// become the app's profile, requests and refusals.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" → (status, body).
  final Map<String, (int, Object)> routes;
  final bodies = <String, Object?>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    bodies[key] = options.data;
    final (status, body) = routes[key] ?? (404, const {});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(ProfileRepository, _FakeAdapter) _repo(Map<String, (int, Object)> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (ProfileRepository(dio), adapter);
}

const _centreId = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';

Map<String, dynamic> _profile() => {
  'id': '019b4e2a-0000-7a43-9f0e-2d5b8c7a1e00',
  'name': 'Ama Mensah',
  'gender': 'FEMALE',
  'date_of_birth': '1990-04-02',
  'email': 'ama@example.com',
  'phone': '+233241234567',
  'profession': 'Nurse',
  'residence': 'Osu',
  'hometown': 'Cape Coast',
  'country': 'GH',
  'country_name': 'Ghana',
  'centre': {'id': _centreId, 'slug': 'accra', 'name': 'Accra Centre'},
  'is_member': true,
  'is_student': false,
  'student_level': null,
  'on_record_since': '2026-01-05T10:00:00Z',
  'photo_url': null,
  'photos_enabled': true,
  'leader_may_contact': true,
  'show_name_in_groups': true,
  'show_name_on_testimonies': false,
  'pending_fields': ['NAME', 'CENTRE'],
};

Map<String, dynamic> _request(String status) => {
  'id': 'req-1',
  'status': status,
  'note': 'Moved',
  'created_at': '2026-12-27T09:00:00Z',
  'reviewed_at': null,
  'changes': [
    {
      'field': 'GENDER',
      'before': '',
      'after': 'FEMALE',
      'before_label': '',
      'after_label': '',
      'status': 'APPROVED',
      'reason': '',
    },
    {
      'field': 'COUNTRY',
      'before': 'NG',
      'after': 'GH',
      'before_label': 'Nigeria',
      'after_label': 'Ghana',
      'status': 'DECLINED',
      'reason': 'Bring your passport.',
    },
    {
      'field': 'CENTRE',
      'before': '',
      'after': _centreId,
      'before_label': '',
      'after_label': 'Accra Centre',
      'status': 'PENDING',
      'reason': '',
    },
  ],
};

void main() {
  test('the JIVA profile reads into the app profile', () async {
    final (repo, _) = _repo({'GET me/profile': (200, _profile())});
    final p = await repo.profile();
    expect(p.fullName, 'Ama Mensah');
    expect(p.gender, 'Female');
    expect(p.country, 'Ghana');
    expect(p.centreId, _centreId);
    expect(p.centreName, 'Accra Centre');
    expect(p.isMember, isTrue);
    expect(p.pendingFields, {'full_name', 'centre'});
    expect(p.pendingCount, 2);
    // Photos cannot change on JIVA yet (D-349).
    expect(p.photosEnabled, isFalse);
    expect(repo.canChangeEmail, isFalse);
    expect(repo.hasSecondPhone, isFalse);
  });

  test('a draft goes out in JIVA names; the email and photo stay', () async {
    final (repo, adapter) = _repo({
      'POST me/changes': (201, _request('PENDING')),
    });
    await repo.submit(
      const ProfileDraft(
        changes: {
          'full_name': 'Ama Serwaa Mensah',
          'gender': 'Female',
          'country': 'Ghana',
          'centre': _centreId,
          'telephone': '0302000000',
          'email': 'new@example.com',
        },
        note: '  Moved ',
      ),
    );
    expect(adapter.bodies['POST me/changes'], {
      'changes': {
        'NAME': 'Ama Serwaa Mensah',
        'GENDER': 'FEMALE',
        'COUNTRY': 'Ghana',
        'CENTRE': _centreId,
      },
      'note': 'Moved',
    });
  });

  test('requests read with app fields, names and statuses', () async {
    final (repo, _) = _repo({
      'GET me/changes': (200, [_request('PARTLY_APPROVED')]),
    });
    final r = (await repo.changes()).single;
    expect(r.id, 'req-1');
    expect(r.status, RequestStatus.partlyApproved);
    final byField = {for (final c in r.changes) c.field: c};
    expect(byField['gender']!.after, 'Female');
    expect(byField['country']!.before, 'Nigeria');
    expect(byField['country']!.after, 'Ghana');
    expect(byField['country']!.status, ChangeStatus.declined);
    expect(byField['country']!.reason, 'Bring your passport.');
    expect(byField['centre']!.after, _centreId);
    expect(byField['centre']!.afterLabel, 'Accra Centre');
  });

  test('JIVA refusals become the app refusals', () async {
    final (repo, _) = _repo({
      'POST me/changes': (
        422,
        {
          'detail': [
            {
              'field': 'profession',
              'code': 'field_pending',
              'message': 'A change to this is already waiting.',
            },
          ],
        },
      ),
      'POST me/changes/req-1/withdraw': (
        409,
        {'detail': 'Nothing in this request is still waiting.'},
      ),
    });
    await expectLater(
      repo.submit(const ProfileDraft(changes: {'profession': 'Teacher'})),
      throwsA(
        isA<ProfileRejected>()
            .having((e) => e.code, 'code', 'field_pending')
            .having((e) => e.field, 'field', 'profession'),
      ),
    );
    await expectLater(
      repo.withdraw('req-1'),
      throwsA(
        isA<ProfileRejected>().having((e) => e.code, 'code', 'not_pending'),
      ),
    );
  });

  test('a refusal without a code is an invalid value for its field', () async {
    final (repo, _) = _repo({
      'POST me/changes': (
        422,
        {
          'detail': [
            {'field': 'name', 'message': 'Write your name.'},
          ],
        },
      ),
    });
    await expectLater(
      repo.submit(const ProfileDraft(changes: {'full_name': ' '})),
      throwsA(
        isA<ProfileRejected>()
            .having((e) => e.code, 'code', 'invalid_value')
            .having((e) => e.field, 'field', 'full_name'),
      ),
    );
  });

  test('privacy switches go to me/preferences', () async {
    final (repo, adapter) = _repo({'PATCH me/preferences': (200, _profile())});
    await repo.setPreferences(showNameOnTestimonies: true);
    expect(adapter.bodies['PATCH me/preferences'], {
      'show_name_on_testimonies': true,
    });
    await repo.setLeaderMayContact(false);
    expect(adapter.bodies['PATCH me/preferences'], {
      'leader_may_contact': false,
    });
  });
}
