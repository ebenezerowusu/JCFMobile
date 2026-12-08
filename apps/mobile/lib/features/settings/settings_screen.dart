import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/config.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../downloads/download_controller.dart';
import '../downloads/download_models.dart';
import '../language_selection/supported_languages.dart';
import '../lessons/content_language.dart';
import '../music/music_widgets.dart' show sizeLabel;
import '../practice/practice_reminders.dart';
import '../profile/sign_out_dialog.dart';
import 'delete_downloads_sheet.dart';
import 'settings_widgets.dart';

/// Settings home (design 21.1): one grouped list, each current value on
/// the right, linking to the screens that already own each setting —
/// app language (21.2), content languages (21.3, design 5.27),
/// notifications (21.4, design 13.7), practice reminders (21.5, design
/// 6.16), quality, offline and storage (21.6–21.8, design 5.20–5.21) —
/// and to the pieces built for section 21: data and privacy (21.9),
/// about (21.12), contact and support (21.13), app version (21.14),
/// deleting downloads (21.15) and signing out (21.16).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Both read their saved state lazily; the rows show it.
    Future.microtask(() {
      if (!mounted) return;
      ref.read(downloadControllerProvider.notifier).ensureLoaded();
      ref.read(practiceRemindersProvider.notifier).ensureLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final appLanguage = languageFor(Localizations.localeOf(context));
    final content = ref.watch(contentLanguageProvider).asData?.value;
    final downloads = ref.watch(downloadControllerProvider);
    final reminders = ref.watch(practiceRemindersProvider);
    final signedIn = ref.watch(isLoggedInProvider);
    final remindersOn = reminders.reminders.where((r) => r.enabled).length;

    String contentValue() {
      if (content == null || content.languages.isEmpty) return '';
      final labels = {for (final f in content.available) f.value: f.label};
      return content.languages.map((c) => labels[c] ?? c).join(', ');
    }

    return SettingsScaffold(
      title: t.settingsTitle,
      children: [
        JcfSettingsGroup(
          title: t.stGroupLanguage,
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-app-language'),
              title: t.stAppLanguage,
              value: appLanguage.nativeName,
              onTap: () => context.push('/settings/language'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-content-languages'),
              title: t.stContentLanguages,
              value: contentValue(),
              onTap: () => context.push('/lessons/languages'),
            ),
          ],
        ),
        JcfSettingsGroup(
          title: t.stGroupNotifications,
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-notifications'),
              title: t.stNotifications,
              onTap: () => context.push(
                signedIn
                    ? '/notifications/preferences'
                    : '/settings/notifications',
              ),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-reminders'),
              title: t.stPracticeReminders,
              value: remindersOn == 0 ? t.stOff : t.stRemindersOn(remindersOn),
              onTap: () => context.push('/practice/reminders'),
            ),
          ],
        ),
        JcfSettingsGroup(
          title: t.stGroupMedia,
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-quality'),
              title: t.stQuality,
              value: downloads.settings.quality == DownloadQuality.high
                  ? t.downloadsQualityHigh
                  : t.downloadsQualityStandard,
              onTap: () => context.push('/lessons/downloads/manage'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-offline'),
              title: t.stOfflineDownloads,
              value: downloads.settings.wifiOnly
                  ? t.stWifiOnly
                  : t.stAnyNetwork,
              onTap: () => context.push('/lessons/downloads/manage'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-storage'),
              title: t.stStorage,
              value: sizeLabel(context, downloads.usedBytes),
              onTap: () => context.push('/lessons/downloads'),
            ),
            if (downloads.done.isNotEmpty)
              JcfSettingsRow(
                key: const ValueKey('st-delete-downloads'),
                title: t.stDeleteDownloads,
                destructive: true,
                onTap: () => showDeleteDownloadsSheet(context, ref),
              ),
          ],
        ),
        JcfSettingsGroup(
          title: t.stGroupPrivacyAbout,
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-privacy'),
              title: t.stDataPrivacy,
              onTap: () => context.push('/settings/privacy'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-terms'),
              title: t.stTerms,
              onTap: () => context.push('/legal/terms'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-privacy-policy'),
              title: t.stPrivacyPolicy,
              onTap: () => context.push('/legal/privacy'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-about'),
              title: t.stAbout,
              onTap: () => context.push('/settings/about'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-support'),
              title: t.stContactSupport,
              onTap: () => context.push('/settings/support'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-help'),
              title: t.stHelp,
              onTap: () => context.push('/settings/help'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-version'),
              title: t.stAppVersion,
              value: appVersion.isEmpty ? null : appVersion,
              onTap: () => context.push('/settings/version'),
            ),
          ],
        ),
        if (signedIn) ...[
          const SizedBox(height: 14),
          JcfSettingsGroup(
            children: [
              JcfSettingsRow(
                key: const ValueKey('st-sign-out'),
                title: t.stSignOut,
                destructive: true,
                centered: true,
                onTap: () => showSignOutDialog(context, ref),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
