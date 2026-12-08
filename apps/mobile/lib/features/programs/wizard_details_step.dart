import 'package:flutter/material.dart' hide FormField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';
import 'wizard_widgets.dart';

/// Step 1 (7.8): the booker, from their record, and the programme's own
/// questions (staff write them in JCFAdmin), prefilled where the record
/// or an earlier registration has the answer.
class WizardDetailsStep extends ConsumerWidget {
  const WizardDetailsStep({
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
    final booker = state.participants.firstOrNull;
    final showErrors = state.showErrors.contains(WizardStep.details);
    final questions = [
      for (final f in program.formSchema)
        if (f.name.isNotEmpty) f,
    ];

    String? errorFor(FormField f) {
      final server = state.serverFieldErrors[f.name];
      if (server != null) return server;
      if (!showErrors) return null;
      return questionError(f, state.answers[f.name]);
    }

    final subtitle = [
      if ((booker?.phone ?? '').isNotEmpty) maskedPhone(booker!.phone),
      t.wizFromRecord,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (booker != null)
          JcfCard(
            key: const ValueKey('wizard-booker-card'),
            flat: true,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                InitialsAvatar(name: booker.fullName, index: 0),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booker.fullName,
                        style: JcfText.title.copyWith(fontSize: 15),
                      ),
                      Text(subtitle, style: JcfText.meta),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (questions.isEmpty) ...[
          const SizedBox(height: 16),
          JcfNote(
            icon: Icons.check_circle_rounded,
            tone: JcfTone.green,
            child: Text(t.wizNoQuestions),
          ),
        ],
        for (final f in questions) ...[
          const SizedBox(height: 16),
          QuestionField(
            field: f,
            value: state.answers[f.name],
            errorCode: errorFor(f),
            onChanged: (v) => controller.setAnswer(f.name, v),
          ),
        ],
      ],
    );
  }
}
