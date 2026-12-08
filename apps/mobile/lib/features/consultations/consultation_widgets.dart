import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../sessions/session_widgets.dart';
import 'consultation_models.dart';

export '../sessions/session_widgets.dart'
    show SessionScaffold, SessionMessage, SessionDateTile, localeOf;

/// Shared pieces of the consultation screens (design 11).

/// "Tue · 10:30 AM".
String consultDayTime(String locale, DateTime when) =>
    '${DateFormat.E(locale).format(when)} · ${DateFormat.jm(locale).format(when)}';

/// "Tue 15 Dec · 10:30 AM".
String consultShortWhen(String locale, DateTime when) =>
    '${DateFormat.MMMEd(locale).format(when)} · ${DateFormat.jm(locale).format(when)}';

/// "10:30 – 11:00 AM" (or "10:30 AM – 11:00 AM", as the locale writes it).
String consultRange(String locale, DateTime start, DateTime end) =>
    '${DateFormat.jm(locale).format(start)} – ${DateFormat.jm(locale).format(end)}';

/// "Onsite · Accra Centre" or "Remote · video call".
String consultModeLine(AppLocalizations t, Consultation c) => c.remote
    ? t.consultRemoteLine
    : t.consultOnsiteLine(c.centre?.name ?? t.consultInPerson);

String consultTopicLabel(AppLocalizations t, String topic) => switch (topic) {
  'practice' => t.consultTopicPractice,
  'personal' => t.consultTopicPersonal,
  'health' => t.consultTopicHealth,
  'path' => t.consultTopicPath,
  _ => t.consultTopicOther,
};

String consultReasonLabel(AppLocalizations t, String reason) =>
    switch (reason) {
      'cant_make' => t.consultReasonCantMake,
      'not_needed' => t.consultReasonNotNeeded,
      _ => t.consultReasonOther,
    };

/// The status badge's words and tone.
(String, JcfTone) consultStatusBadge(AppLocalizations t, Consultation c) =>
    switch (c.state) {
      ConsultationState.waiting => (t.consultStatusWaiting, JcfTone.blue),
      ConsultationState.answerNeeded => (t.consultStatusAnswer, JcfTone.orange),
      ConsultationState.confirmed => (t.consultStatusConfirmed, JcfTone.green),
      ConsultationState.changeRequested => (
        t.consultStatusChange,
        JcfTone.orange,
      ),
      ConsultationState.completed => (t.consultStatusCompleted, JcfTone.green),
      ConsultationState.cancelled => (
        c.cancelReason == 'released'
            ? t.consultStatusReleased
            : c.cancelledBy == 'member'
            ? t.consultStatusCancelledByYou
            : t.consultStatusCancelled,
        JcfTone.dark,
      ),
    };

/// "In 12 days", "Tomorrow", "Today" — counted in calendar days.
String consultInDays(AppLocalizations t, DateTime when, DateTime now) {
  final a = DateTime(now.year, now.month, now.day);
  final b = DateTime(when.year, when.month, when.day);
  final days = b.difference(a).inHours ~/ 24;
  return t.consultInDays(days < 0 ? 0 : days);
}

/// A guest's page: why, and Sign in (D-21, D-32).
class ConsultSignInFirst extends StatelessWidget {
  const ConsultSignInFirst({
    super.key,
    required this.title,
    required this.message,
    required this.body,
  });

  final String title;
  final String message;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SessionScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SessionMessage(
            icon: Icons.lock_outline_rounded,
            title: message,
            body: body,
            actionLabel: t.signIn,
            onAction: () => context.push('/login'),
          ),
        ],
      ),
    );
  }
}

/// One consultation in a list (11.9, 11.11): date tile, day and time,
/// how and where, and the status.
class ConsultationRow extends StatelessWidget {
  const ConsultationRow({
    super.key,
    required this.consultation,
    required this.now,
  });

  final Consultation consultation;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = localeOf(context);
    final c = consultation;
    final when = c.startsAt ?? c.date;
    final (status, tone) = consultStatusBadge(t, c);
    final hint = switch (c.state) {
      ConsultationState.answerNeeded => t.consultNewTimeSuggested,
      _ when c.upcoming && c.startsAt != null => consultInDays(t, when, now),
      _ => '',
    };
    return JcfCard(
      key: ValueKey('consultation-${c.id}'),
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/consultations/${c.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionDateTile(when: when),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.startsAt == null
                      ? DateFormat.MMMEd(locale).format(when)
                      : consultDayTime(locale, when),
                  style: JcfText.title.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(consultModeLine(t, c), style: JcfText.meta),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    JcfBadge(label: status, tone: tone),
                    if (hint.isNotEmpty) Text(hint, style: JcfText.meta),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A step list (11.12, 12.9): done steps ticked, the current one ringed.
class StatusSteps extends StatelessWidget {
  const StatusSteps({super.key, required this.steps});

  /// (title, when, done, current)
  final List<(String, String, bool, bool)> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _Step(
            title: steps[i].$1,
            when: steps[i].$2,
            done: steps[i].$3,
            current: steps[i].$4,
            last: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.when,
    required this.done,
    required this.current,
    required this.last,
  });

  final String title;
  final String when;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? JcfColors.green : Colors.white,
        border: done
            ? null
            : Border.all(
                color: current ? JcfColors.orange : JcfColors.line,
                width: current ? 6 : 2,
              ),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
          : null,
    );
    return Semantics(
      container: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                dot,
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done ? JcfColors.green : JcfColors.line,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: JcfText.title.copyWith(
                        fontSize: 15,
                        fontWeight: current
                            ? FontWeight.w700
                            : done
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: done || current
                            ? JcfColors.ink900
                            : JcfColors.ink400,
                      ),
                    ),
                    if (when.isNotEmpty) Text(when, style: JcfText.meta),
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

/// A two-option choice row for wizards: a card with a radio look.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.body,
    this.icon,
  });

  final String title;
  final String? body;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: JcfCard(
        padding: const EdgeInsets.all(14),
        borderColor: selected ? JcfColors.blue600 : null,
        color: selected ? JcfColors.sky50 : JcfColors.white,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              JcfIconTile(icon: icon!, size: 40),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: JcfText.title.copyWith(fontSize: 16)),
                  if (body != null && body!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(body!, style: JcfText.small),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? JcfColors.blue600 : JcfColors.ink400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The step counter over a wizard: "Step 2 of 4" and a bar.
class WizardProgress extends StatelessWidget {
  const WizardProgress({super.key, required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: JcfText.eyebrow),
        const SizedBox(height: 6),
        JcfProgressBar(value: value, semanticsLabel: label),
      ],
    );
  }
}

/// The bottom bar holding a wizard's main button.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(
          color: JcfColors.white,
          border: Border(top: BorderSide(color: JcfColors.line)),
        ),
        // A button fills the height it is given; keep the bar its own size.
        child: Column(mainAxisSize: MainAxisSize.min, children: [child]),
      ),
    );
  }
}
