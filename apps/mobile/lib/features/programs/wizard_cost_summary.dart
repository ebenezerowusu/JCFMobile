import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'registration_widgets.dart' show formatMoney;
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';

/// The live cost summary (7.15): a bar pinned under every step with the
/// running total from the server's quote (debounced), which opens the
/// line-by-line breakdown. Nothing is estimated in the app.
class WizardCostBar extends ConsumerStatefulWidget {
  const WizardCostBar({
    super.key,
    required this.slug,
    required this.program,
    required this.actionLabel,
    required this.onAction,
    this.busy = false,
  });

  final String slug;
  final Program program;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool busy;

  @override
  ConsumerState<WizardCostBar> createState() => _WizardCostBarState();
}

class _WizardCostBarState extends ConsumerState<WizardCostBar> {
  /// The last quote, shown while the next one loads.
  Quote? _last;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(registrationWizardProvider(widget.slug));
    final request = QuoteRequest.of(widget.slug, state);
    final async = ref.watch(wizardQuoteProvider(request));
    final quote = async.value ?? _last;
    if (async.value != null) _last = async.value;
    final failed = async.hasError && !async.isLoading;

    final String totalText;
    if (quote == null) {
      totalText = failed ? '—' : t.wizCalculating;
    } else {
      totalText = quote.total == 0
          ? t.progFree
          : formatMoney(context, quote.currency, quote.total);
    }

    final total = Semantics(
      button: true,
      label: '${t.wizTotal} $totalText',
      hint: t.wizShowBreakdown,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('wizard-cost-bar'),
        borderRadius: BorderRadius.circular(JcfRadii.sm),
        onTap: quote == null
            ? null
            : () => showJcfSheet<void>(
                context: context,
                builder: (_) =>
                    CostSummarySheet(program: widget.program, quote: quote),
              ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${t.wizTotalTapForDetails} ▴', style: JcfText.meta),
              Text(
                totalText,
                key: const ValueKey('wizard-total'),
                style: JcfText.h3.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              if (failed)
                Text(
                  t.wizQuoteError,
                  style: JcfText.meta.copyWith(color: JcfColors.rose),
                ),
            ],
          ),
        ),
      ),
    );
    final action = JcfButton(
      key: const ValueKey('wizard-next'),
      label: widget.actionLabel,
      loading: widget.busy,
      onPressed: widget.onAction,
    );

    final scale = MediaQuery.textScalerOf(context).scale(1);
    final stacked =
        scale > 1.3 || MediaQuery.sizeOf(context).width < 340 * scale;
    final gutter = homeGutter(context);
    return Container(
      decoration: const BoxDecoration(
        color: JcfColors.white,
        border: Border(top: BorderSide(color: JcfColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 12),
          child: stacked
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [total, const SizedBox(height: 6), action],
                )
              : Row(
                  children: [
                    Expanded(flex: 11, child: total),
                    const SizedBox(width: 12),
                    Expanded(flex: 13, child: action),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The breakdown sheet: every line the server charges.
class CostSummarySheet extends StatelessWidget {
  const CostSummarySheet({
    super.key,
    required this.program,
    required this.quote,
  });

  final Program program;
  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    String money(num v) => formatMoney(context, quote.currency, v);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: t.wizCostSummary,
      child: SingleChildScrollView(
        child: Column(
          key: const ValueKey('wizard-cost-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(t.wizCostSummary, style: JcfText.h2),
                ),
                JcfBadge(label: t.wizLive, tone: JcfTone.blue),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${program.title} · ${t.wizPeopleCount(quote.people)}',
              style: JcfText.small,
            ),
            const SizedBox(height: 12),
            for (final line in quote.lines)
              CostLineRow(
                label: line.label,
                meta: costLineMeta(context, program, quote, line),
                amount: money(line.amount),
              ),
            const Divider(height: 24, color: JcfColors.line),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(t.wizTotal, style: JcfText.h3),
                Text(
                  quote.total == 0 ? t.progFree : money(quote.total),
                  key: const ValueKey('wizard-sheet-total'),
                  style: JcfText.h3.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.wizCalculatedNote(quote.currency), style: JcfText.meta),
            const SizedBox(height: 16),
            JcfButton(
              label: t.wizDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// "GHS 500 × 3 people", "GHS 750 × 3 people · 2 rooms" or "Once per
/// registration".
String costLineMeta(
  BuildContext context,
  Program program,
  Quote quote,
  QuoteLine line,
) {
  final t = AppLocalizations.of(context)!;
  final unit = formatMoney(context, quote.currency, line.unitAmount);
  if (line.kind == 'room') {
    return t.wizRoomLineMeta(
      unit,
      t.wizPeopleCount(line.quantity),
      t.wizRoomsCount(line.rooms),
    );
  }
  final item = program.costLineItems.where((i) => i.id == line.id).firstOrNull;
  final perPerson = item?.perPerson ?? line.quantity > 1;
  return perPerson
      ? t.wizUnitTimes(unit, t.wizPeopleCount(line.quantity))
      : t.wizOncePerRegistration;
}

class CostLineRow extends StatelessWidget {
  const CostLineRow({
    super.key,
    required this.label,
    required this.meta,
    required this.amount,
  });

  final String label;
  final String meta;
  final String amount;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label. $meta. $amount',
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: JcfColors.ink900,
                  ),
                ),
                Text(meta, style: JcfText.meta),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            amount,
            style: JcfText.body.copyWith(
              fontWeight: FontWeight.w700,
              color: JcfColors.ink900,
            ),
          ),
        ],
      ),
    ),
  );
}
