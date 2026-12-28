// The shop from the JIVA API (`/v1/shop/…`), read into the app's shop
// models so the screens stay as they are.
//
// JIVA sends money in minor units (`price_minor: 2500` is GHS 25.00),
// statuses, kinds and tones in upper case, and UUID ids. A guest's order
// answers once with `access_key`, sent back as `X-Shop-Order-Key`. Receipt
// PDFs are not in JIVA yet (D-401): [ShopRepository.canDownloadPdf].

import '../payments/payment_models.dart';
import 'shop_models.dart';

double _money(Object? minor) => minor is num ? minor / 100 : 0;

/// Major units (what the app shows) to JIVA's minor units.
int toMinor(double amount) => (amount * 100).round();

int _int(Object? value) => value is num ? value.toInt() : 0;

String _str(Object? value) => value is String ? value : '';

/// JIVA's upper-case codes as the app's lower-case wire values.
String _low(Object? value) => _str(value).toLowerCase();

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

DateTime? _day(Object? value) {
  final d = value is String ? DateTime.tryParse(value) : null;
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

List<Map<String, dynamic>> _maps(Object? value) => value is List
    ? [
        for (final v in value)
          if (v is Map<String, dynamic>) v,
      ]
    : const [];

Map<String, dynamic>? _map(Object? value) =>
    value is Map<String, dynamic> ? value : null;

/// JIVA's refusal and problem codes as the app knows them.
String shopCode(Object? code) => switch (_low(code)) {
  'no_pickup_point' => 'no_pickup_centre',
  final c => c,
};

ShopCategory categoryFromJiva(Map<String, dynamic> j) => ShopCategory(
  id: _str(j['id']),
  slug: _str(j['slug']),
  name: _str(j['name']),
  tone: ShopTone.parse(_low(j['tone'])),
  productsCount: _int(j['products_count']),
  pickupOnly: j['pickup_only'] == true,
);

ShopProduct productFromJiva(Map<String, dynamic> j) {
  final category = _map(j['category']) ?? const {};
  return ShopProduct(
    id: _str(j['id']),
    slug: _str(j['slug']),
    title: _str(j['title']),
    price: _money(j['price_minor']),
    categorySlug: _str(category['slug']),
    categoryName: _str(category['name']),
    tone: ShopTone.parse(_low(j['tone'])),
    image: _str(j['image']),
    size: _str(j['size']),
    defaultVariantId: j['default_variant_id'] as String?,
    variantsCount: _int(j['variants_count']),
    inStock: j['in_stock'] != false,
    isFresh: j['is_fresh'] == true,
    restockNote: _str(j['restock_note']),
    popularity: _int(j['popularity']),
    createdAt: _date(j['created_at']),
    boughtAt: _date(j['bought_at']),
  );
}

ShopProductDetail productDetailFromJiva(Map<String, dynamic> j) =>
    ShopProductDetail(
      product: productFromJiva(j),
      description: _str(j['description']),
      originNote: _str(j['origin_note']),
      variants: [
        for (final v in _maps(j['variants']))
          ShopVariant(
            id: _str(v['id']),
            label: _str(v['label']),
            price: _money(v['price_minor']),
            stock: _int(v['stock']),
          ),
      ],
      images: [
        for (final i in _maps(j['images']))
          ShopImage(
            url: _str(i['url']),
            caption: _str(i['caption']),
            alt: _str(i['alt']),
          ),
      ],
    );

ShopHome shopHomeFromJiva(Map<String, dynamic> j) => ShopHome(
  categories: [for (final c in _maps(j['categories'])) categoryFromJiva(c)],
  popular: [for (final p in _maps(j['popular'])) productFromJiva(p)],
  buyAgain: [for (final p in _maps(j['buy_again'])) productFromJiva(p)],
);

DeliveryZone zoneFromJiva(Map<String, dynamic> j) => DeliveryZone(
  id: _str(j['id']),
  name: _str(j['name']),
  region: _str(j['region']),
  fee: _money(j['fee_minor']),
  minDays: _int(j['min_days']),
  maxDays: _int(j['max_days']),
);

PickupCentre pickupFromJiva(Map<String, dynamic> j) => PickupCentre(
  id: _str(j['id']),
  centreId: _str(j['centre_id']),
  name: _str(j['name']),
  area: _str(j['area']),
  location: _str(j['area']),
  address: _str(j['address']),
  deskHours: _str(j['desk_hours']),
  readyDate: _day(j['ready_date']),
  latitude: (j['latitude'] as num?)?.toDouble(),
  longitude: (j['longitude'] as num?)?.toDouble(),
  isMine: j['is_mine'] == true,
);

CheckoutOptions optionsFromJiva(Map<String, dynamic> j) => CheckoutOptions(
  zones: [for (final z in _maps(j['zones'])) zoneFromJiva(z)],
  pickupCentres: [
    for (final c in _maps(j['pickup_centres'])) pickupFromJiva(c),
  ],
  holdMinutes: _int(j['hold_minutes']) == 0 ? 30 : _int(j['hold_minutes']),
  pickupHoldDays: _int(j['pickup_hold_days']) == 0
      ? 7
      : _int(j['pickup_hold_days']),
);

ShopQuote quoteFromJiva(Map<String, dynamic> j) {
  final zone = _map(j['zone']);
  return ShopQuote(
    lines: [
      for (final l in _maps(j['lines']))
        QuoteLine(
          variantId: _str(l['variant_id']),
          unitPrice: _money(l['unit_price_minor']),
          quantity: _int(l['quantity']),
          lineTotal: _money(l['line_total_minor']),
          available: _int(l['available']),
          state: _low(l['state']).isEmpty ? 'ok' : _low(l['state']),
          title: _str(l['title']),
          variantLabel: _str(l['variant_label']),
          isFresh: l['is_fresh'] == true,
        ),
    ],
    subtotal: _money(j['subtotal_minor']),
    deliveryFee: _money(j['delivery_fee_minor']),
    total: _money(j['total_minor']),
    currency: _str(j['currency']).isEmpty ? 'GHS' : _str(j['currency']),
    hasFresh: j['has_fresh'] == true,
    problems: [for (final p in j['problems'] as List? ?? const []) shopCode(p)],
    zone: zone == null ? null : zoneFromJiva(zone),
  );
}

ShopOrder orderFromJiva(Map<String, dynamic> j) {
  final payment = _map(j['payment']);
  final rider = _map(j['rider']);
  final zone = _map(j['zone']);
  final address = _map(j['address']);
  final pickup = _map(j['pickup_centre']);
  return ShopOrder(
    reference: _str(j['reference']),
    status: OrderStatus.parse(_low(j['status'])),
    fulfilment: Fulfilment.parse(_low(j['fulfilment'])) ?? Fulfilment.delivery,
    total: _money(j['total_minor']),
    createdAt: _date(j['created_at']),
    paidAt: _date(j['paid_at']),
    items: [
      for (final i in _maps(j['items']))
        OrderItem(
          title: _str(i['title']),
          variantLabel: _str(i['variant_label']),
          quantity: _int(i['quantity']),
          unitPrice: _money(i['unit_price_minor']),
          lineTotal: _money(i['line_total_minor']),
          productSlug: _str(i['product_slug']),
          variantId: i['variant_id'] as String?,
          tone: ShopTone.parse(_low(i['tone'])),
          isFresh: i['is_fresh'] == true,
          image: _str(i['image']),
        ),
    ],
    itemsCount: _int(j['items_count']),
    subtotal: _money(j['subtotal_minor']),
    deliveryFee: _money(j['delivery_fee_minor']),
    currency: _str(j['currency']).isEmpty ? 'GHS' : _str(j['currency']),
    name: _str(j['name']),
    email: _str(j['email']),
    phone: _str(j['phone']),
    address: address == null ? null : DeliveryAddress.fromJson(address),
    zoneName: _str(zone?['name']),
    pickupCentre: pickup == null ? null : pickupFromJiva(pickup),
    expectedFrom: _day(j['expected_from']),
    expectedTo: _day(j['expected_to']),
    pickupCode: _str(j['pickup_code']),
    heldUntil: _day(j['held_until']),
    receiptNumber: _str(j['receipt_number']),
    channel: _str(payment?['channel']),
    last4: _str(payment?['last4']),
    paystackReference: _str(j['receipt_number']),
    riderName: _str(rider?['name']),
    riderPhone: _str(rider?['phone']),
    steps: [
      for (final s in _maps(j['steps']))
        TrackStep(
          key: _str(s['key']),
          state: switch (s['state']) {
            'done' => TrackState.done,
            'now' => TrackState.now,
            _ => TrackState.todo,
          },
          at: _date(s['at']),
        ),
    ],
    canCancel: j['can_cancel'] == true,
    refundReason: _low(j['refund_reason']),
    refundedAt: _date(j['refunded_at']),
    expiresAt: _date(j['expires_at']),
    holdActive: j['hold_active'] == true,
    accessToken: _str(j['access_key']),
  );
}

PaymentCheckout payFromJiva(Map<String, dynamic> j) => PaymentCheckout(
  authorizationUrl: _str(j['checkout_url']),
  reference: _str(j['reference']),
  callbackUrl: _str(j['callback_url']),
);

/// `POST shop/orders/<ref>/verify` as the shared checkout's status.
PaymentStatus shopStatusFromJiva(Map<String, dynamic> j) {
  final payment = _map(j['payment']);
  return PaymentStatus(
    state: switch (j['state']) {
      'CONFIRMED' => PaymentState.confirmed,
      'FAILED' => PaymentState.failed,
      'EXPIRED' => PaymentState.expired,
      'CANCELLED' => PaymentState.cancelled,
      'PAID_NOT_CONFIRMED' => PaymentState.paidNotConfirmed,
      _ => PaymentState.pending,
    },
    reason: _str(j['reason']),
    amount: _money(j['amount_minor']),
    currency: _str(j['currency']).isEmpty ? 'GHS' : _str(j['currency']),
    expiresAt: _date(j['expires_at']),
    holdActive: j['hold_active'] == true,
    receiptNumber: _str(j['receipt_number']),
    paidChannel: _str(payment?['channel']),
    last4: _str(payment?['last4']),
  );
}
