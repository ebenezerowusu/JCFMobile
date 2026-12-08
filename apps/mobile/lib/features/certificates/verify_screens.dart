import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../home/home_widgets.dart' show homeGutter;
import 'certificate_models.dart';
import 'certificate_services.dart';

/// Certificate verification in the app (design 6.22, D-169): scan a
/// certificate's QR code — or type its ID — and see what the public page
/// shows: the name, the achievement, the date and whether it is valid.
/// Anyone can verify, signed in or not.

void _close(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/home');

/// The white full-screen frame with a close button (canvas `.appbar` with
/// a flat X).
class _VerifyPage extends StatelessWidget {
  const _VerifyPage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final gutter = homeGutter(context);
    return Scaffold(
      backgroundColor: JcfColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.close_rounded,
                    tooltip: t.closeLabel,
                    flat: true,
                    onPressed: () => _close(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        t.verifyTitle,
                        style: JcfText.h2,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 32),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Scanner
// ---------------------------------------------------------------------------

class VerifyScannerScreen extends ConsumerStatefulWidget {
  const VerifyScannerScreen({super.key});

  @override
  ConsumerState<VerifyScannerScreen> createState() =>
      _VerifyScannerScreenState();
}

class _VerifyScannerScreenState extends ConsumerState<VerifyScannerScreen> {
  final _field = TextEditingController();
  String? _error;
  bool _handled = false;
  DateTime? _lastWrongCode;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _open(String code) {
    if (_handled) return;
    _handled = true;
    context.pushReplacement(verifyResultRoute(code));
  }

  void _scanned(String raw) {
    final code = findCertificateCode(raw);
    if (code != null) {
      _open(code);
      return;
    }
    // A QR code that is not a certificate: say so, but not on every frame.
    final now = DateTime.now();
    if (_lastWrongCode != null &&
        now.difference(_lastWrongCode!) < const Duration(seconds: 3)) {
      return;
    }
    _lastWrongCode = now;
    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.verifyNotCertificate)));
  }

  void _submit() {
    final t = AppLocalizations.of(context)!;
    final code = findCertificateCode(_field.text.trim());
    if (code == null) {
      setState(() => _error = t.verifyCodeInvalid);
      return;
    }
    setState(() => _error = null);
    _open(code);
  }

  Widget _failure(BuildContext context, ScannerFailure failure) {
    final t = AppLocalizations.of(context)!;
    final denied = failure == ScannerFailure.permissionDenied;
    return ColoredBox(
      key: ValueKey('scanner-${failure.name}'),
      color: JcfColors.sky50,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JcfIconTile(
                icon: denied
                    ? Icons.no_photography_rounded
                    : Icons.videocam_off_rounded,
                tone: denied ? JcfTone.orange : JcfTone.blue,
                size: 56,
              ),
              const SizedBox(height: 12),
              Text(
                denied
                    ? t.verifyCameraDeniedTitle
                    : t.verifyCameraUnavailableTitle,
                textAlign: TextAlign.center,
                style: JcfText.title,
              ),
              const SizedBox(height: 6),
              Text(
                denied
                    ? t.verifyCameraDeniedBody
                    : t.verifyCameraUnavailableBody,
                textAlign: TextAlign.center,
                style: JcfText.small,
              ),
              if (denied) ...[
                const SizedBox(height: 14),
                JcfButton(
                  key: const ValueKey('scanner-settings'),
                  label: t.verifyOpenSettings,
                  size: JcfButtonSize.small,
                  expand: false,
                  onPressed: () =>
                      ref.read(certificateScannerProvider).openSettings(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scanner = ref.watch(certificateScannerProvider);
    return _VerifyPage(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: AspectRatio(
              aspectRatio: 1,
              child: Semantics(
                label: t.verifyCameraSemantics,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(JcfRadii.lg),
                  child: ColoredBox(
                    color: JcfColors.cosmic900,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        scanner.preview(onCode: _scanned, failure: _failure),
                        const IgnorePointer(child: _ScanFrame()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t.verifyScanHint,
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            t.verifyTypeInstead,
            style: JcfText.title.copyWith(fontSize: 15),
          ),
        ),
        const SizedBox(height: 8),
        JcfTextField(
          key: const ValueKey('verify-code-field'),
          label: t.certIdLabel,
          hint: t.verifyCodeHint,
          controller: _field,
          errorText: _error,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 12),
        JcfButton(
          key: const ValueKey('verify-submit'),
          label: t.verifyAction,
          icon: Icons.verified_user_rounded,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Four corner brackets over the camera, so the reader knows where to aim.
class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(36),
    child: CustomPaint(painter: _CornersPainter()),
  );
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const arm = 26.0;
    final w = size.width, h = size.height;
    for (final (x, y, dx, dy) in [
      (0.0, 0.0, 1.0, 1.0),
      (w, 0.0, -1.0, 1.0),
      (0.0, h, 1.0, -1.0),
      (w, h, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(Offset(x, y), Offset(x + arm * dx, y), paint)
        ..drawLine(Offset(x, y), Offset(x, y + arm * dy), paint);
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => false;
}

// ---------------------------------------------------------------------------
// Result
// ---------------------------------------------------------------------------

class VerifyResultScreen extends ConsumerWidget {
  const VerifyResultScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(certificateVerificationProvider(code));
    final scanAgain = JcfButton(
      key: const ValueKey('verify-scan-another'),
      label: t.verifyScanAnother,
      icon: Icons.qr_code_scanner_rounded,
      variant: JcfButtonVariant.outline,
      onPressed: () => context.pushReplacement(verifyScannerRoute),
    );
    return _VerifyPage(
      children: value.when(
        loading: () => const [
          Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
        error: (_, _) => [
          const SizedBox(height: 24),
          const Center(
            child: JcfIconTile(icon: Icons.wifi_off_rounded, size: 64),
          ),
          const SizedBox(height: 14),
          Text(t.verifyError, textAlign: TextAlign.center, style: JcfText.h3),
          const SizedBox(height: 6),
          Text(t.learnErrorBody, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          JcfButton(
            label: t.learnRetry,
            onPressed: () =>
                ref.invalidate(certificateVerificationProvider(code)),
          ),
          const SizedBox(height: 8),
          scanAgain,
        ],
        data: (result) => [
          VerificationResultView(result: result),
          const SizedBox(height: 24),
          scanAgain,
        ],
      ),
    );
  }
}

/// The verdict (seal, badge, title) and, when found, the four public
/// facts.
class VerificationResultView extends StatelessWidget {
  const VerificationResultView({super.key, required this.result});

  final CertificateVerification result;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final (icon, colour, surface) = switch (result.outcome) {
      VerificationOutcome.valid => (
        Icons.verified_user_rounded,
        JcfColors.green,
        JcfColors.green50,
      ),
      VerificationOutcome.revoked => (
        Icons.gpp_bad_rounded,
        JcfColors.rose,
        JcfColors.rose50,
      ),
      VerificationOutcome.notFound => (
        Icons.search_off_rounded,
        JcfColors.ink400,
        JcfColors.sky50,
      ),
    };
    final (title, body) = switch (result.outcome) {
      VerificationOutcome.valid => (t.verifyValidTitle, t.verifyValidBody),
      VerificationOutcome.revoked => (
        t.verifyRevokedTitle,
        t.verifyRevokedBody,
      ),
      VerificationOutcome.notFound => (
        t.verifyNotFoundTitle,
        t.verifyNotFoundBody(result.code),
      ),
    };
    final found = result.outcome != VerificationOutcome.notFound;
    final issued = result.issuedAt == null
        ? ''
        : DateFormat.yMMMMd(
            Localizations.localeOf(context).toString(),
          ).format(result.issuedAt!);
    final achievement = [
      result.title,
      if (result.contextTitle.isNotEmpty) result.contextTitle,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colour.withValues(alpha: 0.08),
                  spreadRadius: 12,
                ),
              ],
            ),
            child: Icon(icon, color: colour, size: 48),
          ),
        ),
        const SizedBox(height: 18),
        if (found)
          Center(
            child: JcfBadge(
              key: ValueKey('verify-${result.outcome.name}'),
              label: result.outcome == VerificationOutcome.valid
                  ? t.verifyValidBadge
                  : t.certRevokedBadge,
              tone: result.outcome == VerificationOutcome.valid
                  ? JcfTone.green
                  : JcfTone.rose,
              dot: true,
            ),
          ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(title, textAlign: TextAlign.center, style: JcfText.h1),
        ),
        const SizedBox(height: 4),
        Text(body, textAlign: TextAlign.center, style: JcfText.body),
        if (found) ...[
          const SizedBox(height: 18),
          JcfCard(
            flat: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _FactRow(label: t.verifyAwardedTo, value: result.holderName),
                _FactRow(label: t.verifyAchievement, value: achievement),
                _FactRow(label: t.certIssuedLabel, value: issued),
                _FactRow(label: t.certIdLabel, value: result.code, last: true),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        JcfNote(icon: Icons.shield_outlined, child: Text(t.verifyPrivacyNote)),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, $value',
    excludeSemantics: true,
    child: Container(
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: JcfColors.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 2,
        children: [
          Text(label, style: JcfText.small),
          Text(
            value,
            textAlign: TextAlign.end,
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
