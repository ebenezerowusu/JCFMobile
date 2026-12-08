import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'shop_browse_screens.dart' show addProductToCart;
import 'shop_cart.dart';
import 'shop_models.dart';
import 'shop_repository.dart';
import 'shop_widgets.dart';

/// 19.8 Cart and 19.9 Empty cart. Quantities change in place; every change
/// is re-priced by the server (D-302), and delivery is worked out at the
/// next step.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  ShopQuote? _quote;
  bool _failed = false;
  bool _loading = false;
  bool _pricesMoved = false;
  Timer? _debounce;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(cartProvider.notifier).ready;
      if (mounted) _reprice();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _soon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reprice);
  }

  Future<void> _reprice() async {
    final lines = ref.read(cartProvider);
    if (lines.isEmpty) {
      setState(() => _quote = null);
      return;
    }
    final asked = ++_asked;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final quote = await ref.read(shopRepositoryProvider).quote(lines);
      if (!mounted || asked != _asked) return;
      final moved = lines.any((l) {
        final q = quote.lineFor(l.variantId);
        return q != null && q.ok && q.unitPrice != l.unitPrice;
      });
      ref.read(cartProvider.notifier).applyQuote(quote);
      setState(() {
        _quote = quote;
        _pricesMoved = _pricesMoved || moved;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || asked != _asked) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lines = ref.watch(cartProvider);
    final count = lines.fold(0, (s, l) => s + l.quantity);
    if (lines.isEmpty) return const EmptyCartView();

    final quote = _quote;
    final subtotal =
        quote?.subtotal ?? lines.fold<double>(0, (s, l) => s + l.lineTotal);
    final blocked = quote == null || !quote.ok || _failed || _loading;
    return ShopScaffold(
      title: t.shCart,
      trailing: Text(t.shItemsCount(count), style: JcfText.meta),
      bottom: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('cart-checkout'),
            label: t.shCheckoutPrice(shopPrice(context, subtotal)),
            loading: _loading && quote == null,
            onPressed: blocked ? null : () => context.push('/shop/checkout'),
          ),
        ],
      ),
      body: ListView(
        padding: shopPadding(context),
        children: [
          if (_pricesMoved)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: JcfNote(
                key: const ValueKey('cart-prices-updated'),
                icon: Icons.info_outline_rounded,
                child: Text(t.shPricesUpdated),
              ),
            ),
          for (final line in lines)
            _CartLineCard(
              line: line,
              quoted: quote?.lineFor(line.variantId),
              onQuantity: (q) {
                ref.read(cartProvider.notifier).setQuantity(line.variantId, q);
                _soon();
              },
              onRemove: () {
                ref.read(cartProvider.notifier).remove(line.variantId);
                _soon();
              },
            ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: JcfNote(
                key: const ValueKey('cart-reprice-failed'),
                tone: JcfTone.orange,
                icon: Icons.wifi_off_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.shRepriceFailed),
                    TextButton(
                      key: const ValueKey('cart-retry'),
                      onPressed: _reprice,
                      child: Text(t.shTryAgain),
                    ),
                  ],
                ),
              ),
            ),
          JcfCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ShopRow(
                  label: t.shSubtotal,
                  value: shopTotal(context, subtotal),
                  valueKey: const ValueKey('cart-subtotal'),
                ),
                ShopRow(label: t.shDelivery, value: t.shNextStep),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({
    required this.line,
    required this.quoted,
    required this.onQuantity,
    required this.onRemove,
  });

  final CartLine line;
  final QuoteLine? quoted;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final q = quoted;
    final problem = q == null || q.ok
        ? null
        : q.title.isEmpty
        ? t.shUnavailable
        : t.shOnlyLeftCart(q.available);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: JcfCard(
        key: ValueKey('cart-line-${line.variantId}'),
        padding: const EdgeInsets.all(10),
        borderColor: problem != null ? JcfColors.orange : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShopThumb(
              tone: line.tone,
              image: line.image,
              width: 64,
              height: 64,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.title, style: JcfText.title),
                          if (line.variantLabel.isNotEmpty)
                            Text(line.variantLabel, style: JcfText.meta),
                        ],
                      ),
                      Text(
                        shopPrice(context, line.lineTotal),
                        key: ValueKey('cart-line-total-${line.variantId}'),
                        style: JcfText.title.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      QuantityStepper(
                        keyPrefix: 'cart-qty-${line.variantId}',
                        value: line.quantity,
                        label: line.title,
                        onChanged: onQuantity,
                      ),
                      TextButton.icon(
                        key: ValueKey('cart-remove-${line.variantId}'),
                        onPressed: onRemove,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: Text(t.shRemove),
                      ),
                    ],
                  ),
                  if (problem != null)
                    Text(
                      problem,
                      key: ValueKey('cart-problem-${line.variantId}'),
                      style: JcfText.small.copyWith(color: JcfColors.warnInk),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.9 Empty cart
// ---------------------------------------------------------------------------

class EmptyCartView extends ConsumerWidget {
  const EmptyCartView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    final again = signedIn
        ? ref.watch(shopHomeProvider).asData?.value.buyAgain ?? const []
        : const <ShopProduct>[];
    return ShopScaffold(
      title: t.shCart,
      body: ListView(
        padding: shopPadding(context),
        children: [
          ShopMessage(
            key: const ValueKey('cart-empty'),
            icon: Icons.shopping_cart_outlined,
            title: t.shCartEmptyTitle,
            body: t.shCartEmptyBody,
            actionLabel: t.shBrowseShop,
            actionKey: const ValueKey('cart-browse'),
            onAction: () => context.go('/shop'),
          ),
          if (again.isNotEmpty) ...[
            Text(
              t.shBuyAgain.toUpperCase(),
              style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
            ),
            const SizedBox(height: 8),
            for (final p in again)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: JcfCard(
                  key: ValueKey('again-${p.slug}'),
                  padding: const EdgeInsets.all(10),
                  onTap: () => context.push('/shop/products/${p.slug}'),
                  child: Row(
                    children: [
                      ShopThumb(
                        tone: p.tone,
                        image: p.image,
                        width: 56,
                        height: 56,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.title, style: JcfText.title),
                            Text(
                              p.boughtAt == null
                                  ? shopPrice(context, p.price)
                                  : t.shBoughtIn(
                                      shopPrice(context, p.price),
                                      shopMonth(context, p.boughtAt!),
                                    ),
                              style: JcfText.meta,
                            ),
                          ],
                        ),
                      ),
                      if (p.inStock)
                        IconButton(
                          key: ValueKey('again-add-${p.slug}'),
                          tooltip: t.shAddToCart(p.title),
                          onPressed: () => addProductToCart(context, ref, p),
                          icon: const Icon(Icons.add_circle_rounded),
                          color: JcfColors.blue600,
                          iconSize: 32,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
