import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../lessons/course_models.dart';
import '../lessons/lessons_repository.dart';
import '../lessons/teaching_models.dart';
import '../music/music_models.dart';
import 'download_models.dart';
import 'download_platform.dart';
import 'downloads_repository.dart';

/// One file to fetch.
class _Request {
  const _Request({
    required this.key,
    required this.kind,
    required this.objectId,
    required this.title,
    required this.asset,
    required this.mediaKind,
    this.subtitle = '',
    this.imageUrl = '',
    this.trackKind = '',
    this.slug = '',
    this.durationSeconds,
    this.expiryDays = defaultExpiryDays,
    this.course,
    this.courseLessonCount,
  });

  final String key;
  final String kind;
  final int objectId;
  final String title;
  final DownloadAsset asset;
  final String mediaKind;
  final String subtitle;
  final String imageUrl;
  final String trackKind;
  final String slug;
  final int? durationSeconds;
  final int expiryDays;
  final SeriesSummary? course;
  final int? courseLessonCount;
}

/// The file's extension, from its URL; a sensible default by kind.
String _extension(String url, String mediaKind) {
  final path = Uri.tryParse(url)?.path ?? '';
  final dot = path.lastIndexOf('.');
  if (dot > path.lastIndexOf('/') && path.length - dot <= 5) {
    return path.substring(dot + 1).toLowerCase();
  }
  return mediaKind == 'video' ? 'mp4' : 'mp3';
}

/// Offline downloads (designs 5.20, 5.21): the queue, the local index,
/// and the rules — signed-in only (D-124), "Wi-Fi only", the storage cap,
/// and the 28-day expiry re-checked online (D-123).
///
/// `build` touches no platform: the index is read by [ensureLoaded], which
/// the app calls at start and the downloads screens call again.
class DownloadController extends Notifier<DownloadsState> {
  Future<void>? _loading;
  StreamSubscription<TransferUpdate>? _subscription;
  String? _directory;
  Future<void> _saving = Future.value();

  @override
  DownloadsState build() {
    ref.onDispose(() => _subscription?.cancel());
    // A sign-in is the moment expired downloads can be re-checked.
    ref.listen<bool>(isLoggedInProvider, (previous, next) {
      if (next && previous != true && state.loaded) {
        unawaited(refreshExpired());
      }
    });
    return const DownloadsState();
  }

  FileTransfers get _transfers => ref.read(fileTransfersProvider);
  DateTime _now() => ref.read(downloadClockProvider)();

  /// Reads the index and starts listening to transfers; once.
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final transfers = _transfers;
      _subscription = transfers.updates.listen(_onUpdate);
      _directory = await transfers.directory();
      final data = await ref.read(downloadStoreProvider).read();
      final records = <String, DownloadRecord>{};
      for (final row in (data?['records'] as List? ?? const [])) {
        try {
          final record = DownloadRecord.fromJson(row as Map<String, dynamic>);
          records[record.key] = record;
        } catch (_) {}
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        records: {...records, ...state.records},
        settings: DownloadSettings.fromJson(
          data?['settings'] as Map<String, dynamic>?,
        ),
        loaded: true,
      );
      await transfers.init();
    } catch (_) {
      // Downloads are an extra: a platform that will not start them must
      // never take the app down.
      if (ref.mounted) state = state.copyWith(loaded: true);
    }
    if (ref.mounted) unawaited(refreshExpired());
  }

  void _put(DownloadRecord record) =>
      state = state.copyWith(records: {...state.records, record.key: record});

  void _drop(String key) {
    final next = {...state.records}..remove(key);
    state = state.copyWith(records: next);
  }

  Future<void> _save() {
    final snapshot = {
      'records': [for (final r in state.records.values) r.toJson()],
      'settings': state.settings.toJson(),
    };
    final store = ref.read(downloadStoreProvider);
    return _saving = _saving
        .then((_) => store.write(snapshot))
        .catchError((Object _) {});
  }

  // -------------------------------------------------------------------------
  // Reading
  // -------------------------------------------------------------------------

  /// The downloaded file for a player item ("teaching:12"), when it is
  /// finished and not expired; otherwise null and the player streams.
  String? localPathFor(String key) {
    final record = state.records[key];
    final directory = _directory;
    if (record == null || directory == null || !record.isDone) return null;
    if (record.isExpired(_now())) return null;
    return '$directory/${record.filename}';
  }

  // -------------------------------------------------------------------------
  // Asking for downloads
  // -------------------------------------------------------------------------

  _Request? _teachingRequest(
    TeachingDetail detail, {
    SeriesSummary? course,
    int? courseLessonCount,
  }) {
    final offer = detail.download;
    if (!offer.available || detail.locked) return null;
    final teaching = detail.teaching;
    final isAudio = teaching.mediaKind == 'audio' || detail.isWritten;
    final asset = offer.asset(
      isAudio ? DownloadQuality.standard : state.settings.quality,
    );
    if (asset == null) return null;
    return _Request(
      key: 'teaching:${teaching.id}',
      kind: 'teaching',
      objectId: teaching.id,
      title: teaching.topic,
      subtitle: teaching.author,
      imageUrl: teaching.thumbnailUrl,
      mediaKind: isAudio ? 'audio' : 'video',
      slug: teaching.slug,
      durationSeconds: teaching.durationSeconds,
      asset: asset,
      expiryDays: offer.expiresInDays,
      course: course,
      courseLessonCount: courseLessonCount,
    );
  }

  _Request? _trackRequest(Track track) {
    final offer = track.download;
    final asset = offer.available
        ? offer.asset(DownloadQuality.standard)
        : null;
    if (asset == null) return null;
    return _Request(
      key: 'track:${track.id}',
      kind: 'track',
      // JIVA track ids are UUIDs: the key carries it (DownloadRecord.trackId).
      objectId: 0,
      title: track.title,
      subtitle: track.credit,
      imageUrl: track.coverUrl,
      mediaKind: 'audio',
      trackKind: track.kind,
      slug: track.slug,
      durationSeconds: track.durationSeconds,
      asset: asset,
      expiryDays: offer.expiresInDays,
    );
  }

  /// A teaching's file, at the chosen quality for video.
  Future<DownloadOutcome> downloadTeaching(TeachingDetail detail) async {
    if (!ref.read(isLoggedInProvider)) return DownloadOutcome.signInRequired;
    final request = _teachingRequest(detail);
    if (request == null) return DownloadOutcome.unavailable;
    return _enqueue([request]);
  }

  /// One track.
  Future<DownloadOutcome> downloadTrack(Track track) => downloadTracks([track]);

  /// A playlist's "Download all": every track that may go offline.
  Future<DownloadOutcome> downloadTracks(List<Track> tracks) async {
    if (!ref.read(isLoggedInProvider)) return DownloadOutcome.signInRequired;
    final requests = [for (final track in tracks) ?_trackRequest(track)];
    if (requests.isEmpty) return DownloadOutcome.unavailable;
    return _enqueue(requests);
  }

  /// A course's "Download all": each open lesson the server lets this
  /// reader take offline. Lessons are fetched one by one for their files.
  Future<DownloadOutcome> downloadCourse(SeriesDetail course) async {
    if (!ref.read(isLoggedInProvider)) return DownloadOutcome.signInRequired;
    final lessons = course.lessons;
    final repo = ref.read(lessonsRepositoryProvider);
    final requests = <_Request>[];
    for (final lesson in lessons) {
      final lessonState = lesson.state;
      if (lessonState == CourseLessonState.locked ||
          lessonState == CourseLessonState.premiumLocked) {
        continue;
      }
      if (state.records['teaching:${lesson.lesson.lessonId}']?.isDone ??
          false) {
        continue;
      }
      try {
        final detail = await repo.detail(lesson.slug);
        final request = _teachingRequest(
          detail,
          course: course.summary,
          courseLessonCount: lessons.length,
        );
        if (request != null) requests.add(request);
      } catch (_) {
        // One lesson that will not load must not stop the others.
      }
      if (!ref.mounted) return DownloadOutcome.unavailable;
    }
    if (requests.isEmpty) {
      final any = lessons.any(
        (l) => state.records['teaching:${l.lesson.lessonId}'] != null,
      );
      return any ? DownloadOutcome.already : DownloadOutcome.unavailable;
    }
    return _enqueue(requests);
  }

  Future<DownloadOutcome> _enqueue(List<_Request> requests) async {
    await ensureLoaded();
    if (!ref.mounted) return DownloadOutcome.unavailable;
    final fresh = [
      for (final r in requests)
        if (state.records[r.key] == null ||
            state.records[r.key]!.status == DownloadStatus.failed)
          r,
    ];
    if (fresh.isEmpty) return DownloadOutcome.already;

    final network = await ref.read(connectivityProbeProvider).current();
    if (network == NetworkKind.none) return DownloadOutcome.offline;
    if (network == NetworkKind.cellular && state.settings.wifiOnly) {
      return DownloadOutcome.wifiRequired;
    }

    // Failed rows are replaced, so they do not count twice.
    final replaced = fresh.fold<int>(
      0,
      (sum, r) => sum + (state.records[r.key]?.sizeBytes ?? 0),
    );
    final adding = fresh.fold<int>(
      0,
      (sum, r) => sum + (r.asset.sizeBytes ?? 0),
    );
    if (state.committedBytes - replaced + adding > state.settings.capBytes) {
      return DownloadOutcome.overCap;
    }

    for (final r in fresh) {
      final record = DownloadRecord(
        key: r.key,
        kind: r.kind,
        objectId: r.objectId,
        title: r.title,
        subtitle: r.subtitle,
        imageUrl: r.imageUrl,
        mediaKind: r.mediaKind,
        trackKind: r.trackKind,
        slug: r.slug,
        durationSeconds: r.durationSeconds,
        quality: r.asset.quality,
        url: r.asset.url,
        filename:
            '${r.kind}_${r.key.substring(r.key.indexOf(':') + 1)}_'
            '${r.asset.quality.name}.'
            '${_extension(r.asset.url, r.mediaKind)}',
        totalBytes: r.asset.sizeBytes,
        expiryDays: r.expiryDays,
        courseSlug: r.course?.slug,
        courseTitle: r.course?.title ?? '',
        courseImageUrl: r.course?.coverUrl ?? '',
        courseLessonCount: r.courseLessonCount,
      );
      _put(record);
      await _start(record);
      if (!ref.mounted) return DownloadOutcome.queued;
    }
    await _save();
    return DownloadOutcome.queued;
  }

  Future<void> _start(DownloadRecord record) async {
    bool ok;
    try {
      ok = await _transfers.enqueue(
        id: record.key,
        url: record.url,
        filename: record.filename,
        displayName: record.title,
        wifiOnly: state.settings.wifiOnly,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok && ref.mounted && state.records[record.key] != null) {
      _put(state.records[record.key]!.copyWith(status: DownloadStatus.failed));
    }
  }

  // -------------------------------------------------------------------------
  // Transfers report back
  // -------------------------------------------------------------------------

  void _onUpdate(TransferUpdate update) {
    if (!ref.mounted) return;
    final record = state.records[update.id];
    if (record == null || record.isDone) return;
    final progress = update.progress;
    if (progress != null) {
      final total = record.totalBytes ?? update.expectedBytes;
      _put(
        record.copyWith(
          totalBytes: total,
          receivedBytes: total == null ? 0 : (progress * total).round(),
          status: record.status == DownloadStatus.queued
              ? DownloadStatus.running
              : null,
        ),
      );
      return;
    }
    switch (update.status) {
      case TransferStatus.running:
        _put(record.copyWith(status: DownloadStatus.running));
      case TransferStatus.paused:
        _put(record.copyWith(status: DownloadStatus.paused));
        unawaited(_save());
      case TransferStatus.failed:
        _put(record.copyWith(status: DownloadStatus.failed));
        unawaited(_save());
      case TransferStatus.complete:
        final now = _now();
        _put(
          record.copyWith(
            status: DownloadStatus.done,
            receivedBytes: record.totalBytes ?? record.receivedBytes,
            downloadedAt: now,
            checkedAt: now,
          ),
        );
        unawaited(_save());
      case TransferStatus.canceled:
        _drop(record.key);
        unawaited(_save());
      case null:
        break;
    }
  }

  // -------------------------------------------------------------------------
  // Manage downloads (5.21)
  // -------------------------------------------------------------------------

  Future<void> pause(String key) async {
    final record = state.records[key];
    if (record == null || record.isDone) return;
    try {
      await _transfers.pause(key);
    } catch (_) {}
    if (!ref.mounted || state.records[key] == null) return;
    _put(state.records[key]!.copyWith(status: DownloadStatus.paused));
    await _save();
  }

  Future<DownloadOutcome> resume(String key) async {
    final record = state.records[key];
    if (record == null || record.isDone) return DownloadOutcome.already;
    final network = await ref.read(connectivityProbeProvider).current();
    if (network == NetworkKind.none) return DownloadOutcome.offline;
    if (network == NetworkKind.cellular && state.settings.wifiOnly) {
      return DownloadOutcome.wifiRequired;
    }
    var resumed = false;
    try {
      resumed = await _transfers.resume(key);
    } catch (_) {}
    if (!ref.mounted) return DownloadOutcome.queued;
    final current = state.records[key];
    if (current == null) return DownloadOutcome.queued;
    if (resumed) {
      _put(current.copyWith(status: DownloadStatus.running));
    } else {
      // The transfer is gone (the app was closed, or it failed): start
      // again from the beginning.
      final restarted = current.copyWith(
        status: DownloadStatus.queued,
        receivedBytes: 0,
      );
      _put(restarted);
      await _start(restarted);
    }
    await _save();
    return DownloadOutcome.queued;
  }

  /// Tries a failed download again.
  Future<DownloadOutcome> retry(String key) => resume(key);

  /// Stops a download that has not finished and forgets it.
  Future<void> cancel(String key) async {
    final record = state.records[key];
    if (record == null) return;
    try {
      await _transfers.cancel(key);
    } catch (_) {}
    await _removeFiles([record]);
  }

  /// Removes one download, finished or not.
  Future<void> delete(String key) async {
    final record = state.records[key];
    if (record == null) return;
    if (record.isActive) {
      try {
        await _transfers.cancel(key);
      } catch (_) {}
    }
    await _removeFiles([record]);
  }

  /// Removes every lesson downloaded with a course.
  Future<void> deleteCourse(String slug) async {
    final records = [
      for (final r in state.records.values)
        if (r.courseSlug == slug) r,
    ];
    for (final r in records.where((r) => r.isActive)) {
      try {
        await _transfers.cancel(r.key);
      } catch (_) {}
    }
    await _removeFiles(records);
  }

  /// "Remove all downloads", and sign-out (D-124). [keepCourse] keeps the
  /// lessons of that course (21.15 "Keep my current level's lessons").
  Future<void> deleteAll({String? keepCourse}) async {
    await ensureLoaded();
    if (!ref.mounted) return;
    final records = [
      for (final r in state.records.values)
        if (keepCourse == null || r.courseSlug != keepCourse) r,
    ];
    for (final r in records.where((r) => r.isActive)) {
      try {
        await _transfers.cancel(r.key);
      } catch (_) {}
    }
    await _removeFiles(records);
  }

  Future<void> _removeFiles(List<DownloadRecord> records) async {
    for (final r in records) {
      try {
        await _transfers.delete(r.filename);
      } catch (_) {}
    }
    if (!ref.mounted) return;
    final keys = {for (final r in records) r.key};
    state = state.copyWith(
      records: {
        for (final e in state.records.entries)
          if (!keys.contains(e.key)) e.key: e.value,
      },
    );
    await _save();
  }

  Future<void> setWifiOnly(bool value) =>
      _setSettings(state.settings.copyWith(wifiOnly: value));

  Future<void> setQuality(DownloadQuality value) =>
      _setSettings(state.settings.copyWith(quality: value));

  Future<void> setCap(int bytes) =>
      _setSettings(state.settings.copyWith(capBytes: bytes));

  Future<void> _setSettings(DownloadSettings settings) async {
    await ensureLoaded();
    if (!ref.mounted) return;
    state = state.copyWith(settings: settings);
    await _save();
  }

  // -------------------------------------------------------------------------
  // Expiry (D-123)
  // -------------------------------------------------------------------------

  /// Asks the server about every expired download: one it still allows
  /// is renewed for another period, one it does not is removed. Offline,
  /// nothing changes — expired files simply do not play until checked.
  Future<void> refreshExpired() =>
      _refreshing ??= _refreshExpired().whenComplete(() => _refreshing = null);

  Future<void>? _refreshing;

  Future<void> _refreshExpired() async {
    if (!ref.read(isLoggedInProvider)) return;
    final now = _now();
    final expired = [
      for (final r in state.done)
        if (r.isExpired(now)) r,
    ];
    if (expired.isEmpty) return;
    final DownloadAccess access;
    try {
      access = await ref
          .read(downloadsRepositoryProvider)
          .check(
            teachings: [
              for (final r in expired)
                if (!r.isTrack) r.objectId,
            ],
            tracks: [
              for (final r in expired)
                if (r.isTrack) r.objectId,
            ],
          );
    } catch (_) {
      return;
    }
    if (!ref.mounted) return;
    final lost = <DownloadRecord>[];
    for (final r in expired) {
      final current = state.records[r.key];
      if (current == null) continue;
      if (access.allows(r.kind, r.objectId)) {
        _put(current.copyWith(checkedAt: now));
      } else {
        lost.add(current);
      }
    }
    if (lost.isEmpty) {
      await _save();
    } else {
      await _removeFiles(lost);
    }
  }
}

final downloadControllerProvider =
    NotifierProvider<DownloadController, DownloadsState>(
      DownloadController.new,
    );
