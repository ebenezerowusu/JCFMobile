import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../l10n/app_localizations.dart';
import '../consultations/consultation_widgets.dart' show BottomAction;
import '../payments/payment_format.dart' show formatMoney;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import '../programs/registration_services.dart' show receiptSharingProvider;
import '../sessions/session_widgets.dart' show SessionScaffold;
import 'give_models.dart';
import 'give_repository.dart';
import 'give_widgets.dart';

/// 18.11 Donation receipt: the formal record with its number (DR-…,
/// D-294), shared as text or saved as the server's PDF. "For your
/// records" (D-68). Opened by a member's gift id, or by the Paystack
/// reference right after a guest's gift.
class GiveReceiptScreen extends ConsumerStatefulWidget {
  const GiveReceiptScreen({super.key, this.giftId, this.reference})
    : assert(giftId != null || reference != null);

  final String? giftId;
  final String? reference;

  @override
  ConsumerState<GiveReceiptScreen> createState() => _GiveReceiptScreenState();
}

class _GiveReceiptScreenState extends ConsumerState<GiveReceiptScreen> {
  bool _saving = false;

  AsyncValue<Gift> _watch() => widget.giftId != null
      ? ref.watch(myGiftProvider(widget.giftId!))
      : ref.watch(receiptByReferenceProvider(widget.reference!));

  void _retry() => widget.giftId != null
      ? ref.invalidate(myGiftProvider(widget.giftId!))
      : ref.invalidate(receiptByReferenceProvider(widget.reference!));

  Future<void> _share(Gift g) async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref
          .read(receiptSharingProvider)
          .shareText(
            t.gvReceiptShareText(
              g.receiptNumber,
              giveMoney(context, g.currency, g.amount),
              giftTitle(t, g),
              giveDate(context, g.donatedAt),
            ),
          );
    } catch (_) {
      if (mounted) giveSnack(context, t.gvShareFailed);
    }
  }

  Future<void> _save(Gift g) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final repo = ref.read(giveRepositoryProvider);
      final bytes = widget.giftId != null
          ? await repo.giftReceiptPdf(widget.giftId!)
          : await repo.referenceReceiptPdf(widget.reference!);
      await ref
          .read(receiptSharingProvider)
          .sharePdf(bytes, 'Receipt-${g.receiptNumber}');
    } catch (_) {
      if (mounted) giveSnack(context, t.gvPdfFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = _watch();
    final g = async.asData?.value;
    return SessionScaffold(
      title: t.gvReceipt,
      background: const Color(0xFFEEF3FB),
      bottom: g == null || g.receiptNumber.isEmpty
          ? null
          : BottomAction(
              child: Row(
                children: [
                  Expanded(
                    child: JcfButton(
                      key: const ValueKey('give-receipt-share'),
                      label: t.gvShare,
                      icon: Icons.ios_share_rounded,
                      variant: JcfButtonVariant.outline,
                      onPressed: () => _share(g),
                    ),
                  ),
                  if (ref.watch(giveRepositoryProvider).canDownloadPdf) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('give-receipt-pdf'),
                        label: t.gvSavePdf,
                        icon: Icons.picture_as_pdf_rounded,
                        loading: _saving,
                        onPressed: _saving ? null : () => _save(g),
                      ),
                    ),
                  ],
                ],
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          PracticeAsync<Gift>(
            value: async,
            onRetry: _retry,
            builder: (g) => GiveReceiptCard(gift: g),
          ),
        ],
      ),
    );
  }
}

class GiveReceiptCard extends StatelessWidget {
  const GiveReceiptCard({super.key, required this.gift});

  final Gift gift;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final g = gift;
    final (badge, tone) = g.status == GiftStatus.refunded
        ? (t.gvStatusRefunded, JcfTone.dark)
        : (t.gvPaid, JcfTone.green);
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
              JcfBadge(label: badge, tone: tone),
            ],
          ),
          const SizedBox(height: 14),
          Text(t.gvAmount, style: JcfText.meta),
          Text(
            formatMoney(context, g.currency, g.amount),
            key: const ValueKey('give-receipt-amount'),
            style: JcfText.h1.copyWith(fontSize: 30),
          ),
          const Divider(height: 28, color: JcfColors.line),
          GiveRow(
            label: t.gvReceiptNo,
            value: g.receiptNumber,
            valueKey: const ValueKey('give-receipt-number'),
          ),
          GiveRow(label: t.gvDate, value: giveDateTime(context, g.donatedAt)),
          GiveRow(label: t.gvCause, value: giftTitle(t, g)),
          GiveRow(
            label: t.gvFrom,
            value: g.isAnonymous ? t.gvAnonymousName : g.shownAs,
          ),
          GiveRow(label: t.gvPaidBy, value: giftVia(t, g)),
          if (g.paystackReference.isNotEmpty)
            GiveRow(label: t.gvPaymentRef, value: g.paystackReference),
          const Divider(height: 28, color: JcfColors.line),
          Text(t.gvReceiptFoot, style: JcfText.meta),
        ],
      ),
    );
  }
}
