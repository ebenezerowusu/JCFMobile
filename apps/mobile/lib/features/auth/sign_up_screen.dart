import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'signin_identifier_screen.dart';
import 'verify_code_screen.dart';

/// Create an account: first and last name and an email; a 6-digit code
/// confirms the email and signs the person in (the JIVA API's sign-up).
///
/// If the email already has an account the server answers the same way
/// and emails that person instead, so nobody can learn who has one.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _given = TextEditingController();
  final _family = TextEditingController();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;
  Map<String, AuthFailureKind> _fields = const {};

  @override
  void initState() {
    super.initState();
    for (final c in [_given, _family, _email]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _given.dispose();
    _family.dispose();
    _email.dispose();
    super.dispose();
  }

  /// The server's own rule: names of at least 2 characters.
  static bool _nameOk(String s) => s.trim().length >= 2;

  bool get _complete =>
      _nameOk(_given.text) &&
      _nameOk(_family.text) &&
      emailPattern.hasMatch(_email.text.trim());

  Future<void> _create() async {
    if (!_complete || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _fields = const {};
    });
    try {
      final challenge = await ref.read(authControllerProvider.notifier).signUp(
            email: _email.text.trim(),
            givenName: _given.text.trim(),
            familyName: _family.text.trim(),
          );
      if (!mounted) return;
      final signedIn = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
              builder: (_) => VerifyCodeScreen(challenge: challenge)));
      if (signedIn == true && mounted) Navigator.of(context).maybePop(true);
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() {
          _fields = e.fields;
          _error = authFailureText(context, e.kind);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    String? fieldError(String field) =>
        _fields[field] == null ? null : authFailureText(context, _fields[field]!);

    return AuthScaffold(
      smallLogo: true,
      centered: false,
      body: [
        const SizedBox(height: 24),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: JcfIconTile(
              icon: Icons.person_add_alt_1_rounded, size: 56, solid: true),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(t.signUpTitle, style: JcfText.h1),
        ),
        const SizedBox(height: 10),
        Text(t.signUpSub, style: JcfText.body),
        const SizedBox(height: 26),
        JcfTextField(
          key: const Key('signup-given-name'),
          label: t.givenNameLabel,
          controller: _given,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          errorText: fieldError('given_name'),
        ),
        const SizedBox(height: 14),
        JcfTextField(
          key: const Key('signup-family-name'),
          label: t.familyNameLabel,
          controller: _family,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.familyName],
          errorText: fieldError('family_name'),
        ),
        const SizedBox(height: 14),
        JcfTextField(
          key: const Key('signup-email'),
          label: t.emailAddress,
          controller: _email,
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _create(),
          autofillHints: const [AutofillHints.email],
          prefix: const Icon(Icons.mail_outline_rounded,
              color: JcfColors.blue600),
          errorText: fieldError('email'),
        ),
        if (_error != null && _fields.isEmpty) ...[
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
          key: const Key('signup-create'),
          label: t.authCreateAccount,
          loading: _busy,
          onPressed: _complete ? _create : null,
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.authHaveAccount, style: JcfText.small),
            TextButton(
              key: const Key('signup-sign-in'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(t.authSignInInstead),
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
              child: Text(t.emailPrivacyNote,
                  textAlign: TextAlign.center, style: JcfText.meta),
            ),
          ],
        ),
      ],
    );
  }
}
