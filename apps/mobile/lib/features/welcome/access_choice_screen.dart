import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../onboarding/onboarding_pages.dart' show OnboardingAssets;
import 'welcome_controller.dart';
import 'welcome_state.dart';
import 'welcome_widgets.dart';

/// Access choice (design 1.8), at /access-choice.
///
/// The last step of the first run, after onboarding and the notification
/// question: sign in as a member or student, or explore as a guest.
/// Accounts come from JCF's own records, so there is nothing to create
/// here. Choosing guest grants nothing — every protected surface still
/// asks the server.
class AccessChoiceScreen extends ConsumerWidget {
  const AccessChoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(welcomeControllerProvider);

    return Scaffold(
      backgroundColor: warmWhite,
      // An entry point: no back button, and system Back leaves the app.
      body: SafeArea(
        // The width limit sits outside the scroll view: IntrinsicHeight
        // measures at the width it is given, so a limit inside it would be
        // measured at full width and drawn narrower — and overflow.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                // Scrolls only when it must: large text or a short phone.
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Image.asset(
                              OnboardingAssets.brandLogo,
                              width: 104,
                              height: 104,
                              semanticLabel: t.splashLogoLabel,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Semantics(
                            header: true,
                            child: Text(
                              t.accessChoiceTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: JcfTypography.displayFamily,
                                fontSize: 28,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: deepNavy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t.accessChoiceSubtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: supportingText,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (state.errorMessage == 'guest_failed') ...[
                            WelcomeErrorMessage(
                              message: t.accessChoiceGuestFailure,
                              onRetry: () => _continueAsGuest(context, ref),
                            ),
                            const SizedBox(height: 12),
                          ],
                          AccessChoiceCard(
                            icon: Icons.badge_outlined,
                            title: t.accessChoiceMemberTitle,
                            body: t.accessChoiceMemberBody,
                            emphasised: true,
                            enabled: !state.busy,
                            onTap: () => _signIn(context, ref),
                          ),
                          const SizedBox(height: 12),
                          AccessChoiceCard(
                            icon: Icons.explore_outlined,
                            title: t.accessChoiceGuestTitle,
                            body: t.accessChoiceGuestBody,
                            loading:
                                state.guestAction ==
                                WelcomeActionStatus.loading,
                            enabled: !state.busy,
                            onTap: () => _continueAsGuest(context, ref),
                          ),
                          const SizedBox(height: 16),
                          AccessChoiceCentreNote(
                            onFindCentre: () => context.push('/centres'),
                          ),
                          const Spacer(),
                          const SizedBox(height: 20),
                          WelcomeLegalAgreement(
                            onTerms: () => context.push('/legal/terms'),
                            onPrivacy: () => context.push('/legal/privacy'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(welcomeControllerProvider.notifier);
    if (!controller.beginAccountJourney()) return;
    // Push: abandoning sign-in comes back here. The notification question
    // was already answered before this screen, so a successful sign-in
    // unwinds back to us — and we move on to home.
    await context.push('/login');
    controller.finishAccountJourney();
    if (!context.mounted) return;
    if (ref.read(isLoggedInProvider)) context.go('/home');
  }

  Future<void> _continueAsGuest(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(welcomeControllerProvider.notifier)
        .continueAsGuest();
    if (!ok || !context.mounted) return;
    // Replace, so the first run cannot be walked back into.
    context.go('/home');
  }
}

/// One way in: a large, fully tappable card (design 1.8).
class AccessChoiceCard extends StatelessWidget {
  const AccessChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.emphasised = false,
    this.enabled = true,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  /// The member card: solid icon tile and a blue outline.
  final bool emphasised;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled && !loading,
      label: '$title. $body',
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: enabled && !loading ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: emphasised ? royalBlue : const Color(0xFFDCE6F7),
                width: emphasised ? 1.5 : 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x120B1B4D),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: emphasised ? royalBlue : const Color(0xFFE4EEFD),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: emphasised ? Colors.white : royalBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: JcfTypography.displayFamily,
                          fontSize: 17,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: deepNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: supportingText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: royalBlue,
                          ),
                        )
                      : const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF8A97B8),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Want to become a member? Membership starts at a centre."
class AccessChoiceCentreNote extends StatelessWidget {
  const AccessChoiceCentreNote({super.key, required this.onFindCentre});

  final VoidCallback onFindCentre;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE4EEFD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.place_outlined, size: 20, color: royalBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.accessChoiceBecomeMember,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: Color(0xFF1E2F66),
                  ),
                ),
                TextButton(
                  onPressed: onFindCentre,
                  style: TextButton.styleFrom(
                    foregroundColor: royalBlue,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 40),
                    alignment: AlignmentDirectional.centerStart,
                    textStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(t.accessChoiceFindCentre),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
