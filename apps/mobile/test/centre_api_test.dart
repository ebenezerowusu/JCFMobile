import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_mobile/features/activities/activities_repository.dart';
import 'package:jcf_mobile/features/activities/event_api.dart';
import 'package:jcf_mobile/features/centres/centre_api.dart';
import 'package:jcf_mobile/features/centres/centre_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centres read the JIVA API (`centres…`); old numeric ids still go to the
/// old API. These check the paths called and how JIVA's centres read.

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.routes);

  final Map<String, Object> routes;
  final calls = <String>[];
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
    queries[key] = options.queryParameters;
    final body = routes[key];
    if (body == null) return ResponseBody.fromString('{}', 404);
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

Dio _dio(_FakeAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.test/v1/'))
      ..httpClientAdapter = adapter;

const _id = '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e31';

Map<String, dynamic> _centre({
  String id = _id,
  String? whatsapp,
  bool hasGroupLinks = true,
  List<Map<String, dynamic>> times = const [],
}) => {
  'id': id,
  'slug': 'accra',
  'name': 'Accra Centre',
  'city': 'Accra',
  'country': 'Ghana',
  'address': '1 Ring Road',
  'latitude': '5.6037000',
  'longitude': -0.187,
  'distance_km': 2.5,
  'leader': {'name': 'Ama', 'title': 'Leader'},
  'service_times': times,
  'upcoming_events_count': 3,
  'has_group_links': hasGroupLinks,
  'whatsapp_link': whatsapp,
  'telegram_link': null,
  'is_my_centre': true,
  'is_following': false,
};

void main() {
  final now = DateTime(2026, 12, 27, 10);

  test('numbers are old-API ids; UUIDs and slugs are JIVA', () {
    expect(isLegacyCentreId('12'), isTrue);
    expect(isLegacyCentreId(_id), isFalse);
    expect(isLegacyCentreId('accra'), isFalse);
  });

  test('a JIVA centre reads into the app centre', () {
    final c = centreFromJiva(_centre(), now: now);
    expect(c.id, _id);
    expect(c.latitude, closeTo(5.6037, 1e-6));
    expect(c.longitude, closeTo(-0.187, 1e-6));
    expect(c.distanceKm, 2.5);
    expect(c.leaderName, 'Ama');
    expect(c.isMyCentre, isTrue);
    expect(c.upcomingEventsCount, 3);
  });

  test('a guest is told about groups without the links', () {
    expect(centreFromJiva(_centre(), now: now).hasGroupLinks, isTrue);
    final member = centreFromJiva(
      _centre(whatsapp: 'https://chat.whatsapp.com/x'),
      now: now,
    );
    expect(member.hasGroupLinks, isFalse);
    expect(member.whatsappLink, 'https://chat.whatsapp.com/x');
  });

  test('the next sitting is the soonest, and one running is on now', () {
    final c = centreFromJiva(
      _centre(
        times: [
          {
            'title': 'Sunday sitting',
            'weekday': 7,
            'time': '09:30',
            'duration_minutes': 90,
            'next_starts_at': DateTime(2026, 12, 27, 9, 30).toIso8601String(),
          },
          {
            'title': 'Wednesday sitting',
            'weekday': 3,
            'time': '18:00',
            'duration_minutes': 60,
            'next_starts_at': DateTime(2026, 12, 30, 18).toIso8601String(),
          },
        ],
      ),
      now: now,
    );
    expect(c.serviceTimes, hasLength(2));
    expect(c.serviceTimes.first.onNow, isTrue);
    expect(c.serviceTimes.last.onNow, isFalse);
    expect(c.nextSitting?.title, 'Sunday sitting');
  });

  test('the finder list offers countries and cities', () {
    final list = centreListFromJiva([_centre(), _centre(id: 'b')], now: now);
    expect(list.countries, ['Ghana']);
    expect(list.cities.single.count, 2);
  });

  test('the repository reads JIVA by id, old ids from the old API', () async {
    final adapter = _FakeAdapter({
      'GET centres': [_centre()],
      'GET centres/$_id': _centre(),
      'GET centres/7/': {'id': 7, 'name': 'Old Centre'},
      'PUT centres/$_id/follow': {'is_following': true},
      'POST centres/7/follow/': {'is_following': true},
    });
    final repo = CentreRepository(_dio(adapter));
    expect((await repo.centres()).centres.single.id, _id);
    expect((await repo.centre(_id)).name, 'Accra Centre');
    expect((await repo.centre('7')).name, 'Old Centre');
    await repo.setFollowing(_id, true);
    await repo.setFollowing('7', true);
    expect(adapter.calls, contains('PUT centres/$_id/follow'));
    expect(adapter.calls, contains('POST centres/7/follow/'));
  });

  test('a JIVA centre\'s events are its events by slug', () async {
    SharedPreferences.setMockInitialValues({});
    final adapter = _FakeAdapter({
      'GET centres/$_id': _centre(),
      'GET events': [
        {
          'id': '019b4e2a-6c1d-7a43-9f0e-2d5b8c7a1e40',
          'slug': 'clean-up',
          'title': 'Clean-up',
          'format': 'IN_PERSON',
          'starts_at': DateTime(2026, 12, 30, 8).toUtc().toIso8601String(),
          'status': 'PUBLISHED',
          'centre': {'slug': 'accra', 'name': 'Accra Centre'},
        },
      ],
    });
    final page = await ActivitiesRepository(_dio(adapter)).centreEvents(_id);
    expect(adapter.queries['GET events']?['centre'], 'accra');
    expect(page.centre.name, 'Accra Centre');
    expect(page.isMyCentre, isTrue);
    expect(page.weekly, isEmpty);
    expect(page.upcoming.single.title, 'Clean-up');
    // The event links back to its centre by slug.
    expect(page.upcoming.single.centre?.id, 'accra');
    expect(
      activityFromEvent(const {
        'id': 'x',
        'starts_at': '2026-12-30T08:00:00Z',
      }).centre,
      isNull,
    );
  });
}
