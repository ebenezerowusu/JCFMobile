import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/launch.dart';
import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_models.dart';
import 'give_api.dart';
import 'give_models.dart';

/// The server's refusal of a giving request, by its code
/// (`already_partner`, `cause_closed`, `bad_email`, `bad_amount`…).
class GiveRefused implements Exception {
  const GiveRefused(this.code);

  final String code;

  @override
  String toString() => 'GiveRefused($code)';
}

/// The JIVA API's `giving/…` endpoints, read into the app's models by
/// give_api.dart.
class GiveRepository {
  GiveRepository(this._dio);

  final Dio _dio;

  /// JIVA makes no receipt or summary PDFs yet (D-401): the receipt and
  /// year screens offer only what works.
  bool get canDownloadPdf => false;

  /// Changing the card of a monthly partnership needs the provider's
  /// subscriptions, not in JIVA yet (D-400).
  bool get canChangeCard => false;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final code = refusalCode(e.response?.data);
      if (code != null) throw GiveRefused(code);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
  ]) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return res.data!;
  });

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, dynamic>? data,
  ]) => _guard(() async {
    final res = await _dio.request<Map<String, dynamic>>(
      path,
      data: data ?? const <String, dynamic>{},
      options: Options(method: method),
    );
    return res.data ?? const {};
  });

  // 18.1–18.4, 18.12
  Future<GiveHome> home() async => giveHomeFromJiva(await _get('giving/home'));

  Future<GiveCauses> causes({String category = ''}) async => causesFromJiva(
    await _get('giving/causes', {
      if (category.isNotEmpty) 'category': category,
    }),
  );

  Future<GiveCause> cause(String slug) async =>
      causeFromJiva(await _get('giving/causes/$slug'));

  Future<GivePlans> plans() async => plansFromJiva(await _get('giving/plans'));

  // 18.5–18.10: a one-time gift through the shared checkout. The method
  // is chosen on the provider's page.
  Future<PaymentCheckout> startGift(
    GiveDraft draft,
    PaymentChannel channel,
  ) async => checkoutFromJiva(
    await _send('POST', 'giving/gifts', {
      'amount_minor': toMinor(draft.amount!),
      'return_url': paymentReturnUrl,
      'cause_id': ?draft.cause?.id,
      if (draft.email.isNotEmpty) 'email': draft.email,
      if (draft.name.isNotEmpty) 'name': draft.name,
      if (draft.phone.isNotEmpty) 'phone': draft.phone,
      'is_anonymous': draft.anonymous,
    }),
  );

  Future<(PaymentStatus, GiveOutcome)> giftStatus(String reference) async =>
      giftStatusFromJiva(await _send('POST', 'giving/gifts/$reference/verify'));

  // 18.13–18.16
  Future<MonthlyGift?> monthly() async {
    final m = (await _get('giving/monthly'))['monthly'];
    return m is Map<String, dynamic> ? monthlyFromJiva(m) : null;
  }

  Future<PaymentCheckout> startMonthly(GiveDraft draft) async =>
      checkoutFromJiva(
        await _send('POST', 'giving/monthly', {
          'amount_minor': toMinor(draft.amount!),
          'day_of_month': draft.day,
          'return_url': paymentReturnUrl,
          'plan_id': ?draft.plan?.id,
          'cause_id': ?draft.cause?.id,
        }),
      );

  Future<(PaymentStatus, GiveOutcome)> monthlyStatus(String reference) async =>
      giftStatusFromJiva(
        await _send('POST', 'giving/monthly/$reference/verify'),
      );

  Future<MonthlyGift> _monthlyFrom(Future<Map<String, dynamic>> call) async =>
      monthlyFromJiva((await call)['monthly'] as Map<String, dynamic>);

  /// [causeId] null with [changeCause] = where it's needed most.
  Future<MonthlyGift> updateMonthly(
    String id, {
    double? amount,
    int? day,
    bool changeCause = false,
    String? causeId,
  }) => _monthlyFrom(
    _send('PATCH', 'giving/monthly/$id', {
      if (amount != null) 'amount_minor': toMinor(amount),
      'day_of_month': ?day,
      if (changeCause) 'cause_id': causeId,
    }),
  );

  Future<MonthlyGift> pauseMonthly(String id, int months) => _monthlyFrom(
    _send('POST', 'giving/monthly/$id/pause', {'months': months}),
  );

  Future<MonthlyGift> resumeMonthly(String id) =>
      _monthlyFrom(_send('POST', 'giving/monthly/$id/resume'));

  /// [reason]: money_tight, giving_another_way, card_changed or other.
  Future<MonthlyGift> cancelMonthly(String id, {String reason = ''}) =>
      _monthlyFrom(
        _send('POST', 'giving/monthly/$id/cancel', {
          if (reason.isNotEmpty) 'reason': reason.toUpperCase(),
        }),
      );

  /// Not in JIVA yet ([canChangeCard] is false, D-400).
  Future<String> cardLink(String id) async =>
      throw const GiveRefused('not_available');

  // 18.11, 18.17–18.20
  Future<GivingSummary> summary({int? year}) async =>
      summaryFromJiva(await _get('giving/mine/summary', {'year': ?year}));

  Future<GivingHistory> history({int? year, String cause = ''}) async =>
      historyFromJiva(
        await _get('giving/mine/history', {
          'year': ?year,
          if (cause.isNotEmpty) 'cause': cause,
        }),
      );

  Future<Gift> gift(String id) async =>
      giftFromJiva(await _get('giving/mine/gifts/$id'));

  Future<Gift> receiptByReference(String reference) async =>
      giftFromJiva(await _get('giving/receipts/$reference'));

  /// Not in JIVA yet ([canDownloadPdf] is false, D-401).
  Future<Uint8List> giftReceiptPdf(String id) async =>
      throw const GiveRefused('not_available');

  Future<Uint8List> referenceReceiptPdf(String reference) async =>
      throw const GiveRefused('not_available');

  Future<Uint8List> summaryPdf(int year) async =>
      throw const GiveRefused('not_available');

  /// Returns the address it went to (always the member's own).
  Future<String> emailSummary(int year) async =>
      (await _send('POST', 'giving/mine/summary/$year/email'))['email']
          as String? ??
      '';
}

final giveRepositoryProvider = Provider<GiveRepository>(
  (ref) => GiveRepository(ref.watch(dioProvider)),
);

/// Opens Paystack's "change your card" page outside the app.
final giveLinkOpenerProvider = Provider<Future<bool> Function(String)>(
  (_) => openExternalUrl,
);

/// "Today" for date maths (18.13), overridable in tests.
final giveTodayProvider = Provider<DateTime Function()>((_) => DateTime.now);

final giveHomeProvider = FutureProvider.autoDispose<GiveHome>((ref) {
  ref.watch(isLoggedInProvider);
  return ref.watch(giveRepositoryProvider).home();
});

final giveCausesProvider = FutureProvider.autoDispose
    .family<GiveCauses, String>(
      (ref, category) =>
          ref.watch(giveRepositoryProvider).causes(category: category),
    );

final giveCauseProvider = FutureProvider.autoDispose.family<GiveCause, String>(
  (ref, slug) => ref.watch(giveRepositoryProvider).cause(slug),
);

final givePlansProvider = FutureProvider.autoDispose<GivePlans>(
  (ref) => ref.watch(giveRepositoryProvider).plans(),
);

final myMonthlyProvider = FutureProvider.autoDispose<MonthlyGift?>((ref) {
  if (!ref.watch(isLoggedInProvider)) return null;
  return ref.watch(giveRepositoryProvider).monthly();
});

final givingSummaryProvider = FutureProvider.autoDispose
    .family<GivingSummary, int?>(
      (ref, year) => ref.watch(giveRepositoryProvider).summary(year: year),
    );

final givingHistoryProvider = FutureProvider.autoDispose
    .family<GivingHistory, (int?, String)>(
      (ref, q) =>
          ref.watch(giveRepositoryProvider).history(year: q.$1, cause: q.$2),
    );

final myGiftProvider = FutureProvider.autoDispose.family<Gift, String>(
  (ref, id) => ref.watch(giveRepositoryProvider).gift(id),
);

final receiptByReferenceProvider = FutureProvider.autoDispose
    .family<Gift, String>(
      (ref, reference) =>
          ref.watch(giveRepositoryProvider).receiptByReference(reference),
    );

// ---------------------------------------------------------------------------
// The gift being made
// ---------------------------------------------------------------------------

/// The gift being put together across 18.3–18.6 and 18.12–18.13, kept
/// outside the widgets (as the registration wizard, D-228) so back and
/// forth never loses a choice.
class GiveDraftController extends Notifier<GiveDraft> {
  @override
  GiveDraft build() => const GiveDraft();

  /// Start giving to [cause] (null = where it's needed most).
  void start({GiveCause? cause, bool monthly = false}) =>
      state = GiveDraft(cause: cause, monthly: monthly);

  void setCause(GiveCause? cause) => state = state.copyWith(cause: () => cause);

  void setAmount(double? amount) =>
      state = state.copyWith(amount: () => amount, plan: () => null);

  void setMonthly(bool monthly) => state = state.copyWith(monthly: monthly);

  void choosePlan(GivePlan plan) => state = state.copyWith(
    plan: () => plan,
    amount: () => plan.amount,
    monthly: true,
  );

  void setDay(int day) => state = state.copyWith(day: day);

  void setDetails({
    required String name,
    required String email,
    required String phone,
    required bool anonymous,
  }) => state = state.copyWith(
    name: name,
    email: email,
    phone: phone,
    anonymous: anonymous,
  );

  void setAnonymous(bool anonymous) =>
      state = state.copyWith(anonymous: anonymous);
}

final giveDraftProvider = NotifierProvider<GiveDraftController, GiveDraft>(
  GiveDraftController.new,
);

// ---------------------------------------------------------------------------
// The shared checkout's subjects (7.17–7.21 reused for 18.6–18.10)
// ---------------------------------------------------------------------------

/// A one-time gift as the shared checkout's [PaymentSubject]. Each start
/// makes a new Paystack reference; the outcome is the server's.
class GiveSubject implements PaymentSubject {
  GiveSubject(this._repo, this.draft);

  final GiveRepository _repo;
  final GiveDraft draft;
  String? reference;
  GiveOutcome outcome = const GiveOutcome();

  @override
  Future<PaymentCheckout> start(PaymentChannel channel) async {
    final checkout = await _repo.startGift(draft, channel);
    reference = checkout.reference;
    return checkout;
  }

  @override
  Future<PaymentStatus> status() async {
    final ref = reference;
    if (ref == null) return const PaymentStatus(state: PaymentState.pending);
    final (status, outcome) = await _repo.giftStatus(ref);
    if (status.state == PaymentState.confirmed) this.outcome = outcome;
    return status;
  }
}

/// A monthly partnership's first (card) gift as the checkout's subject.
class MonthlySubject implements PaymentSubject {
  MonthlySubject(this._repo, this.draft);

  final GiveRepository _repo;
  final GiveDraft draft;
  String? reference;
  GiveOutcome outcome = const GiveOutcome();

  @override
  Future<PaymentCheckout> start(PaymentChannel channel) async {
    try {
      final checkout = await _repo.startMonthly(draft);
      reference = checkout.reference;
      return checkout;
    } on GiveRefused catch (e) {
      if (e.code == 'already_partner') throw const PaymentUnavailable('exists');
      rethrow;
    }
  }

  @override
  Future<PaymentStatus> status() async {
    final ref = reference;
    if (ref == null) return const PaymentStatus(state: PaymentState.pending);
    final (status, outcome) = await _repo.monthlyStatus(ref);
    if (status.state == PaymentState.confirmed) this.outcome = outcome;
    return status;
  }
}
