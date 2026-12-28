import 'package:flutter/foundation.dart';

/// Offline downloads (designs 5.20, 5.21; D-123, D-124).

/// How long a download plays without an online check (D-123). The server
/// sends its own value with each offer; this is the fallback.
const defaultExpiryDays = 28;

/// The default storage cap (D-123): 2 GB.
const defaultStorageCapBytes = 2 * 1024 * 1024 * 1024;

/// The caps offered in Manage downloads.
const storageCapChoices = [
  1 * 1024 * 1024 * 1024,
  2 * 1024 * 1024 * 1024,
  5 * 1024 * 1024 * 1024,
  10 * 1024 * 1024 * 1024,
];

/// Video quality for downloads (D-123). Audio has one quality.
enum DownloadQuality { standard, high }

DownloadQuality downloadQualityFrom(String? raw) =>
    raw == 'high' ? DownloadQuality.high : DownloadQuality.standard;

/// One file the server lets the reader take offline.
@immutable
class DownloadAsset {
  const DownloadAsset({
    required this.quality,
    required this.url,
    this.sizeBytes,
  });

  final DownloadQuality quality;
  final String url;
  final int? sizeBytes;

  factory DownloadAsset.fromJson(Map<String, dynamic> json) => DownloadAsset(
    quality: downloadQualityFrom(json['quality'] as String?),
    url: json['url'] as String? ?? '',
    sizeBytes: json['size_bytes'] as int?,
  );
}

/// The `download` object of a teaching or track: whether this reader may
/// take it offline, and the files by quality.
@immutable
class DownloadOffer {
  const DownloadOffer({
    this.allowed = false,
    this.expiresInDays = defaultExpiryDays,
    this.assets = const [],
  });

  final bool allowed;
  final int expiresInDays;
  final List<DownloadAsset> assets;

  /// Something to download.
  bool get available => allowed && assets.any((a) => a.url.isNotEmpty);

  /// The file for [quality], falling back to standard.
  DownloadAsset? asset(DownloadQuality quality) {
    final usable = [
      for (final a in assets)
        if (a.url.isNotEmpty) a,
    ];
    if (usable.isEmpty) return null;
    for (final a in usable) {
      if (a.quality == quality) return a;
    }
    for (final a in usable) {
      if (a.quality == DownloadQuality.standard) return a;
    }
    return usable.first;
  }

  static DownloadOffer fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return const DownloadOffer();
    return DownloadOffer(
      allowed: raw['allowed'] as bool? ?? false,
      expiresInDays: raw['expires_in_days'] as int? ?? defaultExpiryDays,
      assets: [
        for (final row in (raw['assets'] as List? ?? const []))
          DownloadAsset.fromJson(row as Map<String, dynamic>),
      ],
    );
  }
}

/// Where a download sits in its life.
enum DownloadStatus { queued, running, paused, failed, done }

/// The Downloads screen's groups (design 5.20).
enum DownloadGroup { teachings, courses, music }

/// One download kept on the device. [key] matches the player's item id
/// ("teaching:12", "track:3"), so the player can find the file.
@immutable
class DownloadRecord {
  const DownloadRecord({
    required this.key,
    required this.kind,
    required this.objectId,
    required this.title,
    required this.url,
    required this.filename,
    this.subtitle = '',
    this.imageUrl = '',
    this.mediaKind = 'audio',
    this.trackKind = '',
    this.slug = '',
    this.durationSeconds,
    this.quality = DownloadQuality.standard,
    this.totalBytes,
    this.receivedBytes = 0,
    this.status = DownloadStatus.queued,
    this.downloadedAt,
    this.checkedAt,
    this.expiryDays = defaultExpiryDays,
    this.courseSlug,
    this.courseTitle = '',
    this.courseImageUrl = '',
    this.courseLessonCount,
  });

  final String key;

  /// teaching | track
  final String kind;
  final int objectId;

  /// A track's JIVA id (a UUID), from its key (`track:<id>`); empty for a
  /// teaching. Tracks keep [objectId] 0.
  String get trackId => key.startsWith('track:') ? key.substring(6) : '';
  final String title;

  /// The author or the credit.
  final String subtitle;
  final String imageUrl;

  /// audio | video
  final String mediaKind;

  /// chant / song / instrumental / sleep, for a track.
  final String trackKind;
  final String slug;
  final int? durationSeconds;
  final DownloadQuality quality;
  final String url;

  /// The file's name inside the downloads folder.
  final String filename;

  /// The expected size; null when the server does not know it.
  final int? totalBytes;
  final int receivedBytes;
  final DownloadStatus status;
  final DateTime? downloadedAt;

  /// The last time the server said the reader may still keep it.
  final DateTime? checkedAt;
  final int expiryDays;

  /// Set when it was downloaded as part of a course ("Download all").
  final String? courseSlug;
  final String courseTitle;
  final String courseImageUrl;
  final int? courseLessonCount;

  bool get isTrack => kind == 'track';
  bool get isDone => status == DownloadStatus.done;
  bool get isActive => !isDone;

  DownloadGroup get group => courseSlug != null
      ? DownloadGroup.courses
      : isTrack
      ? DownloadGroup.music
      : DownloadGroup.teachings;

  /// What it takes on the device, or will once finished.
  int get sizeBytes => totalBytes ?? receivedBytes;

  /// 0–1 while downloading.
  double get fraction {
    if (isDone) return 1;
    final total = totalBytes ?? 0;
    if (total <= 0) return 0;
    return (receivedBytes / total).clamp(0.0, 1.0);
  }

  /// When it stops playing without an online check (D-123).
  DateTime? get expiresAt {
    final from = checkedAt ?? downloadedAt;
    return from?.add(Duration(days: expiryDays));
  }

  bool isExpired(DateTime now) {
    final at = expiresAt;
    return isDone && at != null && !now.isBefore(at);
  }

  /// Whole days left, at least 0.
  int daysLeft(DateTime now) {
    final at = expiresAt;
    if (at == null) return expiryDays;
    final hours = at.difference(now).inHours;
    return hours <= 0 ? 0 : (hours / 24).ceil();
  }

  DownloadRecord copyWith({
    int? totalBytes,
    int? receivedBytes,
    DownloadStatus? status,
    DateTime? downloadedAt,
    DateTime? checkedAt,
  }) => DownloadRecord(
    key: key,
    kind: kind,
    objectId: objectId,
    title: title,
    url: url,
    filename: filename,
    subtitle: subtitle,
    imageUrl: imageUrl,
    mediaKind: mediaKind,
    trackKind: trackKind,
    slug: slug,
    durationSeconds: durationSeconds,
    quality: quality,
    totalBytes: totalBytes ?? this.totalBytes,
    receivedBytes: receivedBytes ?? this.receivedBytes,
    status: status ?? this.status,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    checkedAt: checkedAt ?? this.checkedAt,
    expiryDays: expiryDays,
    courseSlug: courseSlug,
    courseTitle: courseTitle,
    courseImageUrl: courseImageUrl,
    courseLessonCount: courseLessonCount,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'kind': kind,
    'object_id': objectId,
    'title': title,
    'subtitle': subtitle,
    'image_url': imageUrl,
    'media_kind': mediaKind,
    'track_kind': trackKind,
    'slug': slug,
    'duration_seconds': durationSeconds,
    'quality': quality.name,
    'url': url,
    'filename': filename,
    'total_bytes': totalBytes,
    'received_bytes': receivedBytes,
    'status': status.name,
    'downloaded_at': downloadedAt?.toIso8601String(),
    'checked_at': checkedAt?.toIso8601String(),
    'expiry_days': expiryDays,
    'course_slug': courseSlug,
    'course_title': courseTitle,
    'course_image_url': courseImageUrl,
    'course_lesson_count': courseLessonCount,
  };

  factory DownloadRecord.fromJson(Map<String, dynamic> json) {
    final status = DownloadStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => DownloadStatus.failed,
    );
    return DownloadRecord(
      key: json['key'] as String,
      kind: json['kind'] as String? ?? 'teaching',
      objectId: json['object_id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      mediaKind: json['media_kind'] as String? ?? 'audio',
      trackKind: json['track_kind'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      durationSeconds: json['duration_seconds'] as int?,
      quality: downloadQualityFrom(json['quality'] as String?),
      url: json['url'] as String? ?? '',
      filename: json['filename'] as String? ?? '',
      totalBytes: json['total_bytes'] as int?,
      receivedBytes: json['received_bytes'] as int? ?? 0,
      status: status,
      downloadedAt: DateTime.tryParse(json['downloaded_at'] as String? ?? ''),
      checkedAt: DateTime.tryParse(json['checked_at'] as String? ?? ''),
      expiryDays: json['expiry_days'] as int? ?? defaultExpiryDays,
      courseSlug: json['course_slug'] as String?,
      courseTitle: json['course_title'] as String? ?? '',
      courseImageUrl: json['course_image_url'] as String? ?? '',
      courseLessonCount: json['course_lesson_count'] as int?,
    );
  }
}

/// Manage downloads' settings (design 5.21; D-123).
@immutable
class DownloadSettings {
  const DownloadSettings({
    this.wifiOnly = true,
    this.quality = DownloadQuality.standard,
    this.capBytes = defaultStorageCapBytes,
  });

  final bool wifiOnly;
  final DownloadQuality quality;
  final int capBytes;

  DownloadSettings copyWith({
    bool? wifiOnly,
    DownloadQuality? quality,
    int? capBytes,
  }) => DownloadSettings(
    wifiOnly: wifiOnly ?? this.wifiOnly,
    quality: quality ?? this.quality,
    capBytes: capBytes ?? this.capBytes,
  );

  Map<String, dynamic> toJson() => {
    'wifi_only': wifiOnly,
    'quality': quality.name,
    'cap_bytes': capBytes,
  };

  factory DownloadSettings.fromJson(Map<String, dynamic>? json) =>
      DownloadSettings(
        wifiOnly: json?['wifi_only'] as bool? ?? true,
        quality: downloadQualityFrom(json?['quality'] as String?),
        capBytes: json?['cap_bytes'] as int? ?? defaultStorageCapBytes,
      );
}

/// Everything the downloads screens show.
@immutable
class DownloadsState {
  const DownloadsState({
    this.records = const {},
    this.settings = const DownloadSettings(),
    this.loaded = false,
  });

  final Map<String, DownloadRecord> records;
  final DownloadSettings settings;
  final bool loaded;

  DownloadRecord? operator [](String key) => records[key];

  List<DownloadRecord> get done => [
    for (final r in records.values)
      if (r.isDone) r,
  ];

  List<DownloadRecord> get active => [
    for (final r in records.values)
      if (r.isActive) r,
  ];

  /// What finished downloads take on the device.
  int get usedBytes => done.fold(0, (sum, r) => sum + r.sizeBytes);

  /// Used plus what the queue will add: what the cap is checked against.
  int get committedBytes =>
      records.values.fold(0, (sum, r) => sum + r.sizeBytes);

  int usedBytesIn(DownloadGroup group) => done
      .where((r) => r.group == group)
      .fold(0, (sum, r) => sum + r.sizeBytes);

  bool isDownloaded(String key) => records[key]?.isDone ?? false;

  DownloadsState copyWith({
    Map<String, DownloadRecord>? records,
    DownloadSettings? settings,
    bool? loaded,
  }) => DownloadsState(
    records: records ?? this.records,
    settings: settings ?? this.settings,
    loaded: loaded ?? this.loaded,
  );
}

/// What a download request came to.
enum DownloadOutcome {
  /// Queued (some or all of it).
  queued,

  /// Everything asked for is already on the device or on its way.
  already,

  /// Downloads belong to an account (D-124).
  signInRequired,

  /// The server does not let this reader take it offline.
  unavailable,

  /// On mobile data with "Wi-Fi only" on.
  wifiRequired,

  /// No connection at all.
  offline,

  /// It would go over the storage cap.
  overCap,
}
