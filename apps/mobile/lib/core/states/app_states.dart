import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_models/jcf_models.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/auth/auth_controller.dart';
import '../../l10n/app_localizations.dart';
import '../relative_time.dart';

/// Design section 22 with the app's words and services: the shared
/// states every feature should reach for instead of drawing its own.
/// Layouts live in `package:jcf_ui` (states.dart); this file adds the
/// translations, routes and device services.

/// Where "Report a problem" goes, with the screen it came from (22.20).
String reportProblemRoute({String? screen}) => screen == null || screen.isEmpty
    ? '/settings/help/report'
    : Uri(
        path: '/settings/help/report',
        queryParameters: {'screen': screen},
      ).toString();

// ---------------------------------------------------------------------------
// 22.1 Empty · 22.2 Loading · 22.3 Error
// ---------------------------------------------------------------------------

/// 22.1: nothing to show yet, and the one action that fixes it.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.tone = JcfTone.blue,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final JcfTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) => JcfStateMessage(
    icon: icon,
    title: title,
    body: body,
    tone: tone,
    actionLabel: actionLabel,
    onAction: onAction,
    compact: compact,
  );
}

/// 22.2: skeletons, with "Still loading…" after four seconds.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.children, this.rows = 4});

  final List<Widget>? children;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfLoadingState(
      semanticsLabel: t.stateLoading,
      slowLabel: t.stateStillLoading,
      rows: rows,
      children: children,
    );
  }
}

/// 22.3: what failed, Try again, and Report a problem (which carries the
/// screen's name only if the person keeps "include" on).
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.title,
    this.body,
    this.onRetry,
    this.screen,
    this.showReport = true,
    this.compact = false,
  });

  final String? title;
  final String? body;
  final VoidCallback? onRetry;

  /// A short route-like name for the report ("learn/continue").
  final String? screen;
  final bool showReport;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfStateMessage(
      icon: Icons.cloud_off_rounded,
      tone: JcfTone.orange,
      title: title ?? t.stateErrorTitle,
      body: body ?? t.stateErrorBody,
      actionLabel: t.stateTryAgain,
      actionKey: const ValueKey('state-retry'),
      onAction: onRetry,
      secondaryLabel: showReport ? t.stateReportProblem : null,
      secondaryKey: const ValueKey('state-report'),
      onSecondary: showReport
          ? () => context.push(reportProblemRoute(screen: screen))
          : null,
      compact: compact,
    );
  }
}

// ---------------------------------------------------------------------------
// 22.4 / 22.5 Offline
// ---------------------------------------------------------------------------

/// 22.4: "Offline. Showing a saved copy from 2 hours ago." + Retry.
class AppOfflineBanner extends StatelessWidget {
  const AppOfflineBanner({super.key, this.savedAt, this.onRetry, this.now});

  final DateTime? savedAt;
  final VoidCallback? onRetry;

  /// For tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final saved = savedAt;
    return JcfOfflineBanner(
      message: saved == null
          ? t.stateOfflineSaved
          : t.stateOfflineSavedAgo(
              relativeTime(
                t,
                Localizations.localeOf(context).toLanguageTag(),
                saved,
                now: now,
              ),
            ),
      retryLabel: t.stateRetry,
      onRetry: onRetry,
    );
  }
}

/// 22.5: this item isn't saved on the phone and needs a connection.
class NotAvailableOfflineState extends StatelessWidget {
  const NotAvailableOfflineState({super.key, this.itemTitle, this.onRetry});

  final String? itemTitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfStateMessage(
      icon: Icons.wifi_off_rounded,
      tone: JcfTone.orange,
      eyebrow: t.stateNotDownloaded,
      title: t.stateNeedsConnection,
      body: itemTitle == null || itemTitle!.isEmpty
          ? t.stateNeedsConnectionBody
          : t.stateNeedsConnectionBodyNamed(itemTitle!),
      actionLabel: t.stateOpenDownloads,
      actionKey: const ValueKey('state-open-downloads'),
      onAction: () => context.push('/lessons/downloads'),
      secondaryLabel: onRetry == null ? null : t.stateTryAgain,
      onSecondary: onRetry,
    );
  }
}

// ---------------------------------------------------------------------------
// 22.6–22.8 Access
// ---------------------------------------------------------------------------

/// 22.6: not open to this account (access ended or changed by the centre).
class AccessDeniedState extends StatelessWidget {
  const AccessDeniedState({super.key, this.onContactCentre});

  final VoidCallback? onContactCentre;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfStateMessage(
      icon: Icons.gpp_bad_outlined,
      tone: JcfTone.rose,
      eyebrow: t.stateNotAvailable,
      title: t.stateAccessDeniedTitle,
      body: t.stateAccessDeniedBody,
      actionLabel: t.stateContactCentre,
      actionKey: const ValueKey('state-contact-centre'),
      onAction: onContactCentre ?? () => context.push('/centres'),
      secondaryLabel: t.stateGoBack,
      onSecondary: () => context.canPop() ? context.pop() : context.go('/home'),
    );
  }
}

/// Who a gate lets through.
enum AccessTier { member, student }

/// 22.7 / 22.8: shows [child] when the signed-in person has [tier], and
/// otherwise the right closed door for who they are: a guest is invited to
/// sign in (never someone already signed in), a member without studies is
/// told how the student path opens.
///
/// The server still decides what each person may open; this only picks
/// what to say.
class TierGate extends ConsumerWidget {
  const TierGate({
    super.key,
    required this.tier,
    required this.child,
    this.programName,
  });

  final AccessTier tier;
  final Widget child;

  /// For 22.8 ("This lesson belongs to the InnerSpace programme").
  final String? programName;

  static bool allows(Member? member, AccessTier tier) => switch (tier) {
    AccessTier.member => member != null && member.isSignedInMember,
    AccessTier.student => member != null && member.canOpenPrivate,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(authControllerProvider).asData?.value;
    if (allows(member, tier)) return child;
    final t = AppLocalizations.of(context)!;
    if (member == null) {
      return JcfStateMessage(
        key: const ValueKey('gate-guest'),
        icon: Icons.lock_outline_rounded,
        tone: JcfTone.purple,
        eyebrow: tier == AccessTier.student
            ? t.stateStudentsEyebrow
            : t.stateMembersEyebrow,
        title: t.stateMemberOnlyTitle,
        body: t.stateMemberOnlyBody,
        actionLabel: t.signIn,
        actionKey: const ValueKey('gate-sign-in'),
        onAction: () => context.push('/login'),
        secondaryLabel: t.stateFindCentre,
        onSecondary: () => context.push('/centres'),
      );
    }
    return JcfStateMessage(
      key: const ValueKey('gate-student'),
      icon: Icons.school_outlined,
      tone: JcfTone.blue,
      eyebrow: t.stateStudentsEyebrow,
      title: t.stateStudentOnlyTitle,
      body: programName == null || programName!.isEmpty
          ? t.stateStudentOnlyBody
          : t.stateStudentOnlyBodyNamed(programName!),
      actionLabel: t.stateAboutStudentPath,
      actionKey: const ValueKey('gate-student-path'),
      onAction: () => context.push('/practice/journey'),
      secondaryLabel: t.stateBackToPublic,
      onSecondary: () => context.go('/lessons'),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.9 / 22.10 Payments
// ---------------------------------------------------------------------------

/// 22.9: not confirmed yet; the reference and amount stay on screen and
/// the server confirms on its own if the app closes.
class PaymentPendingState extends StatelessWidget {
  const PaymentPendingState({
    super.key,
    required this.reference,
    required this.amount,
    required this.onCheck,
    this.onReopen,
    this.checking = false,
  });

  final String reference;
  final String amount;
  final VoidCallback onCheck;
  final VoidCallback? onReopen;
  final bool checking;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JcfStateMessage(
          icon: Icons.hourglass_top_rounded,
          tone: JcfTone.orange,
          eyebrow: t.statePaymentPending,
          title: t.statePaymentPendingTitle,
          body: t.statePaymentPendingBody,
        ),
        JcfDetailRows(
          rows: [(t.stateReference, reference), (t.stateAmount, amount)],
        ),
        const SizedBox(height: 18),
        JcfButton(
          key: const ValueKey('state-pay-check'),
          label: t.statePaidCheckNow,
          loading: checking,
          onPressed: onCheck,
        ),
        if (onReopen != null) ...[
          const SizedBox(height: 8),
          JcfButton(
            label: t.stateOpenPaystackAgain,
            variant: JcfButtonVariant.outline,
            onPressed: onReopen,
          ),
        ],
      ],
    );
  }
}

/// 22.10: confirming, step by step; asks to keep the app open.
class TransactionVerificationState extends StatelessWidget {
  const TransactionVerificationState({super.key, required this.steps});

  final List<(String, JcfStepState)> steps;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    String spoken(String label, JcfStepState s) => switch (s) {
      JcfStepState.done => t.payStepDoneLabel(label),
      JcfStepState.active => t.payStepActiveLabel(label),
      JcfStepState.waiting => t.payStepWaitingLabel(label),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: SizedBox(
            width: 88,
            height: 88,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              backgroundColor: JcfColors.sky100,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            t.stateConfirmingPayment,
            textAlign: TextAlign.center,
            style: JcfText.h2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t.stateKeepAppOpen,
          textAlign: TextAlign.center,
          style: JcfText.body,
        ),
        const SizedBox(height: 16),
        JcfStepList(
          steps: steps,
          spokenLabel: steps.map((s) => spoken(s.$1, s.$2)).join('. '),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 22.11–22.13 Permissions
// ---------------------------------------------------------------------------

/// Opens the phone's settings for this app. A seam so tests never reach
/// the platform.
abstract interface class AppSettingsOpener {
  Future<bool> open();
}

class DeviceAppSettingsOpener implements AppSettingsOpener {
  const DeviceAppSettingsOpener();

  @override
  Future<bool> open() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

final appSettingsOpenerProvider = Provider<AppSettingsOpener>(
  (ref) => const DeviceAppSettingsOpener(),
);

/// 22.11: before the system asks for the camera to scan a QR code.
class QrScannerPermissionState extends StatelessWidget {
  const QrScannerPermissionState({
    super.key,
    required this.onAllow,
    this.onEnterCode,
  });

  final VoidCallback onAllow;
  final VoidCallback? onEnterCode;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfPermissionPrompt(
      dark: true,
      icon: Icons.qr_code_scanner_rounded,
      illustration: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF8FE3FF), width: 5),
        ),
        child: const Icon(
          Icons.qr_code_2_rounded,
          size: 96,
          color: Color(0xFF8FE3FF),
        ),
      ),
      title: t.stateScanQrTitle,
      body: t.stateScanQrBody,
      allowLabel: t.stateAllowCamera,
      onAllow: onAllow,
      altLabel: onEnterCode == null ? null : t.stateEnterCodeInstead,
      onAlt: onEnterCode,
    );
  }
}

/// 22.12: camera declined earlier, so only Settings can turn it back on.
class CameraBlockedState extends ConsumerWidget {
  const CameraBlockedState({super.key, this.onUsePhotos});

  final VoidCallback? onUsePhotos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return JcfPermissionPrompt(
      blocked: true,
      icon: Icons.no_photography_outlined,
      title: t.stateCameraOffTitle,
      body: t.stateCameraOffBody,
      steps: [t.stateCameraStep1, t.stateCameraStep2],
      allowLabel: t.stateOpenSettings,
      onAllow: () => ref.read(appSettingsOpenerProvider).open(),
      altLabel: onUsePhotos == null ? null : t.stateChoosePhotosInstead,
      onAlt: onUsePhotos,
    );
  }
}

/// 22.13: before adding a picture to the photo library.
class MediaPermissionState extends StatelessWidget {
  const MediaPermissionState({
    super.key,
    required this.onAllow,
    this.onShareInstead,
    this.preview,
  });

  final VoidCallback onAllow;
  final VoidCallback? onShareInstead;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return JcfPermissionPrompt(
      icon: Icons.photo_library_outlined,
      illustration: preview == null
          ? null
          : Transform.rotate(
              angle: -0.07,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: SizedBox(width: 180, height: 180, child: preview),
              ),
            ),
      title: t.stateSaveToPhotosTitle,
      body: t.stateSaveToPhotosBody,
      allowLabel: t.stateAllowAndSave,
      onAllow: onAllow,
      altLabel: onShareInstead == null ? null : t.stateShareInstead,
      onAlt: onShareInstead,
    );
  }
}

// ---------------------------------------------------------------------------
// 22.15 Share sheet
// ---------------------------------------------------------------------------

/// The device side of sharing; tests swap it.
abstract interface class ShareService {
  Future<bool> whatsapp(String text);
  Future<void> copy(String text);
  Future<void> system(String text, {String? subject});
}

class DeviceShareService implements ShareService {
  const DeviceShareService();

  @override
  Future<bool> whatsapp(String text) async {
    try {
      return await launchUrl(
        Uri.https('wa.me', '/', {'text': text}),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> system(String text, {String? subject}) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    } catch (_) {}
  }
}

final shareServiceProvider = Provider<ShareService>(
  (ref) => const DeviceShareService(),
);

/// 22.15: WhatsApp, Copy link, and optional Share card / Save, then "More
/// options" (the system sheet via share_plus).
Future<void> showAppShareSheet(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String url,
  Widget? preview,
  VoidCallback? onShareCard,
  VoidCallback? onSave,
}) {
  final share = ref.read(shareServiceProvider);
  final text = '$title\n$url';
  return showJcfSheet<void>(
    context: context,
    builder: (sheet) {
      final t = AppLocalizations.of(sheet)!;
      void close() => Navigator.of(sheet).pop();
      return Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: t.stateShare,
        child: JcfShareSheetBody(
          title: title,
          subtitle: url,
          preview: preview,
          targets: [
            JcfShareTarget(
              key: const ValueKey('share-whatsapp'),
              label: t.stateShareWhatsApp,
              icon: Icons.chat_rounded,
              tone: JcfTone.green,
              solid: true,
              onTap: () {
                close();
                share.whatsapp(text);
              },
            ),
            JcfShareTarget(
              key: const ValueKey('share-copy'),
              label: t.stateCopyLink,
              icon: Icons.link_rounded,
              onTap: () async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                close();
                await share.copy(url);
                messenger?.showSnackBar(
                  SnackBar(content: Text(t.stateLinkCopied)),
                );
              },
            ),
            if (onShareCard != null)
              JcfShareTarget(
                label: t.stateShareCard,
                icon: Icons.image_outlined,
                tone: JcfTone.purple,
                onTap: () {
                  close();
                  onShareCard();
                },
              ),
            if (onSave != null)
              JcfShareTarget(
                label: t.stateSave,
                icon: Icons.bookmark_border_rounded,
                tone: JcfTone.gold,
                onTap: () {
                  close();
                  onSave();
                },
              ),
          ],
          moreLabel: t.stateMoreOptions,
          onMore: () {
            close();
            share.system(text, subject: title);
          },
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// 22.16 Confirmation · 22.17 Success
// ---------------------------------------------------------------------------

/// 22.16 with the app's defaults: the safe choice first.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) {
  final t = AppLocalizations.of(context)!;
  return showJcfConfirmDialog(
    context: context,
    title: title,
    body: body,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel ?? t.stateKeep,
    destructive: destructive,
  );
}

/// 22.17: one line of what happened, details and what comes next.
class AppSuccessState extends StatelessWidget {
  const AppSuccessState({
    super.key,
    required this.title,
    this.subtitle,
    this.details = const [],
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String? subtitle;
  final List<(String, String)> details;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => JcfSuccessPanel(
    title: title,
    subtitle: subtitle,
    details: details,
    actionLabel: actionLabel,
    onAction: onAction,
    secondaryLabel: secondaryLabel,
    onSecondary: onSecondary,
  );
}
