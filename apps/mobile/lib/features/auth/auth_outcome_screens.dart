import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_widgets.dart';
import 'verify_code_screen.dart';

const kSupportEmail = 'support@jancosmicfoundation.org';

/// Contact not found (design 2.6): says what was searched for, explains
/// that accounts come from JCF's records, and offers the ways forward.
class RecordNotFoundScreen extends ConsumerWidget {
  const RecordNotFoundScreen({super.key, this.identifier});

  /// What the reader entered, shown back to them.
  final String? identifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final entered = identifier;
    final body = t.recordNotFoundBody(entered ?? '');
    return AuthScaffold(
      body: [
        const SizedBox(height: 16),
        const AuthBubble(
            icon: Icons.person_search_rounded, badgeIcon: Icons.search_rounded),
        const SizedBox(height: 18),
        AuthTitle(
          badge: JcfBadge(label: t.notFoundBadge),
          title: t.recordNotFoundTitle,
          body: entered == null || entered.isEmpty
              ? TextSpan(text: body)
              : _emphasise(body, entered),
        ),
        const SizedBox(height: 18),
        JcfCard(
          flat: true,
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const JcfIconTile(icon: Icons.lightbulb_outline_rounded, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(t.notFoundTip,
                    style: JcfText.small.copyWith(color: JcfColors.ink700)),
              ),
            ],
          ),
        ),
      ],
      actions: [
        JcfButton(
          label: t.tryDifferentDetail,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 10),
        JcfButton(
          label: t.continueAsGuest,
          variant: JcfButtonVariant.outline,
          onPressed: () => continueAsGuestFromAuth(context, ref),
        ),
        const SizedBox(height: 4),
        JcfButton(
          label: t.findCentreToJoin,
          variant: JcfButtonVariant.ghost,
          onPressed: () => context.push('/centres'),
        ),
      ],
    );
  }

  static InlineSpan _emphasise(String sentence, String bold) {
    final at = sentence.indexOf(bold);
    if (at < 0) return TextSpan(text: sentence);
    return TextSpan(children: [
      TextSpan(text: sentence.substring(0, at)),
      authEmphasis(bold),
      TextSpan(text: sentence.substring(at + bold.length)),
    ]);
  }
}

/// Awaiting approval (design 2.7): the record exists but member or student
/// access is not approved yet. Check Again carries straight on into code
/// entry once it is.
class ApprovalPendingScreen extends ConsumerStatefulWidget {
  const ApprovalPendingScreen(
      {super.key, required this.identifier, required this.isPhone});

  final String identifier;
  final bool isPhone;

  @override
  ConsumerState<ApprovalPendingScreen> createState() =>
      _ApprovalPendingScreenState();
}

class _ApprovalPendingScreenState extends ConsumerState<ApprovalPendingScreen> {
  bool _busy = false;
  String? _notice;

  Future<void> _checkAgain() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final result = await ref
          .read(authControllerProvider.notifier)
          .requestCode(widget.identifier);
      if (!mounted) return;
      if (result.status == 'sent') {
        // Approved since — carry straight on into verification.
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(
            identifier: widget.identifier,
            isPhone: widget.isPhone,
            result: result,
          ),
        ));
      } else {
        setState(() => _notice = AppLocalizations.of(context)!.stillPending);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _notice = AppLocalizations.of(context)!.genericError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AuthScaffold(
      body: [
        const SizedBox(height: 16),
        const AuthBubble(
          icon: Icons.person_rounded,
          badgeIcon: Icons.schedule_rounded,
          badgeColor: JcfColors.orange,
        ),
        const SizedBox(height: 18),
        AuthTitle(
          badge: JcfBadge(
              label: t.approvalPendingChip, tone: JcfTone.orange, dot: true),
          title: t.accessReviewTitle,
          bodyText: t.accessReviewSub,
        ),
        const SizedBox(height: 18),
        JcfNote(
          icon: Icons.menu_book_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.pendingNoteBrowse,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(t.pendingNoteCentre),
            ],
          ),
        ),
        if (_notice != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(_notice!,
                textAlign: TextAlign.center,
                style: JcfText.small.copyWith(color: JcfColors.warnInk)),
          ),
        ],
      ],
      actions: [
        JcfButton(
          label: t.continueAsGuest,
          onPressed: () => continueAsGuestFromAuth(context, ref),
        ),
        const SizedBox(height: 10),
        JcfButton(
          label: t.checkAgain,
          icon: Icons.refresh_rounded,
          variant: JcfButtonVariant.outline,
          loading: _busy,
          onPressed: _busy ? null : _checkAgain,
        ),
        const SizedBox(height: 4),
        JcfButton(
          label: t.contactYourCentre,
          variant: JcfButtonVariant.ghost,
          onPressed: () => context.push('/centres'),
        ),
      ],
    );
  }
}
