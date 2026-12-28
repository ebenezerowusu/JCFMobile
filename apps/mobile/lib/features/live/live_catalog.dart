import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_models.dart';
import 'live_api.dart';
import 'live_models.dart';

/// Live streaming & replays (design 9): the hub, upcoming streams, the
/// replay library, replay progress and giving during a stream. The player
/// itself reads `live/<id>` through [LiveRepository].

/// A stream as a hub card or list row (designs 9.1, 9.5, 9.10). Never
/// carries a playback URL: the player asks for that.
class LiveStreamCard {
  const LiveStreamCard({
    required this.id,
    required this.title,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.access,
    this.durationMinutes = 60,
    this.posterUrl = '',
    this.category = '',
    this.facilitatorName = '',
    this.viewerCount,
    this.replayDurationSeconds,
    this.chaptersCount = 0,
    this.progressSeconds = 0,
    this.completed = false,
  });

  final String id;
  final String title;
  final LiveStatus status;
  final DateTime startsAt;
  final DateTime endsAt;
  final LiveAccess access;
  final int durationMinutes;
  final String posterUrl;
  final String category;
  final String facilitatorName;

  /// Only while live and when the host shows it.
  final int? viewerCount;
  final int? replayDurationSeconds;
  final int chaptersCount;
  final int progressSeconds;
  final bool completed;

  bool get isLive => status == LiveStatus.live;
}

/// The Live hub (9.1).
class LiveHub {
  const LiveHub({
    this.liveNow = const [],
    this.upcoming = const [],
    this.replays = const [],
  });

  final List<LiveStreamCard> liveNow;
  final List<LiveStreamCard> upcoming;
  final List<LiveStreamCard> replays;
}

/// A page of upcoming streams or replays, with the categories to filter by.
class LiveCardPage {
  const LiveCardPage({
    this.results = const [],
    this.categories = const [],
    this.nextPage,
  });

  final List<LiveStreamCard> results;
  final List<String> categories;
  final int? nextPage;
}

/// One gift during a stream, as chosen on the give sheet (9.8).
class LiveGiftRequest {
  const LiveGiftRequest({
    required this.amount,
    this.anonymous = false,
    this.email = '',
  });

  final double amount;
  final bool anonymous;

  /// For the receipt; a signed-in member's own email is used instead.
  final String email;
}

class LiveCatalogRepository {
  LiveCatalogRepository(this._dio);

  final Dio _dio;

  /// Giving inside the player (9.8). JIVA has no gifts during a stream yet
  /// (D-421), so the player's Give opens the causes list instead.
  bool get givesDuringStream => false;

  Future<LiveHub> hub() async {
    final res = await _dio.get<Map<String, dynamic>>('live');
    return liveHubFromJiva(res.data ?? const {});
  }

  Future<LiveCardPage> upcoming({String category = ''}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'live/upcoming',
      queryParameters: {if (category.isNotEmpty) 'category': category},
    );
    return liveCardPageFromJiva(res.data ?? const {});
  }

  Future<LiveCardPage> replays({String category = '', int page = 1}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'live/replays',
      queryParameters: {
        if (category.isNotEmpty) 'category': category,
        if (page > 1) 'page': page,
      },
    );
    return liveCardPageFromJiva(res.data ?? const {});
  }

  /// Where a signed-in member stopped in a replay (9.12).
  Future<void> saveReplayProgress(
    String eventId, {
    required int seconds,
    bool completed = false,
  }) => _dio.put(
    'live/$eventId/replay-progress',
    data: {'position_sec': seconds, 'completed': completed},
  );

  /// Would start a gift during the stream (9.8). Not on JIVA yet (D-421):
  /// always [PaymentUnavailable], and [givesDuringStream] keeps the sheet
  /// from offering it.
  Future<PaymentCheckout> startGift(
    String eventId,
    LiveGiftRequest gift,
    PaymentChannel channel,
  ) async => throw const PaymentUnavailable('cancelled');

  Future<PaymentStatus> giftStatus(String eventId, String reference) async =>
      throw const PaymentUnavailable('cancelled');
}

/// A gift during a stream as the shared checkout's [PaymentSubject].
class LiveGiftSubject implements PaymentSubject {
  LiveGiftSubject(this._repo, this.eventId, this.gift);

  final LiveCatalogRepository _repo;
  final String eventId;
  final LiveGiftRequest gift;

  /// The current Paystack attempt; each start makes a new one.
  String? reference;

  @override
  Future<PaymentCheckout> start(PaymentChannel channel) async {
    final checkout = await _repo.startGift(eventId, gift, channel);
    reference = checkout.reference;
    return checkout;
  }

  @override
  Future<PaymentStatus> status() async {
    final ref = reference;
    if (ref == null) return const PaymentStatus(state: PaymentState.pending);
    return _repo.giftStatus(eventId, ref);
  }
}

final liveCatalogRepositoryProvider = Provider<LiveCatalogRepository>(
  (ref) => LiveCatalogRepository(ref.watch(dioProvider)),
);

/// The hub. Refetched on sign-in/out, since access badges depend on it.
final liveHubProvider = FutureProvider.autoDispose<LiveHub>((ref) {
  ref.watch(isLoggedInProvider);
  return ref.watch(liveCatalogRepositoryProvider).hub();
});

/// Upcoming streams by category ('' = all).
final upcomingStreamsProvider = FutureProvider.autoDispose
    .family<LiveCardPage, String>((ref, category) {
      ref.watch(isLoggedInProvider);
      return ref
          .watch(liveCatalogRepositoryProvider)
          .upcoming(category: category);
    });

/// "1:12:40" / "58:10" — a replay's length or a position in it.
String formatClock(Duration d) {
  String two(int v) => v.toString().padLeft(2, '0');
  final h = d.inHours;
  return h > 0
      ? '$h:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}'
      : '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';
}
