import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

/// Session expired (design 2.9) — shown when the refresh token can no
/// longer be renewed. Reassures that nothing was lost.
class SessionExpiredScreen extends ConsumerWidget {
  const SessionExpiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return AuthScaffold(
      showBack: false,
      body: [
        const SizedBox(height: 12),
        const AuthLogo(size: 96),
        const SizedBox(height: 24),
        const AuthBubble(
            icon: Icons.access_time_rounded, badgeIcon: Icons.lock_rounded),
        const SizedBox(height: 22),
        AuthTitle(title: t.sessionExpiredTitle, bodyText: t.sessionExpiredSub),
        const SizedBox(height: 16),
        JcfNote(
          tone: JcfTone.green,
          icon: Icons.verified_user_outlined,
          child: Text(t.sessionExpiredSafe),
        ),
      ],
      actions: [
        JcfButton(
          label: t.signInAgain,
          onPressed: () {
            // Land on Home, then open the sign-in flow above it so a
            // successful verify unwinds cleanly back to Home.
            context.go('/home');
            context.push('/login');
          },
        ),
        const SizedBox(height: 10),
        JcfButton(
          label: t.continueAsGuest,
          variant: JcfButtonVariant.outline,
          onPressed: () => context.go('/home'),
        ),
      ],
    );
  }
}
