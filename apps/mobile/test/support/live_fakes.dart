import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import 'package:jcf_mobile/features/live/live_catalog.dart';
import 'package:jcf_mobile/features/live/live_models.dart';
import 'package:jcf_mobile/features/live/replay_progress.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';

/// Fakes for the Live screens (design 9): no network, no plugin.

LiveStreamCard liveCard({
  Object id = 11,
  String title = 'Community Circle Live',
  LiveStatus status = LiveStatus.scheduled,
  DateTime? startsAt,
  String tier = 'public',
  bool allowed = true,
  bool signInRequired = false,
  int? viewerCount,
  int? replayDurationSeconds,
  int progressSeconds = 0,
  String category = '',
  String facilitator = '',
}) {
  final start = startsAt ?? DateTime.now().add(const Duration(hours: 3));
  return LiveStreamCard(
    id: '$id',
    title: title,
    status: status,
    startsAt: start,
    endsAt: start.add(const Duration(hours: 1)),
    access: LiveAccess(
      allowed: allowed,
      requiredTier: tier,
      signInRequired: signInRequired,
    ),
    viewerCount: viewerCount,
    replayDurationSeconds: replayDurationSeconds,
    progressSeconds: progressSeconds,
    category: category,
    facilitatorName: facilitator,
  );
}

class FakeLiveCatalogRepository extends LiveCatalogRepository {
  FakeLiveCatalogRepository({
    this.hubValue = const LiveHub(),
    this.upcomingValue = const LiveCardPage(),
    List<LiveCardPage>? replayPages,
    List<PaymentStatus>? statuses,
  }) : replayPages = replayPages ?? const [LiveCardPage()],
       statuses =
           statuses ??
           const [PaymentStatus(state: PaymentState.confirmed, amount: 50)],
       super(Dio());

  LiveHub hubValue;
  LiveCardPage upcomingValue;
  List<LiveCardPage> replayPages;
  List<PaymentStatus> statuses;

  final upcomingAsked = <String>[];
  final replaysAsked = <(String, int)>[];
  final gifts = <(String, LiveGiftRequest, PaymentChannel)>[];
  final progress = <(String, int, bool)>[];
  int statusChecks = 0;
  bool givingClosed = false;

  @override
  Future<LiveHub> hub() async => hubValue;

  @override
  Future<LiveCardPage> upcoming({String category = ''}) async {
    upcomingAsked.add(category);
    if (category.isEmpty) return upcomingValue;
    return LiveCardPage(
      results: [
        for (final c in upcomingValue.results)
          if (c.category == category) c,
      ],
      categories: upcomingValue.categories,
    );
  }

  @override
  Future<LiveCardPage> replays({String category = '', int page = 1}) async {
    replaysAsked.add((category, page));
    return replayPages[(page - 1).clamp(0, replayPages.length - 1)];
  }

  @override
  Future<void> saveReplayProgress(
    String eventId, {
    required int seconds,
    bool completed = false,
  }) async => progress.add((eventId, seconds, completed));

  @override
  Future<PaymentCheckout> startGift(
    String eventId,
    LiveGiftRequest gift,
    PaymentChannel channel,
  ) async {
    if (givingClosed) throw const PaymentUnavailable('cancelled');
    gifts.add((eventId, gift, channel));
    return PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/g${gifts.length}',
      reference: 'G${gifts.length}',
      callbackUrl: 'https://api.example.com/payments/return/',
    );
  }

  @override
  Future<PaymentStatus> giftStatus(String eventId, String reference) async {
    final i = statusChecks++;
    return statuses[i < statuses.length ? i : statuses.length - 1];
  }
}

class MemoryReplayProgressStore implements ReplayProgressStore {
  Map<String, ReplayPosition> saved = {};

  @override
  Future<Map<String, ReplayPosition>> read() async => saved;

  @override
  Future<void> write(Map<String, ReplayPosition> positions) async =>
      saved = {...positions};
}

class FakeLiveCheckout implements CheckoutBrowser {
  FakeLiveCheckout([this.result = CheckoutResult.returned]);

  CheckoutResult result;
  final opened = <String>[];

  @override
  Future<CheckoutResult> open(
    BuildContext context,
    PaymentCheckout checkout,
  ) async {
    opened.add(checkout.authorizationUrl);
    return result;
  }
}

class InstantPaymentClock implements PaymentClock {
  @override
  Future<void> wait(Duration duration) async {}
}
