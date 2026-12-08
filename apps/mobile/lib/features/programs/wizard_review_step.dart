import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'program_widgets.dart';
import 'registration_widgets.dart' show formatMoney, fullDay;
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';
import 'wizard_widgets.dart';

/// Step 4 (7.16): everything on one page with an edit link per section,
/// the total, and the two agreements (D-225) before paying.
class WizardReviewStep extends ConsumerWidget {
  const WizardReviewStep({
    super.key,
    required this.slug,
    required this.program,
  });

  final String slug;
  final Program program;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(registrationWizardProvider(slug));
    final controller = ref.read(registrationWizardProvider(slug).notifier);
    final people = state.people;
    final hasStay = program.tiers.isNotEmpty;
    final tier = program.tiers.where((x) => x.id == state.tierId).firstOrNull;
    final optionLabels = {
      for (final o in program.costLineItems)
        if (o.isOptional) o.id: o.label,
    };
    final chosen = <String>{
      for (final p in people)
        for (final id in p.options)
          if (optionLabels[id] != null) optionLabels[id]!,
    };
    final ages = <String, int>{};
    for (final p in people) {
      final label = ageGroupLabel(t, p.ageGroup);
      ages[label] = (ages[label] ?? 0) + 1;
    }
    final quote = ref
        .watch(wizardQuoteProvider(QuoteRequest.of(slug, state)))
        .value;
    final showConsentError =
        state.showErrors.contains(WizardStep.review) &&
        (!state.agreedGuidelines || !state.agreedPolicy);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReviewCard(
          label: t.wizReviewProgramme,
          value: program.title,
          meta: programMeta(context, program),
        ),
        _ReviewCard(
          key: const ValueKey('review-details'),
          label: t.wizStepDetails,
          value: people.firstOrNull?.fullName ?? '',
          meta: t.wizAnswersCount(state.answers.length),
          onEdit: () => controller.goTo(WizardStep.details),
        ),
        _ReviewCard(
          key: const ValueKey('review-people'),
          label: t.wizShortPeople,
          value: people
              .map(
                (p) => p.hasName
                    ? p.fullName
                    : t.wizPersonN(people.indexOf(p) + 1),
              )
              .join(', '),
          meta: [
            for (final e in ages.entries) '${e.value} × ${e.key}',
          ].join(' · '),
          onEdit: () => controller.goTo(WizardStep.people),
        ),
        if (hasStay || optionLabels.isNotEmpty)
          _ReviewCard(
            key: const ValueKey('review-stay'),
            label: t.wizReviewStay,
            value: [
              if (hasStay) tier?.name ?? t.wizNoRoom,
              if (optionLabels.isNotEmpty)
                chosen.isEmpty ? t.wizNoOptions : chosen.join(', '),
            ].join(' · '),
            meta: tier == null
                ? ''
                : t.wizRoomsCount(tier.roomsNeeded(people.length)),
            onEdit: () =>
                controller.goTo(hasStay ? WizardStep.stay : WizardStep.people),
          ),
        if (quote != null)
          _ReviewCard(
            key: const ValueKey('review-total'),
            label: t.wizTotal,
            value: quote.total == 0
                ? t.progFree
                : formatMoney(context, quote.currency, quote.total),
            meta: quote.lines.map((l) => l.label).join(', '),
          ),
        const SizedBox(height: 4),
        JcfNote(icon: Icons.schedule_rounded, child: Text(t.wizHeldNote)),
        const SizedBox(height: 12),
        WizardCheckRow(
          key: const ValueKey('review-agree-guidelines'),
          value: state.agreedGuidelines,
          label: t.wizAgreeGuidelines,
          onChanged: controller.agreeGuidelines,
        ),
        if (program.guidelinesText.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ProgramTextLink(
              key: const ValueKey('review-read-guidelines'),
              label: t.wizReadGuidelines,
              onTap: () => _showText(
                context,
                t.wizGuidelinesTitle,
                program.guidelinesText,
              ),
            ),
          ),
        WizardCheckRow(
          key: const ValueKey('review-agree-policy'),
          value: state.agreedPolicy,
          label: t.wizAgreePolicy,
          onChanged: controller.agreePolicy,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ProgramTextLink(
            key: const ValueKey('review-read-policy'),
            label: t.wizReadPolicy,
            onTap: () => _showText(
              context,
              t.wizPolicyTitle,
              cancellationPolicy(context, program),
            ),
          ),
        ),
        if (showConsentError) ...[
          const SizedBox(height: 8),
          JcfNote(
            key: const ValueKey('review-consent-error'),
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(t.wizConsentRequired),
          ),
        ],
      ],
    );
  }

  void _showText(BuildContext context, String title, String body) =>
      showJcfSheet<void>(
        context: context,
        builder: (context) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(title, style: JcfText.h2)),
              const SizedBox(height: 12),
              Text(body, style: JcfText.body),
              const SizedBox(height: 16),
              JcfButton(
                label: AppLocalizations.of(context)!.wizDone,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
}

/// The programme's policy, or the standard wording (D-209, D-12).
String cancellationPolicy(BuildContext context, Program program) {
  final t = AppLocalizations.of(context)!;
  if (program.cancellationPolicyText.isNotEmpty) {
    return program.cancellationPolicyText;
  }
  final until = program.freeCancellationUntil;
  return until == null
      ? t.wizPolicyDefault
      : t.wizPolicyDefaultUntil(fullDay(context, until));
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    super.key,
    required this.label,
    required this.value,
    this.meta = '',
    this.onEdit,
  });

  final String label;
  final String value;
  final String meta;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: JcfCard(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: JcfText.meta),
                  Text(
                    value,
                    style: JcfText.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: JcfColors.ink900,
                    ),
                  ),
                  if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                ],
              ),
            ),
            if (onEdit != null)
              Semantics(
                button: true,
                label: t.wizEditSection(label),
                excludeSemantics: true,
                child: ProgramTextLink(label: t.wizEdit, onTap: onEdit),
              ),
          ],
        ),
      ),
    );
  }
}
