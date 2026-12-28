import 'package:flutter/material.dart' hide FormField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'registration_widgets.dart' show formatMoney;
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';
import 'wizard_widgets.dart';

/// Step 2 (7.9–7.12): just me, or me and others; the group with each
/// person's details (7.10, 7.11); and the add-ons each person chooses
/// (7.12, D-204).
class WizardPeopleStep extends ConsumerWidget {
  const WizardPeopleStep({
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
    final booker = state.participants.firstOrNull;
    final max = program.maxPeoplePerRegistration;
    final showErrors = state.showErrors.contains(WizardStep.people);
    final issues = controller.issues(WizardStep.people);
    final options = [
      for (final item in program.costLineItems)
        if (item.isOptional) item,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChoiceCard(
          key: const ValueKey('wizard-just-me'),
          title: t.wizJustMe,
          subtitle: booker?.fullName ?? '',
          selected: !state.withOthers,
          onTap: () => controller.setWithOthers(false),
        ),
        const SizedBox(height: 10),
        _ChoiceCard(
          key: const ValueKey('wizard-with-others'),
          title: t.wizMeAndOthers,
          subtitle: t.wizMeAndOthersHint,
          selected: state.withOthers,
          onTap: () {
            controller.setWithOthers(true);
            if (state.participants.length < 2 && max > 1) {
              _editPerson(context, ref, null);
            }
          },
        ),
        const SizedBox(height: 12),
        Text(
          [
            if (program.placesLeft != null)
              t.wizPlacesLeft(program.placesLeft!),
            t.wizHeldNote,
          ].join(' '),
          style: JcfText.small,
        ),
        if (state.withOthers) ...[
          WizardSectionTitle(t.wizPeopleCount(people.length)),
          Text(t.wizGroupIntro, style: JcfText.small),
          const SizedBox(height: 10),
          for (var i = 0; i < people.length; i++) ...[
            _PersonRow(
              person: people[i],
              index: i,
              optionLabels: {for (final o in options) o.id: o.label},
              needsDetails:
                  !people[i].hasName ||
                  state.serverParticipantErrors[i]?.isNotEmpty == true,
              onEdit: () => _editPerson(context, ref, people[i]),
              onRemove: i == 0
                  ? null
                  : () => controller.removeParticipant(people[i].key),
            ),
            const SizedBox(height: 8),
          ],
          JcfButton(
            key: const ValueKey('wizard-add-person'),
            label: t.wizAddPerson,
            icon: Icons.person_add_alt_1_rounded,
            variant: JcfButtonVariant.outline,
            onPressed: people.length < max
                ? () => _editPerson(context, ref, null)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            t.wizMaxPeople(max),
            key: const ValueKey('wizard-max-people'),
            style: JcfText.meta,
          ),
          const SizedBox(height: 4),
          Text(t.wizSamePrice, style: JcfText.meta),
        ],
        if (showErrors && issues.contains('names')) ...[
          const SizedBox(height: 12),
          JcfNote(
            key: const ValueKey('wizard-people-error'),
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(t.wizMissingNames),
          ),
        ],
        if (showErrors &&
            (issues.contains('email') || issues.contains('answers'))) ...[
          const SizedBox(height: 12),
          JcfNote(
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(t.wizFixErrors),
          ),
        ],
        if (program.whatsIncluded.isNotEmpty || options.isNotEmpty) ...[
          WizardSectionTitle(t.wizOptionsTitle),
          if (program.whatsIncluded.isNotEmpty) ...[
            WizardSectionTitle(t.wizIncludedForEveryone, eyebrow: true),
            JcfCard(
              flat: true,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(
                children: [
                  for (final item in program.whatsIncluded)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: JcfColors.green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(item, style: JcfText.small)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (options.isNotEmpty) ...[
            WizardSectionTitle(t.wizOptionsHint, eyebrow: true),
            for (final option in options) ...[
              _OptionCard(
                program: program,
                option: option,
                people: people,
                onToggle: (person) =>
                    controller.toggleOption(person.key, option.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ],
    );
  }

  Future<void> _editPerson(
    BuildContext context,
    WidgetRef ref,
    WizardParticipant? person,
  ) async {
    final controller = ref.read(registrationWizardProvider(slug).notifier);
    final state = ref.read(registrationWizardProvider(slug));
    final index = person == null
        ? state.participants.length
        : state.participants.indexWhere((p) => p.key == person.key);
    final saved = await showJcfSheet<WizardParticipant>(
      context: context,
      builder: (_) => ParticipantSheet(
        program: program,
        person: person ?? WizardParticipant(key: controller.nextParticipantKey),
        number: index + 1,
        isBooker: person?.key == 0,
        serverErrors: state.serverParticipantErrors[index] ?? const {},
      ),
    );
    if (saved != null) controller.saveParticipant(saved);
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: selected,
    label: '$title. $subtitle',
    excludeSemantics: true,
    child: JcfCard(
      flat: !selected,
      borderColor: selected ? JcfColors.blue600 : null,
      color: selected ? JcfColors.sky25 : JcfColors.white,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? JcfColors.blue600 : JcfColors.ink400,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: JcfText.title.copyWith(fontSize: 15)),
                if (subtitle.isNotEmpty) Text(subtitle, style: JcfText.meta),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.index,
    required this.optionLabels,
    required this.needsDetails,
    required this.onEdit,
    required this.onRemove,
  });

  final WizardParticipant person;
  final int index;
  final Map<String, String> optionLabels;
  final bool needsDetails;
  final VoidCallback onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final name = person.hasName ? person.fullName : t.wizPersonN(index + 1);
    final meta = [
      if (index == 0)
        t.wizYou
      else if (person.relationship.isNotEmpty)
        person.relationship,
      ageGroupLabel(t, person.ageGroup),
      for (final id in person.options)
        if (optionLabels[id] != null) optionLabels[id]!,
    ].join(' · ');
    final (badge, tone) = needsDetails
        ? (t.wizNeedsDetails, JcfTone.orange)
        : (t.wizComplete, JcfTone.green);
    return JcfCard(
      key: ValueKey('wizard-person-$index'),
      flat: true,
      borderColor: needsDetails ? const Color(0xFFF3C58F) : null,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
      child: Row(
        children: [
          InitialsAvatar(
            name: person.fullName,
            index: index,
            fallback: '${index + 1}',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              button: true,
              label: '$name. $meta. $badge',
              excludeSemantics: true,
              onTap: onEdit,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onEdit,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: JcfText.title.copyWith(fontSize: 15)),
                    Text(meta, style: JcfText.meta),
                    const SizedBox(height: 4),
                    JcfBadge(label: badge, tone: tone),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('wizard-edit-person-$index'),
            tooltip: t.wizEditPerson(name),
            icon: const Icon(Icons.edit_rounded, color: JcfColors.blue700),
            onPressed: onEdit,
          ),
          if (onRemove != null)
            IconButton(
              key: ValueKey('wizard-remove-person-$index'),
              tooltip: t.wizRemovePerson(name),
              icon: const Icon(Icons.close_rounded, color: JcfColors.ink500),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.program,
    required this.option,
    required this.people,
    required this.onToggle,
  });

  final Program program;
  final CostLineItem option;
  final List<WizardParticipant> people;
  final ValueChanged<WizardParticipant> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final money = formatMoney(context, program.currency, option.amount);
    final price = option.perPerson
        ? t.wizPerPersonPrice(money)
        : t.wizFlatPrice(money);
    final chosen = people.any((p) => p.options.contains(option.id));
    return JcfCard(
      key: ValueKey('wizard-option-${option.id}'),
      flat: !chosen,
      borderColor: chosen ? JcfColors.blue600 : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(option.label, style: JcfText.title.copyWith(fontSize: 15)),
              Text(
                price,
                style: JcfText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: JcfColors.ink900,
                ),
              ),
            ],
          ),
          if (option.description.isNotEmpty)
            Text(option.description, style: JcfText.meta),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < people.length; i++)
                Semantics(
                  label: t.wizOptionFor(
                    option.label,
                    people[i].hasName
                        ? people[i].fullName
                        : t.wizPersonN(i + 1),
                  ),
                  checked: people[i].options.contains(option.id),
                  excludeSemantics: true,
                  child: JcfChip(
                    key: ValueKey('wizard-option-${option.id}-person-$i'),
                    label: people[i].hasName
                        ? people[i].fullName.split(' ').first
                        : t.wizPersonN(i + 1),
                    icon: people[i].options.contains(option.id)
                        ? Icons.check_rounded
                        : Icons.add_rounded,
                    selected: people[i].options.contains(option.id),
                    onTap: () => onToggle(people[i]),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add or edit a person (7.11): name, age group, relationship, optional
/// phone and email (D-199), and the per-person questions — the booker's
/// answers by default.
class ParticipantSheet extends StatefulWidget {
  const ParticipantSheet({
    super.key,
    required this.program,
    required this.person,
    required this.number,
    this.isBooker = false,
    this.serverErrors = const {},
  });

  final Program program;
  final WizardParticipant person;
  final int number;
  final bool isBooker;
  final Map<String, String> serverErrors;

  @override
  State<ParticipantSheet> createState() => _ParticipantSheetState();
}

class _ParticipantSheetState extends State<ParticipantSheet> {
  late final _name = TextEditingController(text: widget.person.fullName);
  late final _relationship = TextEditingController(
    text: widget.person.relationship == 'self'
        ? ''
        : widget.person.relationship,
  );
  late final _phone = TextEditingController(text: widget.person.phone);
  late final _email = TextEditingController(text: widget.person.email);
  late String _age = widget.person.ageGroup;
  late bool _same = widget.person.sameAnswersAsMe;
  late final Map<String, Object> _answers = {...widget.person.answers};
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _relationship.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  List<FormField> get _questions =>
      widget.isBooker ? const [] : questionsOf(widget.program, perPerson: true);

  void _save() {
    final nameOk = _name.text.trim().isNotEmpty;
    final emailOk = emailError(_email.text) == null;
    final answersOk =
        _same ||
        _questions.every((f) => questionError(f, _answers[f.name]) == null);
    if (!nameOk || !emailOk || !answersOk) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(
      widget.person.copyWith(
        fullName: _name.text.trim(),
        ageGroup: _age,
        relationship: widget.isBooker ? 'self' : _relationship.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        sameAnswersAsMe: _same,
        answers: _answers,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final server = widget.serverErrors;
    final nameError =
        (_tried && _name.text.trim().isEmpty) || server['full_name'] != null
        ? t.wizEnterName
        : null;
    final emailCode = _tried ? emailError(_email.text) : null;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.person.hasName ? widget.person.fullName : t.wizSheetAdd,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                widget.person.hasName
                    ? widget.person.fullName
                    : t.wizPersonN(widget.number),
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 14),
            JcfTextField(
              key: const ValueKey('participant-name'),
              label: t.wizFullName,
              controller: _name,
              errorText: nameError,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: 14),
            Text(
              t.wizAgeGroup,
              style: JcfText.small.copyWith(
                color: JcfColors.ink900,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            JcfSegmented<String>(
              key: const ValueKey('participant-age'),
              segments: [
                for (final g in ageGroups.reversed) (g, ageGroupLabel(t, g)),
              ],
              selected: _age,
              onChanged: (v) => setState(() => _age = v),
            ),
            if (!widget.isBooker) ...[
              const SizedBox(height: 14),
              JcfTextField(
                key: const ValueKey('participant-relationship'),
                label: t.wizRelationship,
                hint: t.wizRelationshipHint,
                controller: _relationship,
                textInputAction: TextInputAction.next,
              ),
            ],
            const SizedBox(height: 14),
            JcfTextField(
              key: const ValueKey('participant-phone'),
              label: t.wizPhoneOptional,
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            JcfTextField(
              key: const ValueKey('participant-email'),
              label: t.wizEmailOptional,
              controller: _email,
              errorText: emailCode == null
                  ? null
                  : questionErrorText(t, emailCode),
              keyboardType: TextInputType.emailAddress,
            ),
            if (_questions.isNotEmpty) ...[
              const SizedBox(height: 8),
              WizardCheckRow(
                key: const ValueKey('participant-same-answers'),
                value: _same,
                label: t.wizSameAnswers,
                onChanged: (v) => setState(() => _same = v),
              ),
              if (!_same)
                for (final f in _questions) ...[
                  const SizedBox(height: 12),
                  QuestionField(
                    field: f,
                    value: _answers[f.name],
                    errorCode:
                        server[f.name] ??
                        (_tried ? questionError(f, _answers[f.name]) : null),
                    onChanged: (v) => setState(() {
                      if (v == null) {
                        _answers.remove(f.name);
                      } else {
                        _answers[f.name] = v;
                      }
                    }),
                  ),
                ],
            ],
            const SizedBox(height: 18),
            JcfButton(
              key: const ValueKey('participant-save'),
              label: t.wizSavePerson,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
