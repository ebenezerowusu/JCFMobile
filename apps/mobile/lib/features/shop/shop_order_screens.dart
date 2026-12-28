import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../core/launch.dart';
import '../../l10n/app_localizations.dart';
import '../payments/payment_format.dart' show paymentChannelLabel;
import '../programs/registration_services.dart'
    show directionsLauncherProvider, receiptSharingProvider;
import 'shop_models.dart';
import 'shop_repository.dart';
import 'shop_widgets.dart';

/// Orders (19.18–19.22): my orders with those on their way first, an
/// order with its pickup code, tracking by the steps staff mark (no live
/// map, D-73), the sales receipt (never a donation receipt, D-27), and
/// the empty state.

/// Opens tel: links (calling the rider), overridable in tests.
final shopLinkOpenerProvider = Provider<Future<bool> Function(String)>(
  (_) => openExternalUrl,
);

String _paidWith(AppLocalizations t, ShopOrder o) =>
    paymentChannelLabel(t, o.channel, o.last4);

// ---------------------------------------------------------------------------
// 19.18 My orders / 19.22 Empty orders
// ---------------------------------------------------------------------------

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(myOrdersProvider);
    return ShopScaffold(
      title: t.shMyOrders,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myOrdersProvider),
        child: ListView(
          padding: shopPadding(context),
          children: [
            ShopAsync<List<ShopOrder>>(
              value: async,
              onRetry: () => ref.invalidate(myOrdersProvider),
              builder: (orders) {
                if (orders.isEmpty) return const _NoOrders();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (onTheWay, group) in groupOrders(orders)) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 8),
                        child: Text(
                          (onTheWay ? t.shOnTheWay : t.shEarlier).toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.ink500,
                          ),
                        ),
                      ),
                      for (final o in group) _OrderCard(order: o),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = order;
    final how =
        o.status == OrderStatus.refundDue && o.refundReason == 'sold_out'
        ? t.shSoldOutMeta
        : o.isPickup
        ? t.shHowPickup
        : t.shHowDelivery;
    final count = o.itemsCount > 0
        ? o.itemsCount
        : o.items.fold(0, (s, i) => s + i.quantity);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: JcfCard(
        key: ValueKey('order-${o.reference}'),
        padding: const EdgeInsets.all(14),
        onTap: () => context.push('/shop/orders/${o.reference}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 6,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.reference, style: JcfText.title),
                    Text(
                      t.shOrderMeta(
                        o.createdAt == null
                            ? ''
                            : shopDay(context, o.createdAt!),
                        t.shItemsCount(count),
                        how,
                      ),
                      style: JcfText.meta,
                    ),
                  ],
                ),
                JcfBadge(
                  label: orderStatusLabel(t, o.status),
                  tone: orderStatusTone(o.status),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final item in o.items.take(4))
                        ShopThumb(
                          tone: item.tone,
                          image: item.image,
                          width: 34,
                          height: 34,
                          radius: 10,
                          iconSize: 14,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  shopPrice(context, o.total, o.currency),
                  style: JcfText.title,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoOrders extends StatelessWidget {
  const _NoOrders();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      key: const ValueKey('orders-empty'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShopMessage(
          icon: Icons.receipt_long_outlined,
          title: t.shNoOrdersTitle,
          body: t.shNoOrdersBody,
          actionLabel: t.shVisitShop,
          actionKey: const ValueKey('orders-visit-shop'),
          onAction: () => context.go('/shop'),
        ),
        Text(
          t.shNoOrdersNote,
          textAlign: TextAlign.center,
          style: JcfText.meta,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 19.19 Order detail
// ---------------------------------------------------------------------------

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.reference});

  final String reference;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    final t = AppLocalizations.of(context)!;
    final sure = await showJcfSheet<bool>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.shCancelTitle, style: JcfText.h2),
          ),
          const SizedBox(height: 8),
          Text(t.shCancelBody, style: JcfText.body),
          const SizedBox(height: 16),
          JcfButton(
            key: const ValueKey('cancel-confirm'),
            label: t.shCancelOrder,
            variant: JcfButtonVariant.danger,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('cancel-keep'),
            label: t.shCancelKeep,
            variant: JcfButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await ref.read(shopRepositoryProvider).cancel(widget.reference);
      if (!mounted) return;
      shopSnack(context, t.shCancelled);
    } on ShopRefused {
      if (mounted) shopSnack(context, t.shCancelTooLate);
    } catch (_) {
      if (mounted) shopSnack(context, t.shErrGeneric);
    } finally {
      ref.invalidate(shopOrderProvider(widget.reference));
      ref.invalidate(myOrdersProvider);
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopOrderProvider(widget.reference));
    return ShopScaffold(
      title: widget.reference,
      body: ListView(
        padding: shopPadding(context),
        children: [
          async.when(
            skipLoadingOnRefresh: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => ShopMessage(
              icon: Icons.search_off_rounded,
              title: t.shLoadError,
              body: t.shOrderNotFound,
              actionLabel: t.shTryAgain,
              onAction: () =>
                  ref.invalidate(shopOrderProvider(widget.reference)),
            ),
            data: (o) => _detail(context, o),
          ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, ShopOrder o) {
    final t = AppLocalizations.of(context)!;
    final centre = o.pickupCentre;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The status, and for a pickup order its code first (19.19).
        JcfCard(
          key: const ValueKey('order-status-card'),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JcfBadge(
                label: orderStatusLabel(t, o.status),
                tone: orderStatusTone(o.status),
              ),
              if (o.isPickup && o.pickupCode.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(t.shPickupCode, style: JcfText.meta),
                Semantics(
                  label:
                      '${t.shPickupCode}: ${o.pickupCode.split('').join(' ')}',
                  excludeSemantics: true,
                  child: Text(
                    o.pickupCode,
                    key: const ValueKey('pickup-code'),
                    style: JcfText.display.copyWith(letterSpacing: 8),
                  ),
                ),
                if (o.heldUntil != null)
                  Text(
                    t.shShowCode(shopDay(context, o.heldUntil!)),
                    style: JcfText.small,
                  ),
              ] else if (o.isPickup && o.status.onTheWay) ...[
                const SizedBox(height: 8),
                Text(t.shAwaitingCode, style: JcfText.small),
              ] else if (o.expectedFrom != null && o.status.onTheWay) ...[
                const SizedBox(height: 8),
                Text(
                  t.shArrives(
                    shopRange(context, o.expectedFrom!, o.expectedTo),
                  ),
                  style: JcfText.small,
                ),
              ],
              if (o.status == OrderStatus.refundDue) ...[
                const SizedBox(height: 8),
                Text(
                  o.refundReason == 'sold_out'
                      ? t.shSoldOutAfterPay
                      : t.shRefundNote,
                  style: JcfText.small,
                ),
              ],
              if (o.status == OrderStatus.refunded && o.refundedAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  t.shRefundedOn(shopDay(context, o.refundedAt!)),
                  style: JcfText.small,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (o.isPickup && centre != null)
          JcfCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.storefront_outlined,
                  tone: JcfTone.green,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        centre.name,
                        style: JcfText.small.copyWith(color: JcfColors.ink900),
                      ),
                      Text(
                        [
                          centre.area,
                          centre.deskHours,
                        ].where((s) => s.isNotEmpty).join(' · '),
                        style: JcfText.meta,
                      ),
                      TextButton(
                        key: const ValueKey('order-directions'),
                        onPressed: () => ref
                            .read(directionsLauncherProvider)
                            .open(
                              latitude: centre.latitude,
                              longitude: centre.longitude,
                              query: [
                                centre.name,
                                centre.address,
                                centre.location,
                              ].where((s) => s.isNotEmpty).join(', '),
                            ),
                        child: Text(t.shDirections),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else if (o.address != null)
          JcfCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const JcfIconTile(
                  icon: Icons.local_shipping_outlined,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.shDeliverTo, style: JcfText.meta),
                      Text(
                        o.address!.oneLine,
                        style: JcfText.small.copyWith(color: JcfColors.ink900),
                      ),
                      if (o.address!.landmark.isNotEmpty)
                        Text(o.address!.landmark, style: JcfText.meta),
                      if (o.isPaid)
                        TextButton(
                          key: const ValueKey('order-track'),
                          onPressed: () =>
                              context.push('/shop/orders/${o.reference}/track'),
                          child: Text(t.shTrackOrder),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        JcfCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              for (final i in o.items)
                ItemLine(
                  quantity: i.quantity,
                  title: i.fullTitle,
                  price: shopPrice(context, i.lineTotal, o.currency),
                ),
              ShopRow(
                label: o.isPickup
                    ? t.shPickupLine
                    : t.shDeliveryLine(o.address?.area ?? ''),
                value: o.deliveryFee == 0
                    ? t.shFree
                    : shopTotal(context, o.deliveryFee, o.currency),
              ),
              const Divider(height: 18, color: JcfColors.line),
              ShopRow(
                label: o.isPaid ? t.shPaidVia(_paidWith(t, o)) : t.shTotal,
                value: shopTotal(context, o.total, o.currency),
                strong: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: JcfButton(
                key: const ValueKey('order-receipt'),
                label: t.shReceipt,
                variant: JcfButtonVariant.soft,
                onPressed: o.isPaid
                    ? () => context.push('/shop/orders/${o.reference}/receipt')
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: JcfButton(
                key: const ValueKey('order-help'),
                label: t.shGetHelp,
                variant: JcfButtonVariant.soft,
                onPressed: () => context.push(
                  centre != null && centre.centreId.isNotEmpty
                      ? '/centres/${centre.centreId}'
                      : '/centres',
                ),
              ),
            ),
          ],
        ),
        if (o.isPickup && o.status.onTheWay) ...[
          const SizedBox(height: 10),
          Text(t.shSomeoneElse, style: JcfText.meta),
        ],
        if (o.canCancel) ...[
          const SizedBox(height: 12),
          JcfButton(
            key: const ValueKey('order-cancel'),
            label: t.shCancelOrder,
            variant: JcfButtonVariant.danger,
            loading: _cancelling,
            onPressed: _cancelling ? null : _cancel,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 19.20 Order tracking
// ---------------------------------------------------------------------------

String stepLabel(AppLocalizations t, String key) => switch (key) {
  'placed' => t.shStepPlaced,
  'paid' => t.shStepPaid,
  'packed' => t.shStepPacked,
  'out_for_delivery' => t.shStepOut,
  'delivered' => t.shStepDelivered,
  'ready_for_pickup' => t.shStepReady,
  'collected' => t.shStepCollected,
  _ => key,
};

class TrackOrderScreen extends ConsumerWidget {
  const TrackOrderScreen({super.key, required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopOrderProvider(reference));
    final now = ref.watch(shopNowProvider)();
    return ShopScaffold(
      title: t.shTrackTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(shopOrderProvider(reference)),
        child: ListView(
          padding: shopPadding(context),
          children: [
            ShopAsync<ShopOrder>(
              value: async,
              onRetry: () => ref.invalidate(shopOrderProvider(reference)),
              builder: (o) {
                final today = DateUtils.dateOnly(now);
                final arriving =
                    o.status == OrderStatus.outForDelivery ||
                        (o.expectedFrom != null &&
                            DateUtils.isSameDay(o.expectedFrom, today) &&
                            DateUtils.isSameDay(
                              o.expectedTo ?? o.expectedFrom,
                              today,
                            ))
                    ? t.shArrivingToday
                    : o.expectedFrom != null
                    ? t.shArrivingRange(
                        shopRange(context, o.expectedFrom!, o.expectedTo),
                      )
                    : orderStatusLabel(t, o.status);
                final where = o.isPickup
                    ? t.shAtCentre(o.pickupCentre?.name ?? '')
                    : t.shToAddress(o.address?.oneLine ?? '');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(JcfRadii.lg),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [JcfColors.cosmic900, JcfColors.cosmic600],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.reference,
                            style: JcfText.meta.copyWith(
                              color: const Color(0xFFDCE6FF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            o.status == OrderStatus.delivered ||
                                    o.status == OrderStatus.collected
                                ? orderStatusLabel(t, o.status)
                                : arriving,
                            key: const ValueKey('track-headline'),
                            style: JcfText.h2.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            where,
                            style: JcfText.small.copyWith(
                              color: const Color(0xFFDCE6FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (o.riderName.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      JcfCard(
                        key: const ValueKey('track-rider'),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const JcfIconTile(
                              icon: Icons.two_wheeler_rounded,
                              tone: JcfTone.orange,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.shRiderOnWay(o.riderName),
                                    style: JcfText.small.copyWith(
                                      color: JcfColors.ink900,
                                    ),
                                  ),
                                  Text(
                                    t.shRiderCalls(o.riderName),
                                    style: JcfText.meta,
                                  ),
                                ],
                              ),
                            ),
                            if (o.riderPhone.isNotEmpty)
                              JcfIconButton(
                                key: const ValueKey('track-call'),
                                icon: Icons.call_rounded,
                                tooltip: t.shCallRider,
                                onPressed: () => ref.read(shopLinkOpenerProvider)(
                                  'tel:${o.riderPhone.replaceAll(RegExp(r'[^0-9+]'), '')}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    JcfCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          for (var i = 0; i < o.steps.length; i++)
                            _StepRow(
                              step: o.steps[i],
                              last: i == o.steps.length - 1,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(t.shNoLiveMap, style: JcfText.meta),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.last});

  final TrackStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final done = step.state == TrackState.done;
    final now = step.state == TrackState.now;
    final label = stepLabel(t, step.key);
    final meta = step.at != null
        ? shopDayTime(context, step.at!)
        : now
        ? t.shStepNow
        : t.shStepNext;
    return Semantics(
      key: ValueKey('step-${step.key}'),
      label:
          '$label, ${done
              ? t.shStepDone
              : now
              ? t.shStepNow
              : t.shStepNext}${step.at != null ? ', $meta' : ''}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? JcfColors.green : Colors.white,
                      border: done
                          ? null
                          : Border.all(
                              color: now
                                  ? JcfColors.orange
                                  : const Color(0xFFCFD8E8),
                              width: now ? 5 : 2,
                            ),
                    ),
                    child: done
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: done ? JcfColors.green : const Color(0xFFE4EAF5),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: JcfText.title.copyWith(
                        fontWeight: step.state == TrackState.todo
                            ? FontWeight.w500
                            : FontWeight.w700,
                        color: step.state == TrackState.todo
                            ? JcfColors.ink400
                            : JcfColors.ink900,
                      ),
                    ),
                    Text(meta, style: JcfText.meta),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.21 Order receipt
// ---------------------------------------------------------------------------

class ShopReceiptScreen extends ConsumerStatefulWidget {
  const ShopReceiptScreen({super.key, required this.reference});

  final String reference;

  @override
  ConsumerState<ShopReceiptScreen> createState() => _ShopReceiptScreenState();
}

class _ShopReceiptScreenState extends ConsumerState<ShopReceiptScreen> {
  bool _saving = false;

  Future<void> _share(ShopOrder o) async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref
          .read(receiptSharingProvider)
          .shareText(
            t.shReceiptShareText(
              o.receiptNumber,
              shopTotal(context, o.total, o.currency),
              o.reference,
              shopFullDate(context, o.paidAt ?? o.createdAt ?? DateTime.now()),
            ),
          );
    } catch (_) {
      if (mounted) shopSnack(context, t.shShareFailed);
    }
  }

  Future<void> _save(ShopOrder o) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final bytes = await ref
          .read(shopRepositoryProvider)
          .receiptPdf(widget.reference);
      await ref
          .read(receiptSharingProvider)
          .sharePdf(bytes, 'Receipt-${o.receiptNumber}');
    } catch (_) {
      if (mounted) shopSnack(context, t.shPdfFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(shopOrderProvider(widget.reference));
    final o = async.asData?.value;
    final ready = o != null && o.isPaid && o.receiptNumber.isNotEmpty;
    return ShopScaffold(
      title: t.shReceipt,
      background: const Color(0xFFEEF3FB),
      bottom: !ready
          ? null
          : ShopBottom(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('receipt-share'),
                        label: t.shShare,
                        icon: Icons.ios_share_rounded,
                        variant: JcfButtonVariant.outline,
                        onPressed: () => _share(o),
                      ),
                    ),
                    if (ref.watch(shopRepositoryProvider).canDownloadPdf) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: JcfButton(
                          key: const ValueKey('receipt-pdf'),
                          label: t.shSavePdf,
                          icon: Icons.picture_as_pdf_rounded,
                          loading: _saving,
                          onPressed: _saving ? null : () => _save(o),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
      body: ListView(
        padding: shopPadding(context),
        children: [
          ShopAsync<ShopOrder>(
            value: async,
            onRetry: () => ref.invalidate(shopOrderProvider(widget.reference)),
            builder: (o) => !o.isPaid
                ? JcfNote(child: Text(t.shReceiptNotReady))
                : ShopReceiptCard(order: o),
          ),
        ],
      ),
    );
  }
}

class ShopReceiptCard extends StatelessWidget {
  const ShopReceiptCard({super.key, required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = order;
    final refunded = o.status == OrderStatus.refunded;
    return JcfCard(
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const JcfLogo(size: 40),
              const Spacer(),
              JcfBadge(
                label: refunded ? t.shStatusRefunded : t.shPaidLabel,
                tone: refunded ? JcfTone.dark : JcfTone.green,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            t.shReceiptKind,
            key: const ValueKey('receipt-kind'),
            style: JcfText.meta,
          ),
          Text(
            shopTotal(context, o.total, o.currency),
            key: const ValueKey('receipt-amount'),
            style: JcfText.h1.copyWith(fontSize: 30),
          ),
          const Divider(height: 28, color: JcfColors.line),
          for (final i in o.items)
            ShopRow(
              label: '${i.quantity} × ${i.fullTitle}',
              value: shopTotal(context, i.lineTotal, o.currency),
            ),
          ShopRow(
            label: o.isPickup
                ? t.shPickupLine
                : t.shDeliveryLine(o.address?.area ?? ''),
            value: o.deliveryFee == 0
                ? t.shFree
                : shopTotal(context, o.deliveryFee, o.currency),
          ),
          const Divider(height: 28, color: JcfColors.line),
          ShopRow(
            label: t.shReceiptNo,
            value: o.receiptNumber,
            valueKey: const ValueKey('receipt-number'),
          ),
          ShopRow(
            label: t.shOrderLabel,
            value: t.shOrderOn(
              o.reference,
              shopFullDate(context, o.paidAt ?? o.createdAt ?? DateTime.now()),
            ),
          ),
          ShopRow(label: t.shPaidBy, value: _paidWith(t, o)),
          if (o.paystackReference.isNotEmpty)
            ShopRow(label: t.shPaymentRef, value: o.paystackReference),
          const Divider(height: 28, color: JcfColors.line),
          Text(
            t.shReceiptFoot,
            key: const ValueKey('receipt-foot'),
            style: JcfText.meta,
          ),
        ],
      ),
    );
  }
}
