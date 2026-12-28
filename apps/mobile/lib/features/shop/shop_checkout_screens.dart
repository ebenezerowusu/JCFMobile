import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart' show Member;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_flow.dart';
import '../payments/payment_models.dart';
import 'shop_cart.dart';
import 'shop_models.dart';
import 'shop_repository.dart';
import 'shop_widgets.dart';

/// Checkout (19.10–19.17): how it reaches you, where, then review and pay.
/// Pickup at a centre is free; delivery shows its fee as soon as the region
/// is known; fresh produce is pickup only. Guests and members can check
/// out. Paying goes through the app's one checkout (PaymentFlow); stock is
/// held from the moment payment starts.

Member? _member(WidgetRef ref) =>
    ref.watch(authControllerProvider).asData?.value;

/// Back to the cart when there is nothing to check out (a restored route).
bool _cartGone(BuildContext context, WidgetRef ref) {
  if (ref.watch(cartProvider).isNotEmpty) return false;
  // Still reading the saved cart: wait, don't send them away.
  if (ref.watch(cartReadyProvider).isLoading) return true;
  // Only the screen on top moves on: the review under a just-paid order
  // must not pull the success page away when the cart is emptied.
  if (ModalRoute.of(context)?.isCurrent ?? true) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/shop/cart');
    });
  }
  return true;
}

// ---------------------------------------------------------------------------
// 19.10 Delivery or centre pickup
// ---------------------------------------------------------------------------

class FulfilmentScreen extends ConsumerWidget {
  const FulfilmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (_cartGone(context, ref)) {
      return const Scaffold(backgroundColor: JcfColors.white);
    }
    final hasFresh = ref.watch(cartProvider).any((l) => l.isFresh);
    final draft = ref.watch(checkoutProvider);
    final chosen = hasFresh && draft.fulfilment == Fulfilment.delivery
        ? null
        : draft.fulfilment;
    final async = ref.watch(checkoutOptionsProvider);
    return ShopScaffold(
      title: t.shCheckout,
      background: JcfColors.white,
      trailing: const StepMeta(1),
      bottom: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('fulfilment-continue'),
            label: t.shContinue,
            onPressed: chosen == null
                ? null
                : () => context.push(
                    chosen == Fulfilment.delivery
                        ? '/shop/checkout/address'
                        : '/shop/checkout/pickup',
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: shopPadding(context),
        children: [
          Semantics(header: true, child: Text(t.shHowReach, style: JcfText.h2)),
          const SizedBox(height: 14),
          ShopAsync<CheckoutOptions>(
            value: async,
            onRetry: () => ref.invalidate(checkoutOptionsProvider),
            builder: (options) {
              final fees = [
                for (final z in options.zones)
                  t.shZoneFee(shopPrice(context, z.fee), z.name),
              ].join(' · ');
              final places = {
                for (final c in options.pickupCentres)
                  c.location.isEmpty ? c.name : c.location,
              }.join(', ');
              final zone = options.zones.isEmpty ? null : options.zones.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (options.zones.isNotEmpty)
                    Opacity(
                      opacity: hasFresh ? 0.55 : 1,
                      child: ShopRadioCard(
                        key: const ValueKey('choose-delivery'),
                        selected: chosen == Fulfilment.delivery,
                        onTap: hasFresh
                            ? () => shopSnack(context, t.shErrFresh)
                            : () => ref
                                  .read(checkoutProvider.notifier)
                                  .setFulfilment(Fulfilment.delivery),
                        leading: const JcfIconTile(
                          icon: Icons.local_shipping_outlined,
                          size: 44,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.shDeliverToMe, style: JcfText.title),
                            Text(fees, style: JcfText.small),
                            if (zone != null)
                              Text(
                                t.shWorkingDays(zone.minDays, zone.maxDays),
                                style: JcfText.meta,
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  if (options.pickupCentres.isNotEmpty)
                    ShopRadioCard(
                      key: const ValueKey('choose-pickup'),
                      selected: chosen == Fulfilment.pickup,
                      onTap: () => ref
                          .read(checkoutProvider.notifier)
                          .setFulfilment(Fulfilment.pickup),
                      leading: const JcfIconTile(
                        icon: Icons.storefront_outlined,
                        tone: JcfTone.green,
                        size: 44,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.shPickUpAtCentre, style: JcfText.title),
                          Text(t.shPickupFreeAt(places), style: JcfText.small),
                          Text(t.shReadyNextDay, style: JcfText.meta),
                        ],
                      ),
                    )
                  else
                    JcfNote(
                      tone: JcfTone.orange,
                      child: Text(t.shNoPickupCentres),
                    ),
                  const SizedBox(height: 14),
                  JcfNote(
                    key: const ValueKey('fresh-note'),
                    icon: Icons.eco_outlined,
                    tone: hasFresh ? JcfTone.orange : JcfTone.green,
                    child: Text(
                      hasFresh ? t.shFreshNoteSome : t.shFreshNoteNone,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(t.shOutsideCities, style: JcfText.meta),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Contact fields (shared by 19.11 and 19.12)
// ---------------------------------------------------------------------------

class _ContactFields extends StatelessWidget {
  const _ContactFields({
    required this.name,
    required this.phone,
    required this.email,
    required this.showEmail,
    required this.errors,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final bool showEmail;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final nameField = JcfTextField(
      key: const ValueKey('field-name'),
      label: t.shName,
      controller: name,
      errorText: errors['name'],
      autofillHints: const [AutofillHints.name],
      textInputAction: TextInputAction.next,
    );
    final phoneField = JcfTextField(
      key: const ValueKey('field-phone'),
      label: t.shPhone,
      controller: phone,
      errorText: errors['phone'],
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      textInputAction: TextInputAction.next,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth >= 420 &&
                MediaQuery.textScalerOf(context).scale(10) <= 12;
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: nameField),
                      const SizedBox(width: 10),
                      Expanded(child: phoneField),
                    ],
                  )
                : Column(
                    children: [
                      nameField,
                      const SizedBox(height: 12),
                      phoneField,
                    ],
                  );
          },
        ),
        if (showEmail) ...[
          const SizedBox(height: 12),
          JcfTextField(
            key: const ValueKey('field-email'),
            label: t.shEmail,
            controller: email,
            errorText: errors['email'],
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
          ),
        ],
      ],
    );
  }
}

Map<String, String> _contactErrors(
  AppLocalizations t, {
  required String name,
  required String phone,
  required String email,
  required bool needEmail,
}) => {
  if (!ShopChecks.nameOk(name)) 'name': t.shErrName,
  if (!ShopChecks.phoneOk(phone)) 'phone': t.shErrPhone,
  if (needEmail && !ShopChecks.emailOk(email)) 'email': t.shErrEmail,
};

// ---------------------------------------------------------------------------
// 19.11 Delivery address
// ---------------------------------------------------------------------------

class AddressScreen extends ConsumerStatefulWidget {
  const AddressScreen({super.key});

  @override
  ConsumerState<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends ConsumerState<AddressScreen> {
  late final CheckoutDraft _d = ref.read(checkoutProvider);
  Member? _m;
  bool _filled = false;
  late final _name = TextEditingController(text: _d.name);
  late final _phone = TextEditingController(text: _d.phone);
  late final _email = TextEditingController(text: _d.email);
  late final _area = TextEditingController(text: _d.address.area);
  late final _street = TextEditingController(text: _d.address.addressLine);
  late final _landmark = TextEditingController(text: _d.address.landmark);
  late final _gps = TextEditingController(text: _d.address.gps);
  late String _region = _d.address.region;
  late bool _save = _d.saveAddress;
  Map<String, String> _errors = const {};

  bool get _needEmail => _m == null || _m!.email.isEmpty;

  /// The member's own name, phone and email, once they are known.
  void _prefill() {
    _m = _member(ref);
    final m = _m;
    if (_filled || m == null) return;
    _filled = true;
    if (_name.text.isEmpty) _name.text = m.fullName;
    if (_phone.text.isEmpty) _phone.text = m.phone;
    if (_email.text.isEmpty) _email.text = m.email;
  }

  @override
  void initState() {
    super.initState();
    _area.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _area, _street, _landmark, _gps]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _continue(CheckoutOptions options) async {
    final t = AppLocalizations.of(context)!;
    final errors = {
      ..._contactErrors(
        t,
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        needEmail: _needEmail,
      ),
      if (options.zoneFor(_region) == null) 'region': t.shErrRegion,
      if (!ShopChecks.areaOk(_area.text)) 'area': t.shErrArea,
      if (!ShopChecks.streetOk(_street.text)) 'street': t.shErrStreet,
      if (!ShopChecks.gpsOk(_gps.text)) 'gps': t.shErrGps,
    };
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    ref.read(checkoutProvider.notifier).setFulfilment(Fulfilment.delivery);
    await ref
        .read(checkoutProvider.notifier)
        .setAddress(
          DeliveryAddress(
            region: _region,
            area: _area.text.trim(),
            addressLine: _street.text.trim(),
            landmark: _landmark.text.trim(),
            gps: _gps.text.trim().toUpperCase(),
          ),
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          save: _save,
        );
    if (mounted) context.push('/shop/checkout/review');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    _prefill();
    final async = ref.watch(checkoutOptionsProvider);
    final options = async.asData?.value;
    final zone = options?.zoneFor(_region);
    return ShopScaffold(
      title: t.shDeliveryAddress,
      background: JcfColors.white,
      trailing: const StepMeta(2),
      bottom: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('address-continue'),
            label: t.shContinue,
            onPressed: options == null ? null : () => _continue(options),
          ),
        ],
      ),
      body: AutofillGroup(
        child: ListView(
          padding: shopPadding(context),
          children: [
            _ContactFields(
              name: _name,
              phone: _phone,
              email: _email,
              showEmail: _needEmail,
              errors: _errors,
            ),
            const SizedBox(height: 14),
            Text(t.shRegion, style: JcfText.title),
            const SizedBox(height: 6),
            ShopAsync<CheckoutOptions>(
              value: async,
              onRetry: () => ref.invalidate(checkoutOptionsProvider),
              builder: (o) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final z in o.zones)
                    JcfChip(
                      key: ValueKey('region-${z.region}'),
                      label: z.region,
                      selected: _region == z.region,
                      onTap: () => setState(() => _region = z.region),
                    ),
                ],
              ),
            ),
            if (_errors['region'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _errors['region']!,
                  style: JcfText.small.copyWith(color: JcfColors.rose),
                ),
              ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('field-area'),
              label: t.shArea,
              controller: _area,
              errorText: _errors['area'],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('field-street'),
              label: t.shHouseStreet,
              controller: _street,
              errorText: _errors['street'],
              autofillHints: const [AutofillHints.streetAddressLine1],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('field-landmark'),
              label: '${t.shLandmark} · ${t.shLandmarkHint}',
              controller: _landmark,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('field-gps'),
              label: '${t.shGps} · ${t.shOptional}',
              hint: 'GA-000-0000',
              controller: _gps,
              errorText: _errors['gps'],
              textInputAction: TextInputAction.done,
            ),
            if (zone != null) ...[
              const SizedBox(height: 14),
              JcfCard(
                key: const ValueKey('address-fee'),
                flat: true,
                color: JcfColors.sky50,
                padding: const EdgeInsets.all(12),
                child: ShopRow(
                  label: t.shDeliveryTo(
                    _area.text.trim().isEmpty ? zone.name : _area.text.trim(),
                  ),
                  value: shopPrice(context, zone.fee),
                ),
              ),
            ],
            const SizedBox(height: 8),
            JcfListRow(
              title: t.shSaveNextTime,
              trailing: JcfSwitch(
                key: const ValueKey('address-save'),
                value: _save,
                semanticsLabel: t.shSaveNextTime,
                onChanged: (v) => setState(() => _save = v),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.12 Select pickup centre
// ---------------------------------------------------------------------------

class PickupCentreScreen extends ConsumerStatefulWidget {
  const PickupCentreScreen({super.key});

  @override
  ConsumerState<PickupCentreScreen> createState() => _PickupCentreScreenState();
}

class _PickupCentreScreenState extends ConsumerState<PickupCentreScreen> {
  late final CheckoutDraft _d = ref.read(checkoutProvider);
  Member? _m;
  bool _filled = false;
  late final _name = TextEditingController(text: _d.name);
  late final _phone = TextEditingController(text: _d.phone);
  late final _email = TextEditingController(text: _d.email);
  Map<String, String> _errors = const {};

  bool get _needEmail => _m == null || _m!.email.isEmpty;

  /// The member's own name, phone and email, once they are known.
  void _prefill() {
    _m = _member(ref);
    final m = _m;
    if (_filled || m == null) return;
    _filled = true;
    if (_name.text.isEmpty) _name.text = m.fullName;
    if (_phone.text.isEmpty) _phone.text = m.phone;
    if (_email.text.isEmpty) _email.text = m.email;
  }

  /// Members with a name and phone on file aren't asked again.
  bool get _askDetails =>
      _m == null || _m!.phone.isEmpty || _m!.fullName.isEmpty || _needEmail;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _continue(String? centreId) {
    final t = AppLocalizations.of(context)!;
    final errors = {
      ..._contactErrors(
        t,
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        needEmail: _needEmail,
      ),
      if (centreId == null) 'centre': t.shChooseCentre,
    };
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      if (errors['centre'] != null) shopSnack(context, t.shChooseCentre);
      return;
    }
    ref.read(checkoutProvider.notifier)
      ..setFulfilment(Fulfilment.pickup)
      ..setPickupCentre(centreId!)
      ..setContact(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
      );
    context.push('/shop/checkout/review');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    _prefill();
    final async = ref.watch(checkoutOptionsProvider);
    final options = async.asData?.value;
    final draft = ref.watch(checkoutProvider);
    final centres = options?.pickupCentres ?? const <PickupCentre>[];
    final selected =
        draft.pickupCentreId ?? centres.where((c) => c.isMine).firstOrNull?.id;
    return ShopScaffold(
      title: t.shPickupCentre,
      trailing: const StepMeta(2),
      bottom: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('pickup-continue'),
            label: t.shContinue,
            onPressed: options == null ? null : () => _continue(selected),
          ),
        ],
      ),
      body: ListView(
        padding: shopPadding(context),
        children: [
          ShopAsync<CheckoutOptions>(
            value: async,
            onRetry: () => ref.invalidate(checkoutOptionsProvider),
            builder: (o) => o.pickupCentres.isEmpty
                ? JcfNote(
                    tone: JcfTone.orange,
                    child: Text(t.shNoPickupCentres),
                  )
                : Column(
                    children: [
                      for (final c in o.pickupCentres)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ShopRadioCard(
                            key: ValueKey('centre-${c.id}'),
                            selected: c.id == selected,
                            onTap: () => ref
                                .read(checkoutProvider.notifier)
                                .setPickupCentre(c.id),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(c.name, style: JcfText.title),
                                    if (c.isMine)
                                      JcfBadge(label: t.shYourCentre),
                                  ],
                                ),
                                if (c.area.isNotEmpty)
                                  Text(
                                    [c.area, c.location]
                                        .where((s) => s.isNotEmpty)
                                        .toSet()
                                        .join(', '),
                                    style: JcfText.small,
                                  ),
                                if (c.readyDate != null)
                                  Text(
                                    t.shReadyDesk(
                                      shopDay(context, c.readyDate!),
                                      c.deskHours,
                                    ),
                                    style: JcfText.meta,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          if (_askDetails) ...[
            const SizedBox(height: 8),
            Text(t.shYourDetails, style: JcfText.title),
            const SizedBox(height: 8),
            _ContactFields(
              name: _name,
              phone: _phone,
              email: _email,
              showEmail: _needEmail,
              errors: _errors,
            ),
          ],
          const SizedBox(height: 14),
          JcfNote(
            icon: Icons.sms_outlined,
            child: Text(t.shPickupNote(options?.pickupHoldDays ?? 7)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.13 Order summary
// ---------------------------------------------------------------------------

class ReviewOrderScreen extends ConsumerStatefulWidget {
  const ReviewOrderScreen({super.key});

  @override
  ConsumerState<ReviewOrderScreen> createState() => _ReviewOrderScreenState();
}

class _ReviewOrderScreenState extends ConsumerState<ReviewOrderScreen> {
  ShopQuote? _quote;
  bool _failed = false;
  bool _placing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await ref.read(cartProvider.notifier).ready;
    if (!mounted) return;
    final d = ref.read(checkoutProvider);
    final lines = ref.read(cartProvider);
    if (lines.isEmpty) return;
    setState(() => _failed = false);
    try {
      final q = await ref
          .read(shopRepositoryProvider)
          .quote(
            lines,
            fulfilment: d.fulfilment,
            region: d.address.region,
            pickupCentreId: d.pickupCentreId,
          );
      if (!mounted) return;
      ref.read(cartProvider.notifier).applyQuote(q);
      setState(() {
        _quote = q;
        _error = q.ok ? null : _problemText(q.problems.first);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  String _problemText(String code) {
    final t = AppLocalizations.of(context)!;
    return switch (code) {
      'out_of_stock' => t.shErrOutOfStock,
      'price_changed' => t.shErrPriceChanged,
      'fresh_pickup_only' => t.shErrFresh,
      'no_delivery_zone' => t.shErrNoZone,
      'bad_phone' => t.shErrPhone,
      'bad_email' => t.shErrEmail,
      'bad_name' => t.shErrName,
      'bad_address' => t.shErrStreet,
      'bad_gps' => t.shErrGps,
      'no_pickup_centre' => t.shChooseCentre,
      _ => t.shErrGeneric,
    };
  }

  Future<void> _pay() async {
    final quote = _quote;
    if (quote == null || _placing) return;
    final lines = ref.read(cartProvider);
    final d = ref.read(checkoutProvider);
    final member = ref.read(authControllerProvider).asData?.value;
    final signature = checkoutSignature(lines, d);
    final pending = ref.read(pendingOrderProvider);
    final now = ref.read(shopNowProvider)();
    if (pending != null &&
        pending.signature == signature &&
        pending.order.expiresAt != null &&
        pending.order.expiresAt!.isAfter(now)) {
      context.push('/shop/checkout/pay');
      return;
    }
    setState(() {
      _placing = true;
      _error = null;
    });
    final repo = ref.read(shopRepositoryProvider);
    try {
      if (pending != null) {
        // A changed cart: let go of the old hold before making a new one.
        repo.cancel(pending.order.reference).ignore();
      }
      final order = await repo.createOrder(
        OrderRequest(
          lines: lines,
          fulfilment: d.fulfilment ?? Fulfilment.pickup,
          name: d.name.isNotEmpty ? d.name : member?.fullName ?? '',
          email: d.email.isNotEmpty ? d.email : member?.email ?? '',
          phone: d.phone.isNotEmpty ? d.phone : member?.phone ?? '',
          address: d.address,
          pickupCentreId: d.pickupCentreId,
          expectedTotal: quote.total,
        ),
      );
      ref
          .read(pendingOrderProvider.notifier)
          .set(PendingOrder(order, signature));
      if (mounted) context.push('/shop/checkout/pay');
    } on ShopRefused catch (e) {
      if (!mounted) return;
      final q = e.quote;
      if (q != null) ref.read(cartProvider.notifier).applyQuote(q);
      setState(() {
        if (q != null) _quote = q;
        _error = _problemText(e.code);
      });
      if (e.code == 'out_of_stock') {
        shopSnack(context, _error!);
        context.go('/shop/cart');
      }
    } catch (_) {
      if (mounted) setState(() => _error = _problemText(''));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (_cartGone(context, ref)) {
      return const Scaffold(backgroundColor: JcfColors.sky25);
    }
    final d = ref.watch(checkoutProvider);
    final lines = ref.watch(cartProvider);
    final member = _member(ref);
    final options = ref.watch(checkoutOptionsProvider).asData?.value;
    final quote = _quote;
    final pickup = d.fulfilment == Fulfilment.pickup;
    final centre = options?.pickupCentres
        .where((c) => c.id == d.pickupCentreId)
        .firstOrNull;
    final zone = options?.zoneFor(d.address.region);
    final now = ref.watch(shopNowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    DateTime working(int n) {
      var day = today;
      var left = n;
      while (left > 0) {
        day = day.add(const Duration(days: 1));
        if (day.weekday <= 5) left--;
      }
      return day;
    }

    final name = d.name.isNotEmpty ? d.name : member?.fullName ?? '';
    final phone = d.phone.isNotEmpty ? d.phone : member?.phone ?? '';
    return ShopScaffold(
      title: t.shReviewOrder,
      trailing: const StepMeta(3),
      bottom: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('review-pay'),
            label: quote == null
                ? t.shContinue
                : t.shPayAmount(shopPrice(context, quote.total)),
            loading: _placing,
            onPressed: quote == null || !quote.ok || _placing ? null : _pay,
          ),
        ],
      ),
      body: ListView(
        padding: shopPadding(context),
        children: [
          if (_failed)
            JcfNote(
              tone: JcfTone.orange,
              icon: Icons.wifi_off_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.shRepriceFailed),
                  TextButton(
                    key: const ValueKey('review-retry'),
                    onPressed: _load,
                    child: Text(t.shTryAgain),
                  ),
                ],
              ),
            )
          else if (quote == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            JcfCard(
              key: const ValueKey('review-summary'),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final l in lines)
                    ItemLine(
                      quantity: l.quantity,
                      title: l.variantLabel.isEmpty
                          ? l.title
                          : '${l.title}, ${l.variantLabel}',
                      price: shopPrice(
                        context,
                        quote.lineFor(l.variantId)?.lineTotal ?? l.lineTotal,
                      ),
                    ),
                  const Divider(height: 18, color: JcfColors.line),
                  ShopRow(
                    label: t.shSubtotal,
                    value: shopTotal(context, quote.subtotal),
                  ),
                  ShopRow(
                    label: pickup
                        ? t.shPickupLine
                        : t.shDeliveryLine(
                            d.address.area.isEmpty
                                ? (zone?.name ?? '')
                                : d.address.area,
                          ),
                    value: pickup
                        ? t.shFree
                        : shopTotal(context, quote.deliveryFee),
                    valueKey: const ValueKey('review-fee'),
                  ),
                  const Divider(height: 18, color: JcfColors.line),
                  ShopRow(
                    label: t.shTotal,
                    value: shopTotal(context, quote.total),
                    strong: true,
                    valueKey: const ValueKey('review-total'),
                  ),
                ],
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            JcfNote(
              key: const ValueKey('review-error'),
              tone: JcfTone.orange,
              icon: Icons.error_outline_rounded,
              child: Text(_error!),
            ),
          ],
          const SizedBox(height: 12),
          JcfCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JcfIconTile(
                  icon: pickup
                      ? Icons.storefront_outlined
                      : Icons.local_shipping_outlined,
                  tone: pickup ? JcfTone.green : JcfTone.blue,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [name, phone].where((s) => s.isNotEmpty).join(' · '),
                        style: JcfText.small.copyWith(color: JcfColors.ink900),
                      ),
                      if (pickup && centre != null) ...[
                        Text(centre.name, style: JcfText.meta),
                        if (centre.readyDate != null)
                          Text(
                            t.shReadyOn(shopDay(context, centre.readyDate!)),
                            style: JcfText.meta,
                          ),
                      ] else if (!pickup) ...[
                        Text(d.address.oneLine, style: JcfText.meta),
                        if (zone != null)
                          Text(
                            t.shArrives(
                              shopRange(
                                context,
                                working(zone.minDays),
                                working(zone.maxDays),
                              ),
                            ),
                            style: JcfText.meta,
                          ),
                      ],
                      TextButton(
                        key: const ValueKey('review-change'),
                        onPressed: () => context.pop(),
                        child: Text(t.shChange),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(t.shPayWith, style: JcfText.title),
          const SizedBox(height: 8),
          for (final (channel, title, meta) in [
            (
              PaymentChannel.mobileMoney,
              t.payMobileMoney,
              t.payMobileMoneyNetworks,
            ),
            (PaymentChannel.card, t.payCard, t.payCardBrands),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ShopRadioCard(
                key: ValueKey('review-${channel.wire}'),
                selected: d.channel == channel,
                onTap: () =>
                    ref.read(checkoutProvider.notifier).setChannel(channel),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: JcfText.title),
                    Text(meta, style: JcfText.meta),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: JcfColors.ink400,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(t.shPaySecure, style: JcfText.meta)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.14–19.17 Paying, through the app's one checkout
// ---------------------------------------------------------------------------

class ShopPayScreen extends ConsumerStatefulWidget {
  const ShopPayScreen({super.key});

  @override
  ConsumerState<ShopPayScreen> createState() => _ShopPayScreenState();
}

class _ShopPayScreenState extends ConsumerState<ShopPayScreen> {
  late final PendingOrder? _pending = ref.read(pendingOrderProvider);
  late final ShopOrderSubject? _subject = _pending == null
      ? null
      : ShopOrderSubject(
          ref.read(shopRepositoryProvider),
          _pending.order.reference,
        );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final pending = _pending;
    if (pending == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? context.go('/shop/cart') : null,
      );
      return const Scaffold(backgroundColor: JcfColors.sky25);
    }
    final order = pending.order;
    final channel = ref.read(checkoutProvider).channel;
    final holdMinutes =
        ref.read(checkoutOptionsProvider).asData?.value.holdMinutes ?? 30;
    return PaymentFlow(
      subject: _subject!,
      amount: order.total,
      currency: order.currency,
      reference: order.reference,
      summary: t.shItemsCount(
        order.itemsCount > 0
            ? order.itemsCount
            : order.items.fold(0, (s, i) => s + i.quantity),
      ),
      initialChannel: channel,
      autoStart: true,
      finalStepLabel: t.shStepFarm,
      holdNote: (status) {
        final until = status?.expiresAt;
        return until != null
            ? t.shHeldUntil(shopTime(context, until))
            : t.shHeldMinutes(holdMinutes);
      },
      expiredMessage: t.shHoldExpired,
      paidIssueMessage: t.shSoldOutAfterPay,
      onClose: () =>
          context.canPop() ? context.pop() : context.go('/shop/cart'),
      onConfirmed: (_) {
        ref.read(cartProvider.notifier).clear();
        ref.read(pendingOrderProvider.notifier).set(null);
        ref.invalidate(myOrdersProvider);
        ref.invalidate(shopHomeProvider);
      },
      onSettled: () {
        ref.invalidate(myOrdersProvider);
      },
      successActions: (_) => const [],
      successBuilder: (context, status) => OrderPlacedView(order: order),
    );
  }
}

// ---------------------------------------------------------------------------
// 19.16 Order successful
// ---------------------------------------------------------------------------

class OrderPlacedView extends ConsumerWidget {
  const OrderPlacedView({super.key, required this.order});

  /// The order as made; the server's fresh copy (with its dates) replaces
  /// it when it arrives.
  final ShopOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final o =
        ref.watch(shopOrderProvider(order.reference)).asData?.value ?? order;
    final first = o.name.trim().split(RegExp(r'\s+')).first;
    final pickup = o.isPickup;
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: ShopBottom(
        children: [
          JcfButton(
            key: const ValueKey('placed-track'),
            label: pickup ? t.shViewOrder : t.shTrackOrder,
            onPressed: () => context.go(
              pickup
                  ? '/shop/orders/${o.reference}'
                  : '/shop/orders/${o.reference}/track',
            ),
          ),
          JcfButton(
            key: const ValueKey('placed-keep-shopping'),
            label: t.shKeepShopping,
            variant: JcfButtonVariant.ghost,
            onPressed: () => context.go('/shop'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: shopPadding(context, top: 32),
          children: [
            const Center(
              child: JcfIconTile(
                icon: Icons.check_rounded,
                tone: JcfTone.green,
                size: 80,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                t.shOrderPlaced,
                key: const ValueKey('order-placed'),
                textAlign: TextAlign.center,
                style: JcfText.h1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              first.isEmpty ? t.shThanks : t.shThanksName(first),
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
            const SizedBox(height: 16),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ShopRow(label: t.shOrderLabel, value: o.reference),
                  if (o.expectedFrom != null)
                    ShopRow(
                      label: pickup ? t.shReadyLabel : t.shArrivesLabel,
                      value: shopRange(context, o.expectedFrom!, o.expectedTo),
                    ),
                  if (pickup && o.pickupCentre != null)
                    ShopRow(label: t.shAtLabel, value: o.pickupCentre!.name)
                  else if (o.address != null)
                    ShopRow(
                      label: t.shToLabel,
                      value: [
                        o.address!.area,
                        o.address!.region,
                      ].where((s) => s.isNotEmpty).join(', '),
                    ),
                  ShopRow(
                    label: t.shPaidLabel,
                    value: shopTotal(context, o.total, o.currency),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              pickup ? t.shTextWhenReady : t.shTextWhenOut,
              textAlign: TextAlign.center,
              style: JcfText.meta,
            ),
          ],
        ),
      ),
    );
  }
}
