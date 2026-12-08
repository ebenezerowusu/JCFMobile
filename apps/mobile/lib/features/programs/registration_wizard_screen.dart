import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../home/home_widgets.dart' show homeGutter;
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import 'program_widgets.dart';
import 'programs_repository.dart';
import 'registration_payment.dart';
import 'registration_widgets.dart';
import 'registration_wizard_controller.dart';
import 'registration_wizard_models.dart';
import 'wizard_cost_summary.dart';
import 'wizard_details_step.dart';
import 'wizard_people_step.dart';
import 'wizard_review_step.dart';
import 'wizard_stay_step.dart';
import 'wizard_widgets.dart';

/// `/programs/<slug>/register`, full screen above the tab bar.
String registrationWizardRoute(String slug) => '/programs/$slug/register';

/// The registration wizard (7.8–7.16): Details → People → Stay → Review,
/// one full-screen route whose step lives in [registrationWizardProvider],
/// so back and forward (and a rotation) keep every choice. Stay is left
/// out when the programme has no rooms. The last step creates the
/// registration and hands off to the checkout (7.17–7.21), or, when the
/// programme is free, to the confirmation (7.22).
class RegistrationWizardScreen extends ConsumerWidget {
  const RegistrationWizardScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final program = ref.watch(programDetailProvider(slug));
    return program.when(
      loading: () => const RegistrationPage(
        title: '',
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => RegistrationPage(
        title: '',
        body: ListView(
          padding: registrationPagePadding(context),
          children: [
            LearningPlaceholder(
              icon: Icons.wifi_off_rounded,
              title: t.progLoadError,
              body: t.learnErrorBody,
              actionLabel: t.learnRetryLoad,
              onAction: () => ref.invalidate(programDetailProvider(slug)),
            ),
          ],
        ),
      ),
      data: (p) => _Wizard(slug: slug, program: p),
    );
  }
}

class _Wizard extends ConsumerWidget {
  const _Wizard({required this.slug, required this.program});

  final String slug;
  final Program program;

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(programRoute(slug));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final provider = registrationWizardProvider(slug);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    if (!state.started) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.start(program, ref.read(authControllerProvider).value);
      });
    }

    ref.listen(provider.select((s) => s.doneReference), (_, reference) {
      if (reference == null) return;
      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(programDetailProvider(slug));
      context.go(registrationConfirmedRoute(reference));
    });
    ref.listen(provider.select((s) => s.payReference), (_, reference) {
      if (reference == null) return;
      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(programDetailProvider(slug));
      context.go(registrationPayRoute(reference));
    });

    final steps = controller.steps(program);
    final step = steps.contains(state.step) ? state.step : steps.first;
    final free = !program.requiresPayment;

    void back() {
      if (!controller.back()) _close(context);
    }

    final error = state.error?.step == step ? state.error : null;
    final gutter = homeGutter(context);

    final Widget body = switch (step) {
      WizardStep.details => WizardDetailsStep(slug: slug, program: program),
      WizardStep.people => WizardPeopleStep(slug: slug, program: program),
      WizardStep.stay => WizardStayStep(slug: slug, program: program),
      WizardStep.review => WizardReviewStep(slug: slug, program: program),
    };

    final String action;
    VoidCallback? onAction = controller.next;
    switch (step) {
      case WizardStep.details:
        action = t.wizContinue;
      case WizardStep.people:
        action = steps.contains(WizardStep.stay)
            ? t.wizChooseRooms
            : t.wizReviewButton;
      case WizardStep.stay:
        action = t.wizReviewButton;
      case WizardStep.review:
        action = free ? t.wizRegisterFree : t.wizContinueToPayment;
        onAction = controller.submit;
        if (error?.code == 'closed' || error?.code == 'not_open') {
          onAction = null;
        }
    }

    return PopScope(
      canPop: steps.indexOf(step) == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: Scaffold(
        backgroundColor: JcfColors.sky25,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              WizardHeader(
                programTitle: program.title,
                steps: steps,
                current: step,
                free: free,
                onBack: back,
              ),
              Expanded(
                child: ListView(
                  key: PageStorageKey('wizard-${step.name}'),
                  padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
                  children: [
                    if (error != null) ...[
                      _ErrorNote(error: error, program: program),
                      const SizedBox(height: 12),
                    ],
                    body,
                  ],
                ),
              ),
              WizardCostBar(
                slug: slug,
                program: program,
                actionLabel: action,
                busy: state.submitting,
                onAction: onAction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A refusal in words, on the step that can fix it.
String wizardErrorText(AppLocalizations t, WizardError error, Program p) =>
    switch (error.code) {
      'full' => t.regFullError,
      'rooms_sold_out' => t.regRoomsSoldOutError,
      'too_many_people' => t.regTooManyPeople(p.maxPeoplePerRegistration),
      'closed' => t.wizClosedError,
      'not_open' => t.wizNotOpenError,
      'consent_required' => t.wizConsentRequired,
      'invalid' => t.wizFixErrors,
      'invalid_options' => t.wizOptionsError,
      _ => t.wizGenericError,
    };

class _ErrorNote extends ConsumerWidget {
  const _ErrorNote({required this.error, required this.program});

  final WizardError error;
  final Program program;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final closed = error.code == 'closed' || error.code == 'not_open';
    return Semantics(
      liveRegion: true,
      child: Column(
        key: const ValueKey('wizard-error'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JcfNote(
            icon: Icons.error_outline_rounded,
            tone: JcfTone.rose,
            child: Text(wizardErrorText(t, error, program)),
          ),
          if (closed) ...[
            const SizedBox(height: 8),
            JcfButton(
              label: t.wizBackToProgramme,
              variant: JcfButtonVariant.outline,
              onPressed: () => context.go(programRoute(program.slug)),
            ),
          ],
        ],
      ),
    );
  }
}
