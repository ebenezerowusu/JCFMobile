import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// The platform pieces downloads need, each behind the app's own
/// contract so widget tests run fakes and never reach a plugin.

// ---------------------------------------------------------------------------
// File transfers
// ---------------------------------------------------------------------------

enum TransferStatus { running, paused, complete, failed, canceled }

/// A status change or progress report for one transfer.
class TransferUpdate {
  const TransferUpdate(
    this.id, {
    this.status,
    this.progress,
    this.expectedBytes,
  });

  final String id;
  final TransferStatus? status;

  /// 0–1, for a progress report.
  final double? progress;
  final int? expectedBytes;
}

/// Downloads files in the background, surviving the app going away.
abstract class FileTransfers {
  Stream<TransferUpdate> get updates;

  /// Starts listening and picks up what happened while the app was away.
  Future<void> init();

  /// The absolute path of the downloads folder.
  Future<String> directory();

  Future<bool> enqueue({
    required String id,
    required String url,
    required String filename,
    required String displayName,
    required bool wifiOnly,
  });

  Future<bool> pause(String id);
  Future<bool> resume(String id);
  Future<void> cancel(String id);

  /// Removes a downloaded (or partly downloaded) file.
  Future<void> delete(String filename);
}

/// The folder, under application support, that holds downloads. Not the
/// documents folder: these files are not the reader's to browse.
const _folder = 'downloads';

/// background_downloader: URLSession background transfers on iOS,
/// WorkManager on Android, with pause and resume.
class BackgroundFileTransfers implements FileTransfers {
  final _downloader = FileDownloader();
  final _updates = StreamController<TransferUpdate>.broadcast();
  Future<void>? _init;

  @override
  Stream<TransferUpdate> get updates => _updates.stream;

  @override
  Future<void> init() => _init ??= _start();

  Future<void> _start() async {
    _downloader.updates.listen((update) {
      switch (update) {
        case TaskStatusUpdate(:final task, :final status):
          final mapped = switch (status) {
            TaskStatus.running ||
            TaskStatus.enqueued ||
            TaskStatus.waitingToRetry => TransferStatus.running,
            TaskStatus.paused => TransferStatus.paused,
            TaskStatus.complete => TransferStatus.complete,
            TaskStatus.canceled => TransferStatus.canceled,
            TaskStatus.failed || TaskStatus.notFound => TransferStatus.failed,
          };
          _updates.add(TransferUpdate(task.taskId, status: mapped));
        case TaskProgressUpdate(:final task, :final progress):
          // Negative values are the package's status codes, not progress.
          if (progress < 0) return;
          _updates.add(
            TransferUpdate(
              task.taskId,
              progress: progress,
              expectedBytes: update.expectedFileSize > 0
                  ? update.expectedFileSize
                  : null,
            ),
          );
      }
    });
    await _downloader.start();
  }

  @override
  Future<String> directory() async {
    final base = await getApplicationSupportDirectory();
    return '${base.path}/$_folder';
  }

  @override
  Future<bool> enqueue({
    required String id,
    required String url,
    required String filename,
    required String displayName,
    required bool wifiOnly,
  }) async {
    await init();
    return _downloader.enqueue(
      DownloadTask(
        taskId: id,
        url: url,
        filename: filename,
        directory: _folder,
        baseDirectory: BaseDirectory.applicationSupport,
        updates: Updates.statusAndProgress,
        requiresWiFi: wifiOnly,
        retries: 3,
        allowPause: true,
        displayName: displayName,
      ),
    );
  }

  Future<DownloadTask?> _task(String id) async {
    final task = await _downloader.taskForId(id);
    return task is DownloadTask ? task : null;
  }

  @override
  Future<bool> pause(String id) async {
    final task = await _task(id);
    return task != null && await _downloader.pause(task);
  }

  @override
  Future<bool> resume(String id) async {
    final task = await _task(id);
    return task != null && await _downloader.resume(task);
  }

  @override
  Future<void> cancel(String id) async {
    await _downloader.cancelTaskWithId(id);
  }

  @override
  Future<void> delete(String filename) async {
    final file = File('${await directory()}/$filename');
    if (await file.exists()) await file.delete();
  }
}

final fileTransfersProvider = Provider<FileTransfers>(
  (ref) => BackgroundFileTransfers(),
);

// ---------------------------------------------------------------------------
// Connectivity
// ---------------------------------------------------------------------------

enum NetworkKind { wifi, cellular, none }

abstract class ConnectivityProbe {
  Future<NetworkKind> current();
}

class PlusConnectivityProbe implements ConnectivityProbe {
  @override
  Future<NetworkKind> current() async {
    final results = await Connectivity().checkConnectivity();
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return NetworkKind.wifi;
    }
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return NetworkKind.none;
    }
    // Mobile data, or a VPN / other link we cannot see through: treated
    // as metered, so "Wi-Fi only" errs on the side of the reader's data.
    return NetworkKind.cellular;
  }
}

final connectivityProbeProvider = Provider<ConnectivityProbe>(
  (ref) => PlusConnectivityProbe(),
);

// ---------------------------------------------------------------------------
// The local index
// ---------------------------------------------------------------------------

/// Keeps the list of downloads and the settings between launches.
abstract class DownloadStore {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
}

/// A JSON file beside the downloads.
class FileDownloadStore implements DownloadStore {
  Future<File> _file() async {
    final base = await getApplicationSupportDirectory();
    return File('${base.path}/$_folder/index.json');
  }

  @override
  Future<Map<String, dynamic>?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> data) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    // Written aside and renamed, so a crash never leaves half an index.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(data), flush: true);
    await temp.rename(file.path);
  }
}

/// In memory; for tests.
class MemoryDownloadStore implements DownloadStore {
  MemoryDownloadStore([this.data]);

  Map<String, dynamic>? data;

  @override
  Future<Map<String, dynamic>?> read() async => data;

  @override
  Future<void> write(Map<String, dynamic> data) async =>
      this.data = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
}

final downloadStoreProvider = Provider<DownloadStore>(
  (ref) => FileDownloadStore(),
);

/// The time, for expiry. Overridden in tests.
final downloadClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
