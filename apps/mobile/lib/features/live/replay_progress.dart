import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_controller.dart';
import 'live_catalog.dart';

/// Where the reader stopped in each replay (design 9.12). Kept on this
/// phone, so a guest resumes too, and sent to the server for a signed-in
/// member so the library and the replay page resume on any device.
///
/// Learn's "Continue watching" is built from teachings' progress on the
/// server and does not list replays yet (D-245).

@immutable
class ReplayPosition {
  const ReplayPosition({
    required this.seconds,
    this.completed = false,
    this.durationSeconds,
  });

  final int seconds;
  final bool completed;
  final int? durationSeconds;

  /// 0–1 for the library's progress line; 1 when watched to the end.
  double get fraction {
    if (completed) return 1;
    final d = durationSeconds;
    if (d == null || d <= 0) return 0;
    return (seconds / d).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    's': seconds,
    'c': completed,
    if (durationSeconds != null) 'd': durationSeconds,
  };

  static ReplayPosition? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final s = json['s'];
    if (s is! int || s < 0) return null;
    return ReplayPosition(
      seconds: s,
      completed: json['c'] as bool? ?? false,
      durationSeconds: json['d'] as int?,
    );
  }
}

/// A replay counts as watched once fewer than this many seconds are left
/// (closing credits), or 97% has played.
const replayCompletionTail = Duration(seconds: 30);

bool isReplayComplete(Duration position, Duration duration) {
  if (duration <= Duration.zero) return false;
  return duration - position <= replayCompletionTail ||
      position.inMilliseconds >= duration.inMilliseconds * 0.97;
}

abstract class ReplayProgressStore {
  Future<Map<String, ReplayPosition>> read();
  Future<void> write(Map<String, ReplayPosition> positions);
}

class PrefsReplayProgressStore implements ReplayProgressStore {
  // v2: keyed by JIVA event ids (v1 held the old API's numbers).
  static const _key = 'live_replay_progress.v2';

  /// Only the most recent replays are kept.
  static const _max = 200;

  @override
  Future<Map<String, ReplayPosition>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const {};
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in json.entries) e.key: ?ReplayPosition.fromJson(e.value),
      };
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<void> write(Map<String, ReplayPosition> positions) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = positions.entries.toList();
    final kept = entries.length > _max
        ? entries.sublist(entries.length - _max)
        : entries;
    await prefs.setString(
      _key,
      jsonEncode({for (final e in kept) e.key: e.value.toJson()}),
    );
  }
}

final replayProgressStoreProvider = Provider<ReplayProgressStore>(
  (_) => PrefsReplayProgressStore(),
);

class ReplayProgressController extends Notifier<Map<String, ReplayPosition>> {
  Future<void>? _loading;

  @override
  Map<String, ReplayPosition> build() {
    Future.microtask(ensureLoaded);
    return const {};
  }

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    var stored = const <String, ReplayPosition>{};
    try {
      stored = await ref.read(replayProgressStoreProvider).read();
    } catch (_) {}
    if (!ref.mounted) return;
    // Anything recorded before the load finished wins.
    state = {...stored, ...state};
  }

  /// Where to start [eventId]: the furthest of this phone's position and
  /// the server's, from the start again once it was watched to the end.
  int resumeAt(String eventId, {int serverSeconds = 0}) {
    final local = state[eventId];
    if (local != null && local.completed) return 0;
    final seconds = local?.seconds ?? 0;
    return seconds > serverSeconds ? seconds : serverSeconds;
  }

  /// Records [position]; [sync] also tells the server (a signed-in member
  /// only; failures are ignored — the phone keeps it).
  Future<void> record(
    String eventId,
    Duration position,
    Duration duration, {
    bool sync = false,
  }) async {
    if (!ref.mounted) return;
    final completed = isReplayComplete(position, duration);
    final next = ReplayPosition(
      seconds: position.inSeconds,
      completed: completed,
      durationSeconds: duration > Duration.zero ? duration.inSeconds : null,
    );
    // Most recent last, so the store trims the oldest.
    state = {...state}
      ..remove(eventId)
      ..[eventId] = next;
    // Everything the provider holds is read now: the screen calling this
    // may be closing.
    final store = ref.read(replayProgressStoreProvider);
    final send = sync && ref.read(isLoggedInProvider);
    final repo = send ? ref.read(liveCatalogRepositoryProvider) : null;
    final snapshot = state;
    try {
      await store.write(snapshot);
    } catch (_) {}
    if (repo == null) return;
    try {
      await repo.saveReplayProgress(
        eventId,
        seconds: next.seconds,
        completed: completed,
      );
    } catch (_) {}
  }
}

final replayProgressProvider =
    NotifierProvider<ReplayProgressController, Map<String, ReplayPosition>>(
      ReplayProgressController.new,
    );
