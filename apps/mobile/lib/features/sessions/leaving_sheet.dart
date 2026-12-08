import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import 'session_models.dart';

/// Remembers "Don't ask me again for Zoom" per platform (10.11).
abstract class LeavingPromptStore {
  Future<bool> skips(String platformKey);
  Future<void> setSkips(String platformKey, bool skip);
}

class PrefsLeavingPromptStore implements LeavingPromptStore {
  static const _key = 'sessions.leaving_prompt_skip.v1';

  @override
  Future<bool> skips(String platformKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_key) ?? const []).contains(platformKey);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setSkips(String platformKey, bool skip) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = {...?prefs.getStringList(_key)};
      skip ? keys.add(platformKey) : keys.remove(platformKey);
      await prefs.setStringList(_key, keys.toList());
    } catch (_) {}
  }
}

final leavingPromptStoreProvider = Provider<LeavingPromptStore>(
  (ref) => PrefsLeavingPromptStore(),
);

/// The name a platform goes by in the sheet: its own name, or "the
/// meeting" when the link says nothing useful.
String platformName(AppLocalizations t, MeetingPlatform p) =>
    p.label.isEmpty ? t.qaTheMeeting : p.label;

/// "Open Zoom?" (design 10.11): asked once before leaving the app, with
/// the platform named from the link's host (D-17). Pops `true` to go on,
/// `false` (or nothing) to stay.
class LeavingSheet extends ConsumerStatefulWidget {
  const LeavingSheet({
    super.key,
    required this.platform,
    this.passcodeCopied = false,
  });

  final MeetingPlatform platform;
  final bool passcodeCopied;

  /// Shows the sheet unless the reader asked not to be asked for this
  /// platform; then it answers `true` straight away.
  static Future<bool> confirm(
    BuildContext context,
    WidgetRef ref,
    MeetingPlatform platform, {
    bool passcodeCopied = false,
  }) async {
    if (await ref.read(leavingPromptStoreProvider).skips(platform.key)) {
      return true;
    }
    if (!context.mounted) return false;
    final go = await showJcfSheet<bool>(
      context: context,
      builder: (_) =>
          LeavingSheet(platform: platform, passcodeCopied: passcodeCopied),
    );
    return go ?? false;
  }

  @override
  ConsumerState<LeavingSheet> createState() => _LeavingSheetState();
}

class _LeavingSheetState extends ConsumerState<LeavingSheet> {
  bool _dontAsk = false;

  Future<void> _go() async {
    final navigator = Navigator.of(context);
    if (_dontAsk) {
      await ref
          .read(leavingPromptStoreProvider)
          .setSkips(widget.platform.key, true);
    }
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final name = platformName(t, widget.platform);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: t.qaOpenPlatform(name),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: JcfColors.sky100,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.open_in_new_rounded,
                size: 34,
                color: JcfColors.blue600,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                t.qaOpenPlatform(name),
                textAlign: TextAlign.center,
                style: JcfText.h2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.qaLeavingBody(name),
              textAlign: TextAlign.center,
              style: JcfText.body,
            ),
            if (widget.passcodeCopied) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: JcfColors.green50,
                  borderRadius: BorderRadius.circular(JcfRadii.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: JcfColors.greenInk,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        t.qaPasscodeCopied,
                        style: JcfText.small.copyWith(
                          color: JcfColors.greenInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('leaving-dont-ask'),
              value: _dontAsk,
              onChanged: (v) => setState(() => _dontAsk = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(
                t.qaDontAskAgain(name),
                style: JcfText.small.copyWith(color: JcfColors.ink700),
              ),
            ),
            const SizedBox(height: 8),
            JcfButton(
              key: const ValueKey('leaving-continue'),
              label: t.qaOpenPlatformButton(name),
              trailingIcon: Icons.open_in_new_rounded,
              onPressed: _go,
            ),
            const SizedBox(height: 8),
            JcfButton(
              key: const ValueKey('leaving-cancel'),
              label: t.qaStayInApp,
              variant: JcfButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
