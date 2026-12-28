import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import '../centres/centre_api.dart';
import 'activity_models.dart';
import 'event_api.dart';

/// The first page of the unfiltered list, kept on disk so the schedule is
/// readable on a cold start with no network. Only page one is cached:
/// further pages are cheap to refetch and a stale cursor is worse than none.
const _cacheKey = 'activities.upcoming.events.v2';
const _cacheStampKey = 'activities.upcoming.events.stamp.v2';

/// How long a cached page may be shown before it is labelled as stale.
const cacheFreshness = Duration(hours: 6);

class CachedActivityPage {
  const CachedActivityPage(this.page, this.cachedAt);

  final ActivityPage page;
  final DateTime cachedAt;

  bool get isStale => DateTime.now().difference(cachedAt) > cacheFreshness;
}

class ActivitiesRepository {
  ActivitiesRepository(this._dio);

  final Dio _dio;

  /// How many events one list or calendar month asks for.
  static const pageSize = 100;

  /// Upcoming events from JIVA (`GET events`), narrowed here by the chips
  /// and search JIVA does not filter by. One page: JIVA lists up to
  /// [pageSize] upcoming events, which is the whole schedule.
  Future<ActivityPage> browse({
    ActivityQuery query = const ActivityQuery(),
    String? cursor,
    int limit = pageSize,
  }) async {
    final rows = await _events(from: query.from, to: query.to);
    final page = ActivityPage(
      results: [
        for (final row in rows)
          if (matchesQuery(activityFromEvent(row), query))
            activityFromEvent(row),
      ],
      serverTime: DateTime.now(),
    );
    // Only an unfiltered list is worth keeping: it is what a cold start
    // shows before anything is chosen.
    if (!query.hasAnyFilter && query.from == null) {
      await _writeCache(rows);
    }
    return page;
  }

  Future<List<Map<String, dynamic>>> _events({
    DateTime? from,
    DateTime? to,
  }) async {
    final res = await _dio.get<List<dynamic>>(
      'events',
      queryParameters: {
        'limit': '$pageSize',
        if (from != null) 'from': ActivityQuery.dayParam(from),
        if (to != null) 'to': ActivityQuery.dayParam(to),
      },
    );
    return [
      for (final row in res.data ?? const []) row as Map<String, dynamic>,
    ];
  }

  /// One event by its id (`GET events/<id>`). [on] is kept for links from
  /// repeating events; JIVA's events do not repeat.
  Future<Activity> detail(String id, {DateTime? on}) async {
    final res = await _dio.get<Map<String, dynamic>>('events/$id');
    return activityFromEvent(res.data ?? const {});
  }

  /// A centre's page of events (design 8.6). An old-API id (a number)
  /// still goes to `centres/<id>/events/`; a JIVA centre is read by id or
  /// slug, then its events by slug. JIVA has no weekly gatherings in
  /// events: the centre's sittings show on its own page (D-348).
  Future<CentreEvents> centreEvents(String centreId) async {
    if (isLegacyCentreId(centreId)) {
      final res = await _dio.get<Map<String, dynamic>>(
        'centres/$centreId/events/',
      );
      return CentreEvents.fromJson(res.data ?? const {});
    }
    final centre =
        (await _dio.get<Map<String, dynamic>>('centres/$centreId')).data ??
        const {};
    final res = await _dio.get<List<dynamic>>(
      'events',
      queryParameters: {'limit': '$pageSize', 'centre': centre['slug']},
    );
    return CentreEvents(
      centre: EventCentre(
        id: '${centre['id'] ?? centreId}',
        name: centre['name'] as String? ?? '',
        location: centre['city'] as String? ?? '',
        address: centre['address'] as String? ?? '',
        latitude: double.tryParse('${centre['latitude']}'),
        longitude: double.tryParse('${centre['longitude']}'),
        leaderName:
            (centre['leader'] as Map<String, dynamic>?)?['name'] as String? ??
            '',
      ),
      isMyCentre: centre['is_my_centre'] as bool? ?? false,
      upcoming: [
        for (final row in res.data ?? const [])
          activityFromEvent(row as Map<String, dynamic>),
      ],
    );
  }

  /// The month's days with events on them, for the calendar's dots.
  Future<List<CalendarDay>> calendar({
    required DateTime month,
    ActivityQuery query = const ActivityQuery(),
  }) async {
    final rows = await _events(
      from: DateTime(month.year, month.month),
      to: DateTime(month.year, month.month + 1, 0),
    );
    return calendarFromActivities([
      for (final row in rows)
        if (matchesQuery(activityFromEvent(row), query)) activityFromEvent(row),
    ]);
  }

  /// Sets the server's "remind me" on an event (`PUT` or `DELETE` on
  /// `events/<id>/reminder`): JIVA pushes shortly before it starts. Answers
  /// the state the server now holds. Kept for the home screen's live card;
  /// the events screens keep reminders on the device instead (D-202, D-238).
  Future<bool> setReminder(String eventId, {required bool on}) async {
    final path = 'events/$eventId/reminder';
    final res = await (on
        ? _dio.put<Map<String, dynamic>>(path)
        : _dio.delete<Map<String, dynamic>>(path));
    return res.data?['reminder'] as bool? ?? on;
  }

  /// Events are saved on JIVA (`saved/event/<id>`); the event page shows
  /// Save while this is true.
  static const canSave = true;

  /// Sets whether the event is saved and answers what the server holds.
  Future<bool> setSaved(String activityId, {required bool saved}) async {
    final path = 'saved/event/$activityId';
    final res = await (saved
        ? _dio.put<Map<String, dynamic>>(path)
        : _dio.delete<Map<String, dynamic>>(path));
    return res.data?['saved'] as bool? ?? saved;
  }

  /// Whether the signed-in reader saved the event (`events/<id>/mine`);
  /// false for a guest or when it cannot be read.
  Future<bool> savedState(String activityId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'events/$activityId/mine',
      );
      return res.data?['saved'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Answers the event: GOING takes a place, NOT_GOING gives it back
  /// (`PUT events/<id>/rsvp`). Then reads the event again, so the seat
  /// count comes from the server. A full event answers 409.
  Future<ActivityRegistrationInfo> register(
    String activityId, {
    bool cancel = false,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      'events/$activityId/rsvp',
      data: {'status': cancel ? 'NOT_GOING' : 'GOING'},
    );
    return (await detail(activityId)).registration;
  }

  Future<void> _writeCache(List<Map<String, dynamic>> body) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(body));
      await prefs.setString(_cacheStampKey, DateTime.now().toIso8601String());
    } catch (_) {
      // A cache that cannot be written is not a reason to fail the load.
    }
  }

  Future<CachedActivityPage?> cachedFirstPage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null) return null;
      final stamp = DateTime.tryParse(prefs.getString(_cacheStampKey) ?? '');
      return CachedActivityPage(
        ActivityPage(
          results: [
            for (final row in jsonDecode(raw) as List)
              activityFromEvent(row as Map<String, dynamic>),
          ],
          serverTime: stamp ?? DateTime.now(),
        ),
        stamp ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Called when a session ends. The cached page carries this person's
  /// saves, reminders and registrations, so it must not outlive them.
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheStampKey);
    } catch (_) {
      // Nothing to do; the next read will simply miss.
    }
  }
}

final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => ActivitiesRepository(ref.watch(dioProvider)),
);
