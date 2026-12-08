import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../payments/payment_format.dart';
import 'registration_models.dart';

export '../payments/payment_format.dart' show formatMoney;

/// Shared pieces of My registrations (7.23–7.28).

const myRegistrationsRoute = '/programs/registrations';
String registrationRoute(String reference) =>
    '$myRegistrationsRoute/$reference';
String registrationCardsRoute(String reference, {int? person}) =>
    '$myRegistrationsRoute/$reference/cards'
    '${person == null ? '' : '?person=$person'}';
String registrationReceiptRoute(String reference) =>
    '$myRegistrationsRoute/$reference/receipt';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// "Sat, Dec 6".
String shortDay(BuildContext context, DateTime date) =>
    DateFormat.MMMEd(_locale(context)).format(date);

/// "6 Dec 2026".
String fullDay(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(_locale(context)).format(date);

/// "6 Dec 2026, 10:42".
String dayAndTime(BuildContext context, DateTime date) =>
    '${DateFormat.yMMMd(_locale(context)).format(date)}, '
    '${DateFormat.jm(_locale(context)).format(date)}';

/// "Sat, Dec 6 – Sun, Dec 7", or one day.
String programDates(BuildContext context, RegistrationProgram program) {
  final start = program.startsOn;
  final end = program.endsOn;
  if (start == null) return '';
  if (end == null || end == start) return shortDay(context, start);
  return '${shortDay(context, start)} – ${shortDay(context, end)}';
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Days until the programme starts (negative once it has).
int? daysUntil(RegistrationProgram program) =>
    program.startsOn?.difference(_today()).inDays;

/// "In 3 days" / "Tomorrow" / "Happening now" / "Ended" — or null when
/// the programme has no dates.
String? programWhen(AppLocalizations t, RegistrationProgram program) {
  final days = daysUntil(program);
  if (days == null) return null;
  if (days >= 0) return t.regStartsInBadge(days);
  final end = program.endsOn ?? program.startsOn!;
  return end.isBefore(_today()) ? t.regEnded : t.regHappeningNow;
}

/// "Card ••• 4081" / "Mobile money ••• 0824".
String paymentMethodLabel(AppLocalizations t, RegistrationPayment payment) =>
    paymentChannelLabel(t, payment.channel, payment.last4);

/// The status as a badge: label and tone.
(String, JcfTone) statusBadge(
  AppLocalizations t,
  RegistrationSummary r, {
  bool past = false,
}) => switch (r.status) {
  RegistrationStatus.pending => (t.regStatusPending, JcfTone.orange),
  RegistrationStatus.cancelled => (t.regStatusCancelled, JcfTone.orange),
  RegistrationStatus.expired => (t.regStatusExpired, JcfTone.orange),
  RegistrationStatus.confirmed when past && r.attended => (
    t.regStatusAttended,
    JcfTone.green,
  ),
  RegistrationStatus.confirmed when past => (t.regStatusEnded, JcfTone.blue),
  RegistrationStatus.confirmed when r.receiptNumber.isNotEmpty => (
    t.regStatusConfirmedPaid,
    JcfTone.green,
  ),
  RegistrationStatus.confirmed => (t.regStatusConfirmed, JcfTone.green),
};

EdgeInsets registrationPagePadding(BuildContext context) {
  final gutter = homeGutter(context);
  return EdgeInsets.fromLTRB(gutter, 8, gutter, 32);
}

/// The light page frame: back button, title (and an optional line above
/// it), actions.
class RegistrationPage extends StatelessWidget {
  const RegistrationPage({
    super.key,
    required this.title,
    required this.body,
    this.eyebrow,
    this.actions = const [],
    this.background = JcfColors.sky25,
    this.bottom,
  });

  final String title;
  final String? eyebrow;
  final Widget body;
  final List<Widget> actions;
  final Color background;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: t.back,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/more'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (eyebrow != null)
                            Text(
                              eyebrow!,
                              style: JcfText.meta.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(
                            title,
                            style: eyebrow == null ? JcfText.h2 : JcfText.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
            Expanded(child: body),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// A label and a value on one line, the value at the end; wraps under a
/// narrow screen or large text.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
    this.onTap,
    this.valueKey,
  });

  final String label;
  final String value;
  final bool strong;
  final VoidCallback? onTap;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final valueStyle = strong
        ? JcfText.h3
        : JcfText.body.copyWith(
            fontWeight: FontWeight.w600,
            color: onTap == null ? JcfColors.ink900 : JcfColors.blue700,
          );
    final valueText = Text(
      value,
      key: valueKey,
      textAlign: TextAlign.end,
      style: valueStyle,
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(
            label,
            style: strong
                ? JcfText.h3
                : JcfText.small.copyWith(color: JcfColors.ink700),
          ),
          valueText,
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
          child: Align(alignment: AlignmentDirectional.centerStart, child: row),
        ),
      ),
    );
  }
}

/// The participant's round initials (canvas avatar gradients, by place).
class ParticipantAvatar extends StatelessWidget {
  const ParticipantAvatar({super.key, required this.participant});

  final RegistrationParticipant participant;

  static const _gradients = [
    [JcfColors.blue500, JcfColors.purple],
    [JcfColors.green, JcfColors.teal],
    [JcfColors.orange, JcfColors.rose],
    [JcfColors.purple, JcfColors.blue600],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _gradients[(participant.position - 1) % _gradients.length];
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Text(
          participant.initials,
          style: JcfText.meta.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}
