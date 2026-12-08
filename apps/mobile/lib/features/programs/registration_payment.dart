import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../payments/payment_flow.dart';
import '../payments/payment_models.dart';
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_widgets.dart';

/// Paying for a registration (designs 7.17–7.21): the shared in-app
/// checkout ([PaymentFlow]) for one registration. Reached from the
/// wizard's last step and from an unpaid registration ("Finish paying",
/// while its places are held). The server confirms — through the status
/// poll or the Paystack webhook, even with the app closed — never the app.

/// `/programs/registrations/<ref>/pay[?channel=card]`, full screen.
String registrationPayRoute(String reference, {PaymentChannel? channel}) =>
    '$myRegistrationsRoute/$reference/pay'
    '${channel == null ? '' : '?channel=${channel.wire}'}';

/// `/programs/registrations/<ref>/confirmed` (7.22), full screen.
String registrationConfirmedRoute(String reference) =>
    '$myRegistrationsRoute/$reference/confirmed';

/// A registration as the checkout's [PaymentSubject].
class RegistrationPaymentSubject implements PaymentSubject {
  RegistrationPaymentSubject(this._repo, this.reference);

  final ProgramsRepository _repo;
  final String reference;

  @override
  Future<PaymentCheckout> start(PaymentChannel channel) async {
    try {
      return await _repo.initializePayment(reference, channel: channel);
    } on RegistrationRefused catch (e) {
      if (const {'expired', 'cancelled', 'confirmed'}.contains(e.code)) {
        throw PaymentUnavailable(e.code);
      }
      rethrow;
    }
  }

  @override
  Future<PaymentStatus> status() => _repo.paymentStatus(reference);
}

class RegistrationPayScreen extends ConsumerStatefulWidget {
  const RegistrationPayScreen({
    super.key,
    required this.reference,
    this.channel,
  });

  final String reference;
  final PaymentChannel? channel;

  @override
  ConsumerState<RegistrationPayScreen> createState() =>
      _RegistrationPayScreenState();
}

class _RegistrationPayScreenState extends ConsumerState<RegistrationPayScreen> {
  /// The registration as it was when paying began: the flow keeps it while
  /// the lists refresh underneath.
  RegistrationDetail? _detail;
  late final _subject = RegistrationPaymentSubject(
    ref.read(programsRepositoryProvider),
    widget.reference,
  );

  String get _ref => widget.reference;

  void _close() => context.canPop()
      ? context.pop()
      : context.go(registrationRoute(widget.reference));

  Future<void> _cancel(RegistrationDetail d) async {
    final t = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.regCancelConfirmTitle),
        content: Text(t.regCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.regKeepPlace),
          ),
          TextButton(
            key: const ValueKey('pay-cancel-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.regCancelPlace),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await ref.read(programsRepositoryProvider).cancel(d.reference);
      if (!mounted) return;
      refreshRegistrations(ref, d.reference);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.regCancelled)));
      context.go(registrationRoute(d.reference));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.regCancelFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(registrationDetailProvider(_ref));
    final d = _detail ??= async.asData?.value;
    if (d == null) {
      return RegistrationPage(
        title: t.payMethodTitle,
        body: async.hasError
            ? ListView(
                padding: registrationPagePadding(context),
                children: [
                  LearningPlaceholder(
                    icon: Icons.wifi_off_rounded,
                    title: t.progLoadError,
                    body: t.learnErrorBody,
                    actionLabel: t.learnRetryLoad,
                    onAction: () =>
                        ref.invalidate(registrationDetailProvider(_ref)),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (d.isConfirmed || d.status != RegistrationStatus.pending) {
      // Nothing to pay: show where it stands.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.go(
          d.isConfirmed
              ? registrationConfirmedRoute(_ref)
              : registrationRoute(_ref),
        );
      });
      return const Scaffold(
        backgroundColor: JcfColors.sky25,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return PaymentFlow(
      subject: _subject,
      amount: d.amount,
      currency: d.currency,
      reference: d.reference,
      summary: t.regPeople(d.quantity),
      initialChannel: widget.channel,
      finalStepLabel: d.roomCount > 0
          ? t.payStepReservingRooms(d.roomCount)
          : t.payStepReservingPlaces(d.quantity),
      holdNote: (status) {
        final at = status?.expiresAt ?? d.expiresAt;
        if (at == null || !at.isAfter(DateTime.now())) return null;
        return t.regHeldUntil(dayAndTime(context, at));
      },
      failedExtraAction: d.cancelRule == CancelRule.allowed
          ? PaymentAction(
              key: const ValueKey('pay-cancel-registration'),
              label: t.regCancelPlace,
              variant: JcfButtonVariant.danger,
              onPressed: () => _cancel(d),
            )
          : null,
      expiredMessage: t.regHoldExpired,
      paidIssueMessage: t.regPaidButFull,
      onClose: _close,
      onConfirmed: (_) => refreshRegistrations(ref, _ref),
      onSettled: () => refreshRegistrations(ref, _ref),
      successActions: (status) => [
        PaymentAction(
          key: const ValueKey('pay-see-registration'),
          label: t.regViewMine,
          onPressed: () => context.go(registrationConfirmedRoute(_ref)),
        ),
        if (status.receiptNumber.isNotEmpty)
          PaymentAction(
            key: const ValueKey('pay-view-receipt'),
            label: t.payViewReceipt,
            variant: JcfButtonVariant.ghost,
            onPressed: () => context.go(registrationReceiptRoute(_ref)),
          ),
      ],
    );
  }
}
