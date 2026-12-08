import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'payment_format.dart';
import 'payment_models.dart';
import 'payment_services.dart';

/// The in-app checkout, start to outcome (designs 7.17–7.21), for anything
/// the app takes payment for. The caller supplies a [PaymentSubject] (how
/// to start a payment and ask the server about it) and what to do after.
///
/// Method (7.17) → Paystack's page (7.18) → processing (7.19), which polls
/// the server with back-off → success (7.20) or failed (7.21). Closing the
/// checkout is never taken as paid: the server is asked once, and unless it
/// says confirmed the member sees "payment not completed" and can retry.
/// When polling runs out the payment is left pending: the webhook confirms
/// it without the app, and the member is notified.

/// A button on an outcome.
class PaymentAction {
  const PaymentAction({
    required this.label,
    required this.onPressed,
    this.key,
    this.variant = JcfButtonVariant.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final Key? key;
  final JcfButtonVariant variant;
}

enum PaymentPhase {
  method,
  processing,
  success,
  failed,
  notCompleted,
  pending,
  expired,
  paidIssue,
}

class PaymentFlow extends ConsumerStatefulWidget {
  const PaymentFlow({
    super.key,
    required this.subject,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.finalStepLabel,
    required this.successActions,
    required this.onClose,
    this.summary,
    this.initialChannel,
    this.holdNote,
    this.failedExtraAction,
    this.expiredMessage = '',
    this.paidIssueMessage = '',
    this.onConfirmed,
    this.onSettled,
    this.details = const [],
    this.methodTitle,
    this.continueLabel,
    this.channels = PaymentChannel.values,
    this.methodNote,
    this.successBuilder,
    this.autoStart = false,
  });

  final PaymentSubject subject;
  final double amount;
  final String currency;

  /// What is being paid for, shown with the amount ("JCF-2026-00142").
  final String reference;

  /// A second line by the amount ("3 people").
  final String? summary;

  /// The last processing step ("Reserving your 3 places").
  final String finalStepLabel;
  final PaymentChannel? initialChannel;

  /// The buttons on success (7.20).
  final List<PaymentAction> Function(PaymentStatus status) successActions;

  /// "Your places are held until …" on failure, from the server's status.
  final String? Function(PaymentStatus? status)? holdNote;

  /// An extra way out of a failure ("Cancel registration").
  final PaymentAction? failedExtraAction;

  /// Said when what was being paid for has gone (hold expired).
  final String expiredMessage;

  /// Said when the money arrived but the place had gone (D-207).
  final String paidIssueMessage;

  /// Leave the flow (back, Done).
  final VoidCallback onClose;

  /// The server confirmed it: refresh what shows it.
  final ValueChanged<PaymentStatus>? onConfirmed;

  /// Something changed on the server (failure, expiry, pending): refresh.
  final VoidCallback? onSettled;

  /// Label and value rows under the amount on the method page, such as
  /// giving's "Receipt to" and "Shown as" (18.6).
  final List<(String, String)> details;

  /// The method page's title and button, when the default
  /// ("How would you like to pay?" / "Continue to checkout") is not right.
  final String? methodTitle;
  final String? continueLabel;

  /// The methods offered, in order. Monthly giving is card only (D-66).
  final List<PaymentChannel> channels;

  /// A note above the methods (monthly giving: "Monthly gifts need a card").
  final Widget? methodNote;

  /// Open Paystack's page straight away on [initialChannel], when the
  /// method was already chosen on the caller's own screen (18.13: a
  /// monthly gift is card only). The method page shows again only if the
  /// start fails or the member switches method after a failure.
  final bool autoStart;

  /// Draws the success page instead of the standard one (7.20), e.g. the
  /// giving thank-you (18.9). The server has confirmed it by then.
  final Widget Function(BuildContext context, PaymentStatus status)?
  successBuilder;

  @override
  ConsumerState<PaymentFlow> createState() => PaymentFlowState();
}

class PaymentFlowState extends ConsumerState<PaymentFlow> {
  late PaymentChannel _channel =
      widget.initialChannel != null &&
          widget.channels.contains(widget.initialChannel)
      ? widget.initialChannel!
      : widget.channels.first;
  PaymentPhase _phase = PaymentPhase.method;
  PaymentStatus? _status;
  bool _starting = false;
  bool _startFailed = false;

  /// Bumped to stop an older polling loop.
  int _run = 0;

  PaymentPhase get phase => _phase;

  @override
  void initState() {
    super.initState();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _start();
      });
    }
  }

  @override
  void dispose() {
    _run++;
    super.dispose();
  }

  void _go(PaymentPhase phase, [PaymentStatus? status]) {
    if (!mounted) return;
    setState(() {
      _phase = phase;
      if (status != null) _status = status;
    });
    if (phase == PaymentPhase.success && status != null) {
      widget.onConfirmed?.call(status);
    } else if (phase != PaymentPhase.method &&
        phase != PaymentPhase.processing) {
      widget.onSettled?.call();
    }
  }

  /// A final server answer, as a phase (null while pending).
  PaymentPhase? _phaseFor(PaymentStatus status) => switch (status.state) {
    PaymentState.confirmed => PaymentPhase.success,
    PaymentState.failed => PaymentPhase.failed,
    PaymentState.expired || PaymentState.cancelled => PaymentPhase.expired,
    PaymentState.paidNotConfirmed => PaymentPhase.paidIssue,
    PaymentState.pending => null,
  };

  Future<void> _start([PaymentChannel? channel]) async {
    if (_starting) return;
    if (channel != null) _channel = channel;
    setState(() {
      _starting = true;
      _startFailed = false;
      _phase = PaymentPhase.method;
    });
    final PaymentCheckout checkout;
    try {
      checkout = await widget.subject.start(_channel);
    } on PaymentUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _starting = false);
      if (e.code == 'confirmed') {
        _poll();
      } else {
        _go(PaymentPhase.expired);
      }
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _startFailed = true;
      });
      return;
    }
    if (!mounted) return;
    final result = await ref
        .read(checkoutBrowserProvider)
        .open(context, checkout);
    if (!mounted) return;
    setState(() => _starting = false);
    if (result == CheckoutResult.returned) {
      _poll();
    } else {
      await _afterClose();
    }
  }

  /// Closed early: one question to the server, in case it was paid anyway
  /// (a wallet approved on the phone). Otherwise, not completed.
  Future<void> _afterClose() async {
    PaymentStatus? status;
    try {
      status = await widget.subject.status();
    } catch (_) {}
    if (!mounted) return;
    final settled = status == null ? null : _phaseFor(status);
    if (settled == PaymentPhase.success ||
        settled == PaymentPhase.paidIssue ||
        settled == PaymentPhase.expired) {
      _go(settled!, status);
    } else {
      _go(PaymentPhase.notCompleted, status);
    }
  }

  /// Ask the server until it has an answer, backing off; then pending.
  Future<void> _poll() async {
    final run = ++_run;
    _go(PaymentPhase.processing);
    final policy = ref.read(paymentPollPolicyProvider);
    final clock = ref.read(paymentClockProvider);
    var waited = Duration.zero;
    var checks = 0;
    while (true) {
      try {
        final status = await widget.subject.status();
        if (run != _run || !mounted) return;
        final settled = _phaseFor(status);
        if (settled != null) {
          _go(settled, status);
          return;
        }
        _status = status;
      } catch (_) {
        // A dropped connection is not an answer: keep asking.
        if (run != _run || !mounted) return;
      }
      if (waited >= policy.timeout) break;
      final delay = policy.delayAfter(checks++);
      waited += delay;
      await clock.wait(delay);
      if (run != _run || !mounted) return;
    }
    _go(PaymentPhase.pending);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final amount = formatMoney(context, widget.currency, widget.amount);
    final hold = widget.holdNote?.call(_status);
    final retry = [
      PaymentAction(
        key: const ValueKey('pay-try-again'),
        label: t.payTryAgain,
        onPressed: () => _start(),
      ),
      PaymentAction(
        key: const ValueKey('pay-switch-method'),
        label: t.payUseAnotherMethod,
        variant: JcfButtonVariant.outline,
        onPressed: () => setState(() => _phase = PaymentPhase.method),
      ),
      ?widget.failedExtraAction,
    ];
    final done = PaymentAction(
      key: const ValueKey('pay-done'),
      label: t.payDone,
      onPressed: widget.onClose,
    );

    final Widget body = switch (_phase) {
      PaymentPhase.method => PaymentMethodView(
        amount: amount,
        reference: widget.reference,
        summary: widget.summary,
        channel: _channel,
        busy: _starting,
        error: _startFailed ? t.payStartFailed : null,
        onChanged: (c) => setState(() => _channel = c),
        onContinue: () => _start(),
        onBack: widget.onClose,
        details: widget.details,
        title: widget.methodTitle,
        continueLabel: widget.continueLabel,
        channels: widget.channels,
        note: widget.methodNote,
      ),
      PaymentPhase.processing => PaymentProcessingView(
        amount: amount,
        reference: widget.reference,
        channel: _channel,
        finalStepLabel: widget.finalStepLabel,
      ),
      PaymentPhase.success =>
        widget.successBuilder?.call(context, _status!) ??
            PaymentSuccessView(
              amount: amount,
              reference: widget.reference,
              status: _status!,
              actions: widget.successActions(_status!),
            ),
      PaymentPhase.failed => PaymentOutcomeView(
        key: const ValueKey('pay-failed'),
        icon: Icons.error_outline_rounded,
        tone: JcfTone.rose,
        title: t.payFailedTitle,
        lines: [
          _failureReason(t, _status),
          if (_status?.failureMessage.isNotEmpty ?? false)
            t.payGatewaySaid(_status!.failureMessage),
        ],
        notes: [
          if (_status?.noMoneyTaken ?? false)
            (t.payNoMoneyTaken, JcfTone.green, Icons.check_circle_outline)
          else
            (t.payMaybeReversed, JcfTone.blue, Icons.info_outline_rounded),
          if (hold != null) (hold, JcfTone.orange, Icons.schedule_rounded),
        ],
        actions: retry,
        onClose: widget.onClose,
      ),
      PaymentPhase.notCompleted => PaymentOutcomeView(
        key: const ValueKey('pay-not-completed'),
        icon: Icons.info_outline_rounded,
        tone: JcfTone.orange,
        title: t.payNotCompletedTitle,
        lines: [t.payNotCompletedBody],
        notes: [
          if (hold != null) (hold, JcfTone.orange, Icons.schedule_rounded),
        ],
        actions: retry,
        onClose: widget.onClose,
      ),
      PaymentPhase.pending => PaymentOutcomeView(
        key: const ValueKey('pay-pending'),
        icon: Icons.hourglass_top_rounded,
        tone: JcfTone.blue,
        title: t.payPendingTitle,
        lines: [t.payPendingBody],
        rows: [(t.payReference, widget.reference), (t.payAmount, amount)],
        actions: [
          PaymentAction(
            key: const ValueKey('pay-check-again'),
            label: t.payCheckAgain,
            onPressed: _poll,
          ),
          PaymentAction(
            key: const ValueKey('pay-done'),
            label: t.payDone,
            variant: JcfButtonVariant.outline,
            onPressed: widget.onClose,
          ),
        ],
        onClose: widget.onClose,
      ),
      PaymentPhase.expired => PaymentOutcomeView(
        key: const ValueKey('pay-expired'),
        icon: Icons.event_busy_rounded,
        tone: JcfTone.orange,
        title: t.payExpiredTitle,
        lines: [widget.expiredMessage],
        actions: [done],
        onClose: widget.onClose,
      ),
      PaymentPhase.paidIssue => PaymentOutcomeView(
        key: const ValueKey('pay-paid-issue'),
        icon: Icons.support_agent_rounded,
        tone: JcfTone.orange,
        title: t.payPaidIssueTitle,
        lines: [widget.paidIssueMessage],
        actions: [done],
        onClose: widget.onClose,
      ),
    };
    return Scaffold(backgroundColor: JcfColors.sky25, body: body);
  }

  String _failureReason(AppLocalizations t, PaymentStatus? status) =>
      switch (status?.channel ?? _channel.wire) {
        'mobile_money' => t.payFailedMobileMoney,
        'card' => t.payFailedCard,
        _ => t.payFailedGeneric,
      };
}

// ---------------------------------------------------------------------------
// Frame
// ---------------------------------------------------------------------------

EdgeInsets _padding(BuildContext context) {
  final gutter = homeGutter(context);
  return EdgeInsets.fromLTRB(gutter, 8, gutter, 24);
}

/// A light page: an optional back (or close) button and title, a
/// scrolling body, and buttons pinned below.
class _PayPage extends StatelessWidget {
  const _PayPage({
    required this.children,
    this.title,
    this.onBack,
    this.backIcon = Icons.arrow_back_rounded,
    this.bottom = const [],
    this.center = false,
  });

  final String? title;
  final VoidCallback? onBack;
  final IconData backIcon;
  final List<Widget> children;
  final List<Widget> bottom;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    return SafeArea(
      child: Column(
        children: [
          if (onBack != null || title != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 4),
              child: Row(
                children: [
                  if (onBack != null) ...[
                    JcfIconButton(
                      key: const ValueKey('pay-back'),
                      icon: backIcon,
                      tooltip: backIcon == Icons.close_rounded
                          ? t.payClose
                          : t.back,
                      onPressed: onBack,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (title != null)
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title!,
                          style: JcfText.h2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: _padding(context),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: center
                        ? (constraints.maxHeight - 32).clamp(
                            0.0,
                            double.infinity,
                          )
                        : 0,
                  ),
                  child: Column(
                    mainAxisAlignment: center
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
          if (bottom.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: bottom,
              ),
            ),
        ],
      ),
    );
  }
}

List<Widget> _buttons(List<PaymentAction> actions) => [
  for (final (i, a) in actions.indexed) ...[
    if (i > 0) const SizedBox(height: 8),
    JcfButton(
      key: a.key,
      label: a.label,
      variant: i > 0 && a.variant == JcfButtonVariant.primary
          ? JcfButtonVariant.ghost
          : a.variant,
      onPressed: a.onPressed,
    ),
  ],
];

/// Label and value on a line; wraps on a narrow screen or large text.
class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.valueKey});

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 2,
      children: [
        Text(label, style: JcfText.small.copyWith(color: JcfColors.ink700)),
        Text(
          value,
          key: valueKey,
          textAlign: TextAlign.end,
          style: JcfText.body.copyWith(
            fontWeight: FontWeight.w700,
            color: JcfColors.ink900,
          ),
        ),
      ],
    ),
  );
}

Widget _rows(List<(String, String)> rows, {List<Key?>? keys}) => JcfCard(
  flat: true,
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Column(
    children: [
      for (final (i, (label, value)) in rows.indexed) ...[
        if (i > 0) const Divider(height: 1, color: JcfColors.line),
        _Row(label, value, valueKey: keys?[i]),
      ],
    ],
  ),
);

// ---------------------------------------------------------------------------
// 7.17 Payment method
// ---------------------------------------------------------------------------

class PaymentMethodView extends StatelessWidget {
  const PaymentMethodView({
    super.key,
    required this.amount,
    required this.reference,
    required this.channel,
    required this.onChanged,
    required this.onContinue,
    required this.onBack,
    this.summary,
    this.busy = false,
    this.error,
    this.details = const [],
    this.title,
    this.continueLabel,
    this.channels = PaymentChannel.values,
    this.note,
  });

  final String amount;
  final String reference;
  final String? summary;
  final List<(String, String)> details;
  final String? title;
  final String? continueLabel;
  final List<PaymentChannel> channels;
  final Widget? note;
  final PaymentChannel channel;
  final ValueChanged<PaymentChannel> onChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return _PayPage(
      title: title ?? t.payMethodTitle,
      onBack: onBack,
      bottom: [
        JcfButton(
          key: const ValueKey('pay-continue'),
          label: continueLabel ?? t.payContinueToCheckout,
          icon: Icons.lock_rounded,
          loading: busy,
          onPressed: busy ? null : onContinue,
        ),
      ],
      children: [
        // The amount, on the cosmic panel.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(JcfRadii.lg),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [JcfColors.cosmic800, JcfColors.cosmic600],
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.payAmountDue.toUpperCase(),
                    style: JcfText.eyebrow.copyWith(
                      color: const Color(0xFFC9D8FF),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amount,
                    key: const ValueKey('pay-amount'),
                    style: JcfText.h1.copyWith(color: Colors.white),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    reference,
                    style: JcfText.meta.copyWith(
                      color: const Color(0xFFC9D8FF),
                    ),
                  ),
                  if (summary != null)
                    Text(
                      summary!,
                      style: JcfText.meta.copyWith(
                        color: const Color(0xFFC9D8FF),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (details.isNotEmpty) ...[
          JcfCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, (label, value)) in details.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: JcfColors.line),
                  _Row(label, value),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (note != null) ...[note!, const SizedBox(height: 12)],
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: JcfNote(
              key: const ValueKey('pay-start-error'),
              icon: Icons.error_outline_rounded,
              tone: JcfTone.rose,
              child: Text(error!),
            ),
          ),
          const SizedBox(height: 12),
        ],
        RadioGroup<PaymentChannel>(
          groupValue: channel,
          onChanged: (c) {
            if (c != null && !busy) onChanged(c);
          },
          child: Column(
            children: [
              if (channels.contains(PaymentChannel.mobileMoney))
                _MethodCard(
                  key: const ValueKey('pay-method-mobile_money'),
                  value: PaymentChannel.mobileMoney,
                  selected: channel == PaymentChannel.mobileMoney,
                  icon: Icons.phone_iphone_rounded,
                  tone: JcfTone.orange,
                  title: t.payMobileMoney,
                  subtitle: t.payMobileMoneyNetworks,
                  onTap: busy
                      ? null
                      : () => onChanged(PaymentChannel.mobileMoney),
                ),
              if (channels.length > 1) const SizedBox(height: 10),
              if (channels.contains(PaymentChannel.card))
                _MethodCard(
                  key: const ValueKey('pay-method-card'),
                  value: PaymentChannel.card,
                  selected: channel == PaymentChannel.card,
                  icon: Icons.credit_card_rounded,
                  tone: JcfTone.blue,
                  title: t.payCard,
                  subtitle: t.payCardBrands,
                  onTap: busy ? null : () => onChanged(PaymentChannel.card),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.lock_rounded,
                size: 16,
                color: JcfColors.greenInk,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(t.paySecuredByPaystack, style: JcfText.small)),
          ],
        ),
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    super.key,
    required this.value,
    required this.selected,
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final PaymentChannel value;
  final bool selected;
  final IconData icon;
  final JcfTone tone;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    button: true,
    label: '$title, $subtitle',
    excludeSemantics: true,
    child: JcfCard(
      flat: true,
      onTap: onTap,
      color: selected ? JcfColors.sky25 : JcfColors.white,
      borderColor: selected ? JcfColors.blue600 : JcfColors.line,
      padding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            JcfIconTile(icon: icon, tone: tone, size: 44, rounded: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: JcfText.title),
                  Text(subtitle, style: JcfText.meta),
                ],
              ),
            ),
            Radio<PaymentChannel>(value: value),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 7.19 Processing
// ---------------------------------------------------------------------------

enum _StepState { done, active, waiting }

class PaymentProcessingView extends StatelessWidget {
  const PaymentProcessingView({
    super.key,
    required this.amount,
    required this.reference,
    required this.channel,
    required this.finalStepLabel,
  });

  final String amount;
  final String reference;
  final PaymentChannel channel;
  final String finalStepLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final steps = [
      (
        channel == PaymentChannel.mobileMoney
            ? t.payStepApprovedPhone
            : t.payStepSubmitted,
        _StepState.done,
      ),
      (t.payStepChecking, _StepState.active),
      (finalStepLabel, _StepState.waiting),
    ];
    String spoken(String label, _StepState s) => switch (s) {
      _StepState.done => t.payStepDoneLabel(label),
      _StepState.active => t.payStepActiveLabel(label),
      _StepState.waiting => t.payStepWaitingLabel(label),
    };
    return _PayPage(
      center: true,
      children: [
        const Center(
          child: SizedBox(
            width: 88,
            height: 88,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              backgroundColor: JcfColors.sky100,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            t.payProcessingTitle,
            key: const ValueKey('pay-processing'),
            textAlign: TextAlign.center,
            style: JcfText.h2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$amount · $reference',
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 16),
        // The shared step list (design 22.10).
        JcfStepList(
          spokenLabel: steps.map((s) => spoken(s.$1, s.$2)).join('. '),
          steps: [
            for (final (label, state) in steps)
              (
                label,
                switch (state) {
                  _StepState.done => JcfStepState.done,
                  _StepState.active => JcfStepState.active,
                  _StepState.waiting => JcfStepState.waiting,
                },
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          t.paySafeToClose,
          textAlign: TextAlign.center,
          style: JcfText.meta,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 7.20 Success
// ---------------------------------------------------------------------------

class PaymentSuccessView extends StatelessWidget {
  const PaymentSuccessView({
    super.key,
    required this.amount,
    required this.reference,
    required this.status,
    required this.actions,
  });

  final String amount;
  final String reference;
  final PaymentStatus status;
  final List<PaymentAction> actions;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final channel = status.paidChannel.isNotEmpty
        ? status.paidChannel
        : status.channel;
    final rows = <(String, String)>[
      if (status.receiptNumber.isNotEmpty)
        (t.payReceiptNumber, status.receiptNumber),
      if (channel.isNotEmpty)
        (t.regMethod, paymentChannelLabel(t, channel, status.last4)),
      (t.payReference, reference),
      if (status.paystackReference.isNotEmpty)
        (t.payPaystackReference, status.paystackReference),
    ];
    return _PayPage(
      center: true,
      bottom: _buttons(actions),
      children: [
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: JcfColors.green50,
              boxShadow: [
                BoxShadow(
                  color: JcfColors.green.withValues(alpha: 0.08),
                  spreadRadius: 14,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 52,
              color: JcfColors.green,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            t.paySuccessTitle,
            key: const ValueKey('pay-success'),
            textAlign: TextAlign.center,
            style: JcfText.h1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t.paySuccessBody(amount),
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 14),
        _rows(
          rows,
          keys: [
            for (final r in rows)
              r.$1 == t.payReceiptNumber
                  ? const ValueKey('pay-receipt-number')
                  : null,
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 7.21 Failed, and the other endings
// ---------------------------------------------------------------------------

class PaymentOutcomeView extends StatelessWidget {
  const PaymentOutcomeView({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.lines,
    required this.actions,
    required this.onClose,
    this.notes = const [],
    this.rows = const [],
  });

  final IconData icon;
  final JcfTone tone;
  final String title;
  final List<String> lines;
  final List<(String, JcfTone, IconData)> notes;
  final List<(String, String)> rows;
  final List<PaymentAction> actions;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return _PayPage(
      onBack: onClose,
      backIcon: Icons.close_rounded,
      bottom: _buttons(actions),
      children: [
        const SizedBox(height: 8),
        Center(
          child: JcfIconTile(icon: icon, tone: tone, size: 72),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(title, textAlign: TextAlign.center, style: JcfText.h2),
        ),
        for (final line in lines.where((l) => l.isNotEmpty)) ...[
          const SizedBox(height: 8),
          Text(line, textAlign: TextAlign.center, style: JcfText.body),
        ],
        if (rows.isNotEmpty) ...[const SizedBox(height: 14), _rows(rows)],
        for (final (text, noteTone, noteIcon) in notes) ...[
          const SizedBox(height: 10),
          JcfNote(icon: noteIcon, tone: noteTone, child: Text(text)),
        ],
      ],
    );
  }
}
