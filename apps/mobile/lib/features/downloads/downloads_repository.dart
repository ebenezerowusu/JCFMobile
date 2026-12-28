import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// What `me/downloads/check` still allows (D-123). Only the kinds the
/// server [checked] are answered: an id of a checked kind left out must be
/// removed from the device; a kind it did not check (music tracks, until
/// music moves to JIVA, D-371) is neither renewed nor removed.
class DownloadAccess {
  const DownloadAccess({this.teachings = const {}, this.checked = const {}});

  final Set<String> teachings;

  /// `teachings`, `tracks`: the kinds the server answered.
  final Set<String> checked;

  /// true: keep and renew; false: remove; null: not checked, leave it.
  bool? allows(String kind, int id) {
    final group = kind == 'track' ? 'tracks' : 'teachings';
    if (!checked.contains(group)) return null;
    return group == 'teachings' && teachings.contains('$id');
  }
}

class DownloadsRepository {
  DownloadsRepository(this._dio);

  final Dio _dio;

  /// Re-checks expired downloads; signed-in only.
  Future<DownloadAccess> check({List<int> teachings = const []}) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'me/downloads/check',
      data: {
        'teachings': [for (final id in teachings) '$id'],
      },
    );
    Set<String> strings(Object? raw) => {
      for (final v in (raw as List? ?? const []))
        if (v is String) v,
    };
    return DownloadAccess(
      teachings: strings(res.data?['teachings']),
      checked: strings(res.data?['checked']),
    );
  }
}

final downloadsRepositoryProvider = Provider<DownloadsRepository>(
  (ref) => DownloadsRepository(ref.watch(dioProvider)),
);
