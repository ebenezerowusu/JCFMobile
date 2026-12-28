import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';
import 'learning_api.dart';
import 'learning_models.dart';

/// The unfiltered first page, kept on disk so the hub is readable on a cold
/// start with no network. It is one slot, not one per member: it is cleared
/// when a session ends (see session_cleanup.dart), which is what stops the
/// next person on the device seeing the previous one's progress.
const _cachePrefix = 'learning.continue.v2';

const cacheFreshness = Duration(hours: 6);

class CachedLearningPayload {
  const CachedLearningPayload(this.payload, this.cachedAt);

  final ContinueLearningPayload payload;
  final DateTime cachedAt;

  bool get isStale => DateTime.now().difference(cachedAt) > cacheFreshness;
}

class LearningRepository {
  LearningRepository(this._dio);

  final Dio _dio;

  /// The learning hub from the JIVA API (`GET /v1/me/learning`): teachings
  /// and course lessons together. JIVA answers it whole, so there is no
  /// next page; the cursors are kept for the controller's contract.
  Future<ContinueLearningPayload> hub({
    LearningFilter filter = const LearningFilter(),
    String? courseCursor,
    String? lessonCursor,
    int limit = 20,
  }) async {
    if (courseCursor != null || lessonCursor != null) {
      // Nothing beyond the first page: an empty one ends the paging.
      return ContinueLearningPayload(
        summary: const LearningSummary(),
        activeCourses: const LearningPage(),
        upNextLessons: const LearningPage(),
        fetchedAt: DateTime.now(),
      );
    }
    final res = await _dio.get<Map<String, dynamic>>(
      'me/learning',
      queryParameters: hubParams(filter),
    );
    final payload = learningHubFromJiva(res.data ?? const {}, filter: filter);
    if (filter.isEmpty) await _writeCache(res.data);
    return payload;
  }

  /// Viewing & listening history, most recent first (design 5.23).
  Future<HistoryPage> history({int offset = 0, int limit = 50}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'me/learning/history',
      queryParameters: {'offset': '$offset', 'limit': '$limit'},
    );
    return historyFromJiva(res.data ?? const {});
  }

  /// Hides one teaching (or, with [courseLesson], a course lesson) from
  /// history and Continue; its progress stays (D-127).
  Future<void> hideFromHistory(String id, {bool courseLesson = false}) async {
    await _dio.delete<void>(
      courseLesson
          ? 'me/learning/history/lessons/$id'
          : 'me/learning/history/items/$id',
    );
  }

  /// Hides all history; progress stays (D-127).
  Future<void> clearHistory() async {
    await _dio.post<void>('me/learning/history/clear');
  }

  String _key(String suffix) => '$_cachePrefix.$suffix';

  Future<void> _writeCache(Map<String, dynamic>? body) async {
    if (body == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key('body'), jsonEncode(body));
      await prefs.setString(_key('stamp'), DateTime.now().toIso8601String());
    } catch (_) {
      // A cache that will not write is not a reason to fail the load.
    }
  }

  Future<CachedLearningPayload?> cached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key('body'));
      if (raw == null) return null;
      final stamp = DateTime.tryParse(prefs.getString(_key('stamp')) ?? '');
      return CachedLearningPayload(
        learningHubFromJiva(jsonDecode(raw) as Map<String, dynamic>),
        stamp ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Called on sign-out: private progress must not survive into the next
  /// session on a shared device.
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key('body'));
      await prefs.remove(_key('stamp'));
      // The old API's copy, from before the move to JIVA.
      await prefs.remove('learning.continue.v1.body');
      await prefs.remove('learning.continue.v1.stamp');
    } catch (_) {
      // Nothing to do; the next read will simply miss.
    }
  }
}

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => LearningRepository(ref.watch(dioProvider)),
);
