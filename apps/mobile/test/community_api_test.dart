import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/centres/centre_services.dart';
import 'package:jcf_mobile/features/groups/group_api.dart';
import 'package:jcf_mobile/features/groups/group_models.dart';
import 'package:jcf_mobile/features/guidance/guidance_api.dart';
import 'package:jcf_mobile/features/guidance/guidance_models.dart';
import 'package:jcf_mobile/features/testimonies/testimony_api.dart';
import 'package:jcf_mobile/features/testimonies/testimony_models.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_api.dart';
import 'package:jcf_mobile/features/volunteer/volunteer_models.dart';

/// Groups, guidance, testimonies, volunteering and following a centre read
/// the JIVA API: the paths and methods called, what is sent, and how JIVA's
/// answers (upper-case values, string ids, 422 codes) become the app's.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" → (status, body).
  final Map<String, (int, Object)> routes;
  final calls = <String>[];
  final bodies = <String, Object?>{};
  final queries = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
    bodies[key] = options.data;
    queries[key] = options.queryParameters;
    final (status, body) = routes[key] ?? (404, const {'detail': 'Not found.'});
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

(Dio, _FakeAdapter) _dio(Map<String, (int, Object)> routes) {
  final adapter = _FakeAdapter(routes);
  return (
    Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
      ..httpClientAdapter = adapter,
    adapter,
  );
}

Map<String, Object> _refusal(String code) => {
  'detail': [
    {'field': null, 'message': 'Refused: $code', 'code': code},
  ],
};

const _g = '019b5a10-2f3e-7c41-8a9d-4e6f1b2c3d4e';

Map<String, dynamic> _group({String status = 'APPROVED'}) => {
  'id': _g,
  'name': 'Awareness Study Circle',
  'description': 'Reads one teaching each week.',
  'kind': 'MUSIC',
  'image': null,
  'centre': {'id': '019b-c1', 'name': 'Accra Centre'},
  'is_online': false,
  'location': 'Library room',
  'meeting_weekday': 3,
  'meeting_start': '17:30',
  'meeting_end': '18:30',
  'meeting_note': '',
  'next_meeting': '2026-12-09T17:30:00Z',
  'next_meeting_end': '2026-12-09T18:30:00Z',
  'leader_name': 'Sister Ama',
  'capacity': 20,
  'member_count': 16,
  'places_left': 4,
  'is_full': false,
  'my_status': status,
  'my_request': {
    'status': status,
    'message': 'Hello',
    'requested_at': '2026-12-01T10:00:00Z',
    'decided_at': '2026-12-02T10:00:00Z',
    'decision_note': '',
  },
  'watching': false,
  'member_since': '2026-12-02T10:00:00Z',
  'whatsapp_link': 'https://chat.whatsapp.com/x',
  'latest_note': {
    'body': 'Bring your notebook.',
    'author_name': 'Sister Ama',
    'created_at': '2026-12-05T10:00:00Z',
  },
  'similar': [],
};

void main() {
  group('groups', () {
    test('a JIVA group reads into the app’s group', () {
      final g = groupFromJiva(_group());
      expect((g.id, g.centreId, g.centreName), (_g, '019b-c1', 'Accra Centre'));
      expect(g.kind, GroupKind.music);
      expect(g.status, GroupStatus.approved);
      expect(g.isMember, isTrue);
      expect(g.request!.status, GroupStatus.approved);
      expect(g.latestNote!.body, 'Bring your notebook.');
      expect(g.whatsappLink, 'https://chat.whatsapp.com/x');
      final guest = groupFromJiva({
        ..._group(),
        'my_status': null,
        'my_request': null,
        'whatsapp_link': null,
        'latest_note': null,
        'centre': null,
      });
      expect(guest.status, GroupStatus.none);
      expect(
        (guest.request, guest.whatsappLink, guest.centreId),
        (null, '', null),
      );
    });

    test('paths and methods', () async {
      final (dio, http) = _dio({
        'GET groups': (200, [_group()]),
        'GET groups/mine': (
          200,
          {
            'groups': [_group()],
            'requests': [_group(status: 'PENDING')],
          },
        ),
        'GET groups/$_g': (200, _group()),
        'POST groups/$_g/join': (201, _group(status: 'PENDING')),
        'DELETE groups/$_g/join': (200, _group(status: 'DECLINED')),
        'POST groups/$_g/leave': (200, _group()),
        'PUT groups/$_g/watch': (200, {..._group(), 'watching': true}),
        'DELETE groups/$_g/watch': (200, _group()),
        'GET groups/$_g/members': (
          200,
          [
            {
              'first_name': 'Ama',
              'hidden': false,
              'centre': 'Accra',
              'is_you': true,
            },
            {
              'first_name': '',
              'hidden': true,
              'centre': 'Tema',
              'is_you': false,
            },
          ],
        ),
      });
      final repo = GroupsRepository(dio);
      expect((await repo.list()).single.id, _g);
      final mine = await repo.mine();
      expect(mine.groups.single.isMember, isTrue);
      expect(mine.waiting, 1);
      expect((await repo.detail(_g)).name, 'Awareness Study Circle');
      final joined = await repo.join(_g, message: '  Hi  ');
      expect(joined.status, GroupStatus.pending);
      expect(http.bodies['POST groups/$_g/join'], {'message': 'Hi'});
      await repo.withdraw(_g);
      await repo.leave(_g);
      expect((await repo.watch(_g, on: true)).watching, isTrue);
      await repo.watch(_g, on: false);
      final members = await repo.members(_g);
      expect(members.map((m) => (m.firstName, m.isYou)), [
        ('Ama', true),
        ('', false),
      ]);
      expect(http.calls, [
        'GET groups',
        'GET groups/mine',
        'GET groups/$_g',
        'POST groups/$_g/join',
        'DELETE groups/$_g/join',
        'POST groups/$_g/leave',
        'PUT groups/$_g/watch',
        'DELETE groups/$_g/watch',
        'GET groups/$_g/members',
      ]);
    });

    test('a refusal carries JIVA’s code; not found and not a member', () {
      final (dio, _) = _dio({'POST groups/$_g/join': (422, _refusal('full'))});
      final repo = GroupsRepository(dio);
      expect(
        () => repo.join(_g),
        throwsA(
          isA<GroupRejected>()
              .having((e) => e.code, 'code', 'full')
              .having((e) => e.message, 'message', 'Refused: full'),
        ),
      );
      expect(() => repo.detail('x'), throwsA(isA<GroupNotFound>()));
      expect(() => repo.members(_g), throwsA(isA<GroupNotFound>()));
    });
  });

  group('guidance', () {
    const id = '019b6000-0000-7000-8000-000000000001';
    Map<String, dynamic> thread() => {
      'id': id,
      'reference': 'G-2026-0001',
      'kind': 'PRAYER',
      'category': 'Grief & loss',
      'category_id': '019b-c3',
      'title': 'For my mother',
      'status': 'ANSWERED',
      'created_at': '2026-12-03T21:40:00Z',
      'updated_at': '2026-12-14T08:00:00Z',
      'answered_at': '2026-12-14T08:00:00Z',
      'unread_replies': 1,
      'last_reply_at': '2026-12-14T08:00:00Z',
      'with_master_at': '2026-12-04T08:00:00Z',
      'closed_at': null,
      'closed_by': 'MEMBER',
      'helpful': null,
      'follow_up_of': null,
      'follow_ups': [
        {
          'id': '019b-f',
          'reference': 'G-2026-0009',
          'title': 'Later',
          'status': 'SENT',
        },
      ],
      'messages': [
        {
          'id': '019b-m1',
          'author': 'MEMBER',
          'body': 'Please hold her in prayer.',
          'created_at': '2026-12-03T21:40:00Z',
          'read': true,
          'suggested_teaching': null,
        },
        {
          'id': '019b-m2',
          'author': 'MASTER',
          'body': 'She is held.',
          'created_at': '2026-12-14T08:00:00Z',
          'read': false,
          'suggested_teaching': {
            'slug': 'three-breaths',
            'title': 'Three Breaths',
            'duration_minutes': 12,
          },
        },
      ],
      'can_add': false,
      'can_withdraw': false,
      'can_close': true,
      'can_follow_up': true,
      'reply_days': 10,
    };

    test('a JIVA thread reads into the app’s request', () {
      final r = guidanceRequestFromJiva(thread());
      expect((r.id, r.categoryId), (id, '019b-c3'));
      expect(r.kind, GuidanceKind.prayer);
      expect(r.status, GuidanceStatus.answered);
      expect(r.closedBy, 'member');
      expect(r.letter!.id, '019b-m1');
      expect(r.replies.single.teaching!.slug, 'three-breaths');
      expect(r.followUps.single.status, GuidanceStatus.sent);
      expect(r.replyDays, 10);
      final options = guidanceOptionsFromJiva({
        'kinds': ['GUIDANCE', 'PRAYER'],
        'categories': [
          {'id': '019b-c3', 'name': 'Grief & loss', 'description': ''},
        ],
        'title_max_length': 120,
        'body_max_length': 3000,
        'reply_days': 14,
        'attachments_enabled': false,
      });
      expect(options.categories.single.id, '019b-c3');
      expect(options.replyDays, 14);
    });

    test('paths and methods', () async {
      final (dio, http) = _dio({
        'GET guidance/options': (200, {'categories': [], 'reply_days': 14}),
        'GET guidance': (
          200,
          {
            'counts': {'open': 2, 'answered': 1, 'closed': 0},
            'results': [thread()],
          },
        ),
        'POST guidance': (201, thread()),
        'GET guidance/$id': (200, thread()),
        'POST guidance/$id/read': (200, {'marked': 1}),
        'POST guidance/$id/messages': (201, thread()),
        'POST guidance/$id/withdraw': (200, thread()),
        'POST guidance/$id/close': (200, thread()),
        'POST guidance/$id/helpful': (200, thread()),
      });
      final repo = GuidanceRepository(dio);
      await repo.options();
      final page = await repo.list(filter: GuidanceFilter.open);
      expect(page.openCount, 2);
      expect(http.queries['GET guidance'], {'status': 'open'});
      await repo.send(
        const GuidanceDraft(
          kind: GuidanceKind.prayer,
          categoryId: '019b-c3',
          title: ' For my mother ',
          body: 'Please.',
          followUpOf: '019b-f',
        ),
      );
      expect(http.bodies['POST guidance'], {
        'kind': 'PRAYER',
        'category_id': '019b-c3',
        'title': 'For my mother',
        'body': 'Please.',
        'follow_up_of': '019b-f',
      });
      await repo.detail(id);
      await repo.markRead(id);
      await repo.add(id, ' More ');
      expect(http.bodies['POST guidance/$id/messages'], {'body': 'More'});
      await repo.withdraw(id);
      await repo.close(id, helpful: true);
      await repo.setHelpful(id, false);
      expect(http.bodies['POST guidance/$id/helpful'], {'helpful': false});
      expect(http.calls.every((c) => !c.endsWith('/')), isTrue);
    });

    test('a refusal carries JIVA’s code; a plain detail is kept', () {
      final (dio, _) = _dio({
        'POST guidance': (422, _refusal('too_many')),
        'POST guidance/$id/withdraw': (409, {'detail': 'Already answered.'}),
      });
      final repo = GuidanceRepository(dio);
      expect(
        () => repo.send(const GuidanceDraft(title: 'T', body: 'B')),
        throwsA(
          isA<GuidanceRejected>().having((e) => e.code, 'code', 'too_many'),
        ),
      );
      expect(
        () => repo.withdraw(id),
        throwsA(
          isA<GuidanceRejected>()
              .having((e) => e.code, 'code', 'rejected')
              .having((e) => e.message, 'message', 'Already answered.'),
        ),
      );
      expect(() => repo.detail('other'), throwsA(isA<GuidanceNotFound>()));
    });
  });

  group('testimonies', () {
    const id = '019b7000-0000-7000-8000-000000000001';
    Map<String, dynamic> mine() => {
      'id': id,
      'title': 'Peace came back',
      'body': 'A long story of peace.',
      'theme': 'GRATITUDE',
      'author_name': 'Ama O.',
      'anonymous': false,
      'centre': 'Accra Centre',
      'published_at': null,
      'health_note': true,
      'status': 'CHANGES_SUGGESTED',
      'name_display': 'SHORT',
      'website_consent': true,
      'submitted_at': '2026-12-01T10:00:00Z',
      'suggested_body': 'Shorter.',
      'editor_note': 'Shortened.',
      'decline_reason': '',
      'can_withdraw': true,
    };

    test('JIVA testimonies read into the app’s', () {
      final x = testimonyFromJiva(mine());
      expect(x.id, id);
      expect(x.theme, TestimonyTheme.gratitude);
      expect(x.status, TestimonyStatus.changesSuggested);
      expect(x.nameDisplay, NameDisplay.short);
      expect(x.suggestedBody, 'Shorter.');
      final public = testimonyFromJiva({
        'id': id,
        'title': 'T',
        'body': 'B',
        'theme': 'PEACE',
        'author_name': null,
        'anonymous': true,
        'centre': '',
        'published_at': '2026-12-02T10:00:00Z',
        'health_note': false,
      });
      expect(public.anonymous, isTrue);
      expect(public.status, TestimonyStatus.published);
    });

    test('paths and methods', () async {
      final (dio, http) = _dio({
        'GET testimonies': (
          200,
          {
            'results': [mine()],
            'next_page': null,
          },
        ),
        'GET testimonies/$id': (200, mine()),
        'POST testimonies': (201, mine()),
        'GET testimonies/mine': (200, [mine()]),
        'GET testimonies/mine/$id': (200, mine()),
        'POST testimonies/mine/$id/approve-edit': (200, mine()),
        'POST testimonies/mine/$id/keep-original': (200, mine()),
        'POST testimonies/mine/$id/withdraw': (200, mine()),
      });
      final repo = TestimoniesRepository(dio);
      await repo.feed(theme: TestimonyTheme.peace);
      expect(http.queries['GET testimonies'], {'theme': 'PEACE'});
      await repo.detail(id);
      await repo.submit(
        const TestimonyDraft(
          title: 'T',
          body: 'B',
          theme: TestimonyTheme.family,
          nameDisplay: NameDisplay.anonymous,
          websiteConsent: true,
        ),
      );
      expect(http.bodies['POST testimonies'], {
        'title': 'T',
        'body': 'B',
        'theme': 'FAMILY',
        'name_display': 'ANONYMOUS',
        'website_consent': true,
        'consent': true,
      });
      expect((await repo.mine()).single.id, id);
      await repo.myOne(id);
      await repo.approveEdit(id);
      await repo.keepOriginal(id);
      await repo.withdraw(id);
      expect(http.calls.last, 'POST testimonies/mine/$id/withdraw');
    });

    test('a refusal carries JIVA’s code', () {
      final (dio, _) = _dio({'POST testimonies': (422, _refusal('bad_body'))});
      final repo = TestimoniesRepository(dio);
      expect(
        () => repo.submit(const TestimonyDraft(title: 'T', body: 'B')),
        throwsA(
          isA<TestimonyRejected>().having((e) => e.code, 'code', 'bad_body'),
        ),
      );
      expect(() => repo.detail('gone'), throwsA(isA<TestimonyNotFound>()));
    });
  });

  group('volunteering', () {
    const o = '019b8000-0000-7000-8000-00000000000a';
    const s = '019b8000-0000-7000-8000-00000000000b';
    const su = '019b8000-0000-7000-8000-00000000000c';
    Map<String, dynamic> shiftJson() => {
      'id': s,
      'starts_at': '2026-12-05T07:00:00Z',
      'ends_at': '2026-12-05T12:00:00Z',
      'capacity': 8,
      'places_left': 3,
      'is_full': false,
      'note': '',
      'meeting_point': 'Gate',
      'transport_note': 'Bus at 6',
      'my_signup': {'id': su, 'status': 'CONFIRMED'},
    };
    Map<String, dynamic> opportunity() => {
      'id': o,
      'title': 'Farm days',
      'description': 'Plant.',
      'category': 'RETREAT',
      'location': 'Aburi',
      'commitment': 'Half a day',
      'image': null,
      'centre': {'id': '019b-c1', 'name': 'Accra Centre'},
      'needs_approval': true,
      'min_age': 14,
      'bring': ['Hat'],
      'coordinator_name': 'Esi',
      'coordinator_role': 'Coordinator',
      'open_shifts': 2,
      'places_needed': 5,
      'next_shift_at': '2026-12-05T07:00:00Z',
      'offers_transport': true,
      'shifts': [shiftJson()],
    };
    Map<String, dynamic> signup() => {
      'id': su,
      'status': 'CONFIRMED',
      'needs_transport': true,
      'created_at': '2026-12-01T10:00:00Z',
      'shift': shiftJson(),
      'opportunity': {
        'id': o,
        'title': 'Farm days',
        'category': 'RETREAT',
        'location': 'Aburi',
        'needs_approval': true,
        'bring': ['Hat'],
        'coordinator_name': 'Esi',
        'coordinator_role': 'Coordinator',
        'coordinator_phone': '+233244000000',
      },
      'upcoming': true,
      'can_cancel': true,
      'hours': null,
    };
    Map<String, dynamic> hours() => {
      'id': '019b-h',
      'title': 'Welcome team',
      'date': '2026-11-29',
      'hours': '2.5',
      'source': 'SHIFT',
      'status': 'CONFIRMED',
      'note': '',
      'area': 'Accra Centre',
    };

    test('JIVA volunteering reads into the app’s', () {
      final x = volOpportunityFromJiva(opportunity());
      expect(
        (x.id, x.category, x.centreName),
        (o, VolCategory.retreat, 'Accra Centre'),
      );
      expect(x.shifts.single.mySignupId, su);
      expect(x.shifts.single.myStatus, SignupStatus.confirmed);
      final y = volSignupFromJiva(signup());
      expect(y.opportunity.coordinatorPhone, '+233244000000');
      expect(y.hours, isNull);
      final h = hoursEntryFromJiva(hours());
      expect(
        (h.hours, h.source, h.status),
        (2.5, HoursSource.shift, HoursStatus.confirmed),
      );
      final home = volHomeFromJiva({
        'year': 2026,
        'year_hours': '12.5',
        'next_shift': signup(),
        'soon': [opportunity()],
      });
      expect((home.yearHours, home.nextShift!.id), (12.5, su));
    });

    test('paths and methods', () async {
      final (dio, http) = _dio({
        'GET volunteer': (
          200,
          {'year': 2026, 'year_hours': '0', 'next_shift': null, 'soon': []},
        ),
        'GET volunteer/opportunities': (200, [opportunity()]),
        'GET volunteer/opportunities/$o': (200, opportunity()),
        'POST volunteer/opportunities/$o/signup': (201, [signup()]),
        'GET volunteer/shifts': (200, [signup()]),
        'GET volunteer/shifts/$su': (200, signup()),
        'POST volunteer/shifts/$su/cancel': (
          200,
          {...signup(), 'status': 'CANCELLED'},
        ),
        'GET volunteer/hours': (
          200,
          {
            'year': 2026,
            'years': [2026, 2025],
            'results': [hours()],
          },
        ),
        'POST volunteer/hours': (201, hours()),
      });
      final repo = VolunteerRepository(dio);
      await repo.home();
      await repo.opportunities(category: VolCategory.farm);
      expect(http.queries['GET volunteer/opportunities'], {'category': 'FARM'});
      await repo.opportunity(o);
      final made = await repo.signUp(o, [s], needsTransport: true);
      expect(made.single.id, su);
      expect(http.bodies['POST volunteer/opportunities/$o/signup'], {
        'shift_ids': [s],
        'needs_transport': true,
      });
      await repo.shifts(when: ShiftsWhen.upcoming);
      expect(http.queries['GET volunteer/shifts'], {'when': 'upcoming'});
      await repo.shift(su);
      expect((await repo.cancel(su)).status, SignupStatus.cancelled);
      final year = await repo.hours(year: 2026);
      expect(year.years, [2026, 2025]);
      await repo.logHours(
        title: ' Welcome ',
        date: DateTime(2026, 11, 29),
        hours: 2.5,
      );
      expect(http.bodies['POST volunteer/hours'], {
        'title': 'Welcome',
        'date': '2026-11-29',
        'hours': '2.5',
        'note': '',
      });
      expect(http.calls.every((c) => !c.endsWith('/')), isTrue);
    });

    test('a refusal carries JIVA’s code', () {
      final (dio, _) = _dio({
        'POST volunteer/opportunities/$o/signup': (422, _refusal('too_young')),
        'POST volunteer/shifts/$su/cancel': (422, _refusal('started')),
      });
      final repo = VolunteerRepository(dio);
      expect(
        () => repo.signUp(o, [s]),
        throwsA(
          isA<VolunteerRejected>().having((e) => e.code, 'code', 'too_young'),
        ),
      );
      expect(
        () => repo.cancel(su),
        throwsA(
          isA<VolunteerRejected>().having((e) => e.code, 'code', 'started'),
        ),
      );
      expect(() => repo.shift('x'), throwsA(isA<VolunteerNotFound>()));
    });
  });

  group('following a centre', () {
    test('PUT follows, DELETE stops, at JIVA’s path', () async {
      const c = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';
      final (dio, http) = _dio({
        'PUT centres/$c/follow': (200, {'is_following': true}),
        'DELETE centres/$c/follow': (200, {'is_following': false}),
      });
      final repo = CentreRepository(dio);
      expect(await repo.setFollowing(c, true), isTrue);
      expect(await repo.setFollowing(c, false), isFalse);
      expect(http.calls, ['PUT centres/$c/follow', 'DELETE centres/$c/follow']);
    });
  });
}
