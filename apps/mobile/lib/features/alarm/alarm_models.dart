import 'package:flutter/foundation.dart';

/// The wake-up chant alarm (design 5.19; D-09).

/// How long "Rise gently" takes to reach full volume.
const riseGentlyDuration = Duration(seconds: 60);

/// How long a snooze lasts.
const snoozeDuration = Duration(minutes: 10);

/// The one wake-up alarm. Kept on the device only.
@immutable
class WakeAlarm {
  const WakeAlarm({
    this.enabled = true,
    this.hour = 5,
    this.minute = 30,
    this.days = const {1, 2, 3, 4, 5},
    this.trackId,
    this.trackTitle = '',
    this.trackCoverUrl = '',
    this.riseGently = true,
    this.snooze = false,
  });

  final bool enabled;
  final int hour;
  final int minute;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7). Empty rings once,
  /// at the next time it comes round.
  final Set<int> days;

  /// The chant; it must be downloaded, so the alarm needs no signal.
  final String? trackId;
  final String trackTitle;
  final String trackCoverUrl;

  /// Volume builds over [riseGentlyDuration].
  final bool riseGently;

  /// Offers a [snoozeDuration] snooze when it rings.
  final bool snooze;

  bool get repeats => days.isNotEmpty;

  WakeAlarm copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    Set<int>? days,
    String? trackId,
    String? trackTitle,
    String? trackCoverUrl,
    bool? riseGently,
    bool? snooze,
  }) => WakeAlarm(
    enabled: enabled ?? this.enabled,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    days: days ?? this.days,
    trackId: trackId ?? this.trackId,
    trackTitle: trackTitle ?? this.trackTitle,
    trackCoverUrl: trackCoverUrl ?? this.trackCoverUrl,
    riseGently: riseGently ?? this.riseGently,
    snooze: snooze ?? this.snooze,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
    'days': days.toList()..sort(),
    'track_id': trackId,
    'track_title': trackTitle,
    'track_cover_url': trackCoverUrl,
    'rise_gently': riseGently,
    'snooze': snooze,
  };

  factory WakeAlarm.fromJson(Map<String, dynamic> json) => WakeAlarm(
    enabled: json['enabled'] as bool? ?? false,
    hour: (json['hour'] as int? ?? 5).clamp(0, 23),
    minute: (json['minute'] as int? ?? 30).clamp(0, 59),
    days: {
      for (final d in (json['days'] as List? ?? const []))
        if (d is int && d >= 1 && d <= 7) d,
    },
    // A JIVA track id. An alarm saved with an old numeric id has no chant
    // any more and asks for one again.
    trackId: json['track_id'] is String ? json['track_id'] as String : null,
    trackTitle: json['track_title'] as String? ?? '',
    trackCoverUrl: json['track_cover_url'] as String? ?? '',
    riseGently: json['rise_gently'] as bool? ?? true,
    snooze: json['snooze'] as bool? ?? false,
  );
}

/// The next time [alarm] rings after [now], in [now]'s time zone.
DateTime nextRing(WakeAlarm alarm, DateTime now) {
  DateTime at(DateTime day) =>
      DateTime(day.year, day.month, day.day, alarm.hour, alarm.minute);
  for (var offset = 0; offset <= 7; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    final candidate = at(day);
    if (!candidate.isAfter(now)) continue;
    if (alarm.days.isEmpty || alarm.days.contains(candidate.weekday)) {
      return candidate;
    }
  }
  return at(DateTime(now.year, now.month, now.day + 1));
}

/// The next ring on one weekday ([DateTime.monday]–[DateTime.sunday]).
DateTime nextRingOn(int weekday, int hour, int minute, DateTime now) {
  for (var offset = 0; offset <= 7; offset++) {
    final candidate = DateTime(
      now.year,
      now.month,
      now.day + offset,
      hour,
      minute,
    );
    if (candidate.weekday == weekday && candidate.isAfter(now)) {
      return candidate;
    }
  }
  return DateTime(now.year, now.month, now.day + 7, hour, minute);
}
