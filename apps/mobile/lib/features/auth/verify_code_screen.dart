import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../notifications/notification_primer_prefs.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'resend_help_screen.dart';

/// Verification code (design 2.4): six boxes driven by one field, so
/// typing, pasting and the platform's one-time-code autofill all work.
class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({
    super.key,
    required this.identifier,
    required this.isPhone,
    required this.result,
  });

  final String identifier;
  final bool isPhone;

  /// What request-code reported: where the code went, the cooldown, and
  /// the contact's other route.
  final RequestCodeResult result;

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  late RequestCodeResult _result = widget.result;
  Timer? _timer;
  int _secondsLeft = 0;
  bool _busy = false;
  bool _resent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown(_result.retryAfter);
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    setState(() => _secondsLeft = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0;
        if (_secondsLeft == 0) timer.cancel();
      });
    });
  }

  Future<void> _verify() async {
    if (_code.text.length < 6 || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verify(widget.identifier, _code.text);
      if (!mounted) return;
      if (ref.read(isLoggedInProvider)) {
        final askAboutNotifications =
            await ref.read(notificationPrimerPrefsProvider).shouldShow();
        if (!mounted) return;
        if (!askAboutNotifications) {
          // Post-first-run sign-in (e.g. the premium gate): unwind the auth
          // stack — this screen, then the /login email screen — so the
          // reader lands back where they started.
          final nav = Navigator.of(context);
          nav.pop();
          if (nav.canPop()) nav.pop();
        } else {
          context.go('/notification-permission');
        }
      } else {
        setState(() => _error = AppLocalizations.of(context)!.invalidCode);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openResendHelp() async {
    final fresh =
        await Navigator.of(context).push<RequestCodeResult>(MaterialPageRoute(
      builder: (_) => ResendHelpScreen(
        identifier: widget.identifier,
        isPhone: widget.isPhone,
        previous: _result,
      ),
    ));
    if (fresh != null && mounted) {
      _code.clear();
      setState(() {
        _result = fresh;
        _resent = true;
        _error = null;
      });
      _startCountdown(fresh.retryAfter);
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final destination = _result.maskedDestination ??
        (widget.isPhone ? t.phoneNumber : t.emailAddress);
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final sentByEmail = _result.channel == 'email' ||
        (_result.channel == null && !widget.isPhone);

    return AuthScaffold(
      body: [
        const SizedBox(height: 16),
        AuthBubble(
            icon: sentByEmail ? Icons.mark_email_unread_rounded : Icons.sms_rounded),
        const SizedBox(height: 22),
        AuthTitle(
          title: t.enterVerificationCode,
          body: _sentTo(t.codeSentToMasked(destination), destination),
        ),
        const SizedBox(height: 26),
        _CodeBoxes(controller: _code, focusNode: _focus, onComplete: _verify),
        const SizedBox(height: 10),
        Text(t.codeExpiryHint,
            textAlign: TextAlign.center, style: JcfText.meta),
        if (_resent) ...[
          const SizedBox(height: 16),
          JcfNote(
            tone: JcfTone.green,
            icon: Icons.check_circle_outline_rounded,
            child: Semantics(
              liveRegion: true,
              child: Text(t.newCodeOnItsWay(destination)),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          JcfNote(
            tone: JcfTone.rose,
            icon: Icons.error_outline_rounded,
            child: Semantics(liveRegion: true, child: Text(_error!)),
          ),
        ],
      ],
      actions: [
        JcfButton(
          label: t.verifyAndContinue,
          loading: _busy,
          onPressed: _code.text.length == 6 ? _verify : null,
        ),
        const SizedBox(height: 8),
        if (_secondsLeft > 0)
          SizedBox(
            height: 44,
            child: Center(
              child: Text.rich(
                _sentTo(t.resendCodeIn('$mm:$ss'), '$mm:$ss'),
                textAlign: TextAlign.center,
                style: JcfText.body,
              ),
            ),
          )
        else
          JcfButton(
            label: t.didntReceiveCode,
            variant: JcfButtonVariant.ghost,
            onPressed: _openResendHelp,
          ),
        JcfButton(
          label: widget.isPhone ? t.changePhoneNumber : t.changeEmailAddress,
          variant: JcfButtonVariant.ghost,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }

  /// [sentence] with [bold] emphasised wherever it appears.
  InlineSpan _sentTo(String sentence, String bold) {
    final at = sentence.indexOf(bold);
    if (at < 0) return TextSpan(text: sentence);
    return TextSpan(children: [
      TextSpan(text: sentence.substring(0, at)),
      authEmphasis(bold),
      TextSpan(text: sentence.substring(at + bold.length)),
    ]);
  }
}

/// Six visible boxes over one real field.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focusNode,
    required this.onComplete,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    return Semantics(
      label: AppLocalizations.of(context)!.enterVerificationCode,
      textField: true,
      value: text,
      child: GestureDetector(
        onTap: focusNode.requestFocus,
        child: Stack(
          children: [
            // The real field: invisible, but it takes typing, paste and
            // the platform's one-time-code suggestion.
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: 56,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  autofocus: true,
                  showCursor: false,
                  enableInteractiveSelection: true,
                  onChanged: (value) {
                    if (value.length == 6) onComplete();
                  },
                ),
              ),
            ),
            ExcludeSemantics(
              child: LayoutBuilder(
                // Narrow phones get narrower boxes rather than an overflow.
                builder: (context, constraints) {
                  final width =
                      ((constraints.maxWidth - 5 * 8) / 6).clamp(36.0, 48.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _Box(
                          width: width,
                          digit: i < text.length ? text[i] : '',
                          active: i == text.length && focusNode.hasFocus,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box(
      {required this.width, required this.digit, required this.active});

  final double width;
  final String digit;
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: JcfColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? JcfColors.blue600 : JcfColors.line,
            width: 1.5,
          ),
          boxShadow: active
              ? const [BoxShadow(color: Color(0x242E6BF0), spreadRadius: 4)]
              : null,
        ),
        child: active
            ? Container(width: 2, height: 26, color: JcfColors.blue600)
            : Text(
                digit,
                style: JcfText.h1.copyWith(fontSize: 24),
              ),
      );
}
