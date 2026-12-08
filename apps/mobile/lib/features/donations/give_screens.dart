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
import 'give_repository.dart';
import 'give_widgets.dart';

// ---------------------------------------------------------------------------
// 18.1 Give home — guests too
// ---------------------------------------------------------------------------

class GiveHomeScreen extends ConsumerWidget {
  const GiveHomeScreen({super.key});

  void _give(WidgetRef ref, BuildContext context, {GiveCause? cause}) {
    ref.read(giveDraftProvider.notifier).start(cause: cause);
    context.push('/give/amount');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(giveHomeProvider);
    final loggedIn = ref.watch(isLoggedInProvider);
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(giveHomeProvider),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            CosmicPanel(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 8,
                20,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    header: true,
                    child: Text(
                      t.gvTitle,
                      style: JcfText.h1.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.gvHomeIntro,
                    style: JcfText.body.copyWith(
                      color: const Color(0xFFDCE6FF),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: 150,
                        child: JcfButton(
                          key: const ValueKey('give-now'),
                          label: t.gvGiveNow,
                          variant: JcfButtonVariant.white,
                          onPressed: () => _give(ref, context),
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: JcfButton(
                          key: const ValueKey('give-monthly'),
                          label: t.gvGiveMonthly,
                          variant: JcfButtonVariant.soft,
                          onPressed: () => context.push('/give/monthly'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: PracticeAsync<GiveHome>(
                value: async,
                onRetry: () => ref.invalidate(giveHomeProvider),
                builder: (home) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (home.featured != null) ...[
                      Text(
                        t.gvFeatured.toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          color: JcfColors.ink500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _FeaturedCard(cause: home.featured!),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.gvAllCauses.toUpperCase(),
                            style: JcfText.eyebrow.copyWith(
                              color: JcfColors.ink500,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('give-see-all'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => context.push('/give/causes'),
                          child: Text(t.gvSeeAll),
                        ),
                      ],
                    ),
                    JcfCard(
                      key: const ValueKey('give-needed-most'),
                      padding: EdgeInsets.zero,
                      onTap: () => _give(ref, context),
                      child: JcfListRow(
                        leading: const JcfIconTile(
                          icon: Icons.place_outlined,
                          tone: JcfTone.teal,
                          size: 44,
                          rounded: true,
                        ),
                        title: t.gvNeededMost,
                        subtitle: t.gvNeededMostSub,
                        showChevron: true,
                      ),
                    ),
                    for (final c in home.causes) ...[
                      const SizedBox(height: 10),
                      CauseCard(cause: c),
                    ],
                    const SizedBox(height: 14),
                    if (loggedIn && home.me != null)
                      JcfCard(
                        key: const ValueKey('give-my-giving'),
                        flat: true,
                        padding: EdgeInsets.zero,
                        onTap: () => context.push('/give/mine'),
                        child: JcfListRow(
                          title: t.gvMyGiving,
                          subtitle: t.gvThisYear(
                            giveMoney(
                              context,
                              home.me!.currency,
                              home.me!.yearTotal,
                            ),
                          ),
                          showChevron: true,
                        ),
                      )
                    else
                      Text(t.gvGuestHint, style: JcfText.meta),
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

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.cause});

  final GiveCause cause;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = cause;
    return JcfCard(
      key: ValueKey('give-featured-${c.slug}'),
      padding: EdgeInsets.zero,
      onTap: () => context.push('/give/causes/${c.slug}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CauseImage(
            url: c.imageUrl,
            width: double.infinity,
            height: 110,
            radius: 0,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(c.title, style: JcfText.title),
                if (c.hasGoal) ...[
                  const SizedBox(height: 8),
                  JcfProgressBar(
                    value: c.progressPercent / 100,
                    semanticsLabel: causeLine(context, t, c),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(
                        t.gvRaised(
                          giveMoney(context, c.currency, c.raisedAmount),
                        ),
                        style: JcfText.small.copyWith(
                          fontWeight: FontWeight.w700,
                          color: JcfColors.ink900,
                        ),
                      ),
                      Text(
                        t.gvPercentOf(
                          c.progressPercent,
                          giveMoney(context, c.currency, c.goalAmount),
                        ),
                        style: JcfText.meta,
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 4),
                  Text(causeLine(context, t, c), style: JcfText.meta),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One cause in a list (18.1, 18.2).
class CauseCard extends StatelessWidget {
  const CauseCard({super.key, required this.cause, this.onTap});

  final GiveCause cause;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = cause;
    return JcfCard(
      key: ValueKey('cause-${c.slug}'),
      padding: const EdgeInsets.all(12),
      onTap: onTap ?? () => context.push('/give/causes/${c.slug}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CauseImage(url: c.imageUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title, style: JcfText.title),
                if (c.hasGoal) ...[
                  const SizedBox(height: 6),
                  JcfProgressBar(value: c.progressPercent / 100, height: 6),
                ],
                const SizedBox(height: 5),
                Text(causeLine(context, t, c), style: JcfText.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.2 Causes directory — also picks a cause for a gift (`pick`)
// ---------------------------------------------------------------------------

class GiveCausesScreen extends ConsumerStatefulWidget {
  const GiveCausesScreen({super.key, this.pick = false});

  /// Choosing where a gift goes (18.4 "Change", 18.13 "Edit"): a tap sets
  /// the draft's cause and comes back.
  final bool pick;

  @override
  ConsumerState<GiveCausesScreen> createState() => _GiveCausesScreenState();
}

class _GiveCausesScreenState extends ConsumerState<GiveCausesScreen> {
  String _category = '';

  void _picked(GiveCause? cause) {
    ref.read(giveDraftProvider.notifier).setCause(cause);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(giveCausesProvider(_category));
    final all = ref.watch(giveCausesProvider('')).asData?.value;
    final categories = all?.categories ?? const <CauseCategoryChip>[];
    return SessionScaffold(
      title: widget.pick ? t.gvChooseCause : t.gvCauses,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(giveCausesProvider(_category)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (categories.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  JcfChip(
                    key: const ValueKey('cat-all'),
                    label: t.gvAll,
                    selected: _category.isEmpty,
                    onTap: () => setState(() => _category = ''),
                  ),
                  for (final c in categories)
                    JcfChip(
                      key: ValueKey('cat-${c.slug}'),
                      label: c.name,
                      selected: _category == c.slug,
                      onTap: () => setState(() => _category = c.slug),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (widget.pick) ...[
              JcfCard(
                key: const ValueKey('pick-general'),
                padding: EdgeInsets.zero,
                onTap: () => _picked(null),
                child: JcfListRow(
                  leading: const JcfIconTile(
                    icon: Icons.place_outlined,
                    tone: JcfTone.teal,
                    size: 44,
                    rounded: true,
                  ),
                  title: t.gvNeededMost,
                  subtitle: t.gvNeededMostSub,
                ),
              ),
              const SizedBox(height: 10),
            ],
            PracticeAsync<GiveCauses>(
              value: async,
              onRetry: () => ref.invalidate(giveCausesProvider(_category)),
              builder: (page) => page.results.isEmpty
                  ? SessionMessage(
                      icon: Icons.volunteer_activism_outlined,
                      title: t.gvNoCauses,
                    )
                  : Column(
                      children: [
                        for (final c in page.results) ...[
                          CauseCard(
                            cause: c,
                            onTap: widget.pick ? () => _picked(c) : null,
                          ),
                          const SizedBox(height: 10),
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

// ---------------------------------------------------------------------------
// 18.3 Cause detail
// ---------------------------------------------------------------------------

class GiveCauseScreen extends ConsumerWidget {
  const GiveCauseScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final async = ref.watch(giveCauseProvider(slug));
    final cause = async.asData?.value;
    return Scaffold(
      backgroundColor: JcfColors.white,
      bottomNavigationBar: cause == null
          ? null
          : BottomAction(
              child: JcfButton(
                key: const ValueKey('give-to-cause'),
                label: t.gvGiveToCause,
                onPressed: () {
                  ref.read(giveDraftProvider.notifier).start(cause: cause);
                  context.push('/give/amount');
                },
              ),
            ),
      body: async.hasValue
          ? _CauseBody(cause: cause!)
          : SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: JcfIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: t.back,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/give'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PracticeAsync<GiveCause>(
                      value: async,
                      onRetry: () => ref.invalidate(giveCauseProvider(slug)),
                      builder: (_) => const SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CauseBody extends StatelessWidget {
  const _CauseBody({required this.cause});

  final GiveCause cause;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = cause;
    String money(num v) => giveMoney(context, c.currency, v);
    final givers = t.gvGiversCount(c.giversCount);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            CauseImage(
              url: c.imageUrl,
              width: double.infinity,
              height: 220,
              radius: 0,
            ),
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + 8,
              start: 12,
              child: JcfIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/give'),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.category.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: JcfBadge(label: c.category),
                ),
              const SizedBox(height: 10),
              Semantics(header: true, child: Text(c.title, style: JcfText.h2)),
              const SizedBox(height: 12),
              if (c.hasGoal) ...[
                JcfProgressBar(
                  value: c.progressPercent / 100,
                  height: 10,
                  semanticsLabel: t.gvRaisedOf(
                    money(c.raisedAmount),
                    money(c.goalAmount),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      money(c.raisedAmount),
                      key: const ValueKey('cause-raised'),
                      style: JcfText.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      t.gvOfGoalGivers(money(c.goalAmount), givers),
                      style: JcfText.meta,
                    ),
                  ],
                ),
                if (c.goalReached) ...[
                  const SizedBox(height: 6),
                  Text(t.gvGoalReached, style: JcfText.meta),
                ],
              ] else
                Text(
                  [
                    if (c.impactStatement.isNotEmpty) c.impactStatement,
                    givers,
                  ].join(' · '),
                  style: JcfText.meta,
                ),
              const SizedBox(height: 12),
              Text(
                c.content.isNotEmpty ? c.content : c.description,
                style: JcfText.body.copyWith(color: JcfColors.ink700),
              ),
              if (c.latestUpdate != null) ...[
                const SizedBox(height: 14),
                JcfNote(
                  key: const ValueKey('cause-update'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (c.latestUpdate!.postedAt == null
                                ? t.gvLatestUpdate
                                : t.gvLatestUpdateOn(
                                    giveShortDate(
                                      context,
                                      c.latestUpdate!.postedAt!,
                                    ),
                                  ))
                            .toUpperCase(),
                        style: JcfText.eyebrow.copyWith(
                          color: JcfColors.blue700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(c.latestUpdate!.body),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 18.4 Donation amount
// ---------------------------------------------------------------------------

class GiveAmountScreen extends ConsumerStatefulWidget {
  const GiveAmountScreen({super.key, this.monthly = false});

  /// Opened as "choose your own amount" for a monthly gift (18.12).
  final bool monthly;

  @override
  ConsumerState<GiveAmountScreen> createState() => _GiveAmountScreenState();
}

class _GiveAmountScreenState extends ConsumerState<GiveAmountScreen> {
  final _other = TextEditingController();
  bool _otherOn = false;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    if (widget.monthly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(giveDraftProvider.notifier).setMonthly(true);
      });
    }
  }

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  List<double> get _amounts =>
      ref.read(giveDraftProvider).cause?.amounts ?? standardGiftAmounts;

  double? get _otherAmount {
    final v = double.tryParse(_other.text.trim().replaceAll(',', '.'));
    return v == null || v < giftMinimum || v > giftMaximum ? null : v;
  }

  void _continue(GiveDraft draft, double? amount) {
    setState(() => _tried = true);
    if (amount == null) return;
    ref.read(giveDraftProvider.notifier).setAmount(amount);
    final loggedIn = ref.read(isLoggedInProvider);
    if (draft.monthly) {
      context.push('/give/monthly/setup');
    } else if (loggedIn) {
      context.push('/give/pay');
    } else {
      context.push('/give/details');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final draft = ref.watch(giveDraftProvider);
    final cause = draft.cause;
    final currency = cause?.currency ?? 'GHS';
    final amounts = _amounts;
    final preset = draft.amount ?? (amounts.length > 2 ? amounts[2] : null);
    final amount = _otherOn ? _otherAmount : preset;
    final impact = amount == null ? null : cause?.impactFor(amount);
    String money(num v) => giveMoney(context, currency, v);
    final loggedIn = ref.watch(isLoggedInProvider);
    return SessionScaffold(
      title: t.gvTitle,
      subtitle: draft.monthly ? null : t.gvStepOf(1, loggedIn ? 2 : 3),
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('give-amount-continue'),
          label: amount == null
              ? t.gvChooseAmount
              : t.gvContinueWith(money(amount)),
          onPressed: () => _continue(draft, amount),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          JcfCard(
            flat: true,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                cause == null
                    ? const JcfIconTile(
                        icon: Icons.place_outlined,
                        tone: JcfTone.teal,
                        size: 44,
                        rounded: true,
                      )
                    : CauseImage(url: cause.imageUrl, width: 44, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.gvGivingTo, style: JcfText.meta),
                      Text(
                        cause?.title ?? t.gvNeededMost,
                        key: const ValueKey('give-amount-cause'),
                        style: JcfText.title,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const ValueKey('give-change-cause'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/give/causes?pick=1'),
                  child: Text(t.gvChange),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          JcfSegmented<bool>(
            key: const ValueKey('give-frequency'),
            segments: [(false, t.gvOneTime), (true, t.gvMonthly)],
            selected: draft.monthly,
            onChanged: (v) =>
                ref.read(giveDraftProvider.notifier).setMonthly(v),
          ),
          if (draft.monthly) ...[
            const SizedBox(height: 10),
            JcfNote(
              key: const ValueKey('give-card-only'),
              icon: Icons.credit_card_rounded,
              tone: JcfTone.orange,
              child: Text(t.gvMonthlyCardOnly),
            ),
          ],
          const SizedBox(height: 16),
          Center(child: Text(t.gvAmount, style: JcfText.meta)),
          const SizedBox(height: 4),
          Center(
            child: Text(
              amount == null ? '—' : money(amount),
              key: const ValueKey('give-amount-value'),
              textAlign: TextAlign.center,
              style: JcfText.display,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final a in amounts)
                JcfChip(
                  key: ValueKey('give-preset-${a.round()}'),
                  label: money(a),
                  selected: !_otherOn && preset == a,
                  onTap: () {
                    setState(() => _otherOn = false);
                    ref.read(giveDraftProvider.notifier).setAmount(a);
                  },
                ),
              JcfChip(
                key: const ValueKey('give-other'),
                label: t.gvOther,
                selected: _otherOn,
                onTap: () => setState(() => _otherOn = true),
              ),
            ],
          ),
          if (_otherOn) ...[
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('give-other-field'),
              controller: _other,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t.gvOtherLabel(currency),
                errorText: _tried && _otherAmount == null
                    ? t.gvAmountError(money(giftMinimum), money(giftMaximum))
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          if (impact != null) ...[
            const SizedBox(height: 14),
            JcfNote(
              key: const ValueKey('give-impact'),
              child: Text(t.gvImpactLine(money(amount!), impact)),
            ),
          ],
          if (loggedIn && !draft.monthly) ...[
            const SizedBox(height: 14),
            GiveAnonymousSwitch(
              value: draft.anonymous,
              onChanged: (v) =>
                  ref.read(giveDraftProvider.notifier).setAnonymous(v),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 18.5 Donor details — guests
// ---------------------------------------------------------------------------

class GiveDetailsScreen extends ConsumerStatefulWidget {
  const GiveDetailsScreen({super.key});

  @override
  ConsumerState<GiveDetailsScreen> createState() => _GiveDetailsScreenState();
}

class _GiveDetailsScreenState extends ConsumerState<GiveDetailsScreen> {
  late final GiveDraft _start = ref.read(giveDraftProvider);
  late final _name = TextEditingController(text: _start.name);
  late final _email = TextEditingController(text: _start.email);
  late final _phone = TextEditingController(text: _start.phone);
  late bool _anonymous = _start.anonymous;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _ok =>
      GuestDetailsCheck.nameOk(_name.text) &&
      GuestDetailsCheck.emailOk(_email.text) &&
      GuestDetailsCheck.phoneOk(_phone.text);

  void _continue() {
    setState(() => _tried = true);
    if (!_ok) return;
    ref
        .read(giveDraftProvider.notifier)
        .setDetails(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          anonymous: _anonymous,
        );
    context.push('/give/pay');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SessionScaffold(
      title: t.gvTitle,
      subtitle: t.gvStepOf(2, 3),
      background: JcfColors.white,
      bottom: BottomAction(
        child: JcfButton(
          key: const ValueKey('give-details-continue'),
          label: t.gvContinue,
          onPressed: _continue,
        ),
      ),
      body: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Semantics(
              header: true,
              child: Text(t.gvDetailsTitle, style: JcfText.h2),
            ),
            const SizedBox(height: 14),
            JcfTextField(
              key: const ValueKey('give-name'),
              label: t.gvYourName,
              controller: _name,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              errorText: _tried && !GuestDetailsCheck.nameOk(_name.text)
                  ? t.gvNameError
                  : null,
            ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('give-email'),
              label: t.gvEmail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              errorText: _tried && !GuestDetailsCheck.emailOk(_email.text)
                  ? t.gvEmailError
                  : null,
            ),
            const SizedBox(height: 12),
            JcfTextField(
              key: const ValueKey('give-phone'),
              label: t.gvPhoneOptional,
              hint: '+233',
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              onChanged: (_) => setState(() {}),
              errorText: _tried && !GuestDetailsCheck.phoneOk(_phone.text)
                  ? t.gvPhoneError
                  : null,
            ),
            const SizedBox(height: 12),
            GiveAnonymousSwitch(
              value: _anonymous,
              onChanged: (v) => setState(() => _anonymous = v),
            ),
            const SizedBox(height: 14),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.gvAreYouMember, style: JcfText.meta),
                TextButton(
                  key: const ValueKey('give-details-sign-in'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => context.push('/login'),
                  child: Text(t.gvSignInInstead),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Give anonymously" with its explanation (18.5).
class GiveAnonymousSwitch extends StatelessWidget {
  const GiveAnonymousSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfCard(
      flat: true,
      padding: EdgeInsets.zero,
      child: MergeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.gvAnonymous,
                          style: JcfText.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: JcfColors.ink900,
                          ),
                        ),
                        Text(t.gvAnonymousSub, style: JcfText.meta),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  JcfSwitch(
                    key: const ValueKey('give-anonymous'),
                    value: value,
                    onChanged: onChanged,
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
