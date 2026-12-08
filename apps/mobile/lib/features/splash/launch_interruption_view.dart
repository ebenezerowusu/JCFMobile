import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../welcome/welcome_widgets.dart'
    show royalBlue, deepNavy, warmWhite, supportingText;

/// The light layout for launch interruptions that are not about the app
/// itself (designs 1.10 maintenance and 1.11 offline): a calm illustration
/// bubble, what is happening in plain words, and the way forward.
///
/// Update required (1.9) stays on the cosmic splash, because it is about
/// this build of the app rather than about the service.
class LaunchInterruptionView extends StatelessWidget {
  const LaunchInterruptionView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.badge,
    this.info,
    this.secondaryLabel,
    this.onSecondary,
    this.footnote,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String message;

  /// A small status pill above the title, e.g. "Scheduled maintenance".
  final String? badge;

  /// A card under the message, e.g. when the app is expected back.
  final String? info;
  final String primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? footnote;

  /// True while a retry is running: the primary button shows progress and
  /// cannot be tapped twice.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: warmWhite,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      Semantics(
                        liveRegion: true,
                        container: true,
                        child: Column(
                          children: [
                            _Bubble(icon: icon),
                            if (badge != null) ...[
                              const SizedBox(height: 20),
                              _Badge(label: badge!),
                            ],
                            SizedBox(height: badge != null ? 14 : 22),
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: JcfTypography.displayFamily,
                                  fontSize: 28,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: deepNavy,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                color: supportingText,
                              ),
                            ),
                            if (info != null) ...[
                              const SizedBox(height: 18),
                              _InfoCard(text: info!),
                            ],
                          ],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: busy ? null : onPrimary,
                        style: FilledButton.styleFrom(
                          backgroundColor: royalBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              royalBlue.withValues(alpha: 0.5),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        child: busy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.4, color: Colors.white),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (primaryIcon != null) ...[
                                    Icon(primaryIcon, size: 20),
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(child: Text(primaryLabel)),
                                ],
                              ),
                      ),
                      if (secondaryLabel != null) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: onSecondary,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: royalBlue,
                            minimumSize: const Size.fromHeight(52),
                            side: const BorderSide(
                                color: royalBlue, width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            textStyle: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          child: Text(secondaryLabel!),
                        ),
                      ],
                      if (footnote != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          footnote!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: Color(0xFF66739A)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 132,
        height: 132,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.3, -0.4),
            radius: 0.9,
            colors: [Colors.white, Color(0xFFE4EEFD)],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x2E2E6BF0),
              blurRadius: 44,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: Icon(icon, size: 56, color: royalBlue),
      );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E2),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                  color: Color(0xFFE07B12), shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF9A4A00),
                ),
              ),
            ),
          ],
        ),
      );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE6F7)),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 20, color: royalBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                    fontSize: 13.5, height: 1.45, color: Color(0xFF1E2F66)),
              ),
            ),
          ],
        ),
      );
}
