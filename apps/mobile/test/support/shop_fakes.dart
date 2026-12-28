import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart' show Member;
import 'package:jcf_mobile/features/auth/auth_controller.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';
import 'package:jcf_mobile/features/programs/registration_services.dart';
import 'package:jcf_mobile/features/shop/shop_models.dart';
import 'package:jcf_mobile/features/shop/shop_order_screens.dart';
import 'package:jcf_mobile/features/shop/shop_repository.dart';
import 'package:jcf_mobile/features/shop/shop_routes.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

/// Fakes and harness for JCF Organic (design 19): no network, no plugin,
/// the checkout's web view and clock faked, the device store in memory,
/// "now" fixed at Thursday 3 December 2026, 9 AM.

final shopToday = DateTime(2026, 12, 3, 9);

const shopper = Member(
  id: '7',
  fullName: 'Ama Owusu',
  email: 'ama@example.com',
  phone: '+233 20 000 0182',
  isMember: true,
  isStudent: false,
  centre: 'Accra Centre',
);

ShopProduct product(
  String slug,
  String title,
  double price, {
  String variant = '1',
  String size = '',
  bool inStock = true,
  bool fresh = false,
  int popularity = 0,
  String category = 'herbs-teas',
  String categoryName = 'Herbs & teas',
  ShopTone tone = ShopTone.green,
  DateTime? created,
  String restock = '',
}) => ShopProduct(
  id: variant,
  slug: slug,
  title: title,
  price: price,
  size: size,
  defaultVariantId: variant,
  inStock: inStock,
  isFresh: fresh,
  popularity: popularity,
  categorySlug: category,
  categoryName: categoryName,
  tone: tone,
  createdAt: created,
  restockNote: restock,
);

final honey = product(
  'wildflower-honey',
  'Wildflower honey',
  85,
  variant: '11',
  size: '500 g',
  popularity: 90,
  category: 'honey',
  categoryName: 'Honey & spreads',
  tone: ShopTone.honey,
);
final moringa = product(
  'moringa-leaf-powder',
  'Moringa leaf powder',
  45,
  variant: '21',
  size: '200 g',
  popularity: 70,
  created: DateTime(2026, 10, 1),
);
final lemongrass = product(
  'lemongrass-tea',
  'Lemongrass tea',
  30,
  variant: '22',
  size: '25 bags',
  popularity: 50,
  created: DateTime(2026, 11, 20),
);
final hibiscus = product(
  'hibiscus-leaves',
  'Hibiscus (sobolo) leaves',
  25,
  variant: '23',
  size: '250 g',
  popularity: 40,
  tone: ShopTone.rose,
  created: DateTime(2026, 9, 1),
);
final ginger = product(
  'ginger-turmeric-tea',
  'Ginger & turmeric tea',
  35,
  variant: '24',
  size: '25 bags',
  inStock: false,
  popularity: 80,
  restock: 'back in January',
);
final basket = product(
  'weekly-vegetable-basket',
  'Weekly vegetable basket',
  120,
  variant: '31',
  fresh: true,
  popularity: 60,
  category: 'fresh-produce',
  categoryName: 'Fresh produce',
  tone: ShopTone.fresh,
);

const zones = [
  DeliveryZone(
    id: '1',
    name: 'Accra and Tema',
    region: 'Greater Accra',
    fee: 25,
    minDays: 2,
    maxDays: 3,
  ),
  DeliveryZone(id: '2', name: 'Kumasi', region: 'Ashanti', fee: 40),
];

final centres = [
  PickupCentre(
    id: '1',
    centreId: '4',
    name: 'Accra Centre',
    area: 'East Legon',
    location: 'Accra',
    deskHours: 'Mon–Sat, 9 AM – 5 PM',
    readyDate: DateTime(2026, 12, 4),
    latitude: 5.63,
    longitude: -0.16,
    isMine: true,
  ),
  PickupCentre(
    id: '2',
    centreId: '5',
    name: 'Kumasi Centre',
    area: 'Adum',
    location: 'Kumasi',
    deskHours: 'Mon–Sat, 9 AM – 5 PM',
    readyDate: DateTime(2026, 12, 7),
  ),
];

ShopOrder anOrder({
  String reference = 'JCF-SHOP-2026-0042',
  OrderStatus status = OrderStatus.outForDelivery,
  Fulfilment fulfilment = Fulfilment.delivery,
  String pickupCode = '',
  String rider = 'Kwame',
  DateTime? created,
  String refundReason = '',
  bool paid = true,
  bool canCancel = false,
}) {
  final pickup = fulfilment == Fulfilment.pickup;
  return ShopOrder(
    reference: reference,
    status: status,
    fulfilment: fulfilment,
    total: pickup ? 195 : 280,
    subtotal: pickup ? 195 : 255,
    deliveryFee: pickup ? 0 : 25,
    createdAt: created ?? DateTime(2026, 12, 3, 16, 20),
    paidAt: paid ? DateTime(2026, 12, 3, 16, 21) : null,
    name: 'Ama Owusu',
    phone: '+233200000182',
    items: pickup
        ? const [
            OrderItem(
              title: 'Weekly vegetable basket',
              quantity: 1,
              lineTotal: 120,
              tone: ShopTone.fresh,
              isFresh: true,
            ),
            OrderItem(
              title: 'Free-range eggs',
              variantLabel: 'tray of 30',
              quantity: 1,
              lineTotal: 75,
            ),
          ]
        : const [
            OrderItem(
              title: 'Wildflower honey',
              variantLabel: '500 g',
              quantity: 2,
              lineTotal: 170,
              tone: ShopTone.honey,
            ),
            OrderItem(
              title: 'Moringa leaf powder',
              variantLabel: '200 g',
              quantity: 1,
              lineTotal: 45,
            ),
            OrderItem(
              title: 'Unrefined shea butter',
              variantLabel: '250 g',
              quantity: 1,
              lineTotal: 40,
              tone: ShopTone.shea,
            ),
          ],
    itemsCount: pickup ? 2 : 4,
    address: pickup
        ? null
        : const DeliveryAddress(
            region: 'Greater Accra',
            area: 'East Legon',
            addressLine: 'House 14, Example Close',
            landmark: 'Opposite the blue kiosk',
          ),
    pickupCentre: pickup ? centres.first : null,
    expectedFrom: pickup ? DateTime(2026, 12, 4) : DateTime(2026, 12, 7),
    expectedTo: pickup ? DateTime(2026, 12, 4) : DateTime(2026, 12, 8),
    pickupCode: pickupCode,
    heldUntil: pickupCode.isEmpty ? null : DateTime(2026, 12, 10),
    receiptNumber: paid ? 'SR-2026-00042' : '',
    channel: 'mobile_money',
    last4: '0182',
    paystackReference: '$reference-AB12CD',
    riderName: status == OrderStatus.outForDelivery ? rider : '',
    riderPhone: status == OrderStatus.outForDelivery ? '+233241112222' : '',
    canCancel: canCancel,
    refundReason: refundReason,
    steps: pickup
        ? [
            TrackStep(
              key: 'placed',
              state: TrackState.done,
              at: DateTime(2026, 12, 2, 10),
            ),
            TrackStep(
              key: 'paid',
              state: TrackState.done,
              at: DateTime(2026, 12, 2, 10, 1),
            ),
            TrackStep(
              key: 'packed',
              state: TrackState.done,
              at: DateTime(2026, 12, 3, 8),
            ),
            TrackStep(
              key: 'ready_for_pickup',
              state: pickupCode.isEmpty ? TrackState.now : TrackState.done,
            ),
            const TrackStep(key: 'collected', state: TrackState.todo),
          ]
        : [
            TrackStep(
              key: 'placed',
              state: TrackState.done,
              at: DateTime(2026, 12, 3, 16, 20),
            ),
            TrackStep(
              key: 'paid',
              state: TrackState.done,
              at: DateTime(2026, 12, 3, 16, 21),
            ),
            TrackStep(
              key: 'packed',
              state: TrackState.done,
              at: DateTime(2026, 12, 4, 11, 40),
            ),
            TrackStep(
              key: 'out_for_delivery',
              state: TrackState.now,
              at: DateTime(2026, 12, 7, 10, 5),
            ),
            const TrackStep(key: 'delivered', state: TrackState.todo),
          ],
  );
}

class FakeShopRepository extends ShopRepository {
  FakeShopRepository() : super(Dio());

  /// The server's prices and stock by variant id.
  final prices = <String, double>{
    '11': 85,
    '21': 45,
    '22': 30,
    '23': 25,
    '24': 35,
    '31': 120,
  };
  final stock = <String, int>{
    '11': 5,
    '21': 9,
    '22': 9,
    '23': 9,
    '24': 0,
    '31': 2,
  };
  final fresh = <String>{'31'};
  List<ShopProduct> popular = [honey, moringa, basket, lemongrass];
  List<ShopProduct> teas = [moringa, lemongrass, hibiscus, ginger];
  List<ShopProduct> buyAgain = const [];
  List<ShopOrder> myOrders = [
    anOrder(),
    anOrder(
      reference: 'JCF-SHOP-2026-0038',
      status: OrderStatus.readyForPickup,
      fulfilment: Fulfilment.pickup,
      pickupCode: '4729',
      created: DateTime(2026, 12, 2),
    ),
    anOrder(
      reference: 'JCF-SHOP-2026-0031',
      status: OrderStatus.delivered,
      created: DateTime(2026, 11, 14),
    ),
    anOrder(
      reference: 'JCF-SHOP-2026-0027',
      status: OrderStatus.refundDue,
      refundReason: 'sold_out',
      created: DateTime(2026, 11, 2),
    ),
  ];
  final details = <String, ShopProductDetail>{};
  List<PaymentStatus> statuses = const [
    PaymentStatus(state: PaymentState.confirmed, amount: 280),
  ];
  String? refuseCreate;
  bool failQuote = false;
  int statusChecks = 0;
  final quotes = <(List<String>, Fulfilment?, String, String?)>[];
  final created = <OrderRequest>[];
  final paid = <(String, PaymentChannel)>[];
  final cancelled = <String>[];
  final pdfs = <String>[];
  String? cancelRefusal;

  @override
  Future<ShopHome> home() async => ShopHome(
    categories: const [
      ShopCategory(
        slug: 'fresh-produce',
        name: 'Fresh produce',
        productsCount: 9,
        pickupOnly: true,
        tone: ShopTone.fresh,
      ),
      ShopCategory(
        slug: 'honey',
        name: 'Honey',
        productsCount: 5,
        tone: ShopTone.honey,
      ),
      ShopCategory(
        slug: 'herbs-teas',
        name: 'Herbs & teas',
        productsCount: 12,
        tone: ShopTone.lime,
      ),
      ShopCategory(
        slug: 'grains',
        name: 'Grains',
        productsCount: 6,
        tone: ShopTone.grain,
      ),
    ],
    popular: popular,
    buyAgain: buyAgain,
  );

  @override
  Future<List<ShopCategory>> categories() async => (await home()).categories;

  @override
  Future<List<ShopProduct>> products({
    String category = '',
    String query = '',
  }) async {
    if (query.isNotEmpty) {
      return {
        for (final p in [...popular, ...teas])
          if (p.title.toLowerCase().contains(query.toLowerCase())) p,
      }.toList();
    }
    return category == 'herbs-teas' ? teas : popular;
  }

  @override
  Future<ShopProductDetail> product(String slug) async =>
      details[slug] ??
      ShopProductDetail(
        product: honey,
        description: 'Raw, unfiltered honey from hives on the farm.',
        originNote: 'Aburi farm · harvested November 2026',
        variants: const [
          ShopVariant(id: '10', label: '250 g', price: 45, stock: 4),
          ShopVariant(id: '11', label: '500 g', price: 85, stock: 5),
          ShopVariant(id: '12', label: '1 kg', price: 160, stock: 0),
        ],
        images: const [
          ShopImage(url: '', caption: 'The hives sit at the top of the farm.'),
          ShopImage(url: '', caption: 'Wildflowers near the hives.'),
        ],
      );

  @override
  Future<CheckoutOptions> checkoutOptions() async =>
      CheckoutOptions(zones: zones, pickupCentres: centres);

  ShopQuote _quote(
    List<CartLine> lines, {
    Fulfilment? fulfilment,
    String region = '',
    String? pickupCentreId,
  }) {
    final out = <QuoteLine>[];
    var subtotal = 0.0;
    var hasFresh = false;
    for (final l in lines) {
      final price = prices[l.variantId];
      final left = stock[l.variantId] ?? 0;
      final state = price == null
          ? 'unavailable'
          : left >= l.quantity
          ? 'ok'
          : left > 0
          ? 'short'
          : 'unavailable';
      final total = state == 'ok' ? price! * l.quantity : 0.0;
      subtotal += total;
      if (fresh.contains(l.variantId)) hasFresh = true;
      out.add(
        QuoteLine(
          variantId: l.variantId,
          unitPrice: price ?? 0,
          quantity: l.quantity,
          lineTotal: total,
          available: left,
          state: state,
          title: price == null ? '' : l.title,
          isFresh: fresh.contains(l.variantId),
        ),
      );
    }
    final problems = <String>[
      if (out.any((l) => !l.ok)) 'out_of_stock',
      if (fulfilment == Fulfilment.delivery && hasFresh) 'fresh_pickup_only',
    ];
    DeliveryZone? zone;
    for (final z in zones) {
      if (z.region == region) zone = z;
    }
    final fee = fulfilment == Fulfilment.delivery ? (zone?.fee ?? 0) : 0.0;
    return ShopQuote(
      lines: out,
      subtotal: subtotal,
      deliveryFee: fee,
      total: subtotal + fee,
      hasFresh: hasFresh,
      problems: problems,
      zone: zone,
    );
  }

  @override
  Future<ShopQuote> quote(
    List<CartLine> lines, {
    Fulfilment? fulfilment,
    String region = '',
    String? pickupCentreId,
  }) async {
    quotes.add((
      [for (final l in lines) l.variantId],
      fulfilment,
      region,
      pickupCentreId,
    ));
    if (failQuote) throw Exception('offline');
    return _quote(
      lines,
      fulfilment: fulfilment,
      region: region,
      pickupCentreId: pickupCentreId,
    );
  }

  @override
  Future<ShopOrder> createOrder(OrderRequest request) async {
    created.add(request);
    final code = refuseCreate;
    if (code != null) {
      refuseCreate = null;
      throw ShopRefused(
        code,
        quote: _quote(request.lines, fulfilment: request.fulfilment),
      );
    }
    final q = _quote(
      request.lines,
      fulfilment: request.fulfilment,
      region: request.address.region,
    );
    return ShopOrder(
      reference: 'JCF-SHOP-2026-00${40 + created.length}',
      status: OrderStatus.pendingPayment,
      fulfilment: request.fulfilment,
      total: q.total,
      subtotal: q.subtotal,
      deliveryFee: q.deliveryFee,
      name: request.name,
      itemsCount: request.lines.fold(0, (s, l) => s + l.quantity),
      address: request.fulfilment == Fulfilment.delivery
          ? request.address
          : null,
      pickupCentre: request.fulfilment == Fulfilment.pickup
          ? centres.first
          : null,
      expiresAt: shopToday.add(const Duration(minutes: 30)),
      holdActive: true,
      accessToken: 'tok${created.length}',
    );
  }

  @override
  Future<PaymentCheckout> pay(String reference, PaymentChannel channel) async {
    paid.add((reference, channel));
    return PaymentCheckout(
      authorizationUrl: 'https://checkout.paystack.com/s${paid.length}',
      reference: '$reference-P${paid.length}',
      callbackUrl: 'https://api.example.com/payments/return/',
    );
  }

  @override
  Future<PaymentStatus> status(String reference) async {
    final i = statusChecks++;
    return statuses[i < statuses.length ? i : statuses.length - 1];
  }

  @override
  Future<List<ShopOrder>> orders() async => myOrders;

  @override
  Future<ShopOrder> order(String reference) async {
    for (final o in myOrders) {
      if (o.reference == reference) return o;
    }
    for (final r in created) {
      final ref = 'JCF-SHOP-2026-00${40 + created.indexOf(r) + 1}';
      if (ref == reference) {
        return ShopOrder(
          reference: ref,
          status: OrderStatus.paid,
          fulfilment: r.fulfilment,
          total: _quote(
            r.lines,
            fulfilment: r.fulfilment,
            region: r.address.region,
          ).total,
          name: r.name,
          paidAt: shopToday,
          address: r.fulfilment == Fulfilment.delivery ? r.address : null,
          pickupCentre: r.fulfilment == Fulfilment.pickup
              ? centres.first
              : null,
          expectedFrom: DateTime(2026, 12, 7),
          expectedTo: DateTime(2026, 12, 8),
        );
      }
    }
    throw DioException(requestOptions: RequestOptions(path: reference));
  }

  @override
  Future<ShopOrder> cancel(String reference) async {
    cancelled.add(reference);
    if (cancelRefusal != null) throw ShopRefused(cancelRefusal!);
    return order(reference);
  }

  @override
  bool get canDownloadPdf => true;

  @override
  Future<Uint8List> receiptPdf(String reference) async {
    pdfs.add(reference);
    return Uint8List.fromList([37, 80, 68, 70]);
  }
}

class FakeShopCheckout implements CheckoutBrowser {
  CheckoutResult result = CheckoutResult.returned;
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

class InstantShopClock implements PaymentClock {
  @override
  Future<void> wait(Duration duration) async {}
}

class FakeShopSharing implements ReceiptSharing {
  final texts = <String>[];
  final files = <String>[];

  @override
  Future<bool> sharePdf(Uint8List bytes, String fileName) async {
    files.add(fileName);
    return true;
  }

  @override
  Future<bool> shareText(String text) async {
    texts.add(text);
    return true;
  }
}

class FakeShopDirections implements DirectionsLauncher {
  final calls = <(double?, double?, String)>[];

  @override
  Future<bool> open({
    double? latitude,
    double? longitude,
    String query = '',
  }) async {
    calls.add((latitude, longitude, query));
    return true;
  }
}

class _FakeAuth extends AuthController {
  _FakeAuth(this.member);

  final Member? member;

  @override
  Future<Member?> build() async => member;
}

late FakeShopRepository shopRepo;
late FakeShopCheckout shopCheckout;
late FakeShopSharing shopSharing;
late FakeShopDirections shopDirections;
late MemoryShopStore shopStore;
late List<String> shopLinks;

void resetShop() {
  shopRepo = FakeShopRepository();
  shopCheckout = FakeShopCheckout();
  shopSharing = FakeShopSharing();
  shopDirections = FakeShopDirections();
  shopStore = MemoryShopStore();
  shopLinks = [];
}

/// The device's cart as saved JSON, for a test that starts with one.
void savedCart(List<CartLine> lines) {
  shopStore.values['cart'] = jsonEncode([for (final l in lines) l.toJson()]);
}

CartLine line(ShopProduct p, {int quantity = 1, double? price}) => CartLine(
  variantId: p.defaultVariantId!,
  productSlug: p.slug,
  title: p.title,
  variantLabel: p.size,
  unitPrice: price ?? p.price,
  quantity: quantity,
  tone: p.tone,
  isFresh: p.isFresh,
);

Widget shopApp(
  String location, {
  Member? member = shopper,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...shopRoutes,
      for (final path in ['/home', '/login', '/centres', '/centres/:id'])
        GoRoute(path: path, builder: (_, s) => Text('stub ${s.uri}')),
    ],
  );
  return ProviderScope(
    overrides: [
      shopRepositoryProvider.overrideWithValue(shopRepo),
      shopStoreProvider.overrideWithValue(shopStore),
      checkoutBrowserProvider.overrideWithValue(shopCheckout),
      paymentClockProvider.overrideWithValue(InstantShopClock()),
      receiptSharingProvider.overrideWithValue(shopSharing),
      directionsLauncherProvider.overrideWithValue(shopDirections),
      shopNowProvider.overrideWithValue(() => shopToday),
      shopLinkOpenerProvider.overrideWithValue((url) async {
        shopLinks.add(url);
        return true;
      }),
      authControllerProvider.overrideWith(() => _FakeAuth(member)),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void shopPhone(WidgetTester tester, {double width = 390, double height = 900}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> openShop(
  WidgetTester tester,
  String location, {
  Member? member = shopper,
}) async {
  shopPhone(tester);
  await tester.pumpWidget(shopApp(location, member: member));
  await tester.pumpAndSettle();
}

Future<void> seeShop(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapShop(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await seeShop(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}
