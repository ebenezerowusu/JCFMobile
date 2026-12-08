import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../payments/payment_flow.dart';
import '../payments/payment_format.dart';
import 'live_catalog.dart';
import 'live_models.dart';

/// The smallest gift the sheet takes; the server enforces its own limits.
const liveGiftMinimum = 1.0;
const liveGiftMaximum = 100000.0;

/// Giving during a stream (design 9.8): a sheet over the player with the
/// stream's cause (or general giving), suggested amounts, "Other", an
/// anonymous switch and — for a guest — an email for the receipt. It
/// resolves to the gift; the caller then opens the shared checkout
/// ([openLiveGiftCheckout]) above the player, which keeps playing.
class LiveGiveSheet extends ConsumerStatefulWidget {
  const LiveGiveSheet({super.key, required this.event});

  final LiveEventDetail event;

  static Future<LiveGiftRequest?> show(
    BuildContext context,
    LiveEventDetail event,
  ) => showModalBottomSheet<LiveGiftRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: JcfColors.white,
    barrierColor: const Color(0x73060E4A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(JcfRadii.xl)),
    ),
    builder: (_) => LiveGiveSheet(event: event),
  );

  @override
  ConsumerState<LiveGiveSheet> createState() => _LiveGiveSheetState();
}

class _LiveGiveSheetState extends ConsumerState<LiveGiveSheet> {
  /// A suggested amount, or null for "Other".
  int? _preset;
  bool _other = false;
  bool _anonymous = false;
  final _amount = TextEditingController();
  final _email = TextEditingController();
  bool _tried = false;

  LiveGiving get _giving =>
      widget.event.giving ?? const LiveGiving(enabled: true);

  @override
  void initState() {
    super.initState();
    final amounts = _giving.suggestedAmounts;
    // The design's default is the middle suggestion.
    _preset = amounts.length > 1 ? amounts[1] : amounts.first;
  }

  @override
  void dispose() {
    _amount.dispose();
    _email.dispose();
    super.dispose();
  }

  double? get _chosenAmount {
    if (!_other) return _preset?.toDouble();
    final value = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (value == null || value < liveGiftMinimum || value > liveGiftMaximum) {
      return null;
    }
    return value;
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get _emailOk => _emailPattern.hasMatch(_email.text.trim());

  void _give() {
    final loggedIn = ref.read(isLoggedInProvider);
    final amount = _chosenAmount;
    setState(() => _tried = true);
    if (amount == null || (!loggedIn && !_emailOk)) return;
    Navigator.of(context).pop(
      LiveGiftRequest(
        amount: amount,
        anonymous: _anonymous,
        email: loggedIn ? '' : _email.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final loggedIn = ref.watch(isLoggedInProvider);
    final giving = _giving;
    final currency = giving.currency;
    final cause = giving.cause;
    final amount = _chosenAmount;
    String money(num v) => formatMoney(context, currency, v);
    final progressLine = [
      if (cause != null && cause.hasGoal)
        t.liveGiveRaised(money(cause.raisedAmount), money(cause.goalAmount)),
      if (giving.sessionGiftCount > 0)
        t.liveGiveSessionGifts(giving.sessionGiftCount),
    ].join(' · ');

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: t.liveGiveSheetLabel,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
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
              const SizedBox(height: 16),
              Row(
                children: [
                  const JcfIconTile(
                    icon: Icons.volunteer_activism_rounded,
                    tone: JcfTone.rose,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.liveGiveDuring(widget.event.title),
                          style: JcfText.meta,
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            cause?.title ?? t.liveGiveGeneral,
                            style: JcfText.title,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (cause != null && cause.hasGoal) ...[
                const SizedBox(height: 14),
                JcfProgressBar(
                  value: cause.progressPercent / 100,
                  semanticsLabel: progressLine,
                ),
              ],
              if (progressLine.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(progressLine, style: JcfText.meta),
              ],
              const SizedBox(height: 16),
              _AmountGrid(
                labels: [
                  for (final a in giving.suggestedAmounts.take(3)) money(a),
                  t.liveGiveOther,
                ],
                selected: _other
                    ? 3
                    : giving.suggestedAmounts
                          .take(3)
                          .toList()
                          .indexOf(_preset ?? -1),
                onSelected: (i) => setState(() {
                  if (i == 3) {
                    _other = true;
                  } else {
                    _other = false;
                    _preset = giving.suggestedAmounts[i];
                  }
                }),
              ),
              if (_other) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('live-give-other'),
                  controller: _amount,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: t.liveGiveOtherLabel(currency),
                    errorText: _tried && amount == null
                        ? t.liveGiveAmountError(
                            money(liveGiftMinimum),
                            money(liveGiftMaximum),
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              if (!loggedIn) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('live-give-email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: t.liveGiveEmail,
                    errorText: _tried && !_emailOk
                        ? t.liveGiveEmailError
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              MergeSemantics(
                child: InkWell(
                  onTap: () => setState(() => _anonymous = !_anonymous),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: JcfSpacing.minTap,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.liveGiveAnonymous,
                            style: JcfText.body.copyWith(
                              color: JcfColors.ink900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        JcfSwitch(
                          key: const ValueKey('live-give-anonymous'),
                          value: _anonymous,
                          onChanged: (v) => setState(() => _anonymous = v),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              JcfButton(
                key: const ValueKey('live-give-submit'),
                label: amount == null
                    ? t.liveGiveChooseAmount
                    : t.liveGiveButton(money(amount)),
                onPressed: _give,
              ),
              const SizedBox(height: 8),
              Text(
                t.liveGiveSecure,
                textAlign: TextAlign.center,
                style: JcfText.meta,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two by two amounts, or one column when large text would not fit two.
class _AmountGrid extends StatelessWidget {
  const _AmountGrid({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
        final columns = (constraints.maxWidth - 10) / 2 < 120 * scale ? 1 : 2;
        final width = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (i, label) in labels.indexed)
              SizedBox(
                width: width,
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  label: label,
                  excludeSemantics: true,
                  child: Material(
                    key: ValueKey('live-give-amount-$i'),
                    color: i == selected ? JcfColors.blue600 : JcfColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      side: i == selected
                          ? BorderSide.none
                          : const BorderSide(color: JcfColors.line),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(JcfRadii.md),
                      onTap: () => onSelected(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: JcfText.title.copyWith(
                                color: i == selected
                                    ? Colors.white
                                    : JcfColors.ink900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Opens the shared checkout (designs 7.17–7.21) for [gift] above the
/// player, which keeps playing underneath. Resolves when it closes; true
/// when the server confirmed the gift.
Future<bool> openLiveGiftCheckout(
  BuildContext context,
  WidgetRef ref,
  LiveEventDetail event,
  LiveGiftRequest gift,
) async {
  final subject = LiveGiftSubject(
    ref.read(liveCatalogRepositoryProvider),
    event.id,
    gift,
  );
  var confirmed = false;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) {
        final t = AppLocalizations.of(context)!;
        void close() => Navigator.of(context).pop();
        return PaymentFlow(
          subject: subject,
          amount: gift.amount,
          currency: event.giving?.currency ?? 'GHS',
          reference: event.giving?.cause?.title ?? t.liveGiveGeneral,
          summary: t.liveGiveDuring(event.title),
          finalStepLabel: t.liveGiveStepRecording,
          expiredMessage: t.liveGiveClosed,
          onClose: close,
          onConfirmed: (_) => confirmed = true,
          successActions: (_) => [
            PaymentAction(
              key: const ValueKey('live-give-back'),
              label: t.liveGiveBackToStream,
              onPressed: close,
            ),
          ],
        );
      },
    ),
  );
  return confirmed;
}
