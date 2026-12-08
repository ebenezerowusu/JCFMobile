import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';

/// "Didn't get the code?" (design 2.5). Resending — by the same route or
/// the contact's other one — returns to code entry with the new result,
/// where the confirmation and the fresh countdown are shown.
class ResendHelpScreen extends ConsumerStatefulWidget {
  const ResendHelpScreen({
    super.key,
    required this.identifier,
    required this.isPhone,
    required this.previous,
  });

  final String identifier;
  final bool isPhone;

  /// The last request-code result: carries the alternate route, if any.
  final RequestCodeResult previous;

  @override
  ConsumerState<ResendHelpScreen> createState() => _ResendHelpScreenState();
}

class _ResendHelpScreenState extends ConsumerState<ResendHelpScreen> {
  /// Which action is running: 'same' or 'other'.
  String? _busy;
  String? _error;

  Future<void> _resend({String? channel}) async {
    if (_busy != null) return;
    setState(() {
      _busy = channel == null ? 'same' : 'other';
      _error = null;
    });
    try {
      final result = await ref
          .read(authControllerProvider.notifier)
          .requestCode(widget.identifier, channel: channel);
      if (mounted) Navigator.of(context).pop(result);
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final alternate = widget.previous.alternateMaskedDestination;
    final alternateChannel = widget.previous.alternateChannel;
    final tips = [
      (Icons.schedule_rounded, t.resendTipTiming),
      (Icons.badge_outlined, t.resendTipRecord),
      (Icons.mark_email_read_outlined, t.resendTipSpam),
    ];

    return AuthScaffold(
      body: [
        const SizedBox(height: 8),
        AuthBubble(
            icon: widget.isPhone
                ? Icons.sms_failed_rounded
                : Icons.mark_email_unread_rounded,
            size: 120),
        const SizedBox(height: 20),
        AuthTitle(title: t.didntReceiveCode, bodyText: t.resendHelpSub),
        const SizedBox(height: 20),
        JcfCard(
          flat: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (index, (icon, tip)) in tips.indexed) ...[
                if (index > 0) const Divider(indent: 16, endIndent: 16),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JcfIconTile(icon: icon, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(tip,
                              style: JcfText.small
                                  .copyWith(color: JcfColors.ink700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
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
          label: t.resendCode,
          icon: Icons.refresh_rounded,
          loading: _busy == 'same',
          onPressed: _busy == null ? () => _resend() : null,
        ),
        if (alternate != null && alternateChannel != null) ...[
          const SizedBox(height: 10),
          JcfButton(
            label: t.sendToInstead(alternate),
            variant: JcfButtonVariant.outline,
            loading: _busy == 'other',
            onPressed:
                _busy == null ? () => _resend(channel: alternateChannel) : null,
          ),
        ],
        const SizedBox(height: 4),
        JcfButton(
          label: widget.isPhone ? t.changePhoneNumber : t.changeEmailAddress,
          variant: JcfButtonVariant.ghost,
          // Back past code entry to the phone or email screen.
          onPressed: () => Navigator.of(context)
            ..pop()
            ..maybePop(),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.stillStuck, style: JcfText.small),
            TextButton(
              onPressed: () => context.push('/centres'),
              child: Text(t.contactYourCentre),
            ),
          ],
        ),
      ],
    );
  }
}
