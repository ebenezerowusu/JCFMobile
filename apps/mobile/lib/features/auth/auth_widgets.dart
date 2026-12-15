import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../notifications/notification_primer_prefs.dart';
import '../welcome/welcome_prefs.dart';
import 'auth_repository.dart';

/// The app's own words for a failed sign-in step: the server's messages
/// are English only.
String authFailureText(BuildContext context, AuthFailureKind kind) {
  final t = AppLocalizations.of(context)!;
  return switch (kind) {
    AuthFailureKind.invalidEmail => t.emailInvalidHint,
    AuthFailureKind.invalidName => t.authNameTooShort,
    AuthFailureKind.tooSoon => t.authTooSoon,
    AuthFailureKind.incorrectCode => t.authIncorrectCode,
    AuthFailureKind.codeExpired => t.authCodeExpired,
    AuthFailureKind.network => t.authNetworkError,
    AuthFailureKind.generic => t.genericError,
  };
}

/// Shared pieces for the sign-in screens (design section 2), built on the
/// Design Foundations components.

const _logoAsset = 'assets/images/splash/splash_brand_logo.png';

/// The layout every sign-in screen shares: a back button (and optionally a
/// small centred logo), content that scrolls, and actions pinned to the
/// bottom so the decision is always in reach at any text size.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.body,
    this.actions = const [],
    this.showBack = true,
    this.smallLogo = false,
    this.centered = true,
  });

  /// The scrolling content.
  final List<Widget> body;
  final List<Widget> actions;
  final bool showBack;

  /// A 56-pixel logo centred in the top bar (designs 2.2, 2.3).
  final bool smallLogo;

  /// Centre the content column; false for the left-aligned entry screens.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: JcfColors.sky25,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // A readable measure on a tablet; outside the scroll view so it
            // is measured at the width it is drawn at.
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: SizedBox(
                    height: JcfSpacing.minTap,
                    child: Row(
                      children: [
                        if (showBack)
                          JcfIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            onPressed: () => Navigator.of(context).maybePop(),
                          )
                        else
                          const SizedBox(width: JcfSpacing.minTap),
                        Expanded(
                          child: smallLogo
                              ? Image.asset(_logoAsset,
                                  height: 48, semanticLabel: t.splashLogoLabel)
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(width: JcfSpacing.minTap),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                        JcfSpacing.gutter, 8, JcfSpacing.gutter, 16),
                    child: Column(
                      crossAxisAlignment: centered
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.stretch,
                      children: body,
                    ),
                  ),
                ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        JcfSpacing.gutter, 8, JcfSpacing.gutter, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: actions,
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

/// The large JCF mark (design 2.1).
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.size = 150});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        _logoAsset,
        width: size,
        height: size,
        semanticLabel: AppLocalizations.of(context)!.splashLogoLabel,
      );
}

/// A soft illustration bubble with an icon and an optional small badge in
/// the corner (designs 2.4, 2.6, 2.7, 2.9).
class AuthBubble extends StatelessWidget {
  const AuthBubble({
    super.key,
    required this.icon,
    this.badgeIcon,
    this.badgeColor = JcfColors.blue600,
    this.size = 140,
  });

  final IconData icon;
  final IconData? badgeIcon;
  final Color badgeColor;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  gradient: const RadialGradient(
                    center: Alignment(-0.3, -0.4),
                    radius: 0.95,
                    colors: [Colors.white, Color(0xFFD9E8FF), JcfColors.sky200],
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x3D2E6BF0),
                        blurRadius: 50,
                        offset: Offset(0, 20)),
                  ],
                ),
                child: Icon(icon, size: size * 0.42, color: JcfColors.blue600),
              ),
              if (badgeIcon != null)
                PositionedDirectional(
                  end: 2,
                  bottom: 2,
                  child: Container(
                    width: size * 0.32,
                    height: size * 0.32,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Icon(badgeIcon,
                        size: size * 0.15, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      );
}

/// A centred heading block: optional badge, title, body.
class AuthTitle extends StatelessWidget {
  const AuthTitle({
    super.key,
    required this.title,
    this.body,
    this.bodyText,
    this.badge,
    this.display = false,
  });

  final String title;

  /// Body as rich content (e.g. with a bold destination)...
  final InlineSpan? body;

  /// ...or as plain text.
  final String? bodyText;
  final Widget? badge;

  /// The larger display size (design 2.1).
  final bool display;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (badge != null) ...[badge!, const SizedBox(height: 12)],
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: display ? JcfText.display : JcfText.h1,
            ),
          ),
          if (body != null || bodyText != null) ...[
            const SizedBox(height: 10),
            Text.rich(
              body ?? TextSpan(text: bodyText),
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
          ],
        ],
      );
}

/// A bold span for names and destinations inside body copy.
TextSpan authEmphasis(String text) => TextSpan(
      text: text,
      style: const TextStyle(
          fontWeight: FontWeight.w700, color: JcfColors.ink900),
    );

/// "Continue as Guest" from anywhere in the sign-in flow: records the
/// choice, then asks about notifications only if that is still open.
Future<void> continueAsGuestFromAuth(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(welcomePrefsProvider).chooseGuest();
  } catch (_) {
    // Guest grants nothing; failing to remember it only means the access
    // choice may be asked again next launch.
  }
  final ask = await ref.read(notificationPrimerPrefsProvider).shouldShow();
  if (!context.mounted) return;
  context.go(ask ? '/notification-permission' : '/home');
}

// --- Legacy names, now thin wrappers over the shared components ---------

/// Primary action.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => JcfButton(
        label: label,
        onPressed: onPressed,
        loading: busy,
        icon: icon,
      );
}

/// Secondary outlined action.
class AuthOutlinedButton extends StatelessWidget {
  const AuthOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => JcfButton(
        label: label,
        onPressed: onPressed,
        loading: busy,
        icon: icon,
        variant: JcfButtonVariant.outline,
      );
}

/// Quiet text action.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.underline = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool underline;

  @override
  Widget build(BuildContext context) => JcfButton(
        label: label,
        onPressed: onPressed,
        variant: JcfButtonVariant.ghost,
      );
}
