import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/consultations/consultation_models.dart';

/// Consultations call the JIVA API (`me/consultations…`, no trailing
/// slashes): these check the paths, what is sent, and how answers and
/// refusals read.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, (int, Object)> routes;
  final calls = <String>[];
  final queries = <String, Map<String, dynamic>>{};
  final bodies = <String, Object?>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key =
        '${options.method} ${options.uri.path.replaceFirst('/v1/', '')}';
    calls.add(key);
    queries[key] = options.queryParameters;
    bodies[key] = options.data;
    final (status, body) = routes[key] ?? (404, {'detail': 'Not Found'});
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

const _id = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';
const _centre = '019b4e2a-0000-7a43-9f0e-2d5b8c7a1e31';

Map<String, dynamic> _consultation({String status = 'SCHEDULED'}) => {
  'id': _id,
  'mode': 'ONSITE',
  'status': status,
  'date': '2027-01-12',
  'starts_at': '2027-01-12T10:00:00Z',
  'confirmed': status == 'SCHEDULED',
  'centre': {
    'id': _centre,
    'name': 'Accra',
    'city': 'Accra',
    'weekdays': [6],
  },
  'topic': 'PATH',
  'cancelled_by': '',
  'cancel_reason': '',
  'join': null,
  'follow_up_of': null,
  'history': [
    {'kind': 'REQUESTED', 'actor': 'MEMBER', 'at': '2027-01-01T09:00:00Z'},
    {'kind': 'CONFIRMED', 'actor': 'OFFICE', 'at': '2027-01-02T09:00:00Z'},
  ],
};

(ConsultationsRepository, _FakeAdapter) _repo(Map<String, (int, Object)> r) {
  final adapter = _FakeAdapter(r);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (ConsultationsRepository(dio), adapter);
}

void main() {
  test('options, month and slots read JIVA shapes', () async {
    final (repo, adapter) = _repo({
      'GET me/consultations/options': (
        200,
        {
          'remote_available': true,
          'remote_weekdays': [1, 2],
          'centres': [
            {
              'id': _centre,
              'name': 'Accra',
              'city': 'Accra',
              'weekdays': [6],
            },
          ],
          'preferred_centre_id': _centre,
          'office_phone': '+233302000000',
        },
      ),
      'GET me/consultations/availability': (
        200,
        {
          'days': [
            {'date': '2027-01-12', 'state': 'FREE'},
            {'date': '2027-01-13', 'state': 'FULL'},
            {'date': '2027-01-14', 'state': 'CLOSED'},
          ],
        },
      ),
      'GET me/consultations/slots': (
        200,
        {
          'slots': [
            {'starts_at': '2027-01-12T10:00:00Z', 'taken': true},
          ],
        },
      ),
    });
    final o = await repo.options();
    expect(o.remoteWeekdays, [0, 1]);
    expect(o.preferredCentreId, _centre);

    final days = await repo.month(
      ConsultationMode.onsite,
      _centre,
      DateTime(2027),
      excluding: _id,
    );
    expect(days.map((d) => d.state), [
      DayState.free,
      DayState.full,
      DayState.closed,
    ]);
    expect(adapter.queries['GET me/consultations/availability'], {
      'mode': 'ONSITE',
      'centre': _centre,
      'month': '2027-01',
      'consultation': _id,
    });

    final slots = await repo.slots(
      ConsultationMode.remote,
      null,
      DateTime(2027, 1, 12),
    );
    expect(slots.single.taken, isTrue);
    expect(adapter.queries['GET me/consultations/slots'], {
      'mode': 'REMOTE',
      'date': '2027-01-12',
    });
    expect(adapter.calls.every((c) => !c.endsWith('/')), isTrue);
  });

  test('book sends JIVA names; answers read into the app model', () async {
    final (repo, adapter) = _repo({
      'POST me/consultations': (201, _consultation(status: 'REQUESTED')),
      'GET me/consultations/$_id': (200, _consultation()),
      'POST me/consultations/$_id/cancel': (
        200,
        {
          ..._consultation(status: 'CANCELLED'),
          'cancelled_by': 'MEMBER',
          'cancel_reason': 'CANT_MAKE',
        },
      ),
    });
    final booked = await repo.book(
      ConsultationDraft(
        mode: ConsultationMode.onsite,
        centre: const ConsultationCentre(id: _centre, name: 'Accra'),
        slot: DateTime.utc(2027, 1, 12, 10),
        topic: 'path',
        note: 'Hello',
        firstTime: true,
      ),
    );
    expect(booked.status, ConsultationStatus.requested);
    expect(adapter.bodies['POST me/consultations'], {
      'mode': 'ONSITE',
      'centre_id': _centre,
      'starts_at': '2027-01-12T10:00:00.000Z',
      'topic': 'PATH',
      'note': 'Hello',
      'first_time': true,
    });

    final c = await repo.detail(_id);
    expect(c.id, _id);
    expect(c.status, ConsultationStatus.confirmed);
    expect(c.topic, 'path');
    expect(c.centre!.weekdays, [5]);
    expect(c.history.map((h) => '${h.kind}/${h.actor}'), [
      'requested/member',
      'confirmed/office',
    ]);

    final gone = await repo.cancel(_id, reason: 'cant_make');
    expect(adapter.bodies['POST me/consultations/$_id/cancel'], {
      'reason': 'CANT_MAKE',
      'note': '',
    });
    expect((gone.cancelledBy, gone.cancelReason), ('member', 'cant_make'));
  });

  test('refusals carry their code; the join window its reason', () async {
    final (repo, _) = _repo({
      'POST me/consultations/$_id/reschedule': (
        409,
        {'code': 'slot_taken', 'detail': 'That time was just taken.'},
      ),
      'POST me/consultations/$_id/accept': (
        422,
        {
          'detail': [
            {'field': 'x', 'message': 'bad'},
          ],
        },
      ),
      'POST me/consultations/$_id/join': (
        403,
        {'code': 'not_allowed', 'reason': 'not_open_yet', 'office_phone': ''},
      ),
    });
    await expectLater(
      repo.reschedule(_id, DateTime.utc(2027, 1, 12, 10)),
      throwsA(
        isA<ConsultationRejected>().having((e) => e.code, 'code', 'slot_taken'),
      ),
    );
    await expectLater(
      repo.accept(_id),
      throwsA(
        isA<ConsultationRejected>().having((e) => e.code, 'code', 'rejected'),
      ),
    );
    await expectLater(
      repo.join(_id),
      throwsA(
        isA<ConsultationRejected>().having(
          (e) => e.code,
          'reason',
          'not_open_yet',
        ),
      ),
    );
    await expectLater(
      repo.detail('missing'),
      throwsA(isA<ConsultationNotFound>()),
    );
  });
}
