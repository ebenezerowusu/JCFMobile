import 'package:go_router/go_router.dart';

import 'shop_browse_screens.dart';
import 'shop_cart_screen.dart';
import 'shop_checkout_screens.dart';
import 'shop_order_screens.dart';
import 'shop_product_screens.dart';

/// JCF Organic (design 19). Fixed paths before parameters; references and
/// slugs are checked before a screen is built.
final _slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
final _order = RegExp(r'^JCF-SHOP-\d{4}-\d{4,6}$');

String? _slugOr(GoRouterState s, String key, String fallback) =>
    _slug.hasMatch(s.pathParameters[key] ?? '') ? null : fallback;

String? _orderOr(GoRouterState s) =>
    _order.hasMatch(s.pathParameters['reference'] ?? '')
    ? null
    : '/shop/orders';

final shopRoutes = <RouteBase>[
  GoRoute(path: '/shop', builder: (_, _) => const ShopHomeScreen()),
  GoRoute(
    path: '/shop/categories',
    builder: (_, _) => const ShopCategoriesScreen(),
  ),
  GoRoute(
    path: '/shop/categories/:slug',
    redirect: (_, s) => _slugOr(s, 'slug', '/shop/categories'),
    builder: (_, s) => CategoryProductsScreen(slug: s.pathParameters['slug']!),
  ),
  GoRoute(path: '/shop/search', builder: (_, _) => const ShopSearchScreen()),
  GoRoute(
    path: '/shop/products/:slug',
    redirect: (_, s) => _slugOr(s, 'slug', '/shop'),
    builder: (_, s) => ProductDetailScreen(slug: s.pathParameters['slug']!),
  ),
  GoRoute(
    path: '/shop/products/:slug/photos',
    redirect: (_, s) => _slugOr(s, 'slug', '/shop'),
    builder: (_, s) => ProductGalleryScreen(
      slug: s.pathParameters['slug']!,
      initial: int.tryParse(s.uri.queryParameters['i'] ?? '') ?? 0,
    ),
  ),
  GoRoute(path: '/shop/cart', builder: (_, _) => const CartScreen()),
  GoRoute(path: '/shop/checkout', builder: (_, _) => const FulfilmentScreen()),
  GoRoute(
    path: '/shop/checkout/address',
    builder: (_, _) => const AddressScreen(),
  ),
  GoRoute(
    path: '/shop/checkout/pickup',
    builder: (_, _) => const PickupCentreScreen(),
  ),
  GoRoute(
    path: '/shop/checkout/review',
    builder: (_, _) => const ReviewOrderScreen(),
  ),
  GoRoute(path: '/shop/checkout/pay', builder: (_, _) => const ShopPayScreen()),
  GoRoute(path: '/shop/orders', builder: (_, _) => const MyOrdersScreen()),
  GoRoute(
    path: '/shop/orders/:reference',
    redirect: (_, s) => _orderOr(s),
    builder: (_, s) =>
        OrderDetailScreen(reference: s.pathParameters['reference']!),
  ),
  GoRoute(
    path: '/shop/orders/:reference/track',
    redirect: (_, s) => _orderOr(s),
    builder: (_, s) =>
        TrackOrderScreen(reference: s.pathParameters['reference']!),
  ),
  GoRoute(
    path: '/shop/orders/:reference/receipt',
    redirect: (_, s) => _orderOr(s),
    builder: (_, s) =>
        ShopReceiptScreen(reference: s.pathParameters['reference']!),
  ),
];
