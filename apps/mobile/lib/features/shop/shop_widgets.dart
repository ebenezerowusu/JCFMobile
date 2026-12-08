import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../payments/payment_format.dart' show formatMoney;
import 'shop_cart.dart';
import 'shop_models.dart';

/// Pieces shared by the shop's screens (design 19).

// ---------------------------------------------------------------------------
// Words and numbers
// ---------------------------------------------------------------------------

/// "GHS 85" for a whole amount, "GHS 85.50" otherwise, in the reader's
/// language. Totals use [shopTotal] ("GHS 255.00").
String shopPrice(
  BuildContext context,
  double amount, [
  String currency = 'GHS',
]) {
  if (amount != amount.roundToDouble()) {
    return formatMoney(context, currency, amount);
  }
  final text = NumberFormat.currency(
    locale: Localizations.localeOf(context).toString(),
    name: currency,
    symbol: currency,
    decimalDigits: 0,
  ).format(amount);
  if (text.startsWith(currency) &&
      text.length > currency.length &&
      text[currency.length].trim().isNotEmpty) {
    return '$currency ${text.substring(currency.length)}';
  }
  return text;
}

String shopTotal(
  BuildContext context,
  double amount, [
  String currency = 'GHS',
]) => formatMoney(context, currency, amount);

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// "Thu 3 Dec".
String shopDay(BuildContext context, DateTime d) =>
    DateFormat('EEE d MMM', _locale(context)).format(d);

/// "Thu 3 Dec, 4:20 PM".
String shopDayTime(BuildContext context, DateTime d) =>
    '${shopDay(context, d)}, ${DateFormat.jm(_locale(context)).format(d)}';

/// "Thu 3 Dec 2026".
String shopFullDate(BuildContext context, DateTime d) =>
    DateFormat('EEE d MMM y', _locale(context)).format(d);

/// "4:51 PM".
String shopTime(BuildContext context, DateTime d) =>
    DateFormat.jm(_locale(context)).format(d);

/// "November".
String shopMonth(BuildContext context, DateTime d) =>
    DateFormat.MMMM(_locale(context)).format(d);

/// "Mon 7 – Tue 8 Dec", or one day.
String shopRange(BuildContext context, DateTime from, DateTime? to) {
  final t = AppLocalizations.of(context)!;
  if (to == null || DateUtils.isSameDay(from, to)) {
    return shopDay(context, from);
  }
  return t.shDateRange(shopDay(context, from), shopDay(context, to));
}

String orderStatusLabel(AppLocalizations t, OrderStatus s) => switch (s) {
  OrderStatus.pendingPayment => t.shStatusPending,
  OrderStatus.paid => t.shStatusPaid,
  OrderStatus.packed => t.shStatusPacked,
  OrderStatus.readyForPickup => t.shStatusReady,
  OrderStatus.outForDelivery => t.shStatusOut,
  OrderStatus.delivered => t.shStatusDelivered,
  OrderStatus.collected => t.shStatusCollected,
  OrderStatus.expired => t.shStatusExpired,
  OrderStatus.cancelled => t.shStatusCancelled,
  OrderStatus.refundDue => t.shStatusRefundDue,
  OrderStatus.refunded => t.shStatusRefunded,
};

JcfTone orderStatusTone(OrderStatus s) => switch (s) {
  OrderStatus.readyForPickup ||
  OrderStatus.paid ||
  OrderStatus.packed => JcfTone.green,
  OrderStatus.outForDelivery || OrderStatus.refundDue => JcfTone.orange,
  OrderStatus.delivered || OrderStatus.collected => JcfTone.blue,
  _ => JcfTone.dark,
};

String sortLabel(AppLocalizations t, ShopSort s) => switch (s) {
  ShopSort.popular => t.shSortPopular,
  ShopSort.newest => t.shSortNewest,
  ShopSort.priceLow => t.shSortPriceLow,
  ShopSort.priceHigh => t.shSortPriceHigh,
};

// ---------------------------------------------------------------------------
// Tiles and images
// ---------------------------------------------------------------------------

/// The design's tint pairs (background, ink) for a tone.
(Color, Color) shopToneColors(ShopTone tone) => switch (tone) {
  ShopTone.fresh => (const Color(0xFFE3F5EA), const Color(0xFF1E8E50)),
  ShopTone.honey => (const Color(0xFFFFF1D6), const Color(0xFF9A6215)),
  ShopTone.green => (const Color(0xFFE6F4E2), const Color(0xFF3C8A3F)),
  ShopTone.lime => (const Color(0xFFEEF6D8), const Color(0xFF55701A)),
  ShopTone.grain => (const Color(0xFFF3EFE6), const Color(0xFF6B5C3F)),
  ShopTone.shea => (const Color(0xFFF6EEE4), const Color(0xFF7A5C3F)),
  ShopTone.rose => (const Color(0xFFFBE6EC), const Color(0xFFB4234F)),
  ShopTone.gift => (const Color(0xFFEEE9FB), const Color(0xFF6A4FC4)),
};

/// A product's photo, or its tinted leaf tile until photos arrive (D-78).
class ShopThumb extends StatelessWidget {
  const ShopThumb({
    super.key,
    required this.tone,
    this.image = '',
    this.width,
    this.height = 92,
    this.radius = 14,
    this.faded = false,
    this.iconSize = 30,
    this.semanticLabel,
  });

  final ShopTone tone;
  final String image;
  final double? width;
  final double height;
  final double radius;
  final bool faded;
  final double iconSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = shopToneColors(tone);
    final tile = Container(
      width: width,
      height: height,
      color: bg,
      alignment: Alignment.center,
      child: Icon(Icons.eco_outlined, size: iconSize, color: fg),
    );
    Widget child = image.isEmpty
        ? tile
        : Image.network(
            image,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => tile,
          );
    child = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Opacity(opacity: faded ? 0.5 : 1, child: child),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: child)
        : Semantics(image: true, label: semanticLabel, child: child);
  }
}

// ---------------------------------------------------------------------------
// Frame
// ---------------------------------------------------------------------------

/// The shop's light page: back button, title, optional trailing (the cart,
/// "1 of 3"), a body and an optional pinned bottom.
class ShopScaffold extends StatelessWidget {
  const ShopScaffold({
    super.key,
    required this.title,
    required this.body,
    this.trailing,
    this.bottom,
    this.background = JcfColors.sky25,
    this.onBack,
  });

  final String title;
  final Widget body;
  final Widget? trailing;
  final Widget? bottom;
  final Color background;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: bottom == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
              child: Row(
                children: [
                  JcfIconButton(
                    key: const ValueKey('shop-back'),
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed:
                        onBack ??
                        () => context.canPop()
                            ? context.pop()
                            : context.go('/shop'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.appBar,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// A bottom bar holding one or two buttons.
class ShopBottom extends StatelessWidget {
  const ShopBottom({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = homeGutter(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 12),
        decoration: const BoxDecoration(
          color: JcfColors.white,
          border: Border(top: BorderSide(color: JcfColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

EdgeInsets shopPadding(
  BuildContext context, {
  double top = 4,
  double bottom = 24,
}) {
  final gutter = homeGutter(context);
  return EdgeInsets.fromLTRB(gutter, top, gutter, bottom);
}

/// "1 of 3" on the checkout's app bar.
class StepMeta extends StatelessWidget {
  const StepMeta(this.step, {super.key, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Text(t.shStepOf(step, total), style: JcfText.meta);
  }
}

/// The cart button with its count (19.1, 19.3, 19.6).
class CartButton extends ConsumerWidget {
  const CartButton({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final count = ref.watch(cartCountProvider);
    return Semantics(
      button: true,
      label: t.shCartLabel(count),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          JcfIconButton(
            key: const ValueKey('shop-cart-button'),
            icon: Icons.shopping_cart_outlined,
            tooltip: t.shCartLabel(count),
            onDark: onDark,
            onPressed: () => context.push('/shop/cart'),
          ),
          if (count > 0)
            PositionedDirectional(
              top: -2,
              end: -2,
              child: IgnorePointer(
                child: Container(
                  key: const ValueKey('shop-cart-count'),
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: JcfColors.blue600,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// − n + with 48-pixel targets (19.6, 19.8).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.max = maxCartQuantity,
    this.min = 1,
    this.label,
    this.keyPrefix = 'qty',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int max;
  final int min;

  /// What the count is of, for screen readers.
  final String? label;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    Widget button(IconData icon, String tip, int? next, String key) => SizedBox(
      width: 48,
      height: 48,
      child: IconButton(
        key: ValueKey('$keyPrefix-$key'),
        tooltip: tip,
        onPressed: next == null ? null : () => onChanged(next),
        icon: Icon(icon, size: 20),
        color: JcfColors.blue700,
        disabledColor: JcfColors.ink400.withValues(alpha: 0.5),
      ),
    );
    return Semantics(
      container: true,
      label: t.shQuantity,
      child: Container(
        decoration: BoxDecoration(
          color: JcfColors.sky50,
          borderRadius: BorderRadius.circular(JcfRadii.pill),
          border: Border.all(color: JcfColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(
              Icons.remove_rounded,
              t.shFewer,
              value > min ? value - 1 : null,
              'minus',
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 24),
              child: Semantics(
                liveRegion: true,
                label: label != null ? t.shQuantityOf(label!, value) : null,
                excludeSemantics: label != null,
                child: Text(
                  '$value',
                  key: ValueKey('$keyPrefix-value'),
                  textAlign: TextAlign.center,
                  style: JcfText.title,
                ),
              ),
            ),
            button(
              Icons.add_rounded,
              t.shMore,
              value < max ? value + 1 : null,
              'plus',
            ),
          ],
        ),
      ),
    );
  }
}

/// A label and value on one line, wrapping to two when they don't fit.
class ShopRow extends StatelessWidget {
  const ShopRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
    this.valueKey,
  });

  final String label;
  final String value;
  final bool strong;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? JcfText.title
        : JcfText.small.copyWith(color: JcfColors.ink900);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(label, style: strong ? JcfText.title : JcfText.meta),
          Text(value, key: valueKey, style: style),
        ],
      ),
    );
  }
}

/// A selectable card row for radio groups (19.10, 19.12, 19.13).
class ShopRadioCard extends StatelessWidget {
  const ShopRadioCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.leading,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? JcfColors.sky50 : JcfColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(JcfRadii.md),
          side: BorderSide(
            color: selected ? JcfColors.blue600 : JcfColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(JcfRadii.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],
                  Expanded(child: child),
                  const SizedBox(width: 10),
                  ExcludeSemantics(
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? JcfColors.blue600
                              : const Color(0xFFA9B6D3),
                          width: selected ? 7 : 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading, error with retry, or the data (the shop's own, so errors say
/// "Couldn't load the shop").
class ShopAsync<T> extends StatelessWidget {
  const ShopAsync({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => ShopMessage(
        icon: Icons.wifi_off_rounded,
        title: t.shLoadError,
        body: t.shErrGeneric,
        actionLabel: t.shTryAgain,
        onAction: onRetry,
      ),
      data: builder,
    );
  }
}

/// An icon, a title, words and an optional button: empty states (19.9,
/// 19.22) and errors.
class ShopMessage extends StatelessWidget {
  const ShopMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.tone = JcfTone.green,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final JcfTone tone;

  @override
  Widget build(BuildContext context) {
    // The shared empty / error layout (design 22.1, 22.3).
    return JcfStateMessage(
      icon: icon,
      tone: tone,
      title: title,
      body: body,
      actionLabel: actionLabel,
      onAction: onAction,
      actionKey: actionKey,
      padding: const EdgeInsets.symmetric(vertical: 24),
    );
  }
}

void shopSnack(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));
}

/// The line "2× Wildflower honey, 500 g …… GHS 170" (19.13, 19.19).
class ItemLine extends StatelessWidget {
  const ItemLine({
    super.key,
    required this.quantity,
    required this.title,
    required this.price,
  });

  final int quantity;
  final String title;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 30, child: Text('$quantity×', style: JcfText.small)),
          Expanded(
            child: Text(
              title,
              style: JcfText.small.copyWith(color: JcfColors.ink900),
            ),
          ),
          const SizedBox(width: 8),
          Text(price, style: JcfText.small.copyWith(color: JcfColors.ink900)),
        ],
      ),
    );
  }
}
