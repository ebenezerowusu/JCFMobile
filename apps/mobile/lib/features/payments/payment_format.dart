import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// "GHS 4,110.00" / "4.110,00 GHS", in the reader's language.
String formatMoney(BuildContext context, String currency, num amount) {
  final text = NumberFormat.currency(
    locale: Localizations.localeOf(context).toString(),
    name: currency,
    symbol: currency,
  ).format(amount);
  // intl (0.20.3) joins an alphabetic code to the number in English
  // ("GHS4,110.00"): part them with a non-breaking space, as intl 0.20.2
  // did, so the amount never wraps between code and number.
  if (text.startsWith(currency) &&
      text.length > currency.length &&
      text[currency.length].trim().isNotEmpty) {
    return '$currency\u00a0${text.substring(currency.length)}';
  }
  return text;
}

/// "Card ••• 4081" / "Mobile money ••• 0824" from Paystack's channel.
String paymentChannelLabel(
  AppLocalizations t,
  String channel, [
  String last4 = '',
]) {
  final name = switch (channel) {
    'card' => t.regMethodCard,
    'mobile_money' => t.regMethodMobileMoney,
    'bank' || 'bank_transfer' => t.regMethodBank,
    _ => t.regMethodOther,
  };
  return last4.isEmpty ? name : t.regMethodWithDigits(name, last4);
}
