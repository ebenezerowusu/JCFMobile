import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jcf_ui/jcf_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/brand.dart';
import '../../l10n/app_localizations.dart';
import '../learning/learning_widgets.dart' show LearningPlaceholder;
import '../practice/journey_models.dart' show levelRoute;
import '../practice/practice_tracking_widgets.dart'
    show PracticeAsync, PracticePage, practicePagePadding;
import 'certificate_models.dart';
import 'certificate_services.dart';

/// Certificates (designs 6.19–6.21): the holder's list, one certificate
/// as its card, and downloading, saving and sharing it. Verification
/// (6.22) is in verify_screens.dart.

/// "12 Sep 2026", in the reader's language.
String certificateDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);

/// "InnerSpace Programme · 12 Sep 2026" or "Course · 28 Oct 2026".
String certificateMeta(
  BuildContext context,
  AppLocalizations t,
  Certificate c,
) => [
  if (c.kind == CertificateKind.course)
    t.certCourseLabel
  else if (c.contextTitle.isNotEmpty)
    c.contextTitle,
  if (c.issuedAt != null) certificateDate(context, c.issuedAt!),
].join(' · ');

// ---------------------------------------------------------------------------
// 6.19 Certificates
// ---------------------------------------------------------------------------

class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final list = ref.watch(certificatesProvider);
    return PracticePage(
      title: t.certTitle,
      actions: [
        JcfIconButton(
          key: const ValueKey('certificates-verify'),
          icon: Icons.qr_code_scanner_rounded,
          tooltip: t.certVerifyAction,
          onPressed: () => context.push(verifyScannerRoute),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(certificatesProvider),
        child: ListView(
          padding: practicePagePadding(context),
          children: [
            PracticeAsync<CertificateList>(
              value: list,
              onRetry: () => ref.invalidate(certificatesProvider),
              builder: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.results.isEmpty)
                    LearningPlaceholder(
                      compact: true,
                      icon: Icons.workspace_premium_rounded,
                      title: t.certEmptyTitle,
                      body: t.certEmptyBody,
                    ),
                  for (final c in data.results) ...[
                    CertificateRow(certificate: c),
                    const SizedBox(height: 12),
                  ],
                  if (data.nextLevel != null) ...[
                    if (data.results.isEmpty) const SizedBox(height: 12),
                    _NextLevelRow(next: data.nextLevel!),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    t.certFooter,
                    textAlign: TextAlign.center,
                    style: JcfText.meta,
                  ),
                  const SizedBox(height: 16),
                  JcfButton(
                    label: t.certVerifyAction,
                    icon: Icons.qr_code_scanner_rounded,
                    variant: JcfButtonVariant.ghost,
                    onPressed: () => context.push(verifyScannerRoute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The small gold certificate tile (canvas 70×52).
class _CertificateThumb extends StatelessWidget {
  const _CertificateThumb({this.faded = false});

  final bool faded;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: faded ? 0.6 : 1,
    child: Container(
      width: 64,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF7E6), Color(0xFFFDF3DC)],
        ),
        border: Border.all(color: const Color(0xFFE8C77A), width: 1.5),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.workspace_premium_rounded,
        color: JcfColors.gold,
        size: 24,
      ),
    ),
  );
}

/// One certificate in the list.
class CertificateRow extends StatelessWidget {
  const CertificateRow({super.key, required this.certificate});

  final Certificate certificate;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = certificate;
    final meta = certificateMeta(context, t, c);
    final status = c.isRevoked ? t.certRevokedBadge : t.certIssuedBadge;
    return Semantics(
      button: true,
      label: [c.title, meta, status].where((s) => s.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push(certificateRoute(c.code)),
        child: Row(
          children: [
            _CertificateThumb(faded: c.isRevoked),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: JcfText.title.copyWith(fontSize: 14.5)),
                  if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                  const SizedBox(height: 6),
                  JcfBadge(
                    label: status,
                    tone: c.isRevoked ? JcfTone.rose : JcfTone.green,
                    dot: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The level being worked on, faded: "In progress · 68% complete".
class _NextLevelRow extends ConsumerWidget {
  const _NextLevelRow({required this.next});

  final CertificateNextLevel next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final title = '${t.levelLabel(next.number)} · ${next.title}';
    final meta = t.certPercentComplete(next.percent);
    return Semantics(
      button: true,
      label: '$title, $meta, ${t.certInProgressBadge}',
      excludeSemantics: true,
      child: JcfCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push(levelRoute('${next.id}')),
        child: Row(
          children: [
            const _CertificateThumb(faded: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: JcfText.title.copyWith(
                      fontSize: 14.5,
                      color: JcfColors.ink500,
                    ),
                  ),
                  Text(meta, style: JcfText.meta),
                  const SizedBox(height: 6),
                  JcfBadge(
                    label: t.certInProgressBadge,
                    tone: JcfTone.orange,
                    dot: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The certificate card (6.20)
// ---------------------------------------------------------------------------

/// The certificate as artwork: cream paper, gold frame, the holder, the
/// achievement, the date, the ID and the QR of its verification link. The
/// app draws it in the reader's language; the PDF is English (D-194).
class CertificateArtwork extends StatelessWidget {
  const CertificateArtwork({super.key, required this.certificate});

  final Certificate certificate;

  static const _cream = Color(0xFFFFFCF5);
  static const _gold = Color(0xFFE8C77A);
  static const _goldInk = Color(0xFF9A6A0B);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = certificate;
    final date = c.issuedAt == null
        ? ''
        : certificateDate(context, c.issuedAt!);
    final facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.certIssuedLabel, style: JcfText.meta.copyWith(fontSize: 11)),
        Text(date, style: _strong),
        const SizedBox(height: 6),
        Text(t.certIdLabel, style: JcfText.meta.copyWith(fontSize: 11)),
        Text(c.code, style: _strong),
      ],
    );
    final qr = Container(
      width: 84,
      height: 84,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _gold),
      ),
      child: c.verifyUrl.isEmpty
          ? const SizedBox.shrink()
          : QrImageView(
              key: ValueKey('qr:${c.verifyUrl}'),
              data: c.verifyUrl,
              padding: EdgeInsets.zero,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: JcfColors.ink900,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: JcfColors.ink900,
              ),
            ),
    );
    return Semantics(
      container: true,
      // One summary for the whole card; the QR is named at the end.
      label:
          '${t.certCardSemantics(c.holderName, c.title, date, c.code)} '
          '${t.certQrSemantics}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x240B1B4D),
              blurRadius: 40,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: _gold, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  const JcfLogo(size: 54),
                  const SizedBox(height: 8),
                  Text(
                    t.certOfCompletion.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: JcfText.eyebrow.copyWith(
                      color: _goldInk,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.certCertifies,
                    textAlign: TextAlign.center,
                    style: JcfText.meta,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    c.holderName,
                    textAlign: TextAlign.center,
                    style: JcfText.h1.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.certHasCompleted,
                    textAlign: TextAlign.center,
                    style: JcfText.small.copyWith(color: JcfColors.ink700),
                  ),
                  Text(
                    c.title,
                    textAlign: TextAlign.center,
                    style: JcfText.small.copyWith(
                      color: JcfColors.ink900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (c.contextTitle.isNotEmpty)
                    Text(
                      t.certOfProgramme(c.contextTitle),
                      textAlign: TextAlign.center,
                      style: JcfText.small.copyWith(color: JcfColors.ink700),
                    ),
                  const SizedBox(height: 14),
                  // Side by side when there is room; the QR below the
                  // facts on a narrow phone with large text.
                  LayoutBuilder(
                    builder: (context, box) =>
                        box.maxWidth < 260 ||
                            MediaQuery.textScalerOf(context).scale(1) > 1.3
                        ? Column(
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: facts,
                              ),
                              const SizedBox(height: 12),
                              qr,
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: facts),
                              const SizedBox(width: 12),
                              qr,
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static final _strong = JcfText.small.copyWith(
    color: JcfColors.ink900,
    fontWeight: FontWeight.w700,
    fontSize: 13,
  );
}

// ---------------------------------------------------------------------------
// 6.20 Certificate detail
// ---------------------------------------------------------------------------

class CertificateDetailScreen extends ConsumerStatefulWidget {
  const CertificateDetailScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<CertificateDetailScreen> createState() =>
      _CertificateDetailScreenState();
}

class _CertificateDetailScreenState
    extends ConsumerState<CertificateDetailScreen> {
  final _cardKey = GlobalKey();
  bool _downloading = false;

  /// The card as a PNG, drawn only when the reader saves or shares it.
  Future<Uint8List> _capture() async {
    final boundary =
        _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _downloadPdf(Certificate c) async {
    if (_downloading) return;
    final t = AppLocalizations.of(context)!;
    final sharing = ref.read(certificateSharingProvider);
    setState(() => _downloading = true);
    try {
      final bytes = await ref.read(certificatesRepositoryProvider).pdf(c.code);
      final picked = await sharing.sharePdf(bytes, c.fileName);
      if (picked) _say(t.certPdfDone('${c.fileName}.pdf'));
    } catch (_) {
      _say(t.certPdfFailed);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _saveImage(Certificate c) async {
    final t = AppLocalizations.of(context)!;
    final result = await ref
        .read(certificateSharingProvider)
        .saveImage(_capture, c.fileName);
    _say(switch (result) {
      CertificateSaveResult.saved => t.certImageSaved,
      CertificateSaveResult.denied => t.permissionDenied,
      CertificateSaveResult.failed => t.unableToSave,
    });
  }

  Future<void> _shareImage(Certificate c) async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref
          .read(certificateSharingProvider)
          .shareImage(
            _capture,
            c.fileName,
            t.certShareText(c.title, c.verifyUrl),
          );
    } catch (_) {
      _say(t.certShareFailed);
    }
  }

  Future<void> _copyLink(Certificate c) async {
    final t = AppLocalizations.of(context)!;
    await ref.read(certificateSharingProvider).copy(c.verifyUrl);
    _say(t.certLinkCopied);
  }

  Future<void> _shareLink(Certificate c) async {
    final t = AppLocalizations.of(context)!;
    try {
      await ref
          .read(certificateSharingProvider)
          .shareLink(t.certShareText(c.title, c.verifyUrl));
    } catch (_) {
      _say(t.certShareFailed);
    }
  }

  Future<void> _openShareSheet(Certificate c) async {
    final choice = await showJcfSheet<CertificateShareChoice>(
      context: context,
      builder: (_) => CertificateShareSheet(certificate: c),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case CertificateShareChoice.pdf:
        await _downloadPdf(c);
      case CertificateShareChoice.image:
        await _saveImage(c);
      case CertificateShareChoice.shareImage:
        await _shareImage(c);
      case CertificateShareChoice.copyLink:
        await _copyLink(c);
      case CertificateShareChoice.more:
        await _shareLink(c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final value = ref.watch(certificateProvider(widget.code));
    return PracticePage(
      title: t.certDetailTitle,
      body: ListView(
        padding: practicePagePadding(context),
        children: [
          PracticeAsync<Certificate>(
            value: value,
            onRetry: () => ref.invalidate(certificateProvider(widget.code)),
            builder: (c) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                RepaintBoundary(
                  key: _cardKey,
                  child: CertificateArtwork(certificate: c),
                ),
                const SizedBox(height: 20),
                if (c.isRevoked)
                  JcfNote(
                    key: const ValueKey('certificate-revoked'),
                    tone: JcfTone.rose,
                    icon: Icons.block_rounded,
                    child: Text(t.certRevokedNote),
                  )
                else ...[
                  JcfButton(
                    key: const ValueKey('certificate-pdf'),
                    label: t.certDownloadPdf,
                    icon: Icons.download_rounded,
                    loading: _downloading,
                    onPressed: () => _downloadPdf(c),
                  ),
                  const SizedBox(height: 8),
                  JcfButton(
                    key: const ValueKey('certificate-share'),
                    label: t.certShare,
                    icon: Icons.ios_share_rounded,
                    variant: JcfButtonVariant.outline,
                    onPressed: () => _openShareSheet(c),
                  ),
                  if (_downloading) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        t.certPdfPreparing,
                        textAlign: TextAlign.center,
                        style: JcfText.meta,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6.21 Share sheet
// ---------------------------------------------------------------------------

enum CertificateShareChoice { pdf, image, shareImage, copyLink, more }

class CertificateShareSheet extends StatelessWidget {
  const CertificateShareSheet({super.key, required this.certificate});

  final Certificate certificate;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    Widget option(
      CertificateShareChoice choice,
      IconData icon,
      JcfTone tone,
      String title,
      String subtitle,
    ) => JcfListRow(
      key: ValueKey('share-${choice.name}'),
      leading: JcfIconTile(icon: icon, tone: tone, size: 42),
      title: title,
      subtitle: subtitle,
      onTap: () => Navigator.of(context).pop(choice),
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(t.certShareTitle, style: JcfText.h2),
          ),
          const SizedBox(height: 8),
          option(
            CertificateShareChoice.pdf,
            Icons.download_rounded,
            JcfTone.blue,
            t.certDownloadPdf,
            t.certPdfSub,
          ),
          option(
            CertificateShareChoice.image,
            Icons.image_rounded,
            JcfTone.purple,
            t.certSaveImage,
            t.certSaveImageSub,
          ),
          option(
            CertificateShareChoice.shareImage,
            Icons.chat_rounded,
            JcfTone.green,
            t.certShareImage,
            t.certShareImageSub,
          ),
          option(
            CertificateShareChoice.copyLink,
            Icons.link_rounded,
            JcfTone.teal,
            t.certCopyLink,
            certificate.verifyUrl,
          ),
          option(
            CertificateShareChoice.more,
            Icons.more_horiz_rounded,
            JcfTone.gold,
            t.certMoreOptions,
            t.certMoreOptionsSub,
          ),
        ],
      ),
    );
  }
}
