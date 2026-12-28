import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_models.dart';
import 'program_discover_models.dart';
import 'programs_api.dart';
import 'registration_models.dart';
import 'registration_services.dart';
import 'registration_wizard_models.dart';

/// The server's refusal code (`full`, `rooms_sold_out`, …) in [error], if
/// it is one.
String? refusalCode(Object error) {
  if (error is RegistrationRefused) return error.code;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['code'] is String) return data['code'] as String;
  }
  return null;
}

class ProgramsRepository {
  ProgramsRepository(this._dio);
  final Dio _dio;

  /// `programmes` with the filters of [query] (7.1–7.5), soonest first.
  Future<Paginated<Program>> list([
    ProgramQuery query = const ProgramQuery(),
    int page = 1,
  ]) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'programmes',
      queryParameters: {...query.toParams(), if (page > 1) 'page': '$page'},
    );
    return Paginated.fromJson(programPageFromJiva(res.data!), Program.fromJson);
  }

  /// How many programmes [query] finds: "Show n programmes" (7.2, 7.4).
  Future<int> count(ProgramQuery query) async => (await list(query)).count;

  /// The types and cities the finder and filter sheet offer.
  Future<ProgramFacets> facets() async {
    final res = await _dio.get<Map<String, dynamic>>('programmes/facets');
    return ProgramFacets.fromJson(programFacetsFromJiva(res.data!));
  }

  Future<Program> detail(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>('programmes/$slug');
    return Program.fromJson(programJsonFromJiva(res.data!));
  }

  /// The wizard's payload (7.8–7.16): answers, participants (with their
  /// add-ons), tier and consent. Throws [RegistrationRefused] (`full`,
  /// `rooms_sold_out`, `too_many_people`, `closed`, `not_open`,
  /// `consent_required`, `invalid_options`) or [RegistrationInvalid].
  Future<({bool requiresPayment, Registration registration})> register(
    String slug,
    Map<String, dynamic> payload,
  ) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'programmes/$slug/register',
        data: registerBodyToJiva(payload),
      );
      return (
        requiresPayment: res.data!['requires_payment'] as bool? ?? false,
        registration: Registration.fromJson(
          registrationJsonFromJiva(
            res.data!['registration'] as Map<String, dynamic>,
          ),
        ),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['code'] == 'invalid') {
        throw RegistrationInvalid.fromJson(data);
      }
      final code = refusalCode(e);
      if (code != null) throw RegistrationRefused(code);
      rethrow;
    }
  }

  /// The live cost summary (7.15): the server's own computation.
  Future<Quote> quote(QuoteRequest request) async {
    final res = await _dio.post<Map<String, dynamic>>(
      'programmes/${request.slug}/quote',
      data: request.toJson(),
    );
    return Quote.fromJson(quoteJsonFromJiva(res.data!));
  }

  /// The schedule by day (7.7).
  Future<List<ScheduleDay>> schedule(String slug) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'programmes/$slug/schedule',
    );
    return scheduleFromJson(res.data!);
  }

  /// Join ([join] true) or leave a sold-out room type's waitlist (7.14).
  Future<void> setWaitlist(
    String slug,
    String tierId, {
    required bool join,
    int people = 1,
  }) async {
    final path = 'programmes/$slug/tiers/$tierId/waitlist';
    if (join) {
      await _dio.put<Map<String, dynamic>>(path, data: {'people': people});
    } else {
      await _dio.delete<Map<String, dynamic>>(path);
    }
  }

  /// Start a payment attempt (7.17, 7.18). JIVA's checkout offers every
  /// method; [channel] is what the member picked. Throws
  /// [RegistrationRefused] (`expired`, `cancelled`, `confirmed`) or a
  /// network error.
  Future<PaymentCheckout> initializePayment(
    String reference, {
    PaymentChannel? channel,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'registrations/$reference/pay',
        data: {'channel': ?channel?.wire},
      );
      return PaymentCheckout(
        authorizationUrl: res.data!['checkout_url'] as String,
        reference: res.data!['order_reference'] as String,
        callbackUrl: res.data!['return_url'] as String? ?? '',
      );
    } on DioException catch (e) {
      final code = refusalCode(e);
      if (code != null) throw RegistrationRefused(code);
      rethrow;
    }
  }

  /// The payment as the server sees it (7.19); it may ask Paystack.
  Future<PaymentStatus> paymentStatus(String reference) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'registrations/$reference/payment',
    );
    return PaymentStatus.fromJson(paymentStatusFromJiva(res.data!));
  }

  Future<Registration> verify(String reference) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'registrations/$reference/verify',
      );
      return Registration.fromJson(registrationJsonFromJiva(res.data!));
    } on DioException catch (e) {
      final code = refusalCode(e);
      if (code != null) throw RegistrationRefused(code);
      rethrow;
    }
  }

  /// 7.26 / 7.27: `when` is `upcoming` or `past`.
  Future<MyRegistrationsPage> mine(String when) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'registrations',
      queryParameters: {'when': when},
    );
    return MyRegistrationsPage.fromJson(myRegistrationsFromJiva(res.data!));
  }

  /// 7.28.
  Future<RegistrationDetail> registration(String reference) async {
    final res = await _dio.get<Map<String, dynamic>>(
      'registrations/$reference',
    );
    return RegistrationDetail.fromJson(registrationJsonFromJiva(res.data!));
  }

  /// Throws [RegistrationRefused] `contact_centre` once free cancellation
  /// has ended (D-12).
  Future<RegistrationDetail> cancel(String reference) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'registrations/$reference/cancel',
      );
      return RegistrationDetail.fromJson(registrationJsonFromJiva(res.data!));
    } on DioException catch (e) {
      final code = refusalCode(e);
      if (code != null) throw RegistrationRefused(code);
      rethrow;
    }
  }

  /// 7.24: the receipt as PDF bytes.
  Future<Uint8List> receiptPdf(String reference) async {
    final res = await _dio.get<List<int>>(
      'registrations/$reference/receipt.pdf',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data!);
  }
}

final programsRepositoryProvider = Provider<ProgramsRepository>(
  (ref) => ProgramsRepository(ref.watch(dioProvider)),
);

final programsListProvider = FutureProvider.autoDispose<Paginated<Program>>((
  ref,
) {
  ref.watch(authControllerProvider);
  return ref.watch(programsRepositoryProvider).list();
});

/// One page-1 list for a query (7.5, and the home's sections).
final programsQueryProvider = FutureProvider.autoDispose
    .family<Paginated<Program>, ProgramQuery>((ref, query) {
      ref.watch(authControllerProvider);
      return ref.watch(programsRepositoryProvider).list(query);
    });

/// The home's hero (7.1): the featured programme, else null.
final featuredProgramProvider = FutureProvider.autoDispose<Program?>((
  ref,
) async {
  ref.watch(authControllerProvider);
  final page = await ref
      .watch(programsRepositoryProvider)
      .list(const ProgramQuery(featured: true));
  return page.results.firstOrNull;
});

final programFacetsProvider = FutureProvider.autoDispose<ProgramFacets>((ref) {
  ref.watch(authControllerProvider);
  return ref.watch(programsRepositoryProvider).facets();
});

/// The schedule (7.7, and its preview on 7.6).
final programScheduleProvider = FutureProvider.autoDispose
    .family<List<ScheduleDay>, String>((ref, slug) {
      ref.watch(authControllerProvider);
      return ref.watch(programsRepositoryProvider).schedule(slug);
    });

final programDetailProvider = FutureProvider.autoDispose
    .family<Program, String>((ref, slug) {
      ref.watch(authControllerProvider);
      return ref.watch(programsRepositoryProvider).detail(slug);
    });

/// My registrations, `upcoming` or `past` (7.25–7.27).
final myRegistrationsProvider = FutureProvider.autoDispose
    .family<MyRegistrationsPage, String>((ref, when) {
      ref.watch(authControllerProvider);
      return ref.watch(programsRepositoryProvider).mine(when);
    });

/// One registration (7.28). A confirmed one is also saved for the QR cards
/// to open offline (7.23).
final registrationDetailProvider = FutureProvider.autoDispose
    .family<RegistrationDetail, String>((ref, reference) async {
      ref.watch(authControllerProvider);
      final detail = await ref
          .watch(programsRepositoryProvider)
          .registration(reference);
      if (detail.isConfirmed) {
        try {
          await ref
              .read(registrationCardCacheProvider)
              .write(reference, detail.json);
        } catch (_) {
          // A cache that cannot be written is not a reason to fail.
        }
      }
      return detail;
    });

/// After a registration changes: every list and that registration.
void refreshRegistrations(WidgetRef ref, [String? reference]) {
  ref.invalidate(myRegistrationsProvider);
  if (reference != null) ref.invalidate(registrationDetailProvider(reference));
}
