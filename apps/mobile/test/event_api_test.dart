import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/activities/activities_repository.dart';
import 'package:jcf_mobile/features/activities/activity_models.dart';
import 'package:jcf_mobile/features/activities/event_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Events read the JIVA API (`events…`): these check the paths called and
/// how JIVA's events become the app's activities.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  /// "METHOD path" (without /v1/) → JSON body, or an int status.
  final Map<String, Object> routes;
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
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('{}', 404);
    if (body is int) return ResponseBody.fromString('{}', body);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(ActivitiesRepository, _FakeAdapter) _repo(Map<String, Object> routes) {
  final adapter = _FakeAdapter(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
    ..httpClientAdapter = adapter;
  return (ActivitiesRepository(dio), adapter);
}

const _id = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e30';

Map<String, dynamic> _event({
  String id = _id,
  String slug = 'retreat',
  String title = 'Annual Retreat',
  String format = 'IN_PERSON',
  DateTime? startsAt,
  DateTime? endsAt,
  int? capacity,
  int? spotsLeft,
  String? myRsvp,
  String status = 'PUBLISHED',
  String? registrationUrl,
  Map<String, dynamic>? centre,
  String location = 'Accra',
  Map<String, dynamic>? join,
}) {
  final starts = startsAt ?? DateTime.utc(2027, 1, 8, 10);
  return {
    'id': id,
    'slug': slug,
    'title': title,
    'summary': 'Three days of practice.',
    'cover_image': null,
    'starts_at': starts.toIso8601String(),
    'ends_at': endsAt?.toIso8601String(),
    'location': location,
    'address': '',
    'centre': centre,
    'capacity': capacity,
    'going_count': 0,
    'spots_left': spotsLeft,
    'registration_url': registrationUrl,
    'status': status,
    'my_rsvp': myRsvp,
    'format': format,
    'online_join':
        join ??
        {
          'available': false,
          'url': null,
          'reason': format == 'IN_PERSON' ? 'NOT_ONLINE' : 'SIGN_IN',
        },
  };
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('an event as an activity', () {
    test('its id, times, place and format', () {
      final a = activityFromEvent(
        _event(
          centre: {'slug': 'accra', 'name': 'Accra Centre'},
          location: 'Osu hall',
        ),
      );
      expect(a.id, _id);
      expect(a.destination.eventId, _id);
      expect(a.format, ActivityFormat.inPerson);
      expect(a.category, EventCategory.centre);
      expect(a.locationLine, 'Osu hall · Accra Centre');
      // No end time: an hour long.
      expect(a.endsAt.difference(a.startsAt), const Duration(hours: 1));
      // The centre opens by its slug (JIVA finds centres by id or slug).
      expect(a.centre?.id, 'accra');
      expect(a.centre?.name, 'Accra Centre');
    });

    test('online: live while it runs, starting soon just before', () {
      final start = DateTime.utc(2027, 1, 8, 10);
      final online = _event(format: 'ONLINE', startsAt: start);
      expect(activityFromEvent(online).category, EventCategory.online);
      expect(
        activityFromEvent(
          online,
          now: start.add(const Duration(minutes: 20)),
        ).isLiveNow,
        isTrue,
      );
      final soon = activityFromEvent(
        online,
        now: start.subtract(const Duration(minutes: 10)),
      );
      expect((soon.isLiveNow, soon.startingSoon), (false, true));
    });

    test('the join link and why it is withheld', () {
      final open = activityFromEvent(
        _event(
          format: 'HYBRID',
          join: {
            'available': true,
            'url': 'https://meet.example/x',
            'reason': '',
          },
        ),
      );
      expect(open.onlineJoin.available, isTrue);
      expect(open.onlineJoin.url, 'https://meet.example/x');
      final answerFirst = activityFromEvent(
        _event(
          format: 'HYBRID',
          join: {'available': false, 'url': null, 'reason': 'RSVP'},
        ),
      );
      expect(answerFirst.onlineJoin.reason, 'register');
    });

    test('places: open, full, mine, cancelled and an outside page', () {
      RegistrationState state(Map<String, dynamic> e) =>
          registrationFromEvent(e).state;
      expect(state(_event()), RegistrationState.open);
      expect(state(_event(capacity: 5, spotsLeft: 0)), RegistrationState.full);
      final mine = registrationFromEvent(
        _event(capacity: 5, spotsLeft: 0, myRsvp: 'GOING'),
      );
      expect(
        (mine.state, mine.mine),
        (RegistrationState.open, MyRegistration.registered),
      );
      expect(state(_event(status: 'CANCELLED')), RegistrationState.cancelled);
      final outside = registrationFromEvent(
        _event(registrationUrl: 'https://tickets.example'),
      );
      expect(outside.state, RegistrationState.external);
      expect(outside.externalUrl, 'https://tickets.example');
    });

    test('chips JIVA cannot answer show nothing', () {
      final a = activityFromEvent(_event());
      expect(matchesQuery(a, const ActivityQuery()), isTrue);
      expect(
        matchesQuery(a, const ActivityQuery(primary: PrimaryFilter.inPerson)),
        isTrue,
      );
      expect(
        matchesQuery(a, const ActivityQuery(primary: PrimaryFilter.online)),
        isFalse,
      );
      expect(
        matchesQuery(a, const ActivityQuery(primary: PrimaryFilter.myCentre)),
        isFalse,
      );
      expect(matchesQuery(a, const ActivityQuery(search: 'retreat')), isTrue);
      expect(matchesQuery(a, const ActivityQuery(search: 'choir')), isFalse);
    });
  });

  group('requests', () {
    test('the list reads events, filtered here, and is cached', () async {
      final (repo, http) = _repo({
        'GET events': [
          _event(),
          _event(id: 'b', slug: 'talk', title: 'Talk', format: 'ONLINE'),
        ],
      });
      final online = await repo.browse(
        query: const ActivityQuery(primary: PrimaryFilter.online),
      );
      expect([for (final a in online.results) a.title], ['Talk']);
      expect(http.queries['GET events']?['limit'], '100');

      await repo.browse();
      final cached = await repo.cachedFirstPage();
      expect(cached!.page.results.map((a) => a.id), [_id, 'b']);
    });

    test('a calendar month asks for its days and counts them', () async {
      final (repo, http) = _repo({
        'GET events': [
          _event(startsAt: DateTime(2027, 1, 8, 10)),
          _event(id: 'b', startsAt: DateTime(2027, 1, 8, 18), format: 'ONLINE'),
        ],
      });
      final days = await repo.calendar(month: DateTime(2027, 1));
      expect(http.queries['GET events']?['from'], '2027-01-01');
      expect(http.queries['GET events']?['to'], '2027-01-31');
      expect(days.single.count, 2);
      expect(days.single.hasLive, isTrue);
      expect(days.single.present, [EventCategory.centre, EventCategory.online]);
    });

    test('an event opens by id; answering it reads the seat back', () async {
      final (repo, http) = _repo({
        'GET events/$_id': _event(capacity: 10, spotsLeft: 9, myRsvp: 'GOING'),
        'PUT events/$_id/rsvp': {'status': 'GOING', 'going_count': 1},
      });
      expect((await repo.detail(_id)).title, 'Annual Retreat');
      final info = await repo.register(_id);
      expect(http.bodies['PUT events/$_id/rsvp'], {'status': 'GOING'});
      expect((info.mine, info.seatsLeft), (MyRegistration.registered, 9));

      await repo.register(_id, cancel: true);
      expect(http.bodies['PUT events/$_id/rsvp'], {'status': 'NOT_GOING'});
    });

    test('an event is saved and reminded on JIVA', () async {
      final (repo, _) = _repo({
        'PUT saved/event/$_id': {'kind': 'event', 'id': _id, 'saved': true},
        'DELETE saved/event/$_id': {'kind': 'event', 'id': _id, 'saved': false},
        'GET events/$_id/mine': {'saved': true, 'reminder': false},
        'PUT events/$_id/reminder': {'saved': true, 'reminder': true},
        'DELETE events/$_id/reminder': {'saved': true, 'reminder': false},
      });
      expect(ActivitiesRepository.canSave, isTrue);
      expect(await repo.setSaved(_id, saved: true), isTrue);
      expect(await repo.setSaved(_id, saved: false), isFalse);
      expect(await repo.savedState(_id), isTrue);
      expect(await repo.setReminder(_id, on: true), isTrue);
      expect(await repo.setReminder(_id, on: false), isFalse);
    });
  });
}
