import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/providers.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_models.dart';
import 'shop_models.dart';

/// The server's refusal of a shop request, by its code (`out_of_stock`,
/// `price_changed`, `fresh_pickup_only`, `no_delivery_zone`, `expired`,
/// `too_late`, `bad_phone`…), with the fresh quote when it sent one.
class ShopRefused implements Exception {
  const ShopRefused(this.code, {this.quote});

  final String code;
  final ShopQuote? quote;

  @override
  String toString() => 'ShopRefused($code)';
}

/// What the device sends to make an order (19.13).
class OrderRequest {
  const OrderRequest({
    required this.lines,
    required this.fulfilment,
    required this.name,
    required this.email,
    required this.phone,
    this.address = const DeliveryAddress(),
    this.pickupCentreId,
    this.expectedTotal,
  });

  final List<CartLine> lines;
  final Fulfilment fulfilment;
  final String name;
  final String email;
  final String phone;
  final DeliveryAddress address;
  final int? pickupCentreId;

  /// The total the customer saw; the server refuses with `price_changed`
  /// if its own differs, so nobody pays a price they were not shown.
  final double? expectedTotal;

  Map<String, dynamic> toJson() => {
    'lines': [for (final l in lines) l.toWire()],
    'fulfilment': fulfilment.wire,
    'name': name,
    'email': email,
    'phone': phone,
    if (fulfilment == Fulfilment.delivery) ...address.toJson(),
    if (fulfilment == Fulfilment.pickup) 'pickup_centre_id': pickupCentreId,
    if (expectedTotal != null)
      'expected_total': expectedTotal!.toStringAsFixed(2),
  };
}

/// JCFAdmin's `shop/…` endpoints (shop/api.py). Guest orders are reached
/// with their access token, which only this device holds ([OrderKeys]).
class ShopRepository {
  ShopRepository(this._dio, {OrderKeys? keys})
    : _keys = keys; // ignore: prefer_initializing_formals

  final Dio _dio;
  final OrderKeys? _keys;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['code'] is String) {
        final quote = data['quote'];
        throw ShopRefused(
          data['code'] as String,
          quote: quote is Map<String, dynamic>
              ? ShopQuote.fromJson(quote)
              : null,
        );
      }
      rethrow;
    }
  }

  Future<Options> _orderOptions(String reference, [Options? base]) async {
    final token = await _keys?.tokenFor(reference);
    final headers = {
      ...?base?.headers,
      if (token != null && token.isNotEmpty) 'X-Shop-Order-Token': token,
    };
    return (base ?? Options()).copyWith(headers: headers);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
  }) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
      options: options,
    );
    return res.data!;
  });

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> data, {
    Options? options,
  }) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      path,
      data: data,
      options: options,
    );
    return res.data ?? const {};
  });

  // 19.1–19.7
  Future<ShopHome> home() async => ShopHome.fromJson(await _get('shop/home/'));

  Future<List<ShopCategory>> categories() async => [
    for (final c in (await _get('shop/categories/'))['results'] as List)
      ShopCategory.fromJson(c as Map<String, dynamic>),
  ];

  Future<List<ShopProduct>> products({
    String category = '',
    String query = '',
  }) async => [
    for (final p
        in (await _get(
              'shop/products/',
              query: {
                if (category.isNotEmpty) 'category': category,
                if (query.isNotEmpty) 'q': query,
              },
            ))['results']
            as List)
      ShopProduct.fromJson(p as Map<String, dynamic>),
  ];

  Future<ShopProductDetail> product(String slug) async =>
      ShopProductDetail.fromJson(await _get('shop/products/$slug/'));

  // 19.8–19.13
  Future<CheckoutOptions> checkoutOptions() async =>
      CheckoutOptions.fromJson(await _get('shop/checkout-options/'));

  Future<ShopQuote> quote(
    List<CartLine> lines, {
    Fulfilment? fulfilment,
    String region = '',
    int? pickupCentreId,
  }) async => ShopQuote.fromJson(
    await _post('shop/quote/', {
      'lines': [for (final l in lines) l.toWire()],
      if (fulfilment != null) 'fulfilment': fulfilment.wire,
      if (region.isNotEmpty) 'region': region,
      'pickup_centre_id': ?pickupCentreId,
    }),
  );

  Future<ShopOrder> createOrder(OrderRequest request) async {
    final order = ShopOrder.fromJson(
      await _post('shop/orders/', request.toJson()),
    );
    if (order.accessToken.isNotEmpty) {
      await _keys?.remember(order.reference, order.accessToken);
    }
    return order;
  }

  // 19.14–19.17: the shared checkout.
  Future<PaymentCheckout> pay(String reference, PaymentChannel channel) async {
    final json = await _post('shop/orders/$reference/pay/', {
      'channel': channel.wire,
    }, options: await _orderOptions(reference));
    return PaymentCheckout(
      authorizationUrl: json['authorization_url'] as String,
      reference: json['reference'] as String,
      callbackUrl: json['callback_url'] as String? ?? '',
    );
  }

  Future<PaymentStatus> status(String reference) async =>
      PaymentStatus.fromJson(
        await _get(
          'shop/orders/$reference/status/',
          options: await _orderOptions(reference),
        ),
      );

  // 19.18–19.21
  Future<List<ShopOrder>> orders() async {
    final keys = await _keys?.all() ?? const <String, String>{};
    final header = [for (final e in keys.entries) '${e.key}:${e.value}'];
    final json = await _get(
      'shop/orders/',
      options: Options(
        headers: {
          if (header.isNotEmpty) 'X-Shop-Order-Tokens': header.join(','),
        },
      ),
    );
    return [
      for (final o in json['results'] as List)
        ShopOrder.fromJson(o as Map<String, dynamic>),
    ];
  }

  Future<ShopOrder> order(String reference) async => ShopOrder.fromJson(
    await _get(
      'shop/orders/$reference/',
      options: await _orderOptions(reference),
    ),
  );

  Future<ShopOrder> cancel(String reference) async => ShopOrder.fromJson(
    await _post(
      'shop/orders/$reference/cancel/',
      const {},
      options: await _orderOptions(reference),
    ),
  );

  Future<Uint8List> receiptPdf(String reference) => _guard(() async {
    final res = await _dio.get<List<int>>(
      'shop/orders/$reference/receipt.pdf',
      options: await _orderOptions(
        reference,
        Options(responseType: ResponseType.bytes),
      ),
    );
    return Uint8List.fromList(res.data!);
  });
}

// ---------------------------------------------------------------------------
// The device's own shop data: the cart, guest order keys, the saved address
// ---------------------------------------------------------------------------

/// A small key-value store for the shop's device data. Hive in the app,
/// memory in tests.
abstract class ShopStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class HiveShopStore implements ShopStore {
  static const _boxName = 'shop_v1';
  static Future<void>? _ready;

  Future<Box<String>> _box() async {
    _ready ??= Hive.initFlutter();
    await _ready;
    return Hive.isBoxOpen(_boxName)
        ? Hive.box<String>(_boxName)
        : Hive.openBox<String>(_boxName);
  }

  @override
  Future<String?> read(String key) async => (await _box()).get(key);

  @override
  Future<void> write(String key, String value) async =>
      (await _box()).put(key, value);

  @override
  Future<void> delete(String key) async => (await _box()).delete(key);
}

class MemoryShopStore implements ShopStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final shopStoreProvider = Provider<ShopStore>((_) => HiveShopStore());

/// Guest orders' access tokens, kept so the guest can see their order,
/// pickup code and receipt from this device (the server's only key).
class OrderKeys {
  OrderKeys(this._store);

  final ShopStore _store;
  static const _key = 'order_keys';

  Future<Map<String, String>> all() async {
    final raw = await _store.read(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? {
              for (final e in decoded.entries)
                if (e.value is String) '${e.key}': e.value as String,
            }
          : {};
    } catch (_) {
      return {};
    }
  }

  Future<String?> tokenFor(String reference) async => (await all())[reference];

  Future<void> remember(String reference, String token) async {
    final keys = await all();
    keys[reference] = token;
    // Keep the newest 30.
    final trimmed = Map.fromEntries(
      keys.entries.toList().reversed.take(30).toList().reversed,
    );
    await _store.write(_key, jsonEncode(trimmed));
  }
}

final orderKeysProvider = Provider<OrderKeys>(
  (ref) => OrderKeys(ref.watch(shopStoreProvider)),
);

final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => ShopRepository(
    ref.watch(dioProvider),
    keys: ref.watch(orderKeysProvider),
  ),
);

// ---------------------------------------------------------------------------
// Reads
// ---------------------------------------------------------------------------

final shopHomeProvider = FutureProvider.autoDispose<ShopHome>((ref) {
  ref.watch(isLoggedInProvider);
  return ref.watch(shopRepositoryProvider).home();
});

final shopCategoriesProvider = FutureProvider.autoDispose<List<ShopCategory>>(
  (ref) => ref.watch(shopRepositoryProvider).categories(),
);

final categoryProductsProvider = FutureProvider.autoDispose
    .family<List<ShopProduct>, String>(
      (ref, slug) => ref.watch(shopRepositoryProvider).products(category: slug),
    );

final shopSearchProvider = FutureProvider.autoDispose
    .family<List<ShopProduct>, String>(
      (ref, query) => query.trim().isEmpty
          ? Future.value(const <ShopProduct>[])
          : ref.watch(shopRepositoryProvider).products(query: query.trim()),
    );

final shopProductProvider = FutureProvider.autoDispose
    .family<ShopProductDetail, String>(
      (ref, slug) => ref.watch(shopRepositoryProvider).product(slug),
    );

final checkoutOptionsProvider = FutureProvider.autoDispose<CheckoutOptions>((
  ref,
) {
  ref.watch(isLoggedInProvider);
  return ref.watch(shopRepositoryProvider).checkoutOptions();
});

final myOrdersProvider = FutureProvider.autoDispose<List<ShopOrder>>((ref) {
  ref.watch(isLoggedInProvider);
  return ref.watch(shopRepositoryProvider).orders();
});

final shopOrderProvider = FutureProvider.autoDispose.family<ShopOrder, String>(
  (ref, reference) => ref.watch(shopRepositoryProvider).order(reference),
);

/// "Now", overridable in tests.
final shopNowProvider = Provider<DateTime Function()>((_) => DateTime.now);
