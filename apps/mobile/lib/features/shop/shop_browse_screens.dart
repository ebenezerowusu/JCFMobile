import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'shop_cart.dart';
import 'shop_models.dart';
import 'shop_repository.dart';
import 'shop_widgets.dart';

/// Browsing JCF Organic (19.1–19.5). Anyone can browse; every product says
/// whether it can be delivered or is pickup only before it goes in the
/// cart; sold-out items stay visible but can't be added.

/// Adds a product's shown size to the cart and says so.
void addProductToCart(BuildContext context, WidgetRef ref, ShopProduct p) {
  final t = AppLocalizations.of(context)!;
  final variant = p.defaultVariantId;
  if (variant == null || !p.inStock) return;
  ref
      .read(cartProvider.notifier)
      .add(
        CartLine(
          variantId: variant,
          productSlug: p.slug,
          title: p.title,
          variantLabel: p.size,
          unitPrice: p.price,
          quantity: 1,
          tone: p.tone,
          isFresh: p.isFresh,
          image: p.image,
        ),
      );
  shopSnack(
    context,
    t.shAdded(p.title),
    action: SnackBarAction(
      label: t.shViewCart,
      onPressed: () => context.push('/shop/cart'),
    ),
  );
}

// ---------------------------------------------------------------------------
// Tiles
// ---------------------------------------------------------------------------

/// A product in a two-column grid (19.1, 19.3).
class ProductTile extends ConsumerWidget {
  const ProductTile({super.key, required this.product, this.showSize = false});

  final ShopProduct product;
  final bool showSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final p = product;
    return JcfCard(
      key: ValueKey('product-${p.slug}'),
      padding: const EdgeInsets.all(8),
      radius: 18,
      onTap: () => context.push('/shop/products/${p.slug}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShopThumb(tone: p.tone, image: p.image, faded: !p.inStock),
          const SizedBox(height: 6),
          Text(
            p.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: JcfText.title.copyWith(fontSize: 13.5),
          ),
          if (showSize && p.size.isNotEmpty) Text(p.size, style: JcfText.meta),
          if (p.isFresh)
            Text(
              t.shPickupLine,
              style: JcfText.meta.copyWith(color: JcfColors.greenInk),
            ),
          const SizedBox(height: 4),
          if (!p.inStock)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: JcfBadge(label: t.shOutOfStock, tone: JcfTone.dark),
            )
          else
            Row(
              children: [
                Expanded(
                  child: Text(
                    shopPrice(context, p.price),
                    style: JcfText.title.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton(
                    key: ValueKey('add-${p.slug}'),
                    tooltip: t.shAddToCart(p.title),
                    onPressed: () => addProductToCart(context, ref, p),
                    style: IconButton.styleFrom(
                      backgroundColor: JcfColors.blue600,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(34, 34),
                      minimumSize: const Size(34, 34),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Two columns that keep each row as tall as its tallest tile, so large
/// text never clips (320 wide at 1.6×).
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.showSize = false});

  final List<ShopProduct> products;
  final bool showSize;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < products.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ProductTile(product: products[i], showSize: showSize),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < products.length
                      ? ProductTile(
                          product: products[i + 1],
                          showSize: showSize,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final ShopCategory category;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = shopToneColors(category.tone);
    return Semantics(
      button: true,
      label: category.name,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('cat-${category.slug}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/shop/categories/${category.slug}'),
        child: SizedBox(
          width: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(Icons.eco_outlined, color: fg, size: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.meta.copyWith(
                    color: JcfColors.ink700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.1 Shop home
// ---------------------------------------------------------------------------

class ShopHomeScreen extends ConsumerWidget {
  const ShopHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopHomeProvider);
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(shopHomeProvider),
          child: ListView(
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
            children: [
              Row(
                children: [
                  JcfIconButton(
                    key: const ValueKey('shop-back'),
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.shEyebrow.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.green,
                          ),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            t.jcfOrganic,
                            style: JcfText.h1.copyWith(fontSize: 26),
                          ),
                        ),
                      ],
                    ),
                  ),
                  JcfIconButton(
                    key: const ValueKey('shop-my-orders'),
                    icon: Icons.receipt_long_outlined,
                    tooltip: t.shMyOrdersLink,
                    onPressed: () => context.push('/shop/orders'),
                  ),
                  const SizedBox(width: 6),
                  const CartButton(),
                ],
              ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: t.shSearchHint,
                excludeSemantics: true,
                child: InkWell(
                  key: const ValueKey('shop-search'),
                  borderRadius: BorderRadius.circular(JcfRadii.md),
                  onTap: () => context.push('/shop/search'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: JcfColors.white,
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      border: Border.all(color: JcfColors.line),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: JcfColors.ink400,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.shSearchHint,
                            style: JcfText.body.copyWith(
                              color: JcfColors.ink400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _HarvestBanner(),
              const SizedBox(height: 12),
              ShopAsync<ShopHome>(
                value: async,
                onRetry: () => ref.invalidate(shopHomeProvider),
                builder: (home) {
                  if (home.categories.isEmpty && home.popular.isEmpty) {
                    return ShopMessage(
                      icon: Icons.eco_outlined,
                      title: t.jcfOrganic,
                      body: t.shEmptyShop,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.shCategories.toUpperCase(),
                              style: JcfText.eyebrow.copyWith(
                                color: JcfColors.ink500,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('shop-all-categories'),
                            onPressed: () => context.push('/shop/categories'),
                            child: Text(t.shSeeAll),
                          ),
                        ],
                      ),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: 8,
                        children: [
                          for (final c in home.categories.take(4))
                            _CategoryTile(category: c),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (home.popular.isNotEmpty) ...[
                        Text(
                          t.shPopular.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.ink500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ProductGrid(products: home.popular),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HarvestBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [Color(0xFF0B3D2A), Color(0xFF1E8E50)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Icon(Icons.eco_rounded, color: Color(0xFFBFF0D2), size: 26),
          const SizedBox(height: 10),
          Text(
            t.shHarvestTitle,
            style: JcfText.h3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            t.shHarvestSub,
            style: JcfText.small.copyWith(color: const Color(0xFFDCF5E6)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.2 Categories
// ---------------------------------------------------------------------------

class ShopCategoriesScreen extends ConsumerWidget {
  const ShopCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopCategoriesProvider);
    return ShopScaffold(
      title: t.shCategories,
      trailing: const CartButton(),
      body: ListView(
        padding: shopPadding(context),
        children: [
          ShopAsync<List<ShopCategory>>(
            value: async,
            onRetry: () => ref.invalidate(shopCategoriesProvider),
            builder: (cats) => Column(
              children: [
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: JcfCard(
                      key: ValueKey('category-${c.slug}'),
                      padding: const EdgeInsets.all(12),
                      onTap: () => context.push('/shop/categories/${c.slug}'),
                      child: Row(
                        children: [
                          ShopThumb(
                            tone: c.tone,
                            width: 52,
                            height: 52,
                            radius: 16,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: JcfText.title),
                                Text(
                                  c.pickupOnly
                                      ? t.shPickupOnlySuffix(
                                          t.shItemsCount(c.productsCount),
                                        )
                                      : t.shItemsCount(c.productsCount),
                                  style: JcfText.meta,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: JcfColors.ink400,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.3 Category products + 19.5 Filters and sorting
// ---------------------------------------------------------------------------

class CategoryProductsScreen extends ConsumerStatefulWidget {
  const CategoryProductsScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends ConsumerState<CategoryProductsScreen> {
  ShopFilters _filters = const ShopFilters();

  Future<void> _openFilters(List<ShopProduct> all) async {
    final chosen = await showJcfSheet<ShopFilters>(
      context: context,
      builder: (_) => FilterSheet(initial: _filters, products: all),
    );
    if (chosen != null && mounted) setState(() => _filters = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(categoryProductsProvider(widget.slug));
    final cats = ref.watch(shopCategoriesProvider).asData?.value ?? const [];
    final category = cats.where((c) => c.slug == widget.slug).firstOrNull;
    final all = async.asData?.value ?? const <ShopProduct>[];
    final title =
        category?.name ??
        (all.isNotEmpty ? all.first.categoryName : t.shCategories);
    return ShopScaffold(
      title: title,
      trailing: const CartButton(),
      body: ListView(
        padding: shopPadding(context),
        children: [
          ShopAsync<List<ShopProduct>>(
            value: async,
            onRetry: () =>
                ref.invalidate(categoryProductsProvider(widget.slug)),
            builder: (products) {
              final shown = _filters.apply(products);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        t.shProductsCount(shown.length),
                        key: const ValueKey('category-count'),
                        style: JcfText.meta,
                      ),
                      JcfChip(
                        key: const ValueKey('open-filters'),
                        label: t.shFilter,
                        icon: Icons.tune_rounded,
                        selected:
                            !_filters.isDefault &&
                            (_filters.price != null ||
                                _filters.inStockOnly ||
                                _filters.deliverableOnly),
                        onTap: () => _openFilters(products),
                      ),
                      JcfChip(
                        key: const ValueKey('open-sort'),
                        label: t.shSortChip(sortLabel(t, _filters.sort)),
                        onTap: () => _openFilters(products),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    ShopMessage(
                      icon: Icons.filter_alt_off_outlined,
                      title: t.shNoProductsMatch,
                      body: t.shSearchEmpty,
                      actionLabel: t.shClearAll,
                      onAction: () =>
                          setState(() => _filters = const ShopFilters()),
                    )
                  else
                    ProductGrid(products: shown, showSize: true),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 19.5: sort, price bands, in stock only, can be delivered — and how many
/// products that leaves, before applying.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.products});

  final ShopFilters initial;
  final List<ShopProduct> products;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late ShopFilters _f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final count = _f.apply(widget.products).length;
    String money(double v) => shopPrice(context, v);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(t.shFilterTitle, style: JcfText.h2),
                  ),
                ),
                TextButton(
                  key: const ValueKey('filters-clear'),
                  onPressed: () => setState(() => _f = const ShopFilters()),
                  child: Text(t.shClearAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.shSortBy, style: JcfText.title),
            const SizedBox(height: 4),
            for (final s in ShopSort.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ShopRadioCard(
                  key: ValueKey('sort-${s.name}'),
                  selected: _f.sort == s,
                  onTap: () => setState(() => _f = _f.copyWith(sort: s)),
                  child: Text(sortLabel(t, s), style: JcfText.body),
                ),
              ),
            const SizedBox(height: 8),
            Text(t.shPrice, style: JcfText.title),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final band in PriceBand.values)
                  JcfChip(
                    key: ValueKey('price-${band.name}'),
                    label: switch (band) {
                      PriceBand.under30 => t.shPriceUnder(money(30)),
                      PriceBand.from30To60 => t.shPriceBetween(
                        money(30),
                        money(60),
                      ),
                      PriceBand.over60 => t.shPriceOver(money(60)),
                    },
                    selected: _f.price == band,
                    onTap: () => setState(
                      () => _f = _f.copyWith(
                        price: () => _f.price == band ? null : band,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            JcfCard(
              flat: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  JcfListRow(
                    title: t.shInStockOnly,
                    trailing: JcfSwitch(
                      key: const ValueKey('filter-in-stock'),
                      value: _f.inStockOnly,
                      semanticsLabel: t.shInStockOnly,
                      onChanged: (v) =>
                          setState(() => _f = _f.copyWith(inStockOnly: v)),
                    ),
                  ),
                  const Divider(height: 1, color: JcfColors.line),
                  JcfListRow(
                    title: t.shCanBeDelivered,
                    subtitle: t.shCanBeDeliveredSub,
                    trailing: JcfSwitch(
                      key: const ValueKey('filter-deliverable'),
                      value: _f.deliverableOnly,
                      semanticsLabel: t.shCanBeDelivered,
                      onChanged: (v) =>
                          setState(() => _f = _f.copyWith(deliverableOnly: v)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            JcfButton(
              key: const ValueKey('filters-apply'),
              label: t.shShowProducts(count),
              onPressed: () => Navigator.of(context).pop(_f),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.4 Product search
// ---------------------------------------------------------------------------

class ShopSearchScreen extends ConsumerStatefulWidget {
  const ShopSearchScreen({super.key});

  @override
  ConsumerState<ShopSearchScreen> createState() => _ShopSearchScreenState();
}

class _ShopSearchScreenState extends ConsumerState<ShopSearchScreen> {
  static const _recentKey = 'recent_searches';
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<String> _recent = const [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    try {
      final raw = await ref.read(shopStoreProvider).read(_recentKey);
      final list = raw == null ? const [] : jsonDecode(raw) as List;
      if (mounted) setState(() => _recent = [for (final s in list) '$s']);
    } catch (_) {}
  }

  void _remember(String q) {
    final next = [q, ..._recent.where((r) => r != q)].take(5).toList();
    setState(() => _recent = next);
    ref.read(shopStoreProvider).write(_recentKey, jsonEncode(next));
  }

  void _search(String value, {bool now = false}) {
    _debounce?.cancel();
    void run() {
      if (!mounted) return;
      final q = value.trim();
      setState(() => _query = q);
      if (q.length >= 2) _remember(q);
    }

    if (now) {
      run();
    } else {
      _debounce = Timer(const Duration(milliseconds: 350), run);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    final results = _query.isEmpty
        ? null
        : ref.watch(shopSearchProvider(_query));
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
          children: [
            Row(
              children: [
                JcfIconButton(
                  key: const ValueKey('shop-back'),
                  icon: Icons.arrow_back_rounded,
                  tooltip: t.back,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/shop'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: JcfTextField(
                    key: const ValueKey('shop-search-field'),
                    controller: _controller,
                    hint: t.shSearchHint,
                    prefix: const Icon(Icons.search_rounded, size: 20),
                    textInputAction: TextInputAction.search,
                    onChanged: _search,
                    onSubmitted: (v) => _search(v, now: true),
                    suffix: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('shop-search-clear'),
                            tooltip: t.shClearSearch,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _controller.clear();
                              _search('', now: true);
                            },
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recent.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(t.shRecent, style: JcfText.meta),
                  for (final r in _recent)
                    JcfChip(
                      label: r,
                      onTap: () {
                        _controller.text = r;
                        _search(r, now: true);
                      },
                    ),
                ],
              ),
            const SizedBox(height: 12),
            if (results == null)
              Text(t.shSearchStart, style: JcfText.body)
            else
              ShopAsync<List<ShopProduct>>(
                value: results,
                onRetry: () => ref.invalidate(shopSearchProvider(_query)),
                builder: (found) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t.shResultsFor(found.length, _query).toUpperCase(),
                      key: const ValueKey('search-count'),
                      style: JcfText.eyebrow.copyWith(color: JcfColors.ink500),
                    ),
                    const SizedBox(height: 8),
                    for (final p in found) _SearchRow(product: p),
                    if (found.isEmpty)
                      Text(t.shSearchEmpty, style: JcfText.body),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            JcfNote(
              icon: Icons.help_outline_rounded,
              child: Text(t.shAskShopNote),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.product});

  final ShopProduct product;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = product;
    final size = p.size.isEmpty ? p.categoryName : p.size;
    final meta = !p.inStock
        ? (p.restockNote.isEmpty
              ? t.shOutOfStock
              : t.shOutOfStockBack(p.restockNote))
        : p.isFresh
        ? t.shSizePickupOnly(size)
        : t.shDeliveryOrPickup(size);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: JcfCard(
        key: ValueKey('result-${p.slug}'),
        padding: const EdgeInsets.all(10),
        onTap: () => context.push('/shop/products/${p.slug}'),
        child: Row(
          children: [
            ShopThumb(
              tone: p.tone,
              image: p.image,
              width: 60,
              height: 60,
              iconSize: 20,
              faded: !p.inStock,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: JcfText.title),
                  Text(meta, style: JcfText.meta),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              shopPrice(context, p.price),
              style: JcfText.title.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
