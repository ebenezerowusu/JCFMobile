import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import '../payments/payment_format.dart';
import 'give_models.dart';

/// Shared pieces of the giving screens (design 18).

const giveHeroAsset = 'assets/images/splash_bg.jpg';
const giveCauseAsset = 'assets/images/guest_find_programme.webp';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// "GHS 200" for a whole amount, "GHS 12.50" otherwise, in the reader's
/// language (D-70: GHS only).
String giveMoney(BuildContext context, String currency, num amount) {
  if (amount != amount.roundToDouble()) {
    return formatMoney(context, currency, amount);
  }
  final text = NumberFormat.currency(
    locale: localeTag(context),
    name: currency,
    symbol: currency,
    decimalDigits: 0,
  ).format(amount);
  if (text.startsWith(currency) &&
      text.length > currency.length &&
      text[currency.length].trim().isNotEmpty) {
    return '$currency ${text.substring(currency.length)}';
  }
  return text;
}

/// "Thu 3 Dec 2026".
String giveDate(BuildContext context, DateTime when) =>
    DateFormat.yMMMEd(localeTag(context)).format(when);

/// "3 Dec".
String giveShortDate(BuildContext context, DateTime when) =>
    DateFormat.MMMd(localeTag(context)).format(when);

/// "Thu 3 Dec 2026, 4:12 PM".
String giveDateTime(BuildContext context, DateTime when) =>
    '${giveDate(context, when)}, ${DateFormat.jm(localeTag(context)).format(when)}';

/// The English ordinal's kind for [day] (1st, 2nd, 3rd, 21st…); the
/// translations use it only where their language needs it (French "1er").
String ordinalKind(int day) => switch (day) {
  1 => 'one',
  21 || 31 => 'st',
  2 || 22 => 'nd',
  3 || 23 => 'rd',
  _ => 'th',
};

String ordinalDay(AppLocalizations t, int day) =>
    t.gvOrdinalDay(day, ordinalKind(day));

String dayChip(AppLocalizations t, int day) =>
    t.gvDayChip(day, ordinalKind(day));

String giftTitle(AppLocalizations t, Gift g) {
  if (g.monthly) return t.gvMonthlyPartnership;
  if (g.liveTitle.isNotEmpty) return t.gvLiveGivingDuring(g.liveTitle);
  if (g.causeTitle.isNotEmpty) return g.causeTitle;
  return t.gvNeededMost;
}

String _officeMethod(AppLocalizations t, String method) => switch (method) {
  'cash' => t.gvMethodCash,
  'bank_transfer' => t.regMethodBank,
  'mobile_money' => t.regMethodMobileMoney,
  _ => t.regMethodOther,
};

/// How it was given: "Mobile money ••• 4417", "Cash at Accra Centre".
String giftVia(AppLocalizations t, Gift g) {
  if (g.recordedByOffice) {
    final method = _officeMethod(t, g.method);
    return g.centre.isEmpty ? method : t.gvMethodAtCentre(method, g.centre);
  }
  if (g.channel.isEmpty) return t.gvViaApp;
  return paymentChannelLabel(t, g.channel, g.last4);
}

(String, JcfTone) giftStatusBadge(AppLocalizations t, Gift g) =>
    switch (g.status) {
      GiftStatus.refunded => (t.gvStatusRefunded, JcfTone.dark),
      _ when g.recordedByOffice => (t.gvStatusRecorded, JcfTone.blue),
      _ => (t.gvStatusCompleted, JcfTone.green),
    };

String groupLabel(AppLocalizations t, GivingGroup g) {
  final label = switch (g.kind) {
    'monthly' => t.gvMonthlyPartnership,
    'live' => t.gvLiveGiving,
    'general' => t.gvNeededMost,
    _ => g.label,
  };
  return g.count > 1 ? t.gvGroupWithCount(label, g.count) : label;
}

String causeLine(BuildContext context, AppLocalizations t, GiveCause c) {
  if (c.hasGoal && c.goalReached) return t.gvGoalReached;
  if (c.hasGoal) {
    return t.gvRaisedOf(
      giveMoney(context, c.currency, c.raisedAmount),
      giveMoney(context, c.currency, c.goalAmount),
    );
  }
  return c.impactStatement.isEmpty
      ? t.gvOngoing
      : t.gvOngoingWith(c.impactStatement);
}

/// A cause's picture, or the packaged one.
class CauseImage extends StatelessWidget {
  const CauseImage({
    super.key,
    required this.url,
    this.width = 72,
    this.height = 72,
    this.radius = JcfRadii.sm,
  });

  final String url;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: RemoteImage(
      url: url,
      asset: giveCauseAsset,
      width: width,
      height: height,
    ),
  );
}

/// Asks a guest to sign in for something that needs an account.
class GiveSignInGate extends StatelessWidget {
  const GiveSignInGate({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const Center(
          child: JcfIconTile(icon: Icons.lock_outline_rounded, size: 64),
        ),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: JcfText.h2),
        const SizedBox(height: 8),
        Text(body, textAlign: TextAlign.center, style: JcfText.body),
        const SizedBox(height: 20),
        JcfButton(
          key: const ValueKey('give-sign-in'),
          label: t.gvSignIn,
          onPressed: () => context.push('/login'),
        ),
      ],
    );
  }
}

/// A label and value on a line; wraps on a narrow screen or large text.
class GiveRow extends StatelessWidget {
  const GiveRow({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
    this.trailing,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(label, style: JcfText.meta),
              Text(
                value,
                key: valueKey,
                textAlign: TextAlign.end,
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.ink900,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Rows in a flat card, divided.
class GiveRows extends StatelessWidget {
  const GiveRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => JcfCard(
    flat: true,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    child: Column(
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const Divider(height: 1, color: JcfColors.line),
          c,
        ],
      ],
    ),
  );
}

/// A choice in a list of amounts or days: a 48-px chip.
class GiveChoiceChips<T> extends StatelessWidget {
  const GiveChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.keyPrefix = 'chip',
  });

  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        JcfChip(
          key: ValueKey('$keyPrefix-$v'),
          label: label(v),
          selected: v == selected,
          onTap: () => onSelected(v),
        ),
    ],
  );
}

/// The cosmic panel behind the Give header and the thank-you (18.1, 18.9).
class CosmicPanel extends StatelessWidget {
  const CosmicPanel({
    super.key,
    required this.child,
    this.radius = const BorderRadius.vertical(bottom: Radius.circular(26)),
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 20),
  });

  final Widget child;
  final BorderRadius radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: radius,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [JcfColors.cosmic900, JcfColors.cosmic600],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                giveHeroAsset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
}

void giveSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// The refusal codes the server sends, in the reader's words.
String giveError(AppLocalizations t, Object error) => switch (error) {
  _ when '$error'.contains('paystack') => t.gvErrorPaystack,
  _ when '$error'.contains('already_partner') => t.gvErrorAlreadyPartner,
  _ when '$error'.contains('cause_closed') => t.gvErrorCauseClosed,
  _ => t.gvErrorGeneric,
};
