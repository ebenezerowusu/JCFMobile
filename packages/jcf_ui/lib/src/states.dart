import 'dart:async';

import 'package:flutter/material.dart';

import 'components.dart';
import 'tokens.dart';
import 'typography.dart';

/// Design section 22 — shared system screens.
///
/// The design-system half: layouts only, with every word passed in, so the
/// package keeps no app or translation dependencies. The app wraps these
/// with its own strings in `lib/core/states/`.

// ---------------------------------------------------------------------------
// 22.1 Empty state · 22.3 Error state
// ---------------------------------------------------------------------------

/// One layout for every "nothing to show yet" and "couldn't load": icon
/// tile, plain title, one sentence of why, one action that fixes it, and an
/// optional quieter second action (22.3's "Report a problem").
class JcfStateMessage extends StatelessWidget {
  const JcfStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.eyebrow,
    this.tone = JcfTone.blue,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.actionIcon,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryKey,
    this.compact = false,
    this.tileSize,
    this.padding,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// A small badge above the title (22.5–22.8: "Members", "Students").
  final String? eyebrow;
  final JcfTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final IconData? actionIcon;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;

  /// Smaller type and a soft inline button, for a state inside a list
  /// rather than one that fills the screen.
  final bool compact;
  final double? tileSize;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final showAction = actionLabel != null && onAction != null;
    final showSecondary = secondaryLabel != null && onSecondary != null;
    return Padding(
      padding:
          padding ??
          EdgeInsets.symmetric(vertical: compact ? 32 : 24, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          JcfIconTile(
            icon: icon,
            tone: tone,
            size: tileSize ?? (compact ? 56 : 72),
          ),
          const SizedBox(height: 14),
          if (eyebrow != null) ...[
            JcfBadge(label: eyebrow!, tone: tone),
            const SizedBox(height: 8),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: compact ? JcfText.h3 : JcfText.h2,
            ),
          ),
          if (body != null && body!.isNotEmpty) ...[
            SizedBox(height: compact ? 6 : 8),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: compact ? JcfText.small : JcfText.body,
            ),
          ],
          if (showAction) ...[
            SizedBox(height: compact ? 14 : 18),
            JcfButton(
              key: actionKey,
              label: actionLabel!,
              icon: actionIcon,
              onPressed: onAction,
              variant: compact
                  ? JcfButtonVariant.soft
                  : JcfButtonVariant.primary,
              expand: !compact,
            ),
          ],
          if (showSecondary) ...[
            const SizedBox(height: 6),
            JcfButton(
              key: secondaryKey,
              label: secondaryLabel!,
              onPressed: onSecondary,
              variant: JcfButtonVariant.ghost,
              expand: !compact,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.2 Loading
// ---------------------------------------------------------------------------

/// A grey block shaped like the content that is coming (never a spinner on
/// an empty screen).
class JcfSkeleton extends StatelessWidget {
  const JcfSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = JcfRadii.md,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: JcfColors.sky100,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Skeleton blocks with "Loading" announced once and, after [slowAfter],
/// a visible [slowLabel] ("Still loading…").
class JcfLoadingState extends StatefulWidget {
  const JcfLoadingState({
    super.key,
    required this.semanticsLabel,
    this.slowLabel,
    this.slowAfter = const Duration(seconds: 4),
    this.children,
    this.rows = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  /// Read by screen readers while loading ("Loading").
  final String semanticsLabel;
  final String? slowLabel;
  final Duration slowAfter;

  /// The skeleton's shape; a hero and [rows] list rows when null.
  final List<Widget>? children;
  final int rows;
  final EdgeInsetsGeometry padding;

  @override
  State<JcfLoadingState> createState() => _JcfLoadingStateState();
}

class _JcfLoadingStateState extends State<JcfLoadingState> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    if (widget.slowLabel != null) {
      _timer = Timer(widget.slowAfter, () {
        if (mounted) setState(() => _slow = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blocks =
        widget.children ??
        [
          const JcfSkeleton(height: 160, radius: JcfRadii.lg),
          for (var i = 0; i < widget.rows; i++)
            const JcfSkeleton(height: 64, radius: 18),
        ];
    return Semantics(
      label: widget.semanticsLabel,
      liveRegion: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: widget.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final b in blocks) ...[b, const SizedBox(height: 14)],
                ],
              ),
            ),
            if (_slow)
              Text(
                widget.slowLabel!,
                key: const ValueKey('jcf-still-loading'),
                textAlign: TextAlign.center,
                style: JcfText.meta,
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.4 Offline content available
// ---------------------------------------------------------------------------

/// "Offline. Showing a saved copy from 2 hours ago." with a Retry link.
class JcfOfflineBanner extends StatelessWidget {
  const JcfOfflineBanner({
    super.key,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
        decoration: BoxDecoration(
          color: JcfColors.orange50,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 18,
              color: JcfColors.warnInk,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  message,
                  style: JcfText.small.copyWith(
                    color: const Color(0xFF7A3B00),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (retryLabel != null && onRetry != null)
              TextButton(
                key: const ValueKey('jcf-offline-retry'),
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: const Color(0xFF7A3B00),
                ),
                child: Text(
                  retryLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.9 / 22.10 / 22.17 Detail rows and steps
// ---------------------------------------------------------------------------

/// "Reference … JCF-2026-00142 / Amount … GHS 1,450.00" in a card.
class JcfDetailRows extends StatelessWidget {
  const JcfDetailRows({super.key, required this.rows});

  final List<(String label, String value)> rows;

  @override
  Widget build(BuildContext context) {
    return JcfCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: JcfColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(rows[i].$1, style: JcfText.small)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.end,
                      style: JcfText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: JcfColors.ink900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum JcfStepState { done, active, waiting }

/// 22.10's checklist: done (tick), active (spinner), waiting (ring).
class JcfStepList extends StatelessWidget {
  const JcfStepList({super.key, required this.steps, this.spokenLabel});

  final List<(String label, JcfStepState state)> steps;

  /// One sentence for screen readers, e.g. "Done: …. In progress: …".
  final String? spokenLabel;

  @override
  Widget build(BuildContext context) {
    final list = JcfCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final (label, state) in steps)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: switch (state) {
                        JcfStepState.done => const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: JcfColors.green,
                        ),
                        JcfStepState.active => const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          backgroundColor: JcfColors.sky200,
                        ),
                        JcfStepState.waiting => const Icon(
                          Icons.radio_button_unchecked_rounded,
                          size: 20,
                          color: JcfColors.sky300,
                        ),
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: JcfText.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: state == JcfStepState.waiting
                              ? JcfColors.ink400
                              : JcfColors.ink900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    if (spokenLabel == null) return list;
    return Semantics(
      liveRegion: true,
      container: true,
      label: spokenLabel,
      excludeSemantics: true,
      child: list,
    );
  }
}

// ---------------------------------------------------------------------------
// 22.11 / 22.12 / 22.13 Permission screens
// ---------------------------------------------------------------------------

/// Explains a permission before the system asks (22.11 camera, 22.13
/// photos), or says it is blocked and how to turn it back on (22.12, with
/// [steps]). Always offers a way forward without it ([altLabel]).
class JcfPermissionPrompt extends StatelessWidget {
  const JcfPermissionPrompt({
    super.key,
    required this.title,
    required this.body,
    required this.allowLabel,
    required this.onAllow,
    this.icon = Icons.photo_camera_rounded,
    this.illustration,
    this.steps = const [],
    this.altLabel,
    this.onAlt,
    this.dark = false,
    this.blocked = false,
  });

  final String title;
  final String body;
  final String allowLabel;
  final VoidCallback onAllow;
  final IconData icon;

  /// Replaces the icon tile (22.13's tilted card, 22.11's scan frame).
  final Widget? illustration;

  /// Numbered steps ("Open Settings, then …"), for the blocked state.
  final List<String> steps;
  final String? altLabel;
  final VoidCallback? onAlt;

  /// The cosmic background of the scanner primer (22.11).
  final bool dark;

  /// Shows a "blocked" mark on the icon (22.12).
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : JcfColors.ink900;
    final bodyInk = dark ? const Color(0xFFDCE6FF) : JcfColors.ink500;
    final art =
        illustration ??
        Stack(
          clipBehavior: Clip.none,
          children: [
            JcfIconTile(
              icon: icon,
              tone: blocked ? JcfTone.orange : JcfTone.blue,
              size: 88,
            ),
            if (blocked)
              const PositionedDirectional(
                end: -2,
                bottom: -2,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: JcfColors.rose,
                  child: Icon(
                    Icons.block_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
    return ColoredBox(
      color: dark ? JcfColors.cosmic900 : Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight.isFinite
                  ? constraints.maxHeight - 48
                  : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(child: art),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: JcfText.h2.copyWith(color: ink),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: JcfText.body.copyWith(color: bodyInk),
                ),
                if (steps.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  JcfCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                            child: Text(
                              '${i + 1}. ${steps[i]}',
                              style: JcfText.small.copyWith(
                                color: JcfColors.ink700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                JcfButton(
                  key: const ValueKey('jcf-permission-allow'),
                  label: allowLabel,
                  onPressed: onAllow,
                  variant: dark
                      ? JcfButtonVariant.white
                      : JcfButtonVariant.primary,
                ),
                if (altLabel != null && onAlt != null) ...[
                  const SizedBox(height: 8),
                  JcfButton(
                    key: const ValueKey('jcf-permission-alt'),
                    label: altLabel!,
                    onPressed: onAlt,
                    variant: dark
                        ? JcfButtonVariant.ghost
                        : JcfButtonVariant.outline,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.14 Download progress
// ---------------------------------------------------------------------------

enum JcfDownloadState { downloading, queued, failed, done }

/// One download: thumbnail, title, progress track and status in the
/// state's colour, and one action (pause / remove / retry / delete).
class JcfDownloadProgressTile extends StatelessWidget {
  const JcfDownloadProgressTile({
    super.key,
    required this.title,
    required this.status,
    required this.state,
    required this.fraction,
    required this.actionIcon,
    required this.actionLabel,
    this.onAction,
    this.thumbnail,
  });

  final String title;
  final String status;
  final JcfDownloadState state;
  final double fraction;
  final IconData actionIcon;

  /// What the button does, for screen readers ("Pause download").
  final String actionLabel;
  final VoidCallback? onAction;
  final Widget? thumbnail;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color track, Color ink) = switch (state) {
      JcfDownloadState.downloading => (
        JcfColors.blue500,
        JcfColors.sky100,
        JcfColors.blue700,
      ),
      JcfDownloadState.queued => (
        JcfColors.sky300,
        JcfColors.sky100,
        JcfColors.ink400,
      ),
      JcfDownloadState.failed => (
        JcfColors.rose,
        JcfColors.rose50,
        const Color(0xFFB4232F),
      ),
      JcfDownloadState.done => (
        JcfColors.green,
        JcfColors.green50,
        JcfColors.greenInk,
      ),
    };
    return JcfCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (thumbnail != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(width: 56, height: 56, child: thumbnail),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: JcfText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: JcfColors.ink900,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(JcfRadii.pill),
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: 5,
                    color: fill,
                    backgroundColor: track,
                    semanticsLabel: title,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  status,
                  style: JcfText.meta.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: actionLabel,
            onPressed: onAction,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(actionIcon, color: JcfColors.ink500),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.15 Share sheet
// ---------------------------------------------------------------------------

/// One choice in the share sheet.
class JcfShareTarget {
  const JcfShareTarget({
    required this.label,
    required this.icon,
    required this.onTap,
    this.tone = JcfTone.blue,
    this.solid = false,
    this.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final JcfTone tone;
  final bool solid;
  final Key? key;
}

/// The share sheet's body: what is being shared, up to four quick choices
/// in a grid, then "More options" (the system sheet).
class JcfShareSheetBody extends StatelessWidget {
  const JcfShareSheetBody({
    super.key,
    required this.title,
    required this.targets,
    this.subtitle,
    this.preview,
    this.moreLabel,
    this.onMore,
  });

  final String title;
  final String? subtitle;
  final Widget? preview;
  final List<JcfShareTarget> targets;
  final String? moreLabel;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (preview != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(width: 52, height: 52, child: preview),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: JcfText.title),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: JcfText.meta,
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceAround,
          runSpacing: 8,
          children: [
            for (final target in targets)
              SizedBox(
                width: 80,
                child: Semantics(
                  button: true,
                  label: target.label,
                  excludeSemantics: true,
                  child: InkWell(
                    key: target.key,
                    borderRadius: BorderRadius.circular(JcfRadii.md),
                    onTap: target.onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          JcfIconTile(
                            icon: target.icon,
                            tone: target.tone,
                            solid: target.solid,
                            size: 52,
                            rounded: true,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            target.label,
                            textAlign: TextAlign.center,
                            style: JcfText.meta.copyWith(
                              fontWeight: FontWeight.w600,
                              color: JcfColors.ink900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (moreLabel != null && onMore != null) ...[
          const SizedBox(height: 10),
          JcfButton(
            key: const ValueKey('jcf-share-more'),
            label: moreLabel!,
            variant: JcfButtonVariant.soft,
            onPressed: onMore,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 22.16 Confirmation dialog
// ---------------------------------------------------------------------------

/// A centred alert that names exactly what is lost and puts the safe
/// choice first. Resolves true only when [confirmLabel] is tapped.
Future<bool> showJcfConfirmDialog({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  IconData icon = Icons.warning_amber_rounded,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x80060E4A),
    builder: (context) => JcfConfirmDialog(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      icon: icon,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

class JcfConfirmDialog extends StatelessWidget {
  const JcfConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    this.icon = Icons.warning_amber_rounded,
    this.destructive = true,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: JcfColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            JcfIconTile(
              icon: icon,
              tone: destructive ? JcfTone.rose : JcfTone.blue,
              size: 56,
            ),
            const SizedBox(height: 12),
            Semantics(header: true, child: Text(title, style: JcfText.h2)),
            const SizedBox(height: 6),
            Text(body, style: JcfText.body),
            const SizedBox(height: 18),
            JcfButton(
              key: const ValueKey('jcf-confirm-cancel'),
              label: cancelLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 8),
            JcfButton(
              key: const ValueKey('jcf-confirm-ok'),
              label: confirmLabel,
              variant: destructive
                  ? JcfButtonVariant.danger
                  : JcfButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 22.17 Success message
// ---------------------------------------------------------------------------

/// Says exactly what happened and what comes next.
class JcfSuccessPanel extends StatelessWidget {
  const JcfSuccessPanel({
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
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(
              color: JcfColors.green50,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0x141E8E50), spreadRadius: 12),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 52,
              color: JcfColors.green,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(title, textAlign: TextAlign.center, style: JcfText.h1),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, textAlign: TextAlign.center, style: JcfText.body),
        ],
        if (details.isNotEmpty) ...[
          const SizedBox(height: 14),
          JcfDetailRows(rows: details),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 20),
          JcfButton(
            key: const ValueKey('jcf-success-action'),
            label: actionLabel!,
            onPressed: onAction,
          ),
        ],
        if (secondaryLabel != null && onSecondary != null) ...[
          const SizedBox(height: 8),
          JcfButton(
            key: const ValueKey('jcf-success-secondary'),
            label: secondaryLabel!,
            variant: JcfButtonVariant.outline,
            onPressed: onSecondary,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Settings rows (21.1 grouped list)
// ---------------------------------------------------------------------------

/// A group heading and a white card of rows (design 21: "Settings are one
/// grouped list, with each current value shown on the right").
class JcfSettingsGroup extends StatelessWidget {
  const JcfSettingsGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 14, 4, 6),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                style: JcfText.small.copyWith(
                  color: JcfColors.ink500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        Material(
          color: JcfColors.white,
          borderRadius: BorderRadius.circular(JcfRadii.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 16,
                    color: Color(0xFFEEF3FB),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One settings row: title, optional subtitle, the current value at the
/// end, a chevron when it opens something, or a trailing control.
class JcfSettingsRow extends StatelessWidget {
  const JcfSettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.icon,
    this.onTap,
    this.trailing,
    this.destructive = false,
    this.centered = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  /// A lone action row ("Sign out") with its label centred.
  final bool centered;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final titleStyle = JcfText.body.copyWith(
      fontWeight: centered ? FontWeight.w700 : FontWeight.w600,
      color: !enabled
          ? const Color(0xFF8A97B8)
          : destructive
          ? const Color(0xFFB4232F)
          : JcfColors.ink900,
    );
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
        child: centered
            ? Center(child: Text(title, style: titleStyle))
            : Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 22, color: JcfColors.blue600),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: titleStyle),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: JcfText.meta),
                        ],
                      ],
                    ),
                  ),
                  if (value != null && value!.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        value!,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.small.copyWith(color: JcfColors.ink400),
                      ),
                    ),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ] else if (onTap != null) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Color(0xFF8A97B8),
                    ),
                  ],
                ],
              ),
      ),
    );
    if (onTap == null) return content;
    return InkWell(onTap: enabled ? onTap : null, child: content);
  }
}

/// A settings row with a switch; the whole row toggles it.
class JcfSettingsSwitchRow extends StatelessWidget {
  const JcfSettingsSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: JcfSettingsRow(
        title: title,
        subtitle: subtitle,
        enabled: onChanged != null,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        trailing: JcfSwitch(value: value, onChanged: onChanged),
      ),
    );
  }
}
