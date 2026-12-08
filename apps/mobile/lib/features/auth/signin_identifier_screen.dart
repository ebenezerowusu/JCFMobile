import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_outcome_screens.dart';
import 'auth_widgets.dart';
import 'verify_code_screen.dart';

/// Dial codes offered by the picker: ISO country code and dial code, shown
/// as "GH +233" (design 2.2), so the list needs no translated names.
const dialCodes = [
  ('GH', '+233'),
  ('NG', '+234'),
  ('CI', '+225'),
  ('TG', '+228'),
  ('GB', '+44'),
  ('US', '+1'),
  ('DE', '+49'),
  ('FR', '+33'),
  ('ES', '+34'),
  ('PT', '+351'),
  ('NL', '+31'),
  ('IT', '+39'),
  ('IN', '+91'),
  ('ZA', '+27'),
];

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

/// Phone (design 2.2) and email (design 2.3) entry.
class SignInIdentifierScreen extends ConsumerStatefulWidget {
  const SignInIdentifierScreen({super.key, required this.isPhone});

  final bool isPhone;

  @override
  ConsumerState<SignInIdentifierScreen> createState() =>
      _SignInIdentifierScreenState();
}

class _SignInIdentifierScreenState
    extends ConsumerState<SignInIdentifierScreen> {
  final _field = TextEditingController();
  String _dialCode = '+233';
  String _country = 'GH';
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

  String get _digits => _field.text.replaceAll(RegExp(r'[^0-9]'), '');

  /// The button wakes up once the input is complete (design 2.3).
  bool get _complete => widget.isPhone
      ? _digits.length >= 7
      : _emailPattern.hasMatch(_field.text.trim());

  String get _identifier {
    final raw = _field.text.trim();
    if (!widget.isPhone) return raw;
    // Drop a leading trunk zero: 020 123 4567 -> +233201234567.
    final national = _digits.startsWith('0') ? _digits.substring(1) : _digits;
    return '$_dialCode$national';
  }

  Future<void> _sendCode() async {
    if (!_complete || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(authControllerProvider.notifier)
          .requestCode(_identifier);
      if (!mounted) return;
      final Widget next = switch (result.status) {
        // email_required: the server refused a phone number (email only).
        'not_found' || 'email_required' => RecordNotFoundScreen(
            // Shown back as the reader typed it.
            identifier: _field.text.trim()),
        'pending' => ApprovalPendingScreen(
            identifier: _identifier, isPhone: widget.isPhone),
        _ => VerifyCodeScreen(
            identifier: _identifier,
            isPhone: widget.isPhone,
            result: result,
          ),
      };
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => next));
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickDialCode() async {
    final picked = await showJcfSheet<(String, String)>(
      context: context,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.6),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (country, code) in dialCodes)
              JcfListRow(
                title: '$country $code',
                trailing: code == _dialCode
                    ? const Icon(Icons.check_rounded, color: JcfColors.blue600)
                    : null,
                onTap: () => Navigator.pop(sheetContext, (country, code)),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _country = picked.$1;
        _dialCode = picked.$2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isPhone = widget.isPhone;
    final typedBadEmail =
        !isPhone && _field.text.trim().isNotEmpty && !_complete;

    return AuthScaffold(
      smallLogo: true,
      centered: false,
      body: [
        const SizedBox(height: 24),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: JcfIconTile(
            icon: isPhone ? Icons.phone_rounded : Icons.mail_rounded,
            size: 56,
            solid: true,
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(isPhone ? t.signInWithPhone : t.signInWithEmail,
              style: JcfText.h1),
        ),
        const SizedBox(height: 10),
        Text(isPhone ? t.signInPhoneSub : t.signInEmailSub,
            style: JcfText.body),
        const SizedBox(height: 26),
        JcfTextField(
          label: isPhone ? t.phoneNumber : t.emailAddress,
          controller: _field,
          hint: isPhone ? '24 412 3824' : 'name@example.com',
          keyboardType:
              isPhone ? TextInputType.phone : TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _sendCode(),
          autofillHints: [
            isPhone
                ? AutofillHints.telephoneNumberNational
                : AutofillHints.email
          ],
          prefix: isPhone
              ? _DialCodeButton(
                  country: _country,
                  dialCode: _dialCode,
                  onTap: _pickDialCode,
                )
              : const Icon(Icons.mail_outline_rounded,
                  color: JcfColors.blue600),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: typedBadEmail,
          child: Text(
            isPhone ? t.phoneLocalFormatHint : t.emailInvalidHint,
            style: JcfText.meta.copyWith(
                color: typedBadEmail ? JcfColors.warnInk : JcfColors.ink400),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          JcfNote(
            tone: JcfTone.rose,
            icon: Icons.error_outline_rounded,
            child: Text(_error!),
          ),
        ],
      ],
      actions: [
        JcfButton(
          label: t.sendCode,
          loading: _busy,
          onPressed: _complete ? _sendCode : null,
        ),
        // Email only: no "use phone instead". The phone variant, kept for
        // when phone sign-in returns, offers the switch to email.
        if (isPhone) ...[
          const SizedBox(height: 6),
          JcfButton(
            label: t.useEmailInstead,
            variant: JcfButtonVariant.ghost,
            onPressed: () => context.pushReplacement('/login'),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline_rounded,
                size: 14, color: JcfColors.ink400),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                isPhone ? t.phonePrivacyNote : t.emailPrivacyNote,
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

/// "GH +233 ▾" inside the phone field, with a divider before the number.
class _DialCodeButton extends StatelessWidget {
  const _DialCodeButton({
    required this.country,
    required this.dialCode,
    required this.onTap,
  });

  final String country;
  final String dialCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$country $dialCode',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(JcfRadii.md),
          child: Container(
            height: JcfSpacing.minTap,
            margin: const EdgeInsetsDirectional.only(start: 6, end: 10),
            padding: const EdgeInsetsDirectional.only(start: 8, end: 10),
            decoration: const BoxDecoration(
              border: BorderDirectional(
                  end: BorderSide(color: JcfColors.line)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$country $dialCode',
                    style: JcfText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900)),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: JcfColors.ink900),
              ],
            ),
          ),
        ),
      );
}
