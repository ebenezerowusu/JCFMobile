import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart' show BottomAction;
import '../payments/payment_format.dart' show formatMoney;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import '../programs/registration_services.dart' show receiptSharingProvider;
import '../sessions/session_widgets.dart' show SessionScaffold, SessionMessage;
import 'give_models.dart';
import 'give_repository.dart';
import 'give_widgets.dart';

/// My giving (18.17–18.20): every gift linked to the member — in the app,
/// on the website, or recorded by the office in cash (D-69, "Recorded");
/// refunds stay listed as "Refunded" (D-71) and are left out of totals.
/// The server does the maths.

Widget _gate(AppLocalizations t, String title) => SessionScaffold(
  title: title,
  body: GiveSignInGate(title: t.gvMineSignInTitle, body: t.gvMineSignInBody),
);

/// A gift in a list (18.17, 18.18).
class GiftTile extends StatelessWidget {
  const GiftTile({super.key, required this.gift, this.showStatus = false});

  final Gift gift;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final g = gift;
    final (status, tone) = giftStatusBadge(t, g);
    return JcfCard(
      key: ValueKey('gift-${g.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => context.push('/give/mine/gifts/${g.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    giftTitle(t, g),
                    style: JcfText.title.copyWith(fontSize: 14),
                  ),
                  Text(
                    '${giveShortDate(context, g.donatedAt)} · ${giftVia(t, g)}',
                    style: JcfText.meta,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  giveMoney(context, g.currency, g.amount),
                  style: JcfText.title.copyWith(
                    fontWeight: FontWeight.w800,
                    decoration: g.status == GiftStatus.refunded
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (showStatus) ...[
                  const SizedBox(height: 2),
                  JcfBadge(label: status, tone: tone),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.17 My giving
// ---------------------------------------------------------------------------

class MyGivingScreen extends ConsumerWidget {
  const MyGivingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return _gate(t, t.gvMyGiving);
    final async = ref.watch(givingSummaryProvider(null));
    return SessionScaffold(
      title: t.gvMyGiving,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(givingSummaryProvider(null)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            PracticeAsync<GivingSummary>(
              value: async,
              onRetry: () => ref.invalidate(givingSummaryProvider(null)),
              builder: (s) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JcfCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.gvGivenIn('${s.year}'), style: JcfText.meta),
                        Text(
                          giveMoney(context, s.currency, s.total),
                          key: const ValueKey('mine-total'),
                          style: JcfText.h1.copyWith(fontSize: 32),
                        ),
                        Text(
                          t.gvGiftsToCauses(
                            t.gvGiftsCount(s.count),
                            t.gvCausesCount(s.causesCount),
                          ),
                          key: const ValueKey('mine-count'),
                          style: JcfText.small,
                        ),
                        TextButton(
                          key: const ValueKey('mine-summary'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () =>
                              context.push('/give/mine/summary/${s.year}'),
                          child: Text(t.gvYearSummaryLink('${s.year}')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (s.monthly != null)
                    JcfCard(
                      key: const ValueKey('mine-monthly'),
                      padding: EdgeInsets.zero,
                      onTap: () => context.push('/give/monthly/manage'),
                      child: JcfListRow(
                        leading: const JcfIconTile(
                          icon: Icons.autorenew_rounded,
                          tone: JcfTone.green,
                          size: 44,
                          rounded: true,
                        ),
                        title: t.gvMonthlyPartnership,
                        subtitle: _monthlyLine(context, t, s.monthly!),
                        trailing: JcfBadge(
                          label: s.monthly!.status == MonthlyStatus.paused
                              ? t.gvStatusPaused
                              : t.gvStatusActive,
                          tone: s.monthly!.status == MonthlyStatus.paused
                              ? JcfTone.orange
                              : JcfTone.green,
                        ),
                      ),
                    )
                  else
                    JcfCard(
                      key: const ValueKey('mine-monthly-offer'),
                      padding: EdgeInsets.zero,
                      onTap: () => context.push('/give/monthly'),
                      child: JcfListRow(
                        leading: const JcfIconTile(
                          icon: Icons.autorenew_rounded,
                          tone: JcfTone.rose,
                          size: 44,
                          rounded: true,
                        ),
                        title: t.gvGiveMonthly,
                        subtitle: t.gvPlansIntroShort,
                        showChevron: true,
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.gvRecentGifts.toUpperCase(),
                          style: JcfText.eyebrow.copyWith(
                            color: JcfColors.ink500,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('mine-all'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => context.push('/give/mine/history'),
                        child: Text(t.gvAllLink),
                      ),
                    ],
                  ),
                  if (s.recent.isEmpty)
                    SessionMessage(
                      icon: Icons.favorite_border_rounded,
                      title: t.gvNoGiftsYet,
                    )
                  else
                    for (final g in s.recent) ...[
                      GiftTile(gift: g),
                      const SizedBox(height: 8),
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

String _monthlyLine(BuildContext context, AppLocalizations t, MonthlyGift m) {
  final money = giveMoney(context, m.currency, m.amount);
  if (m.status == MonthlyStatus.paused && m.pausedUntil != null) {
    return t.gvMonthlyPausedLine(money, giveShortDate(context, m.pausedUntil!));
  }
  if (m.nextChargeDate != null) {
    return t.gvMonthlyNextLine(
      money,
      giveShortDate(context, m.nextChargeDate!),
    );
  }
  return money;
}

// ---------------------------------------------------------------------------
// 18.18 Giving history
// ---------------------------------------------------------------------------

class GivingHistoryScreen extends ConsumerStatefulWidget {
  const GivingHistoryScreen({super.key});

  @override
  ConsumerState<GivingHistoryScreen> createState() =>
      _GivingHistoryScreenState();
}

class _GivingHistoryScreenState extends ConsumerState<GivingHistoryScreen> {
  int? _year;
  String _cause = '';

  Future<void> _pickCause(List<GivingGroup> causes) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            JcfListRow(
              key: const ValueKey('history-cause-all'),
              title: t.gvAllCausesFilter,
              onTap: () => Navigator.of(context).pop(''),
            ),
            for (final c in causes)
              JcfListRow(
                key: ValueKey('history-cause-${c.key}'),
                title: groupLabel(t, c),
                onTap: () => Navigator.of(context).pop(c.filter),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _cause = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return _gate(t, t.gvHistory);
    final query = (_year, _cause);
    final async = ref.watch(givingHistoryProvider(query));
    final h = async.asData?.value;
    final causes = h?.causes ?? const <GivingGroup>[];
    final causeLabel = _cause.isEmpty
        ? t.gvAllCausesFilter
        : causes
                  .where((c) => c.filter == _cause)
                  .map((c) => groupLabel(t, c))
                  .firstOrNull ??
              t.gvAllCausesFilter;
    final locale = localeTag(context);
    return SessionScaffold(
      title: t.gvHistory,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(givingHistoryProvider(query)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final y in h?.years ?? const <int>[])
                  JcfChip(
                    key: ValueKey('history-year-$y'),
                    label: '$y',
                    selected: (h?.year ?? _year) == y,
                    onTap: () => setState(() {
                      _year = y;
                      _cause = '';
                    }),
                  ),
                JcfChip(
                  key: const ValueKey('history-cause'),
                  label: '$causeLabel ▾',
                  selected: _cause.isNotEmpty,
                  onTap: () => _pickCause(causes),
                ),
              ],
            ),
            const SizedBox(height: 8),
            PracticeAsync<GivingHistory>(
              value: async,
              onRetry: () => ref.invalidate(givingHistoryProvider(query)),
              builder: (h) {
                if (h.results.isEmpty) {
                  return SessionMessage(
                    icon: Icons.receipt_long_outlined,
                    title: t.gvNoGiftsFound,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final m in GiftMonth.group(h.results)) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormat.MMMM(
                                locale,
                              ).format(m.month).toUpperCase(),
                              style: JcfText.eyebrow.copyWith(
                                color: JcfColors.ink500,
                              ),
                            ),
                          ),
                          Text(
                            giveMoney(context, 'GHS', m.total),
                            key: ValueKey(
                              'history-month-${m.month.year}-${m.month.month}',
                            ),
                            style: JcfText.small.copyWith(
                              fontWeight: FontWeight.w700,
                              color: JcfColors.ink900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final g in m.gifts) ...[
                        GiftTile(gift: g, showStatus: true),
                        const SizedBox(height: 6),
                      ],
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

// ---------------------------------------------------------------------------
// 18.19 Giving transaction detail
// ---------------------------------------------------------------------------

class GiftDetailScreen extends ConsumerWidget {
  const GiftDetailScreen({super.key, required this.giftId});

  final String giftId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) return _gate(t, t.gvGift);
    final async = ref.watch(myGiftProvider(giftId));
    return SessionScaffold(
      title: t.gvGift,
      background: JcfColors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          PracticeAsync<Gift>(
            value: async,
            onRetry: () => ref.invalidate(myGiftProvider(giftId)),
            builder: (g) {
              final (status, tone) = giftStatusBadge(t, g);
              final given = g.recordedByOffice
                  ? t.gvGivenRecorded
                  : g.monthly
                  ? t.gvGivenMonthly
                  : g.liveTitle.isNotEmpty
                  ? t.gvGivenLive
                  : t.gvGivenOneTime;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: JcfBadge(label: status, tone: tone),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatMoney(context, g.currency, g.amount),
                    key: const ValueKey('gift-amount'),
                    style: JcfText.h1.copyWith(fontSize: 32),
                  ),
                  Text(
                    t.gvToOnDate(
                      giftTitle(t, g),
                      giveDate(context, g.donatedAt),
                    ),
                    style: JcfText.small,
                  ),
                  if (g.status == GiftStatus.refunded) ...[
                    const SizedBox(height: 10),
                    JcfNote(
                      icon: Icons.undo_rounded,
                      child: Text(t.gvRefundedNote),
                    ),
                  ],
                  const SizedBox(height: 14),
                  GiveRows(
                    children: [
                      if (g.receiptNumber.isNotEmpty)
                        GiveRow(label: t.gvReceiptNo, value: g.receiptNumber),
                      GiveRow(label: t.gvPaidBy, value: giftVia(t, g)),
                      if (g.paystackReference.isNotEmpty)
                        GiveRow(
                          label: t.gvPaymentRef,
                          value: g.paystackReference,
                        ),
                      GiveRow(label: t.gvGiven, value: given),
                      GiveRow(
                        label: t.gvShownAs,
                        value: g.isAnonymous ? t.gvAnonymousName : g.shownAs,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (g.receiptNumber.isNotEmpty)
                    JcfButton(
                      key: const ValueKey('gift-view-receipt'),
                      label: t.gvViewReceipt,
                      variant: JcfButtonVariant.soft,
                      onPressed: () =>
                          context.push('/give/mine/gifts/${g.id}/receipt'),
                    ),
                  const SizedBox(height: 18),
                  Text(t.gvSomethingWrong, style: JcfText.meta),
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
// 18.20 Annual giving summary
// ---------------------------------------------------------------------------

class GivingYearScreen extends ConsumerStatefulWidget {
  const GivingYearScreen({super.key, required this.year});

  final int year;

  @override
  ConsumerState<GivingYearScreen> createState() => _GivingYearScreenState();
}

class _GivingYearScreenState extends ConsumerState<GivingYearScreen> {
  bool _saving = false;
  bool _emailing = false;

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final bytes = await ref
          .read(giveRepositoryProvider)
          .summaryPdf(widget.year);
      await ref
          .read(receiptSharingProvider)
          .sharePdf(bytes, 'Giving-summary-${widget.year}');
    } catch (_) {
      if (mounted) giveSnack(context, t.gvPdfFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _email() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _emailing = true);
    try {
      final to = await ref
          .read(giveRepositoryProvider)
          .emailSummary(widget.year);
      if (mounted) giveSnack(context, t.gvEmailedTo(to));
    } catch (_) {
      if (mounted) giveSnack(context, t.gvEmailFailed);
    } finally {
      if (mounted) setState(() => _emailing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final title = t.gvYearSummaryTitle('${widget.year}');
    if (!ref.watch(isLoggedInProvider)) return _gate(t, title);
    final async = ref.watch(givingSummaryProvider(widget.year));
    final s = async.asData?.value;
    return SessionScaffold(
      title: title,
      bottom: s == null
          ? null
          : BottomAction(
              child: Row(
                children: [
                  Expanded(
                    child: JcfButton(
                      key: const ValueKey('year-email'),
                      label: t.gvEmailIt,
                      variant: JcfButtonVariant.outline,
                      loading: _emailing,
                      onPressed: _emailing ? null : _email,
                    ),
                  ),
                  if (ref.watch(giveRepositoryProvider).canDownloadPdf) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: JcfButton(
                        key: const ValueKey('year-pdf'),
                        label: t.gvSavePdf,
                        loading: _saving,
                        onPressed: _saving ? null : _save,
                      ),
                    ),
                  ],
                ],
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          PracticeAsync<GivingSummary>(
            value: async,
            onRetry: () => ref.invalidate(givingSummaryProvider(widget.year)),
            builder: (s) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JcfCard(
                  radius: 18,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          const JcfLogo(size: 36),
                          Text(
                            t.gvYearRange(
                              giveShortDate(context, DateTime(s.year)),
                              giveDate(context, DateTime(s.year, 12, 31)),
                            ),
                            style: JcfText.meta,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s.name.isEmpty
                            ? t.gvTotalGiven
                            : t.gvTotalGivenBy(s.name),
                        style: JcfText.meta,
                      ),
                      Text(
                        formatMoney(context, s.currency, s.total),
                        key: const ValueKey('year-total'),
                        style: JcfText.h1.copyWith(fontSize: 30),
                      ),
                      const Divider(height: 24, color: JcfColors.line),
                      for (final g in s.byCause)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  groupLabel(t, g),
                                  style: JcfText.small.copyWith(
                                    color: JcfColors.ink700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                giveMoney(context, s.currency, g.amount),
                                style: JcfText.small.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: JcfColors.ink900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (s.byCause.isNotEmpty)
                        const Divider(height: 24, color: JcfColors.line),
                      Text(t.gvYearGiftsNote(s.count), style: JcfText.meta),
                      const SizedBox(height: 4),
                      Text(t.gvForYourRecords, style: JcfText.meta),
                    ],
                  ),
                ),
                if (!s.isFinal) ...[
                  const SizedBox(height: 12),
                  JcfNote(
                    key: const ValueKey('year-not-final'),
                    child: Text(t.gvYearNotFinal),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
