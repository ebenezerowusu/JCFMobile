import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_models/jcf_models.dart';

import '../auth/auth_controller.dart';
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_wizard_models.dart';

/// The registration wizard's state (7.8–7.16), kept outside the widgets so
/// going back and forth, a rotation or the keyboard never loses a choice.
/// One per programme slug; it goes when the wizard closes.
class RegistrationWizardController extends Notifier<WizardState> {
  RegistrationWizardController(this.slug);

  final String slug;

  Program? get _program => ref.read(programDetailProvider(slug)).value;

  @override
  WizardState build() {
    final program = _program;
    if (program == null) return const WizardState();
    return initialState(program, ref.read(authControllerProvider).value);
  }

  /// Start from the reader's record (7.8, D-226): participant 1 is the
  /// booker; answers come from the server's prefill.
  static WizardState initialState(Program program, Member? member) {
    final prefill = program.prefill;
    String text(String key, String fallback) {
      final value = prefill[key];
      return value is String && value.isNotEmpty ? value : fallback;
    }

    final answers = <String, Object>{};
    final given = prefill['answers'];
    if (given is Map) {
      for (final field in program.formSchema) {
        final value = given[field.name];
        if (value == null) continue;
        if (field.type == 'yes_no') {
          final yes = value == true || '$value'.toLowerCase() == 'true';
          final no = value == false || '$value'.toLowerCase() == 'false';
          if (yes || no) answers[field.name] = yes;
        } else if ('$value'.trim().isNotEmpty) {
          answers[field.name] = '$value';
        }
      }
    }
    final booker = WizardParticipant(
      key: 0,
      fullName: text('full_name', member?.fullName ?? ''),
      phone: text('phone', member?.phone ?? ''),
      email: text('email', member?.email ?? ''),
      relationship: 'self',
    );
    final open = program.tiers.where((t) => t.hasRoomsFor(1)).toList();
    return WizardState(
      started: true,
      answers: answers,
      participants: [booker],
      tierId: program.tiers.length == 1 && open.length == 1
          ? open.first.id
          : null,
    );
  }

  /// When the programme arrived after the controller was first read.
  void start(Program program, Member? member) {
    if (state.started) return;
    state = initialState(program, member);
  }

  // --- steps ---------------------------------------------------------------

  List<WizardStep> steps([Program? program]) {
    final p = program ?? _program;
    return [
      WizardStep.details,
      WizardStep.people,
      if (p != null && p.tiers.isNotEmpty) WizardStep.stay,
      WizardStep.review,
    ];
  }

  /// What stops [step] from being finished: problem codes, empty when it
  /// is done.
  List<String> issues(WizardStep step) {
    final p = _program;
    if (p == null) return const [];
    switch (step) {
      case WizardStep.details:
        return [
          for (final f in p.formSchema)
            if (f.name.isNotEmpty &&
                questionError(f, state.answers[f.name]) != null)
              f.name,
        ];
      case WizardStep.people:
        final people = state.people;
        return [
          if (people.any((x) => !x.hasName)) 'names',
          if (people.length > p.maxPeoplePerRegistration) 'too_many',
          for (final x in people.skip(1))
            if (emailError(x.email) != null) 'email',
          for (final x in people.skip(1))
            if (!x.sameAnswersAsMe &&
                questionsOf(
                  p,
                  perPerson: true,
                ).any((f) => questionError(f, x.answers[f.name]) != null))
              'answers',
        ];
      case WizardStep.stay:
        if (p.tiers.isEmpty) return const [];
        final tier = p.tiers.where((t) => t.id == state.tierId).firstOrNull;
        if (tier == null) return const ['choose'];
        return tier.hasRoomsFor(state.people.length)
            ? const []
            : const ['rooms'];
      case WizardStep.review:
        return [if (!state.agreedGuidelines || !state.agreedPolicy) 'consent'];
    }
  }

  void goTo(WizardStep step) =>
      state = state.copyWith(step: step, error: null);

  /// Forward, when the step is done; otherwise its problems are shown.
  bool next() {
    final current = state.step;
    if (issues(current).isNotEmpty) {
      state = state.copyWith(showErrors: {...state.showErrors, current});
      return false;
    }
    final all = steps();
    final i = all.indexOf(current);
    if (i < all.length - 1) goTo(all[i + 1]);
    return true;
  }

  /// Back one step; false on the first (the wizard closes).
  bool back() {
    final all = steps();
    final i = all.indexOf(state.step);
    if (i <= 0) return false;
    goTo(all[i - 1]);
    return true;
  }

  // --- details -------------------------------------------------------------

  void setAnswer(String name, Object? value) {
    final answers = {...state.answers};
    if (value == null || (value is String && value.isEmpty)) {
      answers.remove(name);
    } else {
      answers[name] = value;
    }
    final server = {...state.serverFieldErrors}..remove(name);
    state = state.copyWith(answers: answers, serverFieldErrors: server);
  }

  // --- people --------------------------------------------------------------

  void setWithOthers(bool value) =>
      state = state.copyWith(withOthers: value, error: null);

  int get nextParticipantKey => state.participants.fold<int>(
    0,
    (top, p) => p.key >= top ? p.key + 1 : top,
  );

  /// Add or replace (by key) a participant.
  void saveParticipant(WizardParticipant person) {
    final list = [...state.participants];
    final i = list.indexWhere((p) => p.key == person.key);
    if (i >= 0) {
      list[i] = person;
    } else {
      list.add(person);
    }
    final index = list.indexWhere((p) => p.key == person.key);
    final server = {...state.serverParticipantErrors}..remove(index);
    state = state.copyWith(
      participants: list,
      withOthers: state.withOthers || list.length > 1,
      serverParticipantErrors: server,
    );
  }

  void removeParticipant(int key) {
    if (key == 0) return; // the booker stays
    state = state.copyWith(
      participants: [
        for (final p in state.participants)
          if (p.key != key) p,
      ],
    );
  }

  void toggleOption(int participantKey, int optionId) {
    state = state.copyWith(
      participants: [
        for (final p in state.participants)
          if (p.key == participantKey)
            p.copyWith(
              options: p.options.contains(optionId)
                  ? ({...p.options}..remove(optionId))
                  : {...p.options, optionId},
            )
          else
            p,
      ],
    );
  }

  // --- stay ----------------------------------------------------------------

  void selectTier(int id) => state = state.copyWith(tierId: id, error: null);

  /// Whether the reader waits for [tier] (this wizard's change, else the
  /// server's).
  bool onWaitlist(ProgramTier tier) =>
      state.waitlist[tier.id] ?? tier.onWaitlist;

  /// Join or leave; false when the server could not be reached.
  Future<bool> setWaitlist(ProgramTier tier, bool join) async {
    try {
      await ref
          .read(programsRepositoryProvider)
          .setWaitlist(slug, tier.id, join: join, people: state.people.length);
    } catch (_) {
      return false;
    }
    if (!ref.mounted) return true;
    state = state.copyWith(waitlist: {...state.waitlist, tier.id: join});
    return true;
  }

  // --- review --------------------------------------------------------------

  void agreeGuidelines(bool value) =>
      state = state.copyWith(agreedGuidelines: value);

  void agreePolicy(bool value) => state = state.copyWith(agreedPolicy: value);

  /// A participant's per-person answers as sent: the booker's from step 1,
  /// the others' own or the booker's ("same answers as me").
  Map<String, Object> answersFor(WizardParticipant person, Program program) {
    final names = {
      for (final f in questionsOf(program, perPerson: true)) f.name,
    };
    final booker = {
      for (final e in state.answers.entries)
        if (names.contains(e.key)) e.key: e.value,
    };
    if (person.key == 0 || person.sameAnswersAsMe) return booker;
    return {
      for (final e in person.answers.entries)
        if (names.contains(e.key)) e.key: e.value,
    };
  }

  Map<String, dynamic> payload(Program program) {
    final once = {
      for (final f in questionsOf(program, perPerson: false)) f.name,
    };
    return {
      'answers': {
        for (final e in state.answers.entries)
          if (once.contains(e.key)) e.key: e.value,
      },
      'participants': [
        for (final p in state.people) p.toJson(answersFor(p, program)),
      ],
      'accommodation_tier_id': ?state.tierId,
      'consent': {
        'guidelines': state.agreedGuidelines,
        'cancellation_policy': state.agreedPolicy,
      },
    };
  }

  /// The step that can fix a refusal [code].
  WizardStep stepFor(String code) {
    final hasStay = steps().contains(WizardStep.stay);
    return switch (code) {
      'full' || 'too_many_people' || 'invalid_options' => WizardStep.people,
      'rooms_sold_out' => hasStay ? WizardStep.stay : WizardStep.people,
      _ => WizardStep.review,
    };
  }

  /// Create the registration, then hand off to the checkout (7.17), or
  /// finish when free. A refusal returns to the step that can fix it.
  Future<void> submit() async {
    final program = _program;
    if (program == null || state.submitting) return;
    for (final step in steps(program)) {
      if (issues(step).isNotEmpty) {
        state = state.copyWith(
          step: step,
          showErrors: {...state.showErrors, step},
        );
        return;
      }
    }
    state = state.copyWith(submitting: true, error: null);
    final repo = ref.read(programsRepositoryProvider);
    try {
      final result = await repo.register(slug, payload(program));
      if (!ref.mounted) return;
      final reference = result.registration.reference;
      if (!result.requiresPayment || result.registration.isConfirmed) {
        state = state.copyWith(submitting: false, doneReference: reference);
        return;
      }
      state = state.copyWith(
        submitting: false,
        reference: reference,
        payReference: reference,
      );
    } on RegistrationInvalid catch (e) {
      if (!ref.mounted) return;
      final bookerAnswers =
          e.participants[0]?.keys.any(
            (k) => k != 'full_name' && k != 'age_group' && k != 'email',
          ) ??
          false;
      final step = e.fields.isNotEmpty || bookerAnswers
          ? WizardStep.details
          : WizardStep.people;
      state = state.copyWith(
        submitting: false,
        step: step,
        showErrors: {...state.showErrors, step},
        serverFieldErrors: {
          ...e.fields,
          if (e.participants[0] != null) ...e.participants[0]!,
        },
        serverParticipantErrors: e.participants,
        error: WizardError('invalid', step),
      );
    } on RegistrationRefused catch (e) {
      if (!ref.mounted) return;
      final step = stepFor(e.code);
      state = state.copyWith(
        submitting: false,
        step: step,
        error: WizardError(e.code, step, detail: e.detail),
      );
      // Places and rooms have moved: show what is left now.
      ref.invalidate(programDetailProvider(slug));
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        submitting: false,
        error: const WizardError('network', WizardStep.review),
      );
    }
  }
}

final registrationWizardProvider = NotifierProvider.autoDispose
    .family<RegistrationWizardController, WizardState, String>(
      RegistrationWizardController.new,
    );

/// How long the cost bar waits after a change before asking for a quote.
final quoteDebounceProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 350),
);

/// The live quote for the choices so far (7.15), debounced.
final wizardQuoteProvider = FutureProvider.autoDispose
    .family<Quote, QuoteRequest>((ref, request) async {
      var disposed = false;
      ref.onDispose(() => disposed = true);
      final wait = ref.read(quoteDebounceProvider);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
      if (disposed) throw StateError('superseded');
      return ref.read(programsRepositoryProvider).quote(request);
    }, retry: (_, _) => null);
