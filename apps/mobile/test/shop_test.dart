import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/engagement/notification_routes.dart';
import 'package:jcf_mobile/features/payments/payment_models.dart';
import 'package:jcf_mobile/features/payments/payment_services.dart';
import 'package:jcf_mobile/features/shop/shop_api.dart';
import 'package:jcf_mobile/features/shop/shop_cart.dart';
import 'package:jcf_mobile/features/shop/shop_models.dart';
import 'package:jcf_mobile/features/shop/shop_repository.dart';

import 'support/shop_fakes.dart';

/// JCF Organic (design 19): browsing, filters, product, cart kept on the
/// device and re-priced by the server, delivery or pickup, address checks,
/// pickup centre, review and paying through the shared checkout, failed
/// payment hold copy, orders, pickup code, tracking, receipt and the
/// notification routes.
/// Amounts are drawn with a non-breaking space after the currency.
String money(String s) => s.replaceAll('GHS ', 'GHS\u00a0');

Finder txt(String s) => find.text(money(s));

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(resetShop);

  group('models', () {
    final all = [moringa, lemongrass, hibiscus, ginger, basket];

    test('filters: price bands, in stock, deliverable', () {
      expect(
        const ShopFilters(
          price: PriceBand.under30,
        ).apply(all).map((p) => p.slug),
        ['hibiscus-leaves'],
      );
      expect(
        const ShopFilters(price: PriceBand.from30To60).apply(all).length,
        3,
      );
      expect(
        const ShopFilters(inStockOnly: true).apply(all).contains(ginger),
        isFalse,
      );
      expect(
        const ShopFilters(deliverableOnly: true).apply(all).contains(basket),
        isFalse,
      );
    });

    test('sorts: popular keeps sold-out last; price; newest', () {
      expect(const ShopFilters().apply(all).last, ginger);
      expect(
        const ShopFilters(sort: ShopSort.priceLow).apply(all).first,
        hibiscus,
      );
      expect(
        const ShopFilters(sort: ShopSort.priceHigh).apply(all).first,
        basket,
      );
      expect(
        const ShopFilters(sort: ShopSort.newest).apply(all).first,
        lemongrass,
      );
    });

    test('address and contact checks', () {
      expect(ShopChecks.gpsOk(''), isTrue);
      expect(ShopChecks.gpsOk('GA-123-4567'), isTrue);
      expect(ShopChecks.gpsOk('ga1234567'), isTrue);
      expect(ShopChecks.gpsOk('nowhere'), isFalse);
      expect(ShopChecks.phoneOk('+233 20 000 0182'), isTrue);
      expect(ShopChecks.phoneOk('12'), isFalse);
      expect(ShopChecks.emailOk('kofi@example'), isFalse);
      expect(ShopChecks.emailOk('kofi@example.com'), isTrue);
      expect(ShopChecks.streetOk('H1'), isFalse);
    });

    test('orders group on the way first', () {
      final groups = groupOrders(FakeShopRepository().myOrders);
      expect(groups.first.$1, isTrue);
      expect(groups.first.$2.map((o) => o.reference), [
        'JCF-SHOP-2026-0042',
        'JCF-SHOP-2026-0038',
        'JCF-SHOP-2026-0027',
      ]);
      expect(groups.last.$2.single.reference, 'JCF-SHOP-2026-0031');
    });

    test('an order and a quote read the server’s JSON', () {
      final o = orderFromJiva({
        'reference': 'SHOP-AB12CD34EF',
        'status': 'READY_FOR_PICKUP',
        'fulfilment': 'PICKUP',
        'total_minor': 19500,
        'items': [
          {
            'title': 'Eggs',
            'variant_label': 'tray of 30',
            'quantity': 1,
            'line_total_minor': 7500,
            'variant_id': '0190a1b2-0000-7000-8000-000000000031',
          },
        ],
        'pickup_code': '4729',
        'held_until': '2026-12-10',
        'payment': {'channel': 'mobile_money', 'last4': '0182'},
        'steps': [
          {'key': 'placed', 'state': 'done', 'at': '2026-12-02T10:00:00Z'},
          {'key': 'collected', 'state': 'todo', 'at': null},
        ],
        'access_key': 'secret-key',
      });
      expect(o.isPickup, isTrue);
      expect(o.status, OrderStatus.readyForPickup);
      expect(o.total, 195);
      expect(o.pickupCode, '4729');
      expect(o.accessToken, 'secret-key');
      expect(o.heldUntil, DateTime(2026, 12, 10));
      expect(o.items.single.fullTitle, 'Eggs, tray of 30');
      expect(o.items.single.variantId, '0190a1b2-0000-7000-8000-000000000031');
      expect(o.steps.last.state, TrackState.todo);
      final q = quoteFromJiva({
        'lines': [
          {
            'variant_id': '11',
            'unit_price_minor': 9000,
            'quantity': 2,
            'line_total_minor': 18000,
            'state': 'OK',
          },
        ],
        'subtotal_minor': 18000,
        'delivery_fee_minor': 2500,
        'total_minor': 20500,
        'problems': ['FRESH_PICKUP_ONLY', 'NO_PICKUP_POINT'],
      });
      expect(q.lineFor('11')!.unitPrice, 90);
      expect(q.total, 205);
      expect(q.problems, ['fresh_pickup_only', 'no_pickup_centre']);
      expect(q.ok, isFalse);
    });

    test('an order request sends the address only for delivery', () {
      final r = OrderRequest(
        lines: [line(honey, quantity: 2)],
        fulfilment: Fulfilment.pickup,
        name: 'Kofi',
        email: 'k@example.com',
        phone: '0244',
        address: const DeliveryAddress(region: 'Greater Accra'),
        pickupCentreId: 'c1',
        expectedTotal: 170,
      ).toJson();
      expect(r['pickup_centre_id'], 'c1');
      expect(r['fulfilment'], 'PICKUP');
      expect(r.containsKey('region'), isFalse);
      expect(r['expected_total_minor'], 17000);
      expect(r['lines'], [
        {'variant_id': '11', 'quantity': 2},
      ]);
    });
  });

  group('the cart on the device', () {
    test('is saved and read back for a guest or member', () async {
      final store = MemoryShopStore();
      final c1 = ProviderContainer(
        overrides: [shopStoreProvider.overrideWithValue(store)],
      );
      final cart = c1.read(cartProvider.notifier);
      await cart.ready;
      cart.add(line(honey));
      cart.add(line(honey));
      cart.add(line(moringa));
      await Future<void>.delayed(Duration.zero);
      expect(c1.read(cartCountProvider), 3);
      c1.dispose();

      final c2 = ProviderContainer(
        overrides: [shopStoreProvider.overrideWithValue(store)],
      );
      final again = c2.read(cartProvider.notifier);
      await again.ready;
      expect(c2.read(cartProvider).map((l) => (l.variantId, l.quantity)), [
        ('11', 2),
        ('21', 1),
      ]);
      again.setQuantity('11', 0);
      expect(c2.read(cartProvider).single.variantId, '21');
      c2.dispose();
    });

    test('takes the server’s prices', () async {
      final c = ProviderContainer(
        overrides: [shopStoreProvider.overrideWithValue(MemoryShopStore())],
      );
      final cart = c.read(cartProvider.notifier);
      await cart.ready;
      cart.add(line(honey, price: 80));
      cart.applyQuote(
        const ShopQuote(
          lines: [
            QuoteLine(
              variantId: '11',
              unitPrice: 85,
              quantity: 1,
              lineTotal: 85,
            ),
          ],
        ),
      );
      expect(c.read(cartProvider).single.unitPrice, 85);
      c.dispose();
    });

    test('guest order keys are kept for the guest’s own orders', () async {
      final keys = OrderKeys(MemoryShopStore());
      await keys.remember('JCF-SHOP-2026-0001', 'abc');
      await keys.remember('JCF-SHOP-2026-0002', 'def');
      expect(await keys.tokenFor('JCF-SHOP-2026-0001'), 'abc');
      expect((await keys.all()).length, 2);
    });
  });

  group('19.1–19.5 browsing', () {
    testWidgets('home: harvest, categories, popular; add to cart', (
      tester,
    ) async {
      await openShop(tester, '/shop', member: null);
      expect(find.text('JCF Organic'), findsOneWidget);
      expect(find.text('This week’s harvest is in'), findsOneWidget);
      expect(find.text('Herbs & teas'), findsOneWidget);
      expect(find.text('Wildflower honey'), findsOneWidget);
      expect(find.byKey(const ValueKey('shop-cart-count')), findsNothing);
      await tapShop(tester, 'add-wildflower-honey');
      expect(find.text('Wildflower honey is in your cart'), findsOneWidget);
      expect(find.byKey(const ValueKey('shop-cart-count')), findsOneWidget);
      expect(find.bySemanticsLabel('Cart, 1 item'), findsOneWidget);
      expect(shopStore.values['cart'], contains('"variant_id":"11"'));
    });

    testWidgets('categories say which are pickup only', (tester) async {
      await openShop(tester, '/shop/categories');
      expect(find.text('9 items · pickup only'), findsOneWidget);
      expect(find.text('12 items'), findsOneWidget);
    });

    testWidgets('category shows sold out; filters count before applying', (
      tester,
    ) async {
      await openShop(tester, '/shop/categories/herbs-teas');
      expect(find.text('4 products'), findsOneWidget);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('add-ginger-turmeric-tea')),
        findsNothing,
      );
      await tapShop(tester, 'open-filters');
      expect(find.text('Filter & sort'), findsOneWidget);
      expect(find.text('Show 4 products'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filter-in-stock')));
      await tester.pumpAndSettle();
      expect(find.text('Show 3 products'), findsOneWidget);
      await tapShop(tester, 'price-under30');
      expect(find.text('Show 1 product'), findsOneWidget);
      await tapShop(tester, 'filters-apply');
      expect(find.text('1 product'), findsOneWidget);
      expect(find.text('Hibiscus (sobolo) leaves'), findsOneWidget);
    });

    testWidgets('sorting by price puts the cheapest first', (tester) async {
      await openShop(tester, '/shop/categories/herbs-teas');
      await tapShop(tester, 'open-sort');
      await tapShop(tester, 'sort-priceLow');
      await tapShop(tester, 'filters-apply');
      expect(find.text('Sort: Price: low to high'), findsOneWidget);
      final first = tester.getTopLeft(find.text('Hibiscus (sobolo) leaves'));
      final other = tester.getTopLeft(find.text('Moringa leaf powder'));
      expect(first.dy <= other.dy, isTrue);
    });

    testWidgets('search finds products and remembers the search', (
      tester,
    ) async {
      await openShop(tester, '/shop/search');
      await tester.enterText(
        find.byKey(const ValueKey('shop-search-field')),
        'honey',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('1 RESULT FOR “HONEY”'), findsOneWidget);
      expect(find.text('500 g · delivery or pickup'), findsOneWidget);
      expect(shopStore.values['recent_searches'], contains('honey'));
    });
  });

  group('19.6–19.7 product', () {
    testWidgets('detail: sizes, stock, how it reaches you, add', (
      tester,
    ) async {
      await openShop(tester, '/shop/products/wildflower-honey');
      expect(find.text('Wildflower honey'), findsOneWidget);
      // The first size in stock is chosen: 250 g, 4 left.
      expect(find.text('Only 4 left'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('variant-11')));
      await tester.pumpAndSettle();
      expect(find.text('Only 5 left'), findsOneWidget);
      expect(
        find.text('Delivery in Accra, Tema and Kumasi, or pickup at a centre'),
        findsOneWidget,
      );
      expect(find.text('Aburi farm · harvested November 2026'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('detail-qty-plus')));
      await tester.pumpAndSettle();
      expect(txt('Add to cart · GHS 170'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('variant-12')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Out of stock'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('variant-11')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('detail-qty-plus')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('detail-add')));
      await tester.tap(find.byKey(const ValueKey('detail-add')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Cart, 2 items'), findsOneWidget);
    });

    testWidgets('fresh produce says pickup only', (tester) async {
      shopRepo.details['weekly-vegetable-basket'] = ShopProductDetail(
        product: basket,
        variants: const [
          ShopVariant(id: '31', label: 'Basket', price: 120, stock: 2),
        ],
      );
      await openShop(tester, '/shop/products/weekly-vegetable-basket');
      expect(
        find.text('Fresh produce: pickup at a centre only, so it stays fresh'),
        findsOneWidget,
      );
    });

    testWidgets('gallery: count, caption, close', (tester) async {
      await openShop(tester, '/shop/products/wildflower-honey/photos');
      expect(find.text('1 of 2'), findsOneWidget);
      expect(
        find.text('The hives sit at the top of the farm.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('gallery-thumb-1')));
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('Wildflowers near the hives.'), findsOneWidget);
      expect(find.bySemanticsLabel('Close gallery'), findsOneWidget);
    });
  });

  group('19.8–19.9 cart', () {
    testWidgets('a saved cart is re-priced by the server', (tester) async {
      savedCart([line(honey, quantity: 2, price: 80), line(moringa)]);
      await openShop(tester, '/shop/cart');
      expect(find.text('Prices were updated by the shop.'), findsOneWidget);
      expect(txt('GHS 215.00'), findsOneWidget);
      expect(txt('Checkout · GHS 215'), findsOneWidget);
      expect(shopRepo.quotes, isNotEmpty);
    });

    testWidgets('quantity edits and remove are re-priced', (tester) async {
      savedCart([line(honey), line(moringa)]);
      await openShop(tester, '/shop/cart');
      final asked = shopRepo.quotes.length;
      await tapShop(tester, 'cart-qty-11-plus');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(shopRepo.quotes.length, asked + 1);
      expect(txt('GHS 215.00'), findsOneWidget);
      await tapShop(tester, 'cart-remove-21');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(txt('GHS 170.00'), findsOneWidget);
    });

    testWidgets('short stock blocks checkout until fixed', (tester) async {
      savedCart([line(honey, quantity: 7)]);
      await openShop(tester, '/shop/cart');
      expect(
        find.text('Only 5 left. Lower the quantity to continue.'),
        findsOneWidget,
      );
      final button = tester.widget<JcfButton>(
        find.byKey(const ValueKey('cart-checkout')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('re-pricing that fails says so and offers retry', (
      tester,
    ) async {
      shopRepo.failQuote = true;
      savedCart([line(honey)]);
      await openShop(tester, '/shop/cart');
      expect(find.byKey(const ValueKey('cart-reprice-failed')), findsOneWidget);
      shopRepo.failQuote = false;
      await tapShop(tester, 'cart-retry');
      expect(find.byKey(const ValueKey('cart-reprice-failed')), findsNothing);
    });

    testWidgets('empty cart, with buy again for a member', (tester) async {
      shopRepo.buyAgain = [
        ShopProduct(
          id: '22',
          slug: 'lemongrass-tea',
          title: 'Lemongrass tea',
          price: 30,
          defaultVariantId: '22',
          boughtAt: DateTime(2026, 11, 14),
        ),
      ];
      await openShop(tester, '/shop/cart');
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(txt('GHS 30 · you bought this in November'), findsOneWidget);
      await tapShop(tester, 'again-add-lemongrass-tea');
      expect(find.byKey(const ValueKey('cart-line-22')), findsOneWidget);
    });
  });

  group('19.10–19.13 checkout', () {
    testWidgets('fresh produce is pickup only', (tester) async {
      savedCart([line(basket)]);
      await openShop(tester, '/shop/checkout');
      expect(
        find.textContaining('Your cart has fresh produce'),
        findsOneWidget,
      );
      await tapShop(tester, 'choose-delivery');
      expect(
        find.text(
          'Fresh produce is pickup only. Choose pickup, or remove it from your cart.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<JcfButton>(
              find.byKey(const ValueKey('fulfilment-continue')),
            )
            .onPressed,
        isNull,
      );
      await tapShop(tester, 'choose-pickup');
      await tapShop(tester, 'fulfilment-continue');
      expect(find.text('Pickup centre'), findsOneWidget);
    });

    testWidgets('delivery fees show by zone before the address', (
      tester,
    ) async {
      savedCart([line(honey)]);
      await openShop(tester, '/shop/checkout');
      expect(
        txt('GHS 25 in Accra and Tema · GHS 40 in Kumasi'),
        findsOneWidget,
      );
      expect(find.text('Free · Accra, Kumasi'), findsOneWidget);
      expect(find.textContaining('Your cart has none.'), findsOneWidget);
    });

    Future<void> toAddress(WidgetTester tester, {bool guest = false}) async {
      savedCart([line(honey, quantity: 2), line(moringa)]);
      await openShop(tester, '/shop/checkout', member: guest ? null : shopper);
      await tapShop(tester, 'choose-delivery');
      await tapShop(tester, 'fulfilment-continue');
    }

    testWidgets('address is checked; the fee shows once the region is chosen', (
      tester,
    ) async {
      await toAddress(tester);
      await tester.enterText(
        find.byKey(const ValueKey('field-gps')),
        'nowhere',
      );
      await tapShop(tester, 'address-continue');
      expect(find.text('Choose a region we deliver to.'), findsOneWidget);
      expect(find.text('Enter your area.'), findsOneWidget);
      expect(find.text('Enter the house and street.'), findsOneWidget);
      expect(find.textContaining('GhanaPost GPS address like'), findsOneWidget);
      expect(find.byKey(const ValueKey('address-fee')), findsNothing);
      await tapShop(tester, 'region-Ashanti');
      expect(txt('GHS 40'), findsOneWidget);
      await tapShop(tester, 'region-Greater Accra');
      await tester.enterText(
        find.byKey(const ValueKey('field-area')),
        'East Legon',
      );
      await tester.pumpAndSettle();
      expect(find.text('Delivery to East Legon'), findsOneWidget);
      expect(txt('GHS 25'), findsOneWidget);
    });

    testWidgets('guest checkout: details, delivery, review, pay, placed', (
      tester,
    ) async {
      await toAddress(tester, guest: true);
      expect(find.byKey(const ValueKey('field-email')), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('field-name')),
        'Kofi Asante',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-phone')),
        '0244123456',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-email')),
        'kofi@example.com',
      );
      await tapShop(tester, 'region-Greater Accra');
      await tester.enterText(
        find.byKey(const ValueKey('field-area')),
        'East Legon',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-street')),
        'House 14, Example Close',
      );
      await tester.enterText(
        find.byKey(const ValueKey('field-gps')),
        'ga-123-4567',
      );
      await tapShop(tester, 'address-continue');
      expect(find.text('Review order'), findsOneWidget);
      expect(find.text('Delivery · East Legon'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('review-total'))).data,
        money('GHS 240.00'),
      );
      expect(txt('Pay GHS 240'), findsOneWidget);
      await tapShop(tester, 'review-card');
      await tapShop(tester, 'review-pay');
      final request = shopRepo.created.single;
      expect(request.email, 'kofi@example.com');
      expect(request.address.gps, 'GA-123-4567');
      expect(request.expectedTotal, 240);
      expect(shopRepo.paid.single.$2, PaymentChannel.card);
      expect(shopCheckout.opened.single, 'https://checkout.paystack.com/s1');
      expect(find.byKey(const ValueKey('order-placed')), findsOneWidget);
      expect(
        find.text('Thank you, Kofi. The farm is packing your order now.'),
        findsOneWidget,
      );
      expect(find.text('Mon 7 Dec – Tue 8 Dec'), findsOneWidget);
      // The cart is emptied once the server confirms.
      expect(shopStore.values['cart'], '[]');
      // The address was saved for next time.
      expect(shopStore.values['saved_address'], contains('East Legon'));
    });

    testWidgets('pickup: the member’s centre is chosen; free; code note', (
      tester,
    ) async {
      savedCart([line(basket)]);
      await openShop(tester, '/shop/checkout/pickup');
      expect(find.text('Your centre'), findsOneWidget);
      expect(find.textContaining('held for 7 days'), findsOneWidget);
      expect(
        find.text('Ready Fri 4 Dec · desk open Mon–Sat, 9 AM – 5 PM'),
        findsOneWidget,
      );
      // A member with a name, phone and email isn't asked again.
      expect(find.byKey(const ValueKey('field-name')), findsNothing);
      await tapShop(tester, 'centre-2');
      await tapShop(tester, 'pickup-continue');
      expect(find.text('Pickup'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(shopRepo.quotes.last.$2, Fulfilment.pickup);
      expect(shopRepo.quotes.last.$4, '2');
    });

    testWidgets('a guest picking up must give their details', (tester) async {
      savedCart([line(basket)]);
      await openShop(tester, '/shop/checkout/pickup', member: null);
      await tapShop(tester, 'pickup-continue');
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter a phone number we can call.'), findsOneWidget);
      expect(find.text('Enter an email for the receipt.'), findsOneWidget);
    });

    testWidgets('changed prices are shown before paying', (tester) async {
      savedCart([line(honey)]);
      await openShop(tester, '/shop/checkout/pickup');
      await tapShop(tester, 'pickup-continue');
      shopRepo.refuseCreate = 'price_changed';
      await tapShop(tester, 'review-pay');
      expect(
        find.text('Prices changed. Check the new total before paying.'),
        findsOneWidget,
      );
      expect(shopCheckout.opened, isEmpty);
    });
  });

  group('19.14–19.17 paying', () {
    Future<void> toPay(WidgetTester tester) async {
      savedCart([line(honey, quantity: 2)]);
      await openShop(tester, '/shop/checkout/pickup');
      await tapShop(tester, 'pickup-continue');
      await tapShop(tester, 'review-pay');
    }

    testWidgets('failed: items held copy; try again pays the same order', (
      tester,
    ) async {
      shopRepo.statuses = [
        PaymentStatus(
          state: PaymentState.failed,
          channel: 'mobile_money',
          expiresAt: DateTime(2026, 12, 3, 9, 30),
        ),
        const PaymentStatus(state: PaymentState.confirmed),
      ];
      await toPay(tester);
      expect(find.byKey(const ValueKey('pay-failed')), findsOneWidget);
      expect(
        find.textContaining('Your items are held until 9:30'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('pay-try-again')));
      await tester.pumpAndSettle();
      expect(shopRepo.created.length, 1);
      expect(shopRepo.paid.length, 2);
      expect(shopRepo.paid.map((p) => p.$1).toSet().length, 1);
      expect(find.byKey(const ValueKey('order-placed')), findsOneWidget);
    });

    testWidgets('closing and coming back reuses the held order', (
      tester,
    ) async {
      shopCheckout.result = CheckoutResult.closed;
      shopRepo.statuses = const [PaymentStatus(state: PaymentState.pending)];
      await toPay(tester);
      expect(find.byKey(const ValueKey('pay-not-completed')), findsOneWidget);
      expect(find.textContaining('held for 30 minutes'), findsOneWidget);
    });

    testWidgets('sold out after payment says the shop will refund', (
      tester,
    ) async {
      shopRepo.statuses = const [
        PaymentStatus(state: PaymentState.paidNotConfirmed, reason: 'sold_out'),
      ];
      await toPay(tester);
      expect(
        find.textContaining('The shop will refund the full amount'),
        findsOneWidget,
      );
    });

    testWidgets('an expired hold sends them back to the cart', (tester) async {
      shopRepo.statuses = const [PaymentStatus(state: PaymentState.expired)];
      await toPay(tester);
      expect(find.textContaining('Go back to your cart'), findsOneWidget);
    });
  });

  group('19.18–19.22 orders', () {
    testWidgets('my orders: on the way first, statuses', (tester) async {
      await openShop(tester, '/shop/orders');
      expect(find.text('ON THE WAY'), findsOneWidget);
      expect(find.text('EARLIER'), findsOneWidget);
      expect(find.text('Out for delivery'), findsOneWidget);
      expect(find.text('Ready for pickup'), findsOneWidget);
      expect(find.text('Refund on its way'), findsOneWidget);
      expect(find.textContaining('sold out after payment'), findsOneWidget);
    });

    testWidgets('no orders yet', (tester) async {
      shopRepo.myOrders = [];
      await openShop(tester, '/shop/orders', member: null);
      expect(find.text('No orders yet'), findsOneWidget);
      expect(
        find.textContaining('Sign in with the same email'),
        findsOneWidget,
      );
    });

    testWidgets('pickup order leads with its code and hold date', (
      tester,
    ) async {
      await openShop(tester, '/shop/orders/JCF-SHOP-2026-0038');
      expect(find.byKey(const ValueKey('pickup-code')), findsOneWidget);
      expect(find.text('4729'), findsOneWidget);
      expect(
        find.text('Show this at the shop desk. Collect by Thu 10 Dec.'),
        findsOneWidget,
      );
      expect(find.textContaining('Someone else collecting?'), findsOneWidget);
      expect(find.text('Paid · Mobile money ••• 0182'), findsOneWidget);
      await tapShop(tester, 'order-directions');
      expect(shopDirections.calls.single.$1, 5.63);
      await tapShop(tester, 'order-help');
      expect(find.text('stub /centres/4'), findsOneWidget);
    });

    testWidgets('cancel before packing asks first', (tester) async {
      shopRepo.myOrders = [
        anOrder(
          reference: 'JCF-SHOP-2026-0050',
          status: OrderStatus.paid,
          canCancel: true,
        ),
      ];
      await openShop(tester, '/shop/orders/JCF-SHOP-2026-0050');
      await tapShop(tester, 'order-cancel');
      expect(find.text('Cancel this order?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-confirm')));
      await tester.pumpAndSettle();
      expect(shopRepo.cancelled, ['JCF-SHOP-2026-0050']);
      expect(find.text('Order cancelled.'), findsOneWidget);
    });

    testWidgets('tracking: staff-marked steps, the rider calls', (
      tester,
    ) async {
      await openShop(tester, '/shop/orders/JCF-SHOP-2026-0042/track');
      expect(find.text('Arriving today'), findsOneWidget);
      expect(
        find.text('To House 14, Example Close, East Legon'),
        findsOneWidget,
      );
      expect(find.text('Kwame is on the way'), findsOneWidget);
      expect(find.text('Packed at the farm'), findsOneWidget);
      expect(find.textContaining('Fri 4 Dec, 11:40'), findsOneWidget);
      expect(find.text('Coming up'), findsOneWidget);
      await tapShop(tester, 'track-call');
      expect(shopLinks.single, 'tel:+233241112222');
    });

    testWidgets('receipt: a sales receipt, never a donation', (tester) async {
      await openShop(tester, '/shop/orders/JCF-SHOP-2026-0042/receipt');
      expect(find.text('JCF Organic · sales receipt'), findsOneWidget);
      expect(find.text('SR-2026-00042'), findsOneWidget);
      expect(txt('GHS 280.00'), findsOneWidget);
      expect(find.textContaining('It isn’t a donation'), findsOneWidget);
      await tapShop(tester, 'receipt-share');
      expect(shopSharing.texts.single, contains('SR-2026-00042'));
      await tapShop(tester, 'receipt-pdf');
      expect(shopRepo.pdfs.single, 'JCF-SHOP-2026-0042');
      expect(shopSharing.files.single, 'Receipt-SR-2026-00042');
    });
  });

  group('notification routes (D-307)', () {
    test('shop types open the order or its tracking', () {
      expect(
        routeForNotificationData({
          'type': 'order_paid',
          'reference': 'JCF-SHOP-2026-0042',
        }),
        '/shop/orders/JCF-SHOP-2026-0042',
      );
      expect(
        routeForNotificationData({
          'type': 'order_out_for_delivery',
          'reference': 'JCF-SHOP-2026-0042',
        }),
        '/shop/orders/JCF-SHOP-2026-0042/track',
      );
      for (final type in [
        'order_ready_for_pickup',
        'order_delivered',
        'order_refund',
      ]) {
        expect(notificationTypes, contains(type));
        expect(
          routeForNotificationData({
            'type': type,
            'reference': 'JCF-SHOP-2026-0042',
          }),
          '/shop/orders/JCF-SHOP-2026-0042',
        );
      }
      expect(
        routeForNotificationData({
          'type': 'order_paid',
          'reference': 'JCF-R-1/x',
        }),
        isNull,
      );
    });
  });

  group('large text, small phone, right to left', () {
    for (final path in [
      '/shop',
      '/shop/categories/herbs-teas',
      '/shop/products/wildflower-honey',
      '/shop/cart',
      '/shop/checkout',
      '/shop/checkout/address',
      '/shop/checkout/pickup',
      '/shop/checkout/review',
      '/shop/orders',
      '/shop/orders/JCF-SHOP-2026-0038',
      '/shop/orders/JCF-SHOP-2026-0042/track',
      '/shop/orders/JCF-SHOP-2026-0042/receipt',
    ]) {
      testWidgets('$path fits 320×568 at 1.6×', (tester) async {
        savedCart([line(honey, quantity: 2), line(moringa)]);
        shopPhone(tester, width: 320, height: 568);
        await tester.pumpWidget(shopApp(path, textScale: 1.6));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('right to left draws the cart', (tester) async {
      savedCart([line(honey)]);
      shopPhone(tester);
      await tester.pumpWidget(
        shopApp('/shop/cart', direction: TextDirection.rtl),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Wildflower honey'), findsOneWidget);
    });
  });
}
