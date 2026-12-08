/// JCF Organic's data (design 19), read from JCFAdmin's `shop/…` endpoints
/// (shop/api.py). Prices and stock are the server's: the cart on the
/// device keeps what it last saw only to draw itself, and every quote and
/// order is re-priced by the server (D-302).
library;

import 'package:flutter/foundation.dart';

double _money(Object? value) => switch (value) {
  num n => n.toDouble(),
  String s => double.tryParse(s) ?? 0,
  _ => 0,
};

int _int(Object? value) => switch (value) {
  int n => n,
  num n => n.toInt(),
  String s => int.tryParse(s) ?? 0,
  _ => 0,
};

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// A date-only value ("2026-12-07") as a local calendar day.
DateTime? _day(Object? value) {
  if (value is! String) return null;
  final d = DateTime.tryParse(value);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

String _str(Object? value) => value is String ? value : '';

/// The tint families of the shop's tiles until photos arrive (D-78).
enum ShopTone {
  fresh,
  honey,
  green,
  lime,
  grain,
  shea,
  rose,
  gift;

  static ShopTone parse(Object? value) => ShopTone.values.firstWhere(
    (t) => t.name == value,
    orElse: () => ShopTone.green,
  );
}

class ShopCategory {
  const ShopCategory({
    required this.slug,
    required this.name,
    this.id = 0,
    this.tone = ShopTone.green,
    this.productsCount = 0,
    this.pickupOnly = false,
  });

  final int id;
  final String slug;
  final String name;
  final ShopTone tone;
  final int productsCount;
  final bool pickupOnly;

  factory ShopCategory.fromJson(Map<String, dynamic> j) => ShopCategory(
    id: _int(j['id']),
    slug: _str(j['slug']),
    name: _str(j['name']),
    tone: ShopTone.parse(j['tone']),
    productsCount: _int(j['products_count']),
    pickupOnly: j['pickup_only'] == true,
  );
}

/// A product as a tile or a search row (19.1, 19.3, 19.4).
class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.slug,
    required this.title,
    required this.price,
    this.categorySlug = '',
    this.categoryName = '',
    this.tone = ShopTone.green,
    this.image = '',
    this.size = '',
    this.defaultVariantId,
    this.variantsCount = 1,
    this.inStock = true,
    this.isFresh = false,
    this.restockNote = '',
    this.popularity = 0,
    this.createdAt,
    this.boughtAt,
  });

  final int id;
  final String slug;
  final String title;
  final double price;
  final String categorySlug;
  final String categoryName;
  final ShopTone tone;
  final String image;

  /// The size the price is for ("500 g").
  final String size;
  final int? defaultVariantId;
  final int variantsCount;
  final bool inStock;

  /// Fresh produce: pickup only (D-26).
  final bool isFresh;
  final String restockNote;
  final int popularity;
  final DateTime? createdAt;

  /// "Buy again" (19.9): when the member last bought it.
  final DateTime? boughtAt;

  bool get canDeliver => !isFresh;

  factory ShopProduct.fromJson(Map<String, dynamic> j) {
    final category = j['category'] as Map<String, dynamic>? ?? const {};
    final variant = j['default_variant_id'];
    return ShopProduct(
      id: _int(j['id']),
      slug: _str(j['slug']),
      title: _str(j['title']),
      price: _money(j['price']),
      categorySlug: _str(category['slug']),
      categoryName: _str(category['name']),
      tone: ShopTone.parse(j['tone']),
      image: _str(j['image']),
      size: _str(j['size']),
      defaultVariantId: variant is int ? variant : null,
      variantsCount: _int(j['variants_count']),
      inStock: j['in_stock'] != false,
      isFresh: j['is_fresh'] == true,
      restockNote: _str(j['restock_note']),
      popularity: _int(j['popularity']),
      createdAt: _date(j['created_at']),
      boughtAt: _date(j['bought_at']),
    );
  }
}

class ShopVariant {
  const ShopVariant({
    required this.id,
    required this.label,
    required this.price,
    required this.stock,
  });

  final int id;
  final String label;
  final double price;
  final int stock;

  bool get inStock => stock > 0;

  factory ShopVariant.fromJson(Map<String, dynamic> j) => ShopVariant(
    id: _int(j['id']),
    label: _str(j['label']),
    price: _money(j['price']),
    stock: _int(j['stock']),
  );
}

class ShopImage {
  const ShopImage({required this.url, this.caption = '', this.alt = ''});

  final String url;
  final String caption;
  final String alt;

  factory ShopImage.fromJson(Map<String, dynamic> j) => ShopImage(
    url: _str(j['url']),
    caption: _str(j['caption']),
    alt: _str(j['alt']),
  );
}

/// The product page (19.6) and its gallery (19.7).
class ShopProductDetail {
  const ShopProductDetail({
    required this.product,
    this.description = '',
    this.originNote = '',
    this.variants = const [],
    this.images = const [],
  });

  final ShopProduct product;
  final String description;
  final String originNote;
  final List<ShopVariant> variants;
  final List<ShopImage> images;

  factory ShopProductDetail.fromJson(Map<String, dynamic> j) =>
      ShopProductDetail(
        product: ShopProduct.fromJson(j),
        description: _str(j['description']),
        originNote: _str(j['origin_note']),
        variants: [
          for (final v in j['variants'] as List? ?? const [])
            ShopVariant.fromJson(v as Map<String, dynamic>),
        ],
        images: [
          for (final i in j['images'] as List? ?? const [])
            ShopImage.fromJson(i as Map<String, dynamic>),
        ],
      );
}

class ShopHome {
  const ShopHome({
    this.categories = const [],
    this.popular = const [],
    this.buyAgain = const [],
  });

  final List<ShopCategory> categories;
  final List<ShopProduct> popular;
  final List<ShopProduct> buyAgain;

  factory ShopHome.fromJson(Map<String, dynamic> j) => ShopHome(
    categories: [
      for (final c in j['categories'] as List? ?? const [])
        ShopCategory.fromJson(c as Map<String, dynamic>),
    ],
    popular: [
      for (final p in j['popular'] as List? ?? const [])
        ShopProduct.fromJson(p as Map<String, dynamic>),
    ],
    buyAgain: [
      for (final p in j['buy_again'] as List? ?? const [])
        ShopProduct.fromJson(p as Map<String, dynamic>),
    ],
  );
}

// ---------------------------------------------------------------------------
// Filters and sort (19.5)
// ---------------------------------------------------------------------------

enum ShopSort { popular, newest, priceLow, priceHigh }

enum PriceBand {
  under30,
  from30To60,
  over60;

  bool contains(double price) => switch (this) {
    PriceBand.under30 => price < 30,
    PriceBand.from30To60 => price >= 30 && price <= 60,
    PriceBand.over60 => price > 60,
  };
}

/// The filter sheet's choices. Applied on the device to the category's
/// products, so the sheet can say how many will show before it is applied
/// (19.5); the server applies the same rules for its own callers.
@immutable
class ShopFilters {
  const ShopFilters({
    this.sort = ShopSort.popular,
    this.price,
    this.inStockOnly = false,
    this.deliverableOnly = false,
  });

  final ShopSort sort;
  final PriceBand? price;
  final bool inStockOnly;
  final bool deliverableOnly;

  bool get isDefault =>
      sort == ShopSort.popular &&
      price == null &&
      !inStockOnly &&
      !deliverableOnly;

  ShopFilters copyWith({
    ShopSort? sort,
    PriceBand? Function()? price,
    bool? inStockOnly,
    bool? deliverableOnly,
  }) => ShopFilters(
    sort: sort ?? this.sort,
    price: price != null ? price() : this.price,
    inStockOnly: inStockOnly ?? this.inStockOnly,
    deliverableOnly: deliverableOnly ?? this.deliverableOnly,
  );

  List<ShopProduct> apply(List<ShopProduct> products) {
    final rows = [
      for (final p in products)
        if ((price == null || price!.contains(p.price)) &&
            (!inStockOnly || p.inStock) &&
            (!deliverableOnly || p.canDeliver))
          p,
    ];
    int byTitle(ShopProduct a, ShopProduct b) => a.title.compareTo(b.title);
    switch (sort) {
      case ShopSort.popular:
        rows.sort((a, b) {
          if (a.inStock != b.inStock) return a.inStock ? -1 : 1;
          final c = b.popularity.compareTo(a.popularity);
          return c != 0 ? c : byTitle(a, b);
        });
      case ShopSort.newest:
        final epoch = DateTime(2000);
        rows.sort(
          (a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch),
        );
      case ShopSort.priceLow:
        rows.sort((a, b) {
          final c = a.price.compareTo(b.price);
          return c != 0 ? c : byTitle(a, b);
        });
      case ShopSort.priceHigh:
        rows.sort((a, b) {
          final c = b.price.compareTo(a.price);
          return c != 0 ? c : byTitle(a, b);
        });
    }
    return rows;
  }

  @override
  bool operator ==(Object other) =>
      other is ShopFilters &&
      other.sort == sort &&
      other.price == price &&
      other.inStockOnly == inStockOnly &&
      other.deliverableOnly == deliverableOnly;

  @override
  int get hashCode => Object.hash(sort, price, inStockOnly, deliverableOnly);
}

// ---------------------------------------------------------------------------
// The cart (kept on the device, D-302)
// ---------------------------------------------------------------------------

/// One line of the device's cart: which size, how many, and what it looked
/// like when added (shown until the server's quote arrives).
@immutable
class CartLine {
  const CartLine({
    required this.variantId,
    required this.productSlug,
    required this.title,
    required this.variantLabel,
    required this.unitPrice,
    required this.quantity,
    this.tone = ShopTone.green,
    this.isFresh = false,
    this.image = '',
  });

  final int variantId;
  final String productSlug;
  final String title;
  final String variantLabel;
  final double unitPrice;
  final int quantity;
  final ShopTone tone;
  final bool isFresh;
  final String image;

  double get lineTotal => unitPrice * quantity;

  CartLine copyWith({int? quantity, double? unitPrice}) => CartLine(
    variantId: variantId,
    productSlug: productSlug,
    title: title,
    variantLabel: variantLabel,
    unitPrice: unitPrice ?? this.unitPrice,
    quantity: quantity ?? this.quantity,
    tone: tone,
    isFresh: isFresh,
    image: image,
  );

  Map<String, dynamic> toJson() => {
    'variant_id': variantId,
    'slug': productSlug,
    'title': title,
    'variant_label': variantLabel,
    'unit_price': unitPrice,
    'quantity': quantity,
    'tone': tone.name,
    'is_fresh': isFresh,
    'image': image,
  };

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
    variantId: _int(j['variant_id']),
    productSlug: _str(j['slug']),
    title: _str(j['title']),
    variantLabel: _str(j['variant_label']),
    unitPrice: _money(j['unit_price']),
    quantity: _int(j['quantity']),
    tone: ShopTone.parse(j['tone']),
    isFresh: j['is_fresh'] == true,
    image: _str(j['image']),
  );

  /// What the server prices: `[{variant_id, quantity}]`.
  Map<String, dynamic> toWire() => {
    'variant_id': variantId,
    'quantity': quantity,
  };
}

const maxCartQuantity = 50;

enum Fulfilment {
  delivery('delivery'),
  pickup('pickup');

  const Fulfilment(this.wire);

  final String wire;

  static Fulfilment? parse(Object? value) => switch (value) {
    'delivery' => Fulfilment.delivery,
    'pickup' => Fulfilment.pickup,
    _ => null,
  };
}

/// One line as the server priced it (`state`: ok, short, unavailable).
class QuoteLine {
  const QuoteLine({
    required this.variantId,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.available = 0,
    this.state = 'ok',
    this.title = '',
    this.variantLabel = '',
    this.isFresh = false,
  });

  final int variantId;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final int available;
  final String state;
  final String title;
  final String variantLabel;
  final bool isFresh;

  bool get ok => state == 'ok';

  factory QuoteLine.fromJson(Map<String, dynamic> j) => QuoteLine(
    variantId: _int(j['variant_id']),
    unitPrice: _money(j['unit_price']),
    quantity: _int(j['quantity']),
    lineTotal: _money(j['line_total']),
    available: _int(j['available']),
    state: _str(j['state']).isEmpty ? 'ok' : _str(j['state']),
    title: _str(j['title']),
    variantLabel: _str(j['variant_label']),
    isFresh: j['is_fresh'] == true,
  );
}

class ShopQuote {
  const ShopQuote({
    this.lines = const [],
    this.subtotal = 0,
    this.deliveryFee = 0,
    this.total = 0,
    this.currency = 'GHS',
    this.hasFresh = false,
    this.problems = const [],
    this.zone,
  });

  final List<QuoteLine> lines;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String currency;
  final bool hasFresh;

  /// out_of_stock, fresh_pickup_only, no_delivery_zone, no_pickup_centre.
  final List<String> problems;
  final DeliveryZone? zone;

  bool get ok => problems.isEmpty;

  QuoteLine? lineFor(int variantId) {
    for (final l in lines) {
      if (l.variantId == variantId) return l;
    }
    return null;
  }

  factory ShopQuote.fromJson(Map<String, dynamic> j) => ShopQuote(
    lines: [
      for (final l in j['lines'] as List? ?? const [])
        QuoteLine.fromJson(l as Map<String, dynamic>),
    ],
    subtotal: _money(j['subtotal']),
    deliveryFee: _money(j['delivery_fee']),
    total: _money(j['total']),
    currency: _str(j['currency']).isEmpty ? 'GHS' : _str(j['currency']),
    hasFresh: j['has_fresh'] == true,
    problems: [for (final p in j['problems'] as List? ?? const []) '$p'],
    zone: j['zone'] is Map<String, dynamic>
        ? DeliveryZone.fromJson(j['zone'] as Map<String, dynamic>)
        : null,
  );
}

// ---------------------------------------------------------------------------
// Checkout options (19.10–19.12)
// ---------------------------------------------------------------------------

class DeliveryZone {
  const DeliveryZone({
    required this.id,
    required this.name,
    required this.region,
    required this.fee,
    this.minDays = 2,
    this.maxDays = 3,
  });

  final int id;

  /// "Accra and Tema".
  final String name;

  /// "Greater Accra": the address's region picks the zone (D-304).
  final String region;
  final double fee;
  final int minDays;
  final int maxDays;

  factory DeliveryZone.fromJson(Map<String, dynamic> j) => DeliveryZone(
    id: _int(j['id']),
    name: _str(j['name']),
    region: _str(j['region']),
    fee: _money(j['fee']),
    minDays: _int(j['min_days']),
    maxDays: _int(j['max_days']),
  );
}

class PickupCentre {
  const PickupCentre({
    required this.id,
    required this.name,
    this.centreId = 0,
    this.area = '',
    this.location = '',
    this.address = '',
    this.deskHours = '',
    this.readyDate,
    this.latitude,
    this.longitude,
    this.isMine = false,
  });

  final int id;
  final int centreId;
  final String name;
  final String area;
  final String location;
  final String address;
  final String deskHours;
  final DateTime? readyDate;
  final double? latitude;
  final double? longitude;
  final bool isMine;

  factory PickupCentre.fromJson(Map<String, dynamic> j) => PickupCentre(
    id: _int(j['id']),
    centreId: _int(j['centre_id']),
    name: _str(j['name']),
    area: _str(j['area']),
    location: _str(j['location']),
    address: _str(j['address']),
    deskHours: _str(j['desk_hours']),
    readyDate: _day(j['ready_date']),
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    isMine: j['is_mine'] == true,
  );
}

class CheckoutOptions {
  const CheckoutOptions({
    this.zones = const [],
    this.pickupCentres = const [],
    this.holdMinutes = 30,
    this.pickupHoldDays = 7,
  });

  final List<DeliveryZone> zones;
  final List<PickupCentre> pickupCentres;
  final int holdMinutes;
  final int pickupHoldDays;

  DeliveryZone? zoneFor(String region) {
    for (final z in zones) {
      if (z.region.toLowerCase() == region.trim().toLowerCase()) return z;
    }
    return null;
  }

  factory CheckoutOptions.fromJson(Map<String, dynamic> j) => CheckoutOptions(
    zones: [
      for (final z in j['zones'] as List? ?? const [])
        DeliveryZone.fromJson(z as Map<String, dynamic>),
    ],
    pickupCentres: [
      for (final c in j['pickup_centres'] as List? ?? const [])
        PickupCentre.fromJson(c as Map<String, dynamic>),
    ],
    holdMinutes: _int(j['hold_minutes']) == 0 ? 30 : _int(j['hold_minutes']),
    pickupHoldDays: _int(j['pickup_hold_days']) == 0
        ? 7
        : _int(j['pickup_hold_days']),
  );
}

/// Where a delivery goes (19.11). GhanaPost GPS is optional.
@immutable
class DeliveryAddress {
  const DeliveryAddress({
    this.region = '',
    this.area = '',
    this.addressLine = '',
    this.landmark = '',
    this.gps = '',
  });

  final String region;
  final String area;
  final String addressLine;
  final String landmark;
  final String gps;

  bool get isEmpty => region.isEmpty && area.isEmpty && addressLine.isEmpty;

  String get oneLine =>
      [addressLine, area].where((s) => s.trim().isNotEmpty).join(', ');

  Map<String, dynamic> toJson() => {
    'region': region,
    'area': area,
    'address_line': addressLine,
    'landmark': landmark,
    'ghanapost_gps': gps,
  };

  factory DeliveryAddress.fromJson(Map<String, dynamic> j) => DeliveryAddress(
    region: _str(j['region']),
    area: _str(j['area']),
    addressLine: _str(j['address_line']),
    landmark: _str(j['landmark']),
    gps: _str(j['ghanapost_gps']),
  );
}

/// The checks the address and contact forms make before the server does.
abstract final class ShopChecks {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?[0-9 ()-]{9,18}$');
  static final _gps = RegExp(r'^[A-Za-z]{2}-?\d{3,4}-?\d{3,4}$');

  static bool nameOk(String v) => v.trim().length >= 2;
  static bool emailOk(String v) => _email.hasMatch(v.trim());
  static bool phoneOk(String v) =>
      _phone.hasMatch(v.trim()) && v.replaceAll(RegExp(r'\D'), '').length >= 9;
  static bool areaOk(String v) => v.trim().length >= 2;
  static bool streetOk(String v) => v.trim().length >= 3;

  /// Optional: empty is fine.
  static bool gpsOk(String v) => v.trim().isEmpty || _gps.hasMatch(v.trim());
}

// ---------------------------------------------------------------------------
// Orders (19.16–19.22)
// ---------------------------------------------------------------------------

enum OrderStatus {
  pendingPayment('pending_payment'),
  paid('paid'),
  packed('packed'),
  readyForPickup('ready_for_pickup'),
  outForDelivery('out_for_delivery'),
  delivered('delivered'),
  collected('collected'),
  expired('expired'),
  cancelled('cancelled'),
  refundDue('refund_due'),
  refunded('refunded');

  const OrderStatus(this.wire);

  final String wire;

  static OrderStatus parse(Object? value) => OrderStatus.values.firstWhere(
    (s) => s.wire == value,
    orElse: () => OrderStatus.pendingPayment,
  );

  /// Still on its way to the customer (19.18 "On the way").
  bool get onTheWay => switch (this) {
    OrderStatus.paid ||
    OrderStatus.packed ||
    OrderStatus.readyForPickup ||
    OrderStatus.outForDelivery ||
    OrderStatus.refundDue => true,
    _ => false,
  };
}

class OrderItem {
  const OrderItem({
    required this.title,
    required this.quantity,
    required this.lineTotal,
    this.variantLabel = '',
    this.unitPrice = 0,
    this.productSlug = '',
    this.variantId,
    this.tone = ShopTone.green,
    this.isFresh = false,
    this.image = '',
  });

  final String title;
  final String variantLabel;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String productSlug;
  final int? variantId;
  final ShopTone tone;
  final bool isFresh;
  final String image;

  /// "Wildflower honey, 500 g".
  String get fullTitle =>
      variantLabel.isEmpty ? title : '$title, $variantLabel';

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    title: _str(j['title']),
    variantLabel: _str(j['variant_label']),
    quantity: _int(j['quantity']),
    unitPrice: _money(j['unit_price']),
    lineTotal: _money(j['line_total']),
    productSlug: _str(j['product_slug']),
    variantId: j['variant_id'] is int ? j['variant_id'] as int : null,
    tone: ShopTone.parse(j['tone']),
    isFresh: j['is_fresh'] == true,
    image: _str(j['image']),
  );
}

enum TrackState { done, now, todo }

/// A tracking step staff mark in the admin (19.20, D-73).
class TrackStep {
  const TrackStep({required this.key, required this.state, this.at});

  /// placed, paid, packed, out_for_delivery / ready_for_pickup,
  /// delivered / collected.
  final String key;
  final TrackState state;
  final DateTime? at;

  factory TrackStep.fromJson(Map<String, dynamic> j) => TrackStep(
    key: _str(j['key']),
    state: switch (j['state']) {
      'done' => TrackState.done,
      'now' => TrackState.now,
      _ => TrackState.todo,
    },
    at: _date(j['at']),
  );
}

class ShopOrder {
  const ShopOrder({
    required this.reference,
    required this.status,
    required this.fulfilment,
    required this.total,
    this.createdAt,
    this.paidAt,
    this.items = const [],
    this.itemsCount = 0,
    this.subtotal = 0,
    this.deliveryFee = 0,
    this.currency = 'GHS',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address,
    this.zoneName = '',
    this.pickupCentre,
    this.expectedFrom,
    this.expectedTo,
    this.pickupCode = '',
    this.heldUntil,
    this.receiptNumber = '',
    this.channel = '',
    this.last4 = '',
    this.paystackReference = '',
    this.riderName = '',
    this.riderPhone = '',
    this.steps = const [],
    this.canCancel = false,
    this.refundReason = '',
    this.refundedAt,
    this.expiresAt,
    this.holdActive = false,
    this.accessToken = '',
  });

  /// JCF-SHOP-YYYY-NNNN.
  final String reference;
  final OrderStatus status;
  final Fulfilment fulfilment;
  final double total;
  final DateTime? createdAt;
  final DateTime? paidAt;
  final List<OrderItem> items;
  final int itemsCount;
  final double subtotal;
  final double deliveryFee;
  final String currency;
  final String name;
  final String email;
  final String phone;
  final DeliveryAddress? address;
  final String zoneName;
  final PickupCentre? pickupCentre;
  final DateTime? expectedFrom;
  final DateTime? expectedTo;

  /// Shown once the order is ready (D-74).
  final String pickupCode;
  final DateTime? heldUntil;

  /// SR-YYYY-NNNNN, a sales receipt (D-306).
  final String receiptNumber;
  final String channel;
  final String last4;
  final String paystackReference;
  final String riderName;
  final String riderPhone;
  final List<TrackStep> steps;
  final bool canCancel;

  /// sold_out, cancelled, return.
  final String refundReason;
  final DateTime? refundedAt;
  final DateTime? expiresAt;
  final bool holdActive;

  /// A guest's key to this order; returned only when it is made.
  final String accessToken;

  bool get isPaid => paidAt != null;
  bool get isPickup => fulfilment == Fulfilment.pickup;

  factory ShopOrder.fromJson(Map<String, dynamic> j) {
    final payment = j['payment'] as Map<String, dynamic>?;
    final rider = j['rider'] as Map<String, dynamic>?;
    final zone = j['zone'] as Map<String, dynamic>?;
    return ShopOrder(
      reference: _str(j['reference']),
      status: OrderStatus.parse(j['status']),
      fulfilment: Fulfilment.parse(j['fulfilment']) ?? Fulfilment.delivery,
      total: _money(j['total']),
      createdAt: _date(j['created_at']),
      paidAt: _date(j['paid_at']),
      items: [
        for (final i in j['items'] as List? ?? const [])
          OrderItem.fromJson(i as Map<String, dynamic>),
      ],
      itemsCount: _int(j['items_count']),
      subtotal: _money(j['subtotal']),
      deliveryFee: _money(j['delivery_fee']),
      currency: _str(j['currency']).isEmpty ? 'GHS' : _str(j['currency']),
      name: _str(j['name']),
      email: _str(j['email']),
      phone: _str(j['phone']),
      address: j['address'] is Map<String, dynamic>
          ? DeliveryAddress.fromJson(j['address'] as Map<String, dynamic>)
          : null,
      zoneName: _str(zone?['name']),
      pickupCentre: j['pickup_centre'] is Map<String, dynamic>
          ? PickupCentre.fromJson(j['pickup_centre'] as Map<String, dynamic>)
          : null,
      expectedFrom: _day(j['expected_from']),
      expectedTo: _day(j['expected_to']),
      pickupCode: _str(j['pickup_code']),
      heldUntil: _day(j['held_until']),
      receiptNumber: _str(j['receipt_number']),
      channel: _str(payment?['channel']),
      last4: _str(payment?['last4']),
      paystackReference: _str(j['paystack_reference']),
      riderName: _str(rider?['name']),
      riderPhone: _str(rider?['phone']),
      steps: [
        for (final s in j['steps'] as List? ?? const [])
          TrackStep.fromJson(s as Map<String, dynamic>),
      ],
      canCancel: j['can_cancel'] == true,
      refundReason: _str(j['refund_reason']),
      refundedAt: _date(j['refunded_at']),
      expiresAt: _date(j['expires_at']),
      holdActive: j['hold_active'] == true,
      accessToken: _str(j['access_token']),
    );
  }
}

/// My orders (19.18): on their way first, then earlier, newest first.
List<(bool onTheWay, List<ShopOrder> orders)> groupOrders(
  List<ShopOrder> orders,
) {
  final epoch = DateTime(2000);
  final sorted = [...orders]
    ..sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
  final now = [
    for (final o in sorted)
      if (o.status.onTheWay) o,
  ];
  final earlier = [
    for (final o in sorted)
      if (!o.status.onTheWay) o,
  ];
  return [
    if (now.isNotEmpty) (true, now),
    if (earlier.isNotEmpty) (false, earlier),
  ];
}
