import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// What `downloads/check/` still allows (D-123): an id left out must be
/// removed from the device.
class DownloadAccess {
  const DownloadAccess({this.teachings = const {}, this.tracks = const {}});

  final Set<int> teachings;
  final Set<int> tracks;

  bool allows(String kind, int id) =>
      kind == 'track' ? tracks.contains(id) : teachings.contains(id);
}

class DownloadsRepository {
  DownloadsRepository(this._dio);

  final Dio _dio;

  /// Re-checks expired downloads; signed-in only.
  Future<DownloadAccess> check({
    List<int> teachings = const [],
    List<int> tracks = const [],
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'downloads/check/',
      data: {'teachings': teachings, 'tracks': tracks},
    );
    Set<int> ids(Object? raw) => {
      for (final v in (raw as List? ?? const []))
        if (v is int) v,
    };
    return DownloadAccess(
      teachings: ids(res.data?['teachings']),
      tracks: ids(res.data?['tracks']),
    );
  }
}

final downloadsRepositoryProvider = Provider<DownloadsRepository>(
  (ref) => DownloadsRepository(ref.watch(dioProvider)),
);
