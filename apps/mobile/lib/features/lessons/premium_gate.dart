import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';

/// Premium-content gate (design/14): the card shown when someone opens a
/// students-only teaching they cannot open.
///
/// A guest is invited to sign in, and [onSignedIn] runs afterwards so the
/// caller can refetch the now-unlocked content. Someone already signed in
/// is not: they are a member without student access, signing in again
/// would change nothing, and being asked to would read as a broken app.
class PremiumGate extends ConsumerWidget {
  const PremiumGate({super.key, required this.onSignedIn});

  final VoidCallback onSignedIn;

  Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    await context.push('/login');
    if (context.mounted && ref.read(isLoggedInProvider)) {
      onSignedIn();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isLoggedInProvider);
    // Design 2.8: a card over the locked teaching.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(JcfSpacing.gutter),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: JcfColors.white,
              borderRadius: BorderRadius.circular(JcfRadii.xl),
              boxShadow: JcfShadows.s2,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: JcfIconButton(
                      icon: Icons.close_rounded,
                      flat: true,
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const Center(
                    child: JcfIconTile(icon: Icons.lock_rounded, size: 84),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.memberStudentContent.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: JcfText.eyebrow,
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    header: true,
                    child: Text(
                      signedIn
                          ? t.premiumStudentsOnlyTitle
                          : t.signInToContinue,
                      textAlign: TextAlign.center,
                      style: JcfText.h1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    signedIn ? t.premiumStudentsOnlyBody : t.premiumTeachingSub,
                    textAlign: TextAlign.center,
                    style: JcfText.body,
                  ),
                  const SizedBox(height: 22),
                  if (!signedIn) ...[
                    JcfButton(
                      label: t.signIn,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () => _signIn(context, ref),
                    ),
                    const SizedBox(height: 10),
                  ],
                  JcfButton(
                    label: t.returnToPublicTeachings,
                    variant: JcfButtonVariant.outline,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
