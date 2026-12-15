import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'verify_code_screen.dart';

/// A plausible email address; the server has the final say.
final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

/// Email entry (design 2.3). Sign-in is by email (the JIVA API's
/// identity); "Create an account" opens sign-up.
class SignInIdentifierScreen extends ConsumerStatefulWidget {
  const SignInIdentifierScreen({super.key});

  @override
  ConsumerState<SignInIdentifierScreen> createState() =>
      _SignInIdentifierScreenState();
}

class _SignInIdentifierScreenState
    extends ConsumerState<SignInIdentifierScreen> {
  final _field = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _field.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// The button wakes up once the input is complete (design 2.3).
  bool get _complete => emailPattern.hasMatch(_field.text.trim());

  String get _email => _field.text.trim();

  Future<void> _sendCode() async {
    if (!_complete || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final challenge =
          await ref.read(authControllerProvider.notifier).requestCode(_email);
      if (!mounted) return;
      final signedIn = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
              builder: (_) => VerifyCodeScreen(challenge: challenge)));
      if (signedIn == true && mounted) _closeSignedIn();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = authFailureText(context, e.kind));
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openSignUp() async {
    final signedIn = await context.push<bool>('/signup');
    if (signedIn == true && mounted) _closeSignedIn();
  }

  /// Signed in from a later screen: close too, back to where sign-in began.
  void _closeSignedIn() {
    if (context.canPop()) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final typedBadEmail = _field.text.trim().isNotEmpty && !_complete;

    return AuthScaffold(
      smallLogo: true,
      centered: false,
      body: [
        const SizedBox(height: 24),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: JcfIconTile(icon: Icons.mail_rounded, size: 56, solid: true),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(t.signInWithEmail, style: JcfText.h1),
        ),
        const SizedBox(height: 10),
        Text(t.signInEmailSub, style: JcfText.body),
        const SizedBox(height: 26),
        JcfTextField(
          label: t.emailAddress,
          controller: _field,
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _sendCode(),
          autofillHints: const [AutofillHints.email],
          prefix: const Icon(Icons.mail_outline_rounded,
              color: JcfColors.blue600),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: typedBadEmail,
          child: Text(
            t.emailInvalidHint,
            style: JcfText.meta.copyWith(
                color: typedBadEmail ? JcfColors.warnInk : JcfColors.ink400),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          JcfNote(
            tone: JcfTone.rose,
            icon: Icons.error_outline_rounded,
            child: Semantics(liveRegion: true, child: Text(_error!)),
          ),
        ],
      ],
      actions: [
        JcfButton(
          key: const Key('signin-send-code'),
          label: t.sendCode,
          loading: _busy,
          onPressed: _complete ? _sendCode : null,
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.authNewHere, style: JcfText.small),
            TextButton(
              key: const Key('signin-create-account'),
              onPressed: _openSignUp,
              child: Text(t.authCreateAccount),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline_rounded,
                size: 14, color: JcfColors.ink400),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                t.emailPrivacyNote,
                textAlign: TextAlign.center,
                style: JcfText.meta,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
