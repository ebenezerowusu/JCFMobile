import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/launch.dart';
import '../player/media_controller.dart';
import '../player/media_models.dart';
import '../player/mini_player.dart';
import 'teaching_models.dart';

/// How a teaching is played. Every Play, Read and chapter tap goes through
/// [teachingPlaybackProvider].
abstract class TeachingPlayback {
  /// Opens [detail], from [from] when given (a chapter). Answers whether
  /// anything opened.
  Future<bool> play(
    BuildContext context,
    TeachingDetail detail, {
    Duration? from,
  });
}

/// Learn phase 2: in the app.
///
/// * A written teaching opens the reader (design 5.8).
/// * A hosted file plays in the audio (5.7) or video (5.6) player, from
///   [from], else where the reader left off.
/// * A YouTube-only teaching opens YouTube, at the chapter's time (D-121);
///   the teaching page labels it "Opens YouTube".
class InAppTeachingPlayback implements TeachingPlayback {
  const InAppTeachingPlayback(this._ref);

  final Ref _ref;

  @override
  Future<bool> play(
    BuildContext context,
    TeachingDetail detail, {
    Duration? from,
  }) async {
    final teaching = detail.teaching;
    if (detail.isWritten && from == null) {
      // A course lesson is read from its course.
      final course = detail.lessonId.isEmpty ? '' : teaching.seriesSlug ?? '';
      unawaited(
        context.push(
          Uri(
            path: '/read/${teaching.slug}',
            queryParameters: course.isEmpty ? null : {'course': course},
          ).toString(),
        ),
      );
      return true;
    }
    final item = PlayableItem.fromDetail(detail);
    if (item != null) {
      // Not awaited: the player shows its own loading state.
      unawaited(
        _ref
            .read(mediaControllerProvider.notifier)
            .open(
              item,
              from: from,
              queue: detail.seriesPosition?.items ?? const [],
            ),
      );
      unawaited(context.push(playerRouteFor(item.kind)));
      return true;
    }
    if (teaching.youtubeUrl.isNotEmpty) {
      return openExternalUrl(youtubeAt(teaching.youtubeUrl, from));
    }
    return false;
  }
}

/// [url] with a start time, keeping any query it already has.
String youtubeAt(String url, Duration? from) {
  final uri = Uri.tryParse(url);
  if (uri == null || from == null || from.inSeconds <= 0) return url;
  return uri
      .replace(
        queryParameters: {...uri.queryParameters, 't': '${from.inSeconds}s'},
      )
      .toString();
}

final teachingPlaybackProvider = Provider<TeachingPlayback>(
  InAppTeachingPlayback.new,
);
