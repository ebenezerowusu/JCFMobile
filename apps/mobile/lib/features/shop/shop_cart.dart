import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../payments/payment_models.dart';
import 'shop_models.dart';
import 'shop_repository.dart';

/// The cart, kept on the device for guests and members alike (D-302) so it
/// survives closing the app; and the checkout being put together. Neither
/// decides a price: the server re-prices both.

// ---------------------------------------------------------------------------
// Cart
// ---------------------------------------------------------------------------

class CartController extends Notifier<List<CartLine>> {
  static const _key = 'cart';
  bool _loaded = false;
  Completer<void>? _loading;

  ShopStore get _store => ref.read(shopStoreProvider);

  @override
  List<CartLine> build() {
    _loading = Completer<void>();
    Future.microtask(_load);
    return const [];
  }

  /// Done when the saved cart has been read.
  Future<void> get ready => _loading?.future ?? Future.value();

  Future<void> _load() async {
    try {
      final raw = await _store.read(_key);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final saved = [
            for (final l in decoded)
              if (l is Map<String, dynamic>) CartLine.fromJson(l),
          ].where((l) => l.variantId.isNotEmpty && l.quantity > 0).toList();
          // Anything added before the saved cart was read is kept on top.
          final merged = [...saved];
          for (final line in state) {
            final i = merged.indexWhere((l) => l.variantId == line.variantId);
            if (i >= 0) {
              merged[i] = line;
            } else {
              merged.add(line);
            }
          }
          state = merged;
        }
      }
    } catch (_) {
      // A damaged cart starts empty.
    } finally {
      _loaded = true;
      _save();
      if (!(_loading?.isCompleted ?? true)) _loading!.complete();
    }
  }

  void _save() {
    if (!_loaded) return;
    unawaited(
      _store.write(_key, jsonEncode([for (final l in state) l.toJson()])),
    );
  }

  void _set(List<CartLine> value) {
    state = value;
    _save();
  }

  int get count => state.fold(0, (sum, l) => sum + l.quantity);

  int quantityOf(String variantId) {
    for (final l in state) {
      if (l.variantId == variantId) return l.quantity;
    }
    return 0;
  }

  void add(CartLine line) {
    final i = state.indexWhere((l) => l.variantId == line.variantId);
    if (i < 0) {
      _set([
        ...state,
        line.copyWith(quantity: line.quantity.clamp(1, maxCartQuantity)),
      ]);
    } else {
      final next = [...state];
      next[i] = line.copyWith(
        quantity: (state[i].quantity + line.quantity).clamp(1, maxCartQuantity),
      );
      _set(next);
    }
  }

  void setQuantity(String variantId, int quantity) {
    if (quantity <= 0) return remove(variantId);
    _set([
      for (final l in state)
        if (l.variantId == variantId)
          l.copyWith(quantity: quantity.clamp(1, maxCartQuantity))
        else
          l,
    ]);
  }

  void remove(String variantId) => _set([
    for (final l in state)
      if (l.variantId != variantId) l,
  ]);

  /// Take the server's prices into the device's lines, so the cart draws
  /// what the server will charge.
  void applyQuote(ShopQuote quote) {
    var changed = false;
    final next = [
      for (final l in state)
        () {
          final q = quote.lineFor(l.variantId);
          if (q != null && q.ok && q.unitPrice != l.unitPrice) {
            changed = true;
            return l.copyWith(unitPrice: q.unitPrice);
          }
          return l;
        }(),
    ];
    if (changed) _set(next);
  }

  void clear() => _set(const []);
}

final cartProvider = NotifierProvider<CartController, List<CartLine>>(
  CartController.new,
);

/// Done once the saved cart has been read from the device.
final cartReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(cartProvider.notifier).ready,
);

final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, l) => sum + l.quantity),
);

// ---------------------------------------------------------------------------
// Checkout
// ---------------------------------------------------------------------------

@immutable
class CheckoutDraft {
  const CheckoutDraft({
    this.fulfilment,
    this.address = const DeliveryAddress(),
    this.pickupCentreId,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.saveAddress = true,
    this.channel = PaymentChannel.mobileMoney,
  });

  final Fulfilment? fulfilment;
  final DeliveryAddress address;
  final String? pickupCentreId;
  final String name;
  final String email;
  final String phone;
  final bool saveAddress;
  final PaymentChannel channel;

  CheckoutDraft copyWith({
    Fulfilment? fulfilment,
    DeliveryAddress? address,
    String? Function()? pickupCentreId,
    String? name,
    String? email,
    String? phone,
    bool? saveAddress,
    PaymentChannel? channel,
  }) => CheckoutDraft(
    fulfilment: fulfilment ?? this.fulfilment,
    address: address ?? this.address,
    pickupCentreId: pickupCentreId != null
        ? pickupCentreId()
        : this.pickupCentreId,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    saveAddress: saveAddress ?? this.saveAddress,
    channel: channel ?? this.channel,
  );

  Map<String, dynamic> toSaved() => {
    'address': address.toJson(),
    'name': name,
    'phone': phone,
    'email': email,
  };
}

/// The checkout across 19.10–19.13, outside the widgets so back and forth
/// never loses a choice; a failed payment keeps it too (19.17). The
/// delivery address and contact are saved for next time when asked.
class CheckoutController extends Notifier<CheckoutDraft> {
  static const _key = 'saved_address';

  @override
  CheckoutDraft build() {
    Future.microtask(_load);
    return const CheckoutDraft();
  }

  Future<void> _load() async {
    try {
      final raw = await ref.read(shopStoreProvider).read(_key);
      if (raw == null) return;
      final j = jsonDecode(raw);
      if (j is! Map<String, dynamic>) return;
      final s = state;
      state = s.copyWith(
        address: s.address.isEmpty && j['address'] is Map<String, dynamic>
            ? DeliveryAddress.fromJson(j['address'] as Map<String, dynamic>)
            : null,
        name: s.name.isEmpty ? j['name'] as String? : null,
        phone: s.phone.isEmpty ? j['phone'] as String? : null,
        email: s.email.isEmpty ? j['email'] as String? : null,
      );
    } catch (_) {}
  }

  void setFulfilment(Fulfilment f) => state = state.copyWith(fulfilment: f);

  void setPickupCentre(String id) =>
      state = state.copyWith(pickupCentreId: () => id);

  void setChannel(PaymentChannel c) => state = state.copyWith(channel: c);

  void setContact({String? name, String? email, String? phone}) =>
      state = state.copyWith(name: name, email: email, phone: phone);

  Future<void> setAddress(
    DeliveryAddress address, {
    required String name,
    required String phone,
    String? email,
    required bool save,
  }) async {
    state = state.copyWith(
      address: address,
      name: name,
      phone: phone,
      email: email,
      saveAddress: save,
    );
    final store = ref.read(shopStoreProvider);
    if (save) {
      await store.write(_key, jsonEncode(state.toSaved()));
    } else {
      await store.delete(_key);
    }
  }
}

final checkoutProvider = NotifierProvider<CheckoutController, CheckoutDraft>(
  CheckoutController.new,
);

/// The unpaid order made from the cart, kept so "Try again" after a
/// failure pays the same order (and its held stock) instead of making a
/// new one. Forgotten when the cart or checkout changes.
class PendingOrder {
  const PendingOrder(this.order, this.signature);

  final ShopOrder order;
  final String signature;
}

class PendingOrderController extends Notifier<PendingOrder?> {
  @override
  PendingOrder? build() => null;

  void set(PendingOrder? value) => state = value;
}

final pendingOrderProvider =
    NotifierProvider<PendingOrderController, PendingOrder?>(
      PendingOrderController.new,
    );

/// What an order was made from: the lines and the checkout choices.
String checkoutSignature(List<CartLine> lines, CheckoutDraft d) => jsonEncode({
  'l': [for (final l in lines) '${l.variantId}x${l.quantity}'],
  'f': d.fulfilment?.wire,
  'a': d.address.toJson(),
  'p': d.pickupCentreId,
  'n': d.name,
  'e': d.email,
  'ph': d.phone,
});

/// An order as the shared checkout's [PaymentSubject] (19.14–19.17). Each
/// start makes a new one-use Paystack reference; only the server says paid.
class ShopOrderSubject implements PaymentSubject {
  ShopOrderSubject(this._repo, this.reference);

  final ShopRepository _repo;
  final String reference;

  @override
  Future<PaymentCheckout> start(PaymentChannel channel) async {
    try {
      return await _repo.pay(reference, channel);
    } on ShopRefused catch (e) {
      if (e.code == 'confirmed') throw const PaymentUnavailable('confirmed');
      if (e.code == 'expired' || e.code == 'cancelled') {
        throw PaymentUnavailable(e.code);
      }
      rethrow;
    }
  }

  @override
  Future<PaymentStatus> status() => _repo.status(reference);
}
