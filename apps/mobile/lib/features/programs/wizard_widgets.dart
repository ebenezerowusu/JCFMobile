import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jcf_models/jcf_models.dart' as models;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'registration_wizard_models.dart';

/// Shared pieces of the registration wizard (7.8–7.16).

String stepTitle(AppLocalizations t, WizardStep step, {bool free = false}) =>
    switch (step) {
      WizardStep.details => t.wizStepDetails,
      WizardStep.people => t.wizStepPeople,
      WizardStep.stay => t.wizStepStay,
      WizardStep.review => free ? t.wizStepReviewFree : t.wizStepReview,
    };

String stepShort(AppLocalizations t, WizardStep step) => switch (step) {
  WizardStep.details => t.wizShortDetails,
  WizardStep.people => t.wizShortPeople,
  WizardStep.stay => t.wizShortStay,
  WizardStep.review => t.wizShortReview,
};

String ageGroupLabel(AppLocalizations t, String group) => switch (group) {
  'teen' => t.wizAgeTeen,
  'child' => t.wizAgeChild,
  _ => t.wizAgeAdult,
};

/// A validation code as words.
String questionErrorText(AppLocalizations t, String code) => switch (code) {
  'email' => t.wizErrorEmail,
  'phone' => t.wizErrorPhone,
  'number' => t.wizErrorNumber,
  'choice' => t.wizErrorChoice,
  'invalid' => t.wizFixErrors,
  _ => t.wizErrorRequired,
};

/// The wizard's top: back, the programme, "Step 2 of 4 · Who's attending?"
/// and the four-part progress (announced as "Step 2 of 4: …").
class WizardHeader extends StatelessWidget {
  const WizardHeader({
    super.key,
    required this.programTitle,
    required this.steps,
    required this.current,
    required this.onBack,
    this.free = false,
  });

  final String programTitle;
  final List<WizardStep> steps;
  final WizardStep current;
  final VoidCallback onBack;
  final bool free;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final index = steps.indexOf(current);
    final title = stepTitle(t, current, free: free);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              JcfIconButton(
                key: const ValueKey('wizard-back'),
                icon: Icons.arrow_back_rounded,
                tooltip: t.back,
                onPressed: onBack,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  key: const ValueKey('wizard-step-header'),
                  header: true,
                  liveRegion: true,
                  label: t.wizStepSemantics(index + 1, steps.length, title),
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        programTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.meta.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${t.wizStepOf(index + 1, steps.length)} · $title',
                        style: JcfText.title,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: i <= index
                            ? JcfColors.blue600
                            : JcfColors.sky200,
                        borderRadius: BorderRadius.circular(JcfRadii.pill),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A heading inside a step.
class WizardSectionTitle extends StatelessWidget {
  const WizardSectionTitle(this.text, {super.key, this.eyebrow = false});

  final String text;
  final bool eyebrow;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        eyebrow ? text.toUpperCase() : text,
        style: eyebrow
            ? JcfText.meta.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: JcfColors.blue700,
              )
            : JcfText.h3,
      ),
    ),
  );
}

/// A checkbox row with the whole row as its 48-pixel target.
class WizardCheckRow extends StatelessWidget {
  const WizardCheckRow({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: value,
    label: label,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(JcfRadii.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Row(
          children: [
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
            const SizedBox(width: 4),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  label,
                  style: JcfText.small.copyWith(color: JcfColors.ink900),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// One programme question (7.8): text, textarea, number, email, phone,
/// yes/no or choice, with its error.
class QuestionField extends StatefulWidget {
  const QuestionField({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    this.errorCode,
  });

  final models.FormField field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final String? errorCode;

  @override
  State<QuestionField> createState() => _QuestionFieldState();
}

class _QuestionFieldState extends State<QuestionField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.value is String ? widget.value as String : '',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = widget.field;
    final label = f.required ? f.label : t.wizOptionalLabel(f.label);
    final error = widget.errorCode == null
        ? null
        : questionErrorText(t, widget.errorCode!);
    final key = ValueKey('question-${f.name}');

    if (f.type == 'yes_no' || f.type == 'choice') {
      final choices = f.type == 'yes_no'
          ? <(Object, String)>[(true, t.wizYes), (false, t.wizNo)]
          : [for (final o in f.options) (o as Object, o)];
      return Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (f.help.isNotEmpty) Text(f.help, style: JcfText.meta),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final (value, text) in choices)
                JcfChip(
                  key: ValueKey('question-${f.name}-$text'),
                  label: text,
                  selected: widget.value == value,
                  onTap: () => widget.onChanged(
                    widget.value == value && !f.required ? null : value,
                  ),
                ),
            ],
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: JcfText.small.copyWith(color: JcfColors.rose),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JcfTextField(
          key: key,
          label: label,
          hint: f.help.isEmpty ? null : f.help,
          controller: _text,
          errorText: error,
          maxLines: f.type == 'textarea' ? 4 : 1,
          keyboardType: switch (f.type) {
            'number' => const TextInputType.numberWithOptions(decimal: true),
            'email' => TextInputType.emailAddress,
            'phone' => TextInputType.phone,
            'textarea' => TextInputType.multiline,
            _ => TextInputType.text,
          },
          textInputAction: f.type == 'textarea'
              ? TextInputAction.newline
              : TextInputAction.next,
          autofillHints: switch (f.type) {
            'email' => const [AutofillHints.email],
            'phone' => const [AutofillHints.telephoneNumber],
            _ => null,
          },
          onChanged: (v) => widget.onChanged(v.trim().isEmpty ? null : v),
        ),
      ],
    );
  }
}

/// Keeps a phone number readable but private: "+233 ••• ••• 824".
String maskedPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'\s'), '');
  if (digits.length < 7) return phone;
  return '${digits.substring(0, 4)} ••• ••• ${digits.substring(digits.length - 3)}';
}

/// Haptic tick for a selection.
void selectionTick() => HapticFeedback.selectionClick();

/// Round initials for a participant, coloured by place (as the QR cards).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    required this.index,
    this.fallback = '',
  });

  final String name;
  final int index;

  /// Shown when there is no name yet (the person's number).
  final String fallback;

  static const _gradients = [
    [JcfColors.blue500, JcfColors.purple],
    [JcfColors.green, JcfColors.teal],
    [JcfColors.orange, JcfColors.rose],
    [JcfColors.purple, JcfColors.blue600],
  ];

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.isEmpty
        ? fallback
        : words.take(2).map((w) => w.characters.first.toUpperCase()).join();
    final named = words.isNotEmpty;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: named ? null : const Color(0xFFA9B6D3),
          gradient: named
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _gradients[index % _gradients.length],
                )
              : null,
        ),
        child: Text(
          initials,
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
