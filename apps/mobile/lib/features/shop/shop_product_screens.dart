import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'shop_cart.dart';
import 'shop_models.dart';
import 'shop_repository.dart';
import 'shop_widgets.dart';

/// 19.6 Product detail and 19.7 its gallery. Price, size, stock and how it
/// can reach you sit above the fold.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String? _variantId;
  int _quantity = 1;
  int _photo = 0;

  ShopVariant? _variant(ShopProductDetail d) {
    if (d.variants.isEmpty) return null;
    return d.variants.where((v) => v.id == _variantId).firstOrNull ??
        d.variants.where((v) => v.inStock).firstOrNull ??
        d.variants.first;
  }

  void _add(ShopProductDetail d, ShopVariant v) {
    final t = AppLocalizations.of(context)!;
    final p = d.product;
    ref
        .read(cartProvider.notifier)
        .add(
          CartLine(
            variantId: v.id,
            productSlug: p.slug,
            title: p.title,
            variantLabel: v.label,
            unitPrice: v.price,
            quantity: _quantity,
            tone: p.tone,
            isFresh: p.isFresh,
            image: d.images.isNotEmpty ? d.images.first.url : p.image,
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
    setState(() => _quantity = 1);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopProductProvider(widget.slug));
    final d = async.asData?.value;
    final v = d == null ? null : _variant(d);
    final inCart = v == null
        ? 0
        : ref.watch(
            cartProvider.select(
              (lines) => lines
                  .where((l) => l.variantId == v.id)
                  .fold(0, (s, l) => s + l.quantity),
            ),
          );
    final room = v == null ? 0 : (v.stock - inCart).clamp(0, maxCartQuantity);
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: d == null || v == null
          ? null
          : ShopBottom(
              children: [
                Row(
                  children: [
                    QuantityStepper(
                      keyPrefix: 'detail-qty',
                      value: _quantity.clamp(1, room < 1 ? 1 : room),
                      max: room < 1 ? 1 : room,
                      label: d.product.title,
                      onChanged: (q) => setState(() => _quantity = q),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('detail-add'),
                        label: v.inStock
                            ? t.shAddToCartPrice(
                                shopPrice(context, v.price * _quantity),
                              )
                            : t.shOutOfStock,
                        onPressed: v.inStock && room > 0
                            ? () => _add(d, v)
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
      body: async.when(
        loading: () =>
            const SafeArea(child: Center(child: CircularProgressIndicator())),
        error: (_, _) => SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/shop'),
                  ),
                ),
              ),
              ShopMessage(
                icon: Icons.wifi_off_rounded,
                title: t.shLoadError,
                body: t.shErrGeneric,
                actionLabel: t.shTryAgain,
                onAction: () =>
                    ref.invalidate(shopProductProvider(widget.slug)),
              ),
            ],
          ),
        ),
        data: (d) => _body(context, d, v),
      ),
    );
  }

  Widget _body(BuildContext context, ShopProductDetail d, ShopVariant? v) {
    final t = AppLocalizations.of(context)!;
    final p = d.product;
    final total = d.images.isEmpty ? 1 : d.images.length;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 300,
          child: Stack(
            children: [
              Positioned.fill(
                child: d.images.isEmpty
                    ? ShopThumb(
                        tone: p.tone,
                        height: 300,
                        radius: 0,
                        iconSize: 64,
                        semanticLabel: t.shPhotoOfProduct(p.title),
                      )
                    : Semantics(
                        button: true,
                        label: t.shOpenGallery,
                        child: GestureDetector(
                          key: const ValueKey('detail-photos'),
                          onTap: () => context.push(
                            '/shop/products/${p.slug}/photos?i=$_photo',
                          ),
                          child: PageView.builder(
                            itemCount: d.images.length,
                            onPageChanged: (i) => setState(() => _photo = i),
                            itemBuilder: (_, i) => ShopThumb(
                              tone: p.tone,
                              image: d.images[i].url,
                              height: 300,
                              radius: 0,
                              semanticLabel: d.images[i].alt.isEmpty
                                  ? t.shPhotoOfProduct(p.title)
                                  : d.images[i].alt,
                            ),
                          ),
                        ),
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      JcfIconButton(
                        key: const ValueKey('shop-back'),
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/shop'),
                      ),
                      const Spacer(),
                      const CartButton(),
                    ],
                  ),
                ),
              ),
              if (d.images.length > 1)
                PositionedDirectional(
                  end: 14,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xB8060E4A),
                      borderRadius: BorderRadius.circular(JcfRadii.pill),
                    ),
                    child: Text(
                      t.shPhotoOf(_photo + 1, total),
                      style: JcfText.meta.copyWith(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: shopPadding(context, top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.categoryName.isNotEmpty)
                JcfBadge(label: p.categoryName, tone: JcfTone.orange),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(p.title, style: JcfText.h2),
                  ),
                  if (v != null)
                    Text(
                      shopPrice(context, v.price),
                      key: const ValueKey('detail-price'),
                      style: JcfText.h2.copyWith(fontWeight: FontWeight.w800),
                    ),
                ],
              ),
              if (d.variants.length > 1) ...[
                const SizedBox(height: 12),
                Semantics(
                  label: t.shSizeLabel,
                  container: true,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in d.variants)
                        JcfChip(
                          key: ValueKey('variant-${option.id}'),
                          label: option.label,
                          selected: option.id == v?.id,
                          onTap: () => setState(() {
                            _variantId = option.id;
                            _quantity = 1;
                          }),
                        ),
                    ],
                  ),
                ),
              ] else if (v != null && v.label.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(v.label, style: JcfText.meta),
              ],
              const SizedBox(height: 10),
              if (v != null)
                Row(
                  key: const ValueKey('detail-stock'),
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: v.inStock ? JcfColors.green : JcfColors.ink400,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        !v.inStock
                            ? (p.restockNote.isEmpty
                                  ? t.shOutOfStock
                                  : t.shOutOfStockBack(p.restockNote))
                            : v.stock <= 5
                            ? t.shOnlyLeft(v.stock)
                            : t.shInStock,
                        style: JcfText.small.copyWith(
                          color: v.inStock
                              ? JcfColors.greenInk
                              : JcfColors.ink500,
                        ),
                      ),
                    ),
                  ],
                ),
              if (d.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(d.description, style: JcfText.body),
              ],
              const SizedBox(height: 14),
              JcfCard(
                flat: true,
                color: JcfColors.sky50,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    if (d.originNote.isNotEmpty) ...[
                      _InfoLine(icon: Icons.eco_outlined, text: d.originNote),
                      const SizedBox(height: 8),
                    ],
                    _InfoLine(
                      key: const ValueKey('detail-reach'),
                      icon: p.isFresh
                          ? Icons.storefront_outlined
                          : Icons.local_shipping_outlined,
                      text: p.isFresh ? t.shPickupOnlyInfo : t.shDeliveryInfo,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: JcfColors.blue700),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: JcfText.small)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 19.7 Product image gallery
// ---------------------------------------------------------------------------

class ProductGalleryScreen extends ConsumerStatefulWidget {
  const ProductGalleryScreen({super.key, required this.slug, this.initial = 0});

  final String slug;
  final int initial;

  @override
  ConsumerState<ProductGalleryScreen> createState() =>
      _ProductGalleryScreenState();
}

class _ProductGalleryScreenState extends ConsumerState<ProductGalleryScreen> {
  late int _index = widget.initial;
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final d = ref.watch(shopProductProvider(widget.slug)).asData?.value;
    final images = d?.images ?? const <ShopImage>[];
    final count = images.isEmpty ? 1 : images.length;
    final index = _index.clamp(0, count - 1);
    final current = images.isEmpty ? null : images[index];
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  JcfIconButton(
                    key: const ValueKey('gallery-close'),
                    icon: Icons.close_rounded,
                    tooltip: t.shCloseGallery,
                    onDark: true,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/shop/products/${widget.slug}'),
                  ),
                  Expanded(
                    child: Text(
                      t.shGalleryCount(index + 1, count),
                      key: const ValueKey('gallery-count'),
                      textAlign: TextAlign.center,
                      style: JcfText.title.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: d == null
                  ? const Center(child: CircularProgressIndicator())
                  : PageView.builder(
                      controller: _pages,
                      itemCount: count,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => InteractiveViewer(
                        child: Center(
                          child: ShopThumb(
                            tone: d.product.tone,
                            image: images.isEmpty ? '' : images[i].url,
                            height: 360,
                            radius: 16,
                            iconSize: 64,
                            semanticLabel:
                                images.isEmpty || images[i].alt.isEmpty
                                ? t.shPhotoOfProduct(d.product.title)
                                : images[i].alt,
                          ),
                        ),
                      ),
                    ),
            ),
            if (current != null && current.caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(
                  current.caption,
                  textAlign: TextAlign.center,
                  style: JcfText.body.copyWith(color: const Color(0xFFDCE6FF)),
                ),
              ),
            if (images.length > 1)
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  itemCount: images.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Semantics(
                    button: true,
                    selected: i == index,
                    label: t.shGalleryCount(i + 1, images.length),
                    child: GestureDetector(
                      key: ValueKey('gallery-thumb-$i'),
                      onTap: () => _pages.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: i == index
                                ? Colors.white
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ShopThumb(
                          tone: d!.product.tone,
                          image: images[i].url,
                          width: 52,
                          height: 52,
                          radius: 10,
                          iconSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
