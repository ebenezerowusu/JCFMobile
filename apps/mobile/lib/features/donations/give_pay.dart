import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_flow.dart';
import '../payments/payment_models.dart';
import 'give_models.dart';
import 'give_repository.dart';
import 'give_widgets.dart';

/// Paying for a gift (18.6–18.10) through the app's one checkout
/// (lib/features/payments, designs 7.17–7.21): the method page is the
/// review (18.6), Paystack's page (18.7), processing with status polling
/// (18.8), then the thank-you (18.9) or the shared failed page (18.10),
/// whose words follow D-231 — "No money was taken" only when the server
/// says so. The cause is fixed in the draft before payment starts and
/// travels in the transaction's metadata.

String _firstName(String full) {
  final parts = full.trim().split(RegExp(r'\s+'));
  return parts.isEmpty ? '' : parts.first;
}

// ---------------------------------------------------------------------------
// 18.6–18.10 One-time gift
// ---------------------------------------------------------------------------

class GivePayScreen extends ConsumerStatefulWidget {
  const GivePayScreen({super.key});

  @override
  ConsumerState<GivePayScreen> createState() => _GivePayScreenState();
}

class _GivePayScreenState extends ConsumerState<GivePayScreen> {
  late final GiveDraft _draft = ref.read(giveDraftProvider);
  late final GiveSubject _subject = GiveSubject(
    ref.read(giveRepositoryProvider),
    _draft,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final member = ref.watch(authControllerProvider).asData?.value;
    final amount = _draft.amount;
    if (amount == null) {
      // Opened without a gift in hand (e.g. a restored route).
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? context.go('/give') : null,
      );
      return const Scaffold(backgroundColor: JcfColors.sky25);
    }
    final money = giveMoney(context, _draft.cause?.currency ?? 'GHS', amount);
    final receiptTo = member?.email.isNotEmpty == true
        ? member!.email
        : _draft.email;
    final name = member?.fullName ?? _draft.name;
    return PaymentFlow(
      subject: _subject,
      amount: amount,
      currency: _draft.cause?.currency ?? 'GHS',
      reference: _draft.cause?.title ?? t.gvNeededMost,
      summary: t.gvOneTimeLower,
      methodTitle: t.gvReviewTitle,
      continueLabel: t.gvGiveAmount(money),
      details: [
        if (receiptTo.isNotEmpty) (t.gvReceiptTo, receiptTo),
        (t.gvShownAs, _draft.anonymous ? t.gvAnonymousName : name),
      ],
      finalStepLabel: t.gvStepReceipt,
      expiredMessage: t.gvErrorCauseClosed,
      onClose: () => context.pop(),
      onConfirmed: (_) {
        ref.invalidate(giveHomeProvider);
        ref.invalidate(givingSummaryProvider);
      },
      successActions: (_) => const [],
      successBuilder: (context, status) => GiveSuccessView(
        amount: amount,
        currency: _draft.cause?.currency ?? 'GHS',
        reference: _subject.reference ?? '',
        outcome: _subject.outcome,
        fallbackName: _draft.anonymous && member == null ? '' : name,
        causeTitle: _draft.cause?.title,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.9 Donation successful
// ---------------------------------------------------------------------------

class GiveSuccessView extends ConsumerWidget {
  const GiveSuccessView({
    super.key,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.outcome,
    this.fallbackName = '',
    this.causeTitle,
  });

  final double amount;
  final String currency;
  final String reference;
  final GiveOutcome outcome;
  final String fallbackName;
  final String? causeTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final money = giveMoney(context, currency, amount);
    final name = _firstName(
      outcome.donorName.isNotEmpty ? outcome.donorName : fallbackName,
    );
    final title = outcome.causeTitle.isNotEmpty
        ? outcome.causeTitle
        : causeTitle;
    final today = ref.read(giveTodayProvider)();
    final day = today.day > 28 ? 28 : today.day;
    const soft = Color(0xFFDCE6FF);
    return Scaffold(
      backgroundColor: JcfColors.cosmic900,
      body: CosmicPanel(
        radius: BorderRadius.zero,
        padding: EdgeInsets.zero,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(top: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        name.isEmpty ? t.gvThankYou : t.gvThankYouName(name),
                        key: const ValueKey('give-success'),
                        textAlign: TextAlign.center,
                        style: JcfText.h1.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title == null
                          ? t.gvSuccessBodyGeneral(money)
                          : t.gvSuccessBody(money, title),
                      textAlign: TextAlign.center,
                      style: JcfText.body.copyWith(color: soft),
                    ),
                    if (outcome.receiptNumber.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        t.gvReceiptNumberIs(outcome.receiptNumber),
                        key: const ValueKey('give-success-receipt'),
                        textAlign: TextAlign.center,
                        style: JcfText.meta.copyWith(color: soft),
                      ),
                    ],
                    if (outcome.hasGoal) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(JcfRadii.md),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              children: [
                                Text(
                                  t.gvNowPercent(outcome.progressPercent),
                                  style: JcfText.small.copyWith(color: soft),
                                ),
                                Text(
                                  giveMoney(
                                    context,
                                    currency,
                                    outcome.raisedAmount,
                                  ),
                                  style: JcfText.small.copyWith(color: soft),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            JcfProgressBar(
                              value: outcome.progressPercent / 100,
                              onDark: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: JcfCard(
                  key: const ValueKey('give-make-monthly'),
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.gvMakeMonthly, style: JcfText.title),
                          Text(
                            t.gvAmountOnDay(money, ordinalDay(t, day)),
                            style: JcfText.meta,
                          ),
                        ],
                      ),
                      JcfButton(
                        key: const ValueKey('give-make-monthly-set-up'),
                        label: t.gvSetUp,
                        size: JcfButtonSize.small,
                        expand: false,
                        onPressed: () {
                          ref.read(giveDraftProvider.notifier)
                            ..setAmount(amount)
                            ..setMonthly(true)
                            ..setDay(day);
                          context.pushReplacement('/give/monthly/setup');
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('give-view-receipt'),
                        label: t.gvViewReceipt,
                        variant: JcfButtonVariant.white,
                        onPressed: reference.isEmpty
                            ? null
                            : () => context.pushReplacement(
                                '/give/receipt/$reference',
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('give-done'),
                        label: t.gvDone,
                        variant: JcfButtonVariant.soft,
                        onPressed: () => context.go('/give'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.13 → checkout (card only) → 18.14
// ---------------------------------------------------------------------------

class MonthlyPayScreen extends ConsumerStatefulWidget {
  const MonthlyPayScreen({super.key});

  @override
  ConsumerState<MonthlyPayScreen> createState() => _MonthlyPayScreenState();
}

class _MonthlyPayScreenState extends ConsumerState<MonthlyPayScreen> {
  late final GiveDraft _draft = ref.read(giveDraftProvider);
  late final MonthlySubject _subject = MonthlySubject(
    ref.read(giveRepositoryProvider),
    _draft,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final amount = _draft.amount;
    final day = _draft.day;
    if (amount == null || day == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? context.go('/give/monthly') : null,
      );
      return const Scaffold(backgroundColor: JcfColors.sky25);
    }
    final money = giveMoney(context, 'GHS', amount);
    return PaymentFlow(
      subject: _subject,
      amount: amount,
      currency: 'GHS',
      reference: _draft.cause?.title ?? t.gvNeededMost,
      summary: t.gvPerMonth(money),
      methodTitle: t.gvMonthlyTitle,
      continueLabel: t.gvAddCardStart,
      channels: const [PaymentChannel.card],
      initialChannel: PaymentChannel.card,
      autoStart: true,
      methodNote: JcfNote(
        icon: Icons.credit_card_rounded,
        tone: JcfTone.orange,
        child: Text(t.gvMonthlyCardOnly),
      ),
      finalStepLabel: t.gvStepMonthly,
      expiredMessage: t.gvErrorAlreadyPartner,
      onClose: () => context.pop(),
      onConfirmed: (_) {
        ref.invalidate(myMonthlyProvider);
        ref.invalidate(giveHomeProvider);
        ref.invalidate(givingSummaryProvider);
      },
      successActions: (_) => const [],
      successBuilder: (context, status) => MonthlyConfirmationView(
        outcome: _subject.outcome,
        amount: amount,
        day: day,
      ),
    );
  }
}

/// 18.14 Recurring giving confirmation — or, if the card could not be
/// kept for monthly charges, that the first gift went through and
/// monthly did not start.
class MonthlyConfirmationView extends ConsumerWidget {
  const MonthlyConfirmationView({
    super.key,
    required this.outcome,
    required this.amount,
    required this.day,
  });

  final GiveOutcome outcome;
  final double amount;
  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final member = ref.watch(authControllerProvider).asData?.value;
    final name = _firstName(member?.fullName ?? outcome.donorName);
    final money = giveMoney(context, 'GHS', amount);
    final m = outcome.monthly;
    final started = outcome.monthlyStarted;
    final next = m?.nextChargeDate;
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                children: [
                  Center(
                    child: JcfIconTile(
                      icon: started
                          ? Icons.check_rounded
                          : Icons.info_outline_rounded,
                      tone: started ? JcfTone.green : JcfTone.orange,
                      size: 88,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      started ? t.gvPartnerTitle : t.gvPartnerNotStartedTitle,
                      key: ValueKey(
                        started ? 'monthly-confirmed' : 'monthly-not-started',
                      ),
                      textAlign: TextAlign.center,
                      style: JcfText.h2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    started
                        ? (next == null
                              ? t.gvPartnerBodyNoDate(name, money)
                              : t.gvPartnerBody(
                                  name,
                                  money,
                                  giveShortDate(context, next),
                                ))
                        : t.gvPartnerNotStartedBody(money),
                    textAlign: TextAlign.center,
                    style: JcfText.body,
                  ),
                  const SizedBox(height: 16),
                  if (started)
                    GiveRows(
                      children: [
                        GiveRow(
                          label: t.gvEachMonth,
                          value: t.gvAmountOnDay(money, ordinalDay(t, day)),
                        ),
                        if (m != null && m.cardLast4.isNotEmpty)
                          GiveRow(
                            label: t.gvCard,
                            value: t.regMethodWithDigits(
                              m.cardBrand.isEmpty
                                  ? t.regMethodCard
                                  : _brand(m.cardBrand),
                              m.cardLast4,
                            ),
                          ),
                        GiveRow(
                          label: t.gvReceipts,
                          value: t.gvReceiptsEachMonth,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  JcfButton(
                    key: const ValueKey('monthly-done'),
                    label: t.gvDone,
                    onPressed: () => context.go('/give'),
                  ),
                  if (started) ...[
                    const SizedBox(height: 8),
                    JcfButton(
                      key: const ValueKey('monthly-manage'),
                      label: t.gvManagePartnership,
                      variant: JcfButtonVariant.ghost,
                      onPressed: () => context.go('/give/monthly/manage'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "visa" → "Visa".
String _brand(String brand) =>
    brand.isEmpty ? brand : brand[0].toUpperCase() + brand.substring(1);

String cardBrandLabel(String brand) => _brand(brand);
