import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../consultations/consultation_widgets.dart' show BottomAction;
import '../practice/practice_tracking_widgets.dart' show PracticeAsync;
import '../sessions/session_widgets.dart' show SessionScaffold, SessionMessage;
import 'give_models.dart';
import 'give_pay.dart' show cardBrandLabel;
import 'give_repository.dart';
import 'give_widgets.dart';

/// Monthly partnership (18.12–18.16). Card only (D-66): Paystack
/// subscriptions cannot charge mobile money, and the set-up says so.
/// Changing, pausing and cancelling are one tap each from Manage;
/// cancelling is never hidden (D-295).

// ---------------------------------------------------------------------------
// 18.12 Recurring giving plans
// ---------------------------------------------------------------------------

class MonthlyPlansScreen extends ConsumerStatefulWidget {
  const MonthlyPlansScreen({super.key});

  @override
  ConsumerState<MonthlyPlansScreen> createState() => _MonthlyPlansScreenState();
}

class _MonthlyPlansScreenState extends ConsumerState<MonthlyPlansScreen> {
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(givePlansProvider);
    final mine = ref.watch(myMonthlyProvider).asData?.value;
    final plans = async.asData?.value.plans ?? const <GivePlan>[];
    final chosen = plans
        .where((p) => p.id == _chosen)
        .followedBy(plans.where((p) => p.highlighted))
        .firstOrNull;
    return SessionScaffold(
      title: t.gvMonthlyTitle,
      bottom: mine != null && mine.running
          ? BottomAction(
              child: JcfButton(
                key: const ValueKey('plans-manage'),
                label: t.gvManagePartnership,
                onPressed: () => context.push('/give/monthly/manage'),
              ),
            )
          : BottomAction(
              child: JcfButton(
                key: const ValueKey('plans-continue'),
                label: t.gvContinue,
                onPressed: chosen == null
                    ? null
                    : () {
                        final draft = ref.read(giveDraftProvider.notifier);
                        if (!ref.read(giveDraftProvider).monthly) {
                          draft.start(
                            cause: ref.read(giveDraftProvider).cause,
                            monthly: true,
                          );
                        }
                        draft.choosePlan(chosen);
                        context.push('/give/monthly/setup');
                      },
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            t.gvPlansIntro,
            style: JcfText.body.copyWith(color: JcfColors.ink700),
          ),
          const SizedBox(height: 12),
          if (mine != null && mine.running) ...[
            JcfNote(
              key: const ValueKey('plans-already'),
              icon: Icons.favorite_rounded,
              tone: JcfTone.green,
              child: Text(
                t.gvAlreadyPartner(giveMoney(context, 'GHS', mine.amount)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          PracticeAsync(
            value: async,
            onRetry: () => ref.invalidate(givePlansProvider),
            builder: (GivePlans data) => RadioGroup<String>(
              groupValue: chosen?.id,
              onChanged: (v) => setState(() => _chosen = v),
              child: Column(
                children: [
                  for (final p in data.plans) ...[
                    _PlanCard(
                      plan: p,
                      selected: p.id == chosen?.id,
                      onTap: () => setState(() => _chosen = p.id),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
          Center(
            child: TextButton(
              key: const ValueKey('plans-own-amount'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () {
                ref
                    .read(giveDraftProvider.notifier)
                    .start(
                      cause: ref.read(giveDraftProvider).cause,
                      monthly: true,
                    );
                context.push('/give/amount?monthly=1');
              },
              child: Text(t.gvOwnAmount),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final GivePlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final money = giveMoney(context, plan.currency, plan.amount);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: '${plan.name}, ${t.gvPerMonth(money)}, ${plan.description}',
      excludeSemantics: true,
      child: JcfCard(
        key: ValueKey('plan-${plan.id}'),
        flat: true,
        onTap: onTap,
        color: selected ? JcfColors.sky50 : JcfColors.white,
        borderColor: selected ? JcfColors.blue600 : JcfColors.line,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(plan.name, style: JcfText.title),
                      Text(
                        t.gvPerMonth(money),
                        style: JcfText.title.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (plan.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(plan.description, style: JcfText.small),
                  ],
                ],
              ),
            ),
            Radio<String>(value: plan.id),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.13 Set up monthly partnership
// ---------------------------------------------------------------------------

class MonthlySetupScreen extends ConsumerWidget {
  const MonthlySetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return SessionScaffold(
        title: t.gvMonthlyTitle,
        body: GiveSignInGate(
          title: t.gvMonthlySignInTitle,
          body: t.gvMonthlySignInBody,
        ),
      );
    }
    final draft = ref.watch(giveDraftProvider);
    final plans = ref.watch(givePlansProvider).asData?.value;
    final today = ref.watch(giveTodayProvider)();
    final days = MonthlyDates.offeredDays(
      plans?.days ?? const [1, 15, 25],
      today,
    );
    final day = draft.day ?? (today.day <= 28 ? today.day : days.first);
    final amount = draft.amount;
    final next = MonthlyDates.firstNext(day, today);
    final money = amount == null ? '—' : giveMoney(context, 'GHS', amount);
    return SessionScaffold(
      title: t.gvMonthlyTitle,
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('monthly-start'),
          label: t.gvAddCardStart,
          icon: Icons.lock_rounded,
          onPressed: amount == null
              ? null
              : () {
                  ref.read(giveDraftProvider.notifier).setDay(day);
                  context.push('/give/monthly/pay');
                },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          GiveRows(
            children: [
              GiveRow(
                label: t.gvAmount,
                value: t.gvPerMonth(money),
                valueKey: const ValueKey('monthly-amount'),
                trailing: TextButton(
                  key: const ValueKey('monthly-edit-amount'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/give/amount?monthly=1'),
                  child: Text(t.gvEdit),
                ),
              ),
              GiveRow(
                label: t.gvGoesTo,
                value: draft.cause?.title ?? t.gvNeededMost,
                trailing: TextButton(
                  key: const ValueKey('monthly-edit-cause'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/give/causes?pick=1'),
                  child: Text(t.gvEdit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(t.gvDayOfMonth, style: JcfText.title.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          GiveChoiceChips<int>(
            values: days,
            selected: day,
            keyPrefix: 'monthly-day',
            label: (d) => dayChip(t, d),
            onSelected: (d) => ref.read(giveDraftProvider.notifier).setDay(d),
          ),
          const SizedBox(height: 14),
          JcfNote(
            key: const ValueKey('monthly-dates'),
            child: Text(
              t.gvFirstTodayThen(ordinalDay(t, day), giveDate(context, next)),
            ),
          ),
          const SizedBox(height: 10),
          JcfNote(
            key: const ValueKey('monthly-card-only'),
            icon: Icons.credit_card_rounded,
            tone: JcfTone.orange,
            child: Text(t.gvMonthlyCardOnly),
          ),
          const SizedBox(height: 14),
          Text(t.gvCancelAnyTime, style: JcfText.meta),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.15 Manage recurring giving
// ---------------------------------------------------------------------------

class MonthlyManageScreen extends ConsumerStatefulWidget {
  const MonthlyManageScreen({super.key});

  @override
  ConsumerState<MonthlyManageScreen> createState() =>
      _MonthlyManageScreenState();
}

class _MonthlyManageScreenState extends ConsumerState<MonthlyManageScreen> {
  bool _busy = false;

  Future<void> _run(
    Future<MonthlyGift> Function(GiveRepository repo) call,
    String done,
  ) async {
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await call(ref.read(giveRepositoryProvider));
      ref.invalidate(myMonthlyProvider);
      ref.invalidate(giveHomeProvider);
      if (mounted) giveSnack(context, done);
    } catch (e) {
      if (mounted) giveSnack(context, giveError(t, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeAmount(MonthlyGift m) async {
    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AmountSheet(current: m.amount),
    );
    if (amount == null || !mounted) return;
    final t = AppLocalizations.of(context)!;
    await _run((r) => r.updateMonthly(m.id, amount: amount), t.gvChangedAmount);
  }

  Future<void> _changeCause(MonthlyGift m) async {
    final picked = await showModalBottomSheet<(GiveCause?,)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CauseSheet(),
    );
    if (picked == null || !mounted) return;
    final t = AppLocalizations.of(context)!;
    await _run(
      (r) => r.updateMonthly(m.id, changeCause: true, causeId: picked.$1?.id),
      t.gvChangedCause,
    );
  }

  Future<void> _changeDate(MonthlyGift m) async {
    final t = AppLocalizations.of(context)!;
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DaySheet(current: m.dayOfMonth),
    );
    if (!mounted || result == null) return;
    if (result == 'card') {
      try {
        final link = await ref.read(giveRepositoryProvider).cardLink(m.id);
        final opened = await ref.read(giveLinkOpenerProvider)(link);
        if (!opened && mounted) giveSnack(context, t.gvErrorGeneric);
      } catch (e) {
        if (mounted) giveSnack(context, giveError(t, e));
      }
    } else if (result is int && result != m.dayOfMonth) {
      await _run((r) => r.updateMonthly(m.id, day: result), t.gvChangedDay);
    }
  }

  Future<void> _pause(MonthlyGift m) async {
    final months = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => const _PauseSheet(),
    );
    if (months == null || !mounted) return;
    final t = AppLocalizations.of(context)!;
    await _run((r) => r.pauseMonthly(m.id, months), t.gvPaused);
  }

  Future<void> _cancel(MonthlyGift m) async {
    final t = AppLocalizations.of(context)!;
    final result = await MonthlyCancelSheet.show(context);
    if (result == null || !mounted) return;
    if (result.pauseInstead) {
      await _pause(m);
      return;
    }
    await _run(
      (r) => r.cancelMonthly(m.id, reason: result.reason),
      t.gvCancelled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!ref.watch(isLoggedInProvider)) {
      return SessionScaffold(
        title: t.gvMonthlyTitle,
        body: GiveSignInGate(
          title: t.gvMonthlySignInTitle,
          body: t.gvMonthlySignInBody,
        ),
      );
    }
    final async = ref.watch(myMonthlyProvider);
    return SessionScaffold(
      title: t.gvMonthlyTitle,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myMonthlyProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            PracticeAsync<MonthlyGift?>(
              value: async,
              onRetry: () => ref.invalidate(myMonthlyProvider),
              builder: (m) => m == null || !m.running
                  ? Column(
                      children: [
                        SessionMessage(
                          icon: Icons.autorenew_rounded,
                          title: t.gvNoPartnership,
                          body: t.gvNoPartnershipBody,
                        ),
                        JcfButton(
                          key: const ValueKey('manage-start'),
                          label: t.gvGiveMonthly,
                          onPressed: () =>
                              context.pushReplacement('/give/monthly'),
                        ),
                      ],
                    )
                  : _ManageBody(
                      monthly: m,
                      busy: _busy,
                      onAmount: () => _changeAmount(m),
                      onCause: () => _changeCause(m),
                      onDate: () => _changeDate(m),
                      onPause: () => _pause(m),
                      onResume: () =>
                          _run((r) => r.resumeMonthly(m.id), t.gvResumed),
                      onCancel: () => _cancel(m),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageBody extends StatelessWidget {
  const _ManageBody({
    required this.monthly,
    required this.busy,
    required this.onAmount,
    required this.onCause,
    required this.onDate,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
  });

  final MonthlyGift monthly;
  final bool busy;
  final VoidCallback onAmount;
  final VoidCallback onCause;
  final VoidCallback onDate;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final m = monthly;
    final paused = m.status == MonthlyStatus.paused;
    final money = giveMoney(context, m.currency, m.amount);
    final cause = m.causeId == null ? t.gvNeededMost : m.causeTitle;
    const soft = Color(0xFFDCE6FF);
    final card = m.cardLast4.isEmpty
        ? t.regMethodCard
        : t.regMethodWithDigits(
            m.cardBrand.isEmpty ? t.regMethodCard : cardBrandLabel(m.cardBrand),
            m.cardLast4,
          );
    Widget action(String key, String title, String sub, VoidCallback onTap) =>
        JcfListRow(
          key: ValueKey(key),
          title: title,
          subtitle: sub,
          showChevron: true,
          onTap: busy ? null : onTap,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CosmicPanel(
          radius: BorderRadius.circular(22),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JcfBadge(
                label: paused ? t.gvStatusPaused : t.gvStatusActive,
                tone: paused ? JcfTone.orange : JcfTone.green,
              ),
              const SizedBox(height: 6),
              Text(
                t.gvPerMonth(money),
                key: const ValueKey('manage-amount'),
                style: JcfText.h2.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                paused && m.pausedUntil != null
                    ? t.gvPausedUntil(giveDate(context, m.pausedUntil!), cause)
                    : m.nextChargeDate != null
                    ? t.gvNextGiftLine(
                        giveDate(context, m.nextChargeDate!),
                        cause,
                      )
                    : cause,
                style: JcfText.small.copyWith(color: soft),
              ),
              if (m.since != null) ...[
                const SizedBox(height: 2),
                Text(
                  t.gvPartnerSince(
                    giveShortDate(context, m.since!),
                    m.giftsCount,
                    giveMoney(context, m.currency, m.giftsTotal),
                  ),
                  style: JcfText.small.copyWith(color: soft),
                ),
              ],
            ],
          ),
        ),
        if (m.lastFailedAt != null) ...[
          const SizedBox(height: 12),
          JcfNote(
            key: const ValueKey('manage-failed'),
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(t.gvLastGiftFailed),
          ),
        ],
        const SizedBox(height: 12),
        JcfCard(
          flat: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              action(
                'manage-change-amount',
                t.gvChangeAmount,
                t.gvFromNextGift,
                onAmount,
              ),
              const Divider(height: 1, color: JcfColors.line),
              action('manage-change-cause', t.gvChangeCause, cause, onCause),
              const Divider(height: 1, color: JcfColors.line),
              action(
                'manage-change-date',
                t.gvChangeCardOrDate,
                '$card · ${ordinalDay(t, m.dayOfMonth)}',
                onDate,
              ),
              const Divider(height: 1, color: JcfColors.line),
              paused
                  ? action(
                      'manage-resume',
                      t.gvResumeNow,
                      t.gvResumeSub,
                      onResume,
                    )
                  : action('manage-pause', t.gvPause, t.gvPauseSub, onPause),
            ],
          ),
        ),
        const SizedBox(height: 20),
        JcfButton(
          key: const ValueKey('manage-cancel'),
          label: t.gvCancelMonthly,
          variant: JcfButtonVariant.danger,
          onPressed: busy ? null : onCancel,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sheets
// ---------------------------------------------------------------------------

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: JcfColors.sky200,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Semantics(header: true, child: Text(title, style: JcfText.h2)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );
}

class _AmountSheet extends ConsumerStatefulWidget {
  const _AmountSheet({required this.current});

  final double current;

  @override
  ConsumerState<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends ConsumerState<_AmountSheet> {
  late final _field = TextEditingController(
    text: widget.current == widget.current.roundToDouble()
        ? widget.current.round().toString()
        : widget.current.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  double? get _value {
    final v = double.tryParse(_field.text.trim().replaceAll(',', '.'));
    return v == null || v < giftMinimum || v > giftMaximum ? null : v;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final plans = ref.watch(givePlansProvider).asData?.value.plans ?? const [];
    String money(num v) => giveMoney(context, 'GHS', v);
    return _SheetFrame(
      title: t.gvChangeAmount,
      children: [
        Text(t.gvFromNextGift, style: JcfText.small),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in plans)
              JcfChip(
                key: ValueKey('amount-plan-${p.id}'),
                label: '${p.name} · ${money(p.amount)}',
                selected: _value == p.amount,
                onTap: () =>
                    setState(() => _field.text = p.amount.round().toString()),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('amount-sheet-field'),
          controller: _field,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: t.gvOtherLabel('GHS'),
            errorText: _value == null
                ? t.gvAmountError(money(giftMinimum), money(giftMaximum))
                : null,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        JcfButton(
          key: const ValueKey('amount-sheet-save'),
          label: t.gvSave,
          onPressed: _value == null
              ? null
              : () => Navigator.of(context).pop(_value),
        ),
      ],
    );
  }
}

class _CauseSheet extends ConsumerWidget {
  const _CauseSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(giveCausesProvider(''));
    return _SheetFrame(
      title: t.gvChangeCause,
      children: [
        JcfListRow(
          key: const ValueKey('cause-sheet-general'),
          title: t.gvNeededMost,
          subtitle: t.gvNeededMostSub,
          onTap: () => Navigator.of(context).pop((null,)),
        ),
        PracticeAsync<GiveCauses>(
          value: async,
          onRetry: () => ref.invalidate(giveCausesProvider('')),
          builder: (page) => Column(
            children: [
              for (final c in page.results)
                JcfListRow(
                  key: ValueKey('cause-sheet-${c.slug}'),
                  title: c.title,
                  onTap: () => Navigator.of(context).pop((c,)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DaySheet extends ConsumerStatefulWidget {
  const _DaySheet({required this.current});

  final int current;

  @override
  ConsumerState<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<_DaySheet> {
  late int _day = widget.current;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final today = ref.watch(giveTodayProvider)();
    final days = {
      ...MonthlyDates.offeredDays(
        ref.watch(givePlansProvider).asData?.value.days ?? const [1, 15, 25],
        today,
      ),
      widget.current,
    }.toList()..sort();
    return _SheetFrame(
      title: t.gvChangeCardOrDate,
      children: [
        Text(t.gvDayOfMonth, style: JcfText.title.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        GiveChoiceChips<int>(
          values: days,
          selected: _day,
          keyPrefix: 'day-sheet',
          label: (d) => dayChip(t, d),
          onSelected: (d) => setState(() => _day = d),
        ),
        const SizedBox(height: 14),
        JcfButton(
          key: const ValueKey('day-sheet-save'),
          label: t.gvSave,
          onPressed: () => Navigator.of(context).pop(_day),
        ),
        if (ref.watch(giveRepositoryProvider).canChangeCard) ...[
          const SizedBox(height: 16),
          Text(t.gvChangeCardNote, style: JcfText.small),
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('day-sheet-card'),
            label: t.gvChangeCard,
            icon: Icons.credit_card_rounded,
            variant: JcfButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop('card'),
          ),
        ],
      ],
    );
  }
}

class _PauseSheet extends StatefulWidget {
  const _PauseSheet();

  @override
  State<_PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends State<_PauseSheet> {
  int _months = 1;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return _SheetFrame(
      title: t.gvPauseTitle,
      children: [
        Text(t.gvPauseBody, style: JcfText.small),
        const SizedBox(height: 12),
        GiveChoiceChips<int>(
          values: const [1, 2, 3],
          selected: _months,
          keyPrefix: 'pause',
          label: t.gvMonthsCount,
          onSelected: (m) => setState(() => _months = m),
        ),
        const SizedBox(height: 14),
        JcfButton(
          key: const ValueKey('pause-confirm'),
          label: t.gvPauseFor(_months),
          onPressed: () => Navigator.of(context).pop(_months),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 18.16 Cancel recurring giving — with a pause offer, never hidden
// ---------------------------------------------------------------------------

class MonthlyCancelResult {
  const MonthlyCancelResult({this.reason = '', this.pauseInstead = false});

  final String reason;
  final bool pauseInstead;
}

class MonthlyCancelSheet extends StatefulWidget {
  const MonthlyCancelSheet({super.key});

  static Future<MonthlyCancelResult?> show(BuildContext context) =>
      showModalBottomSheet<MonthlyCancelResult>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: JcfColors.white,
        barrierColor: const Color(0x80060E4A),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(JcfRadii.xl),
          ),
        ),
        builder: (_) => const MonthlyCancelSheet(),
      );

  @override
  State<MonthlyCancelSheet> createState() => _MonthlyCancelSheetState();
}

class _MonthlyCancelSheetState extends State<MonthlyCancelSheet> {
  String _reason = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final reasons = [
      ('money_tight', t.gvReasonMoney),
      ('giving_another_way', t.gvReasonAnotherWay),
      ('card_changed', t.gvReasonCard),
      ('other', t.gvReasonOther),
    ];
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: t.gvCancelTitle,
      child: _SheetFrame(
        title: t.gvCancelTitle,
        children: [
          Text(t.gvCancelBody, style: JcfText.small),
          const SizedBox(height: 12),
          JcfNote(
            key: const ValueKey('cancel-pause-offer'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.gvNeedBreak),
                TextButton(
                  key: const ValueKey('cancel-pause-instead'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(const MonthlyCancelResult(pauseInstead: true)),
                  child: Text(t.gvPauseInstead),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(t.gvWhyOptional, style: JcfText.title.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (code, label) in reasons)
                JcfChip(
                  key: ValueKey('cancel-reason-$code'),
                  label: label,
                  selected: _reason == code,
                  onTap: () =>
                      setState(() => _reason = _reason == code ? '' : code),
                ),
            ],
          ),
          const SizedBox(height: 16),
          JcfButton(
            key: const ValueKey('cancel-confirm'),
            label: t.gvCancelConfirm,
            variant: JcfButtonVariant.danger,
            onPressed: () =>
                Navigator.of(context).pop(MonthlyCancelResult(reason: _reason)),
          ),
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('cancel-keep'),
            label: t.gvKeepGiving,
            variant: JcfButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
