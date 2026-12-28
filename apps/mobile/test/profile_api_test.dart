import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_api_client/jcf_api_client.dart';
import 'package:jcf_mobile/features/profile/profile_models.dart';

/// The profile reads the JIVA API (`me/profile`, `me/preferences`,
/// `me/changes`, `me/email`, `me/photo`, `me/card`, `me/activity`): the
/// paths called, what is sent, and how JIVA's answers become the app's
/// profile, requests, card, activity and refusals.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" → (status, body).
  final Map<String, (int, Object)> routes;
  final bodies = <String, Object?>{};
  final extras = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    bodies[key] = options.data;
    extras[key] = options.extra;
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
    expect(p.photosEnabled, isTrue);
    expect(repo.canChangeEmail, isTrue);
    expect(repo.hasSecondPhone, isTrue);
  });

  test('a draft goes out in JIVA names; the email is not part of it', () async {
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
        'TELEPHONE': '0302000000',
      },
      'note': 'Moved',
    });
  });

  test(
    'a new photo is uploaded to its signed link, then sent as its key',
    () async {
      final (repo, adapter) = _repo({
        'POST me/photo/upload': (
          200,
          {
            'key': 'photos/p1/abc.jpg',
            'upload_url': 'https://r2.test/jiva-private/photos/p1/abc.jpg?X=1',
            'expires_in': 900,
          },
        ),
        'PUT /jiva-private/photos/p1/abc.jpg': (200, const {}),
        'POST me/changes': (201, _request('PENDING')),
      });
      await repo.submit(ProfileDraft(photo: Uint8List.fromList([1, 2, 3])));
      expect(adapter.bodies['POST me/photo/upload'], {
        'content_type': 'image/jpeg',
        'size_bytes': 3,
      });
      expect(adapter.bodies['PUT /jiva-private/photos/p1/abc.jpg'], [1, 2, 3]);
      // No Authorization header on the storage link.
      expect(
        adapter.extras['PUT /jiva-private/photos/p1/abc.jpg']![AuthInterceptor
            .signInStep],
        isTrue,
      );
      expect(adapter.bodies['POST me/changes'], {
        'changes': {'PHOTO': 'photos/p1/abc.jpg'},
        'note': '',
      });
    },
  );

  test(
    'the email changes by a code; removing the photo is immediate',
    () async {
      final (repo, adapter) = _repo({
        'POST me/email/code': (
          200,
          {'masked_destination': 'n•••@example.com', 'retry_after': 30},
        ),
        'POST me/email/confirm': (200, _profile()),
        'DELETE me/photo': (200, _profile()),
      });
      final sent = await repo.requestEmailCode('new@example.com');
      expect(sent.maskedDestination, 'n•••@example.com');
      final p = await repo.confirmEmailCode('new@example.com', '123456');
      expect(adapter.bodies['POST me/email/confirm'], {
        'email': 'new@example.com',
        'code': '123456',
      });
      expect(p.fullName, 'Ama Mensah');
      expect((await repo.removePhoto()).fullName, 'Ama Mensah');
    },
  );

  test('wrong and too many codes read as the app refusals', () async {
    final (repo, _) = _repo({
      'POST me/email/confirm': (
        422,
        {
          'detail': [
            {'field': 'code', 'code': 'invalid_code', 'message': 'No.'},
          ],
        },
      ),
      'POST me/email/code': (
        422,
        {
          'detail': [
            {'field': 'email', 'code': 'email_in_use', 'message': 'Taken.'},
          ],
        },
      ),
    });
    await expectLater(
      repo.confirmEmailCode('a@example.com', '1'),
      throwsA(
        isA<ProfileRejected>().having((e) => e.code, 'code', 'invalid_code'),
      ),
    );
    await expectLater(
      repo.requestEmailCode('a@example.com'),
      throwsA(
        isA<ProfileRejected>().having((e) => e.code, 'code', 'email_in_use'),
      ),
    );
    final (limited, _) = _repo({
      'POST me/email/confirm': (429, {'detail': 'Too many wrong codes.'}),
    });
    await expectLater(
      limited.confirmEmailCode('a@example.com', '1'),
      throwsA(
        isA<ProfileRejected>().having(
          (e) => e.code,
          'code',
          'too_many_attempts',
        ),
      ),
    );
  });

  test(
    'the card reads from me/card and a new code from me/card/new-code',
    () async {
      final card = {
        'full_name': 'Ama Mensah',
        'membership_number': 'JCF-M-00042',
        'centre': 'Accra',
        'is_member': true,
        'is_student': true,
        'student': {
          'level_number': 1,
          'level_title': 'Beginner',
          'lessons_done': 3,
          'lessons_total': 12,
        },
        'status': 'ACTIVE',
        'photo_url': null,
        'qr': 'signed-code',
        'updated_at': '2026-12-28T10:00:00Z',
      };
      final (repo, _) = _repo({
        'GET me/card': (200, card),
        'POST me/card/new-code': (200, {...card, 'qr': 'newer'}),
      });
      final c = await repo.card();
      expect(c.active, isTrue);
      expect(c.membershipNumber, 'JCF-M-00042');
      expect(c.student!.levelTitle, 'Beginner');
      expect(c.qr, 'signed-code');
      expect((await repo.reissueCard()).qr, 'newer');
    },
  );

  test('activity reads from me/activity with string ids', () async {
    const id = '019b5f10-0000-7000-8000-000000000001';
    final entry = {
      'id': 'learning:$id',
      'source': 'learning',
      'kind': 'learning',
      'occurred_at': '2026-12-27T18:02:11Z',
      'title': 'Lesson 1',
      'route': '/lessons/series/grounding',
      'hideable': true,
      'reference': '',
      'status': '',
      'amount': null,
      'currency': '',
      'learning_kind': 'lesson',
      'course_title': 'Grounding',
      'starts_at': null,
    };
    final (repo, adapter) = _repo({
      'GET me/activity': (
        200,
        {
          'results': [entry],
          'next_before': null,
        },
      ),
      'GET me/activity/learning/$id': (200, entry),
      'POST me/activity/learning/$id/hide': (204, const {}),
      'DELETE me/activity/learning/$id/hide': (204, const {}),
    });
    final page = await repo.activity();
    final item = page.items.single;
    expect(item.pk, id);
    expect(item.kind, ActivityKind.learning);
    expect(safeActivityRoute(item.route), '/lessons/series/grounding');
    expect((await repo.activityDetail('learning', id)).title, 'Lesson 1');
    await repo.hideActivity('learning', id);
    await repo.unhideActivity('learning', id);
    expect(
      adapter.bodies.keys,
      contains('DELETE me/activity/learning/$id/hide'),
    );
    expect(safeActivityRoute('/activities/$id'), '/activities/$id');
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
