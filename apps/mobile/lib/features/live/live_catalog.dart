import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_models.dart';
import 'live_models.dart';

/// Live streaming & replays (design 9): the hub, upcoming streams, the
/// replay library, replay progress and giving during a stream. The player
/// itself reads `events/<id>/live/` through [LiveRepository].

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

  final int id;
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

  factory LiveStreamCard.fromJson(Map<String, dynamic> json) {
    final replay = json['replay'] as Map<String, dynamic>?;
    return LiveStreamCard(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      status: LiveStatus.parse(json['status'] as String?),
      startsAt: DateTime.parse(json['starts_at'] as String).toLocal(),
      endsAt: DateTime.parse(json['ends_at'] as String).toLocal(),
      access: LiveAccess.fromJson(
        json['access'] as Map<String, dynamic>? ?? const {'allowed': true},
      ),
      durationMinutes: json['duration_minutes'] as int? ?? 60,
      posterUrl: json['poster_url'] as String? ?? '',
      category: json['category'] as String? ?? '',
      facilitatorName: json['facilitator_name'] as String? ?? '',
      viewerCount: json['viewer_count'] as int?,
      replayDurationSeconds: replay?['duration_seconds'] as int?,
      chaptersCount: replay?['chapters_count'] as int? ?? 0,
      progressSeconds: replay?['progress_seconds'] as int? ?? 0,
      completed: replay?['completed'] as bool? ?? false,
    );
  }
}

List<LiveStreamCard> _cards(Object? rows) => [
  for (final row in (rows as List? ?? const []))
    if (row is Map<String, dynamic>) LiveStreamCard.fromJson(row),
];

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

  factory LiveHub.fromJson(Map<String, dynamic> json) => LiveHub(
    liveNow: _cards(json['live_now']),
    upcoming: _cards(json['upcoming']),
    replays: _cards(json['replays']),
  );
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

  factory LiveCardPage.fromJson(Map<String, dynamic> json) => LiveCardPage(
    results: _cards(json['results']),
    categories: [
      for (final c in (json['categories'] as List? ?? const []))
        if (c is String && c.isNotEmpty) c,
    ],
    nextPage: json['next_page'] as int?,
  );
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

  Future<LiveHub> hub() async {
    final res = await _dio.get<Map<String, dynamic>>('live/');
    return LiveHub.fromJson(res.data ?? const {});
  }

  Future<LiveCardPage> upcoming({String category = ''}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'live/upcoming/',
      queryParameters: {if (category.isNotEmpty) 'category': category},
    );
    return LiveCardPage.fromJson(res.data ?? const {});
  }

  Future<LiveCardPage> replays({String category = '', int page = 1}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'live/replays/',
      queryParameters: {
        if (category.isNotEmpty) 'category': category,
        if (page > 1) 'page': page,
      },
    );
    return LiveCardPage.fromJson(res.data ?? const {});
  }

  /// Where a signed-in member stopped in a replay (9.12).
  Future<void> saveReplayProgress(
    int eventId, {
    required int seconds,
    bool completed = false,
  }) => _dio.post(
    'events/$eventId/replay-progress/',
    data: {'position_seconds': seconds, 'completed': completed},
  );

  /// Starts a Paystack gift during the stream (9.8). Throws
  /// [PaymentUnavailable] when giving has closed.
  Future<PaymentCheckout> startGift(
    int eventId,
    LiveGiftRequest gift,
    PaymentChannel channel,
  ) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'events/$eventId/give/',
        data: {
          'amount': gift.amount.toStringAsFixed(2),
          'channel': channel.wire,
          'is_anonymous': gift.anonymous,
          if (gift.email.isNotEmpty) 'email': gift.email,
        },
      );
      return PaymentCheckout(
        authorizationUrl: res.data!['authorization_url'] as String,
        reference: res.data!['reference'] as String,
        callbackUrl: res.data!['callback_url'] as String? ?? '',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 409 &&
          data is Map &&
          data['code'] == 'giving_off') {
        throw const PaymentUnavailable('cancelled');
      }
      rethrow;
    }
  }

  /// The gift as the server sees it; it may ask Paystack and record it.
  Future<PaymentStatus> giftStatus(int eventId, String reference) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'events/$eventId/give/$reference/status/',
    );
    return PaymentStatus.fromJson(res.data!);
  }
}

/// A gift during a stream as the shared checkout's [PaymentSubject].
class LiveGiftSubject implements PaymentSubject {
  LiveGiftSubject(this._repo, this.eventId, this.gift);

  final LiveCatalogRepository _repo;
  final int eventId;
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
