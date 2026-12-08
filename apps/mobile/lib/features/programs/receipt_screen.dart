import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../l10n/app_localizations.dart';
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_services.dart';
import 'registration_widgets.dart';

/// The registration receipt (design 7.24): number, when and how it was
/// paid, the lines and the total — shared as text or as the server's PDF
/// (D-201).
class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({super.key, required this.reference});

  final String reference;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  bool _downloading = false;

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  String _summary(AppLocalizations t, RegistrationDetail d) {
    final paid = d.payment?.amountPaid ?? d.amount;
    return [
      t.regReceiptShareText(
        d.receiptNumber,
        d.program.title,
        formatMoney(context, d.currency, paid),
      ),
      t.regReceiptRegistration(d.reference),
    ].join(' · ');
  }

  Future<void> _share(RegistrationDetail d) async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref.read(receiptSharingProvider).shareText(_summary(t, d));
    } catch (_) {
      if (mounted) _snack(t.regReceiptShareFailed);
    }
  }

  Future<void> _downloadPdf(RegistrationDetail d) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _downloading = true);
    try {
      final bytes = await ref
          .read(programsRepositoryProvider)
          .receiptPdf(d.reference);
      await ref
          .read(receiptSharingProvider)
          .sharePdf(bytes, 'Receipt-${d.receiptNumber}');
    } catch (_) {
      if (mounted) _snack(t.regReceiptPdfFailed);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final detail = ref.watch(registrationDetailProvider(widget.reference));
    final d = detail.asData?.value;
    final ready = d != null && d.hasReceipt;
    return RegistrationPage(
      title: t.regReceipt,
      background: const Color(0xFFEEF3FB),
      body: ListView(
        padding: registrationPagePadding(context),
        children: [
          PracticeAsync<RegistrationDetail>(
            value: detail,
            onRetry: () =>
                ref.invalidate(registrationDetailProvider(widget.reference)),
            builder: (d) => d.hasReceipt
                ? _ReceiptCard(detail: d)
                : JcfNote(
                    icon: Icons.receipt_long_rounded,
                    child: Text(t.regReceiptNone),
                  ),
          ),
        ],
      ),
      bottom: ready
          ? Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: JcfButton(
                      key: const ValueKey('receipt-share'),
                      label: t.certShare,
                      icon: Icons.ios_share_rounded,
                      variant: JcfButtonVariant.soft,
                      onPressed: () => _share(d),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 7,
                    child: JcfButton(
                      key: const ValueKey('receipt-pdf'),
                      label: t.certDownloadPdf,
                      icon: Icons.picture_as_pdf_rounded,
                      loading: _downloading,
                      onPressed: _downloading ? null : () => _downloadPdf(d),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.detail});

  final RegistrationDetail detail;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final d = detail;
    final payment = d.payment;
    return JcfCard(
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              JcfLogo(size: 42),
              const Spacer(),
              Flexible(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(t.regReceipt, style: JcfText.meta),
                    Text(
                      d.receiptNumber,
                      key: const ValueKey('receipt-number'),
                      textAlign: TextAlign.end,
                      style: JcfText.title.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: JcfColors.line),
          if (payment?.paidAt != null)
            LabelValueRow(
              label: t.regPaidOn,
              value: dayAndTime(context, payment!.paidAt!),
            ),
          if (payment != null)
            LabelValueRow(
              label: t.regMethod,
              value: paymentMethodLabel(t, payment),
            ),
          LabelValueRow(label: t.regRegistration, value: d.reference),
          const Divider(height: 24, color: JcfColors.line),
          for (final line in d.priceLines)
            LabelValueRow(
              label: line.quantity > 1
                  ? t.regLineTimes(line.label, line.quantity)
                  : line.label,
              value: formatMoney(context, d.currency, line.amount),
            ),
          const Divider(height: 24, color: JcfColors.line),
          LabelValueRow(
            label: t.regTotalPaid,
            value: formatMoney(
              context,
              d.currency,
              payment?.amountPaid ?? d.amount,
            ),
            strong: true,
          ),
          const SizedBox(height: 8),
          Text(t.regReceiptFoundation, style: JcfText.meta),
          const SizedBox(height: 4),
          Text(t.regRefundsByCentre, style: JcfText.meta),
        ],
      ),
    );
  }
}
