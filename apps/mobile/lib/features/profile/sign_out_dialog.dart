import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../music/music_widgets.dart' show sizeLabel;

/// Sign-out confirmation (design 2.10): a bottom sheet that says what
/// signing out costs (a new code next time) and what it clears, with the
/// safe choice first. Since design 21.16 it also says exactly what goes:
/// the downloads on this phone (count and size), the saved membership
/// card, and practice reminders (SessionCleanup clears them all).
Future<void> showSignOutDialog(BuildContext context, WidgetRef ref) {
  final downloads = ref.read(downloadControllerProvider).done;
  final bytes = downloads.fold<int>(0, (sum, r) => sum + r.sizeBytes);
  return showJcfSheet<void>(
    context: context,
    builder: (sheetContext) {
      final t = AppLocalizations.of(sheetContext)!;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(t.signOutQuestion, style: JcfText.h2),
          ),
          const SizedBox(height: 6),
          Text(t.signOutWarning, style: JcfText.body),
          const SizedBox(height: 14),
          JcfNote(icon: Icons.info_outline_rounded, child: Text(t.signOutNote)),
          const SizedBox(height: 10),
          JcfNote(
            key: const ValueKey('sign-out-cleared'),
            icon: Icons.phone_iphone_rounded,
            tone: JcfTone.gold,
            child: Text(
              downloads.isEmpty
                  ? t.stSignOutClearsCard
                  : t.stSignOutClears(
                      downloads.length,
                      sizeLabel(sheetContext, bytes),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(t.stSignOutReminders, style: JcfText.small),
          const SizedBox(height: 18),
          JcfButton(
            label: t.staySignedIn,
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
          const SizedBox(height: 8),
          JcfButton(
            label: t.signOutConfirm,
            variant: JcfButtonVariant.danger,
            onPressed: () async {
              Navigator.of(sheetContext).pop();
              await ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
      );
    },
  );
}
