import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/brand.dart';
import '../../core/config.dart';
import '../../core/states/app_states.dart';
import '../../l10n/app_localizations.dart';
import '../centres/centre_services.dart';
import '../support/support_models.dart';
import 'settings_widgets.dart';

// ---------------------------------------------------------------------------
// 21.12 About JCF
// ---------------------------------------------------------------------------

/// About the foundation (21.12): who it is, a few numbers from the server
/// (centres, teachings, languages), and links to the story, the centres,
/// the website and social pages the office has set.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final info = ref.watch(supportInfoProvider).asData?.value;
    final launcher = ref.read(centreLauncherProvider);
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    Widget stat(int? value, String label) => Expanded(
      child: JcfCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Text(
              value == null || value == 0 ? '–' : number.format(value),
              style: JcfText.h3,
            ),
            Text(label, textAlign: TextAlign.center, style: JcfText.meta),
          ],
        ),
      ),
    );
    return SettingsScaffold(
      title: t.stAbout,
      children: [
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [JcfColors.cosmic800, JcfColors.cosmic900],
            ),
            borderRadius: BorderRadius.circular(JcfRadii.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: JcfLogo(size: 48, onDark: true)),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  t.stFoundationName,
                  style: JcfText.h2.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(t.stAboutBody, style: JcfText.body),
        const SizedBox(height: 14),
        Row(
          children: [
            stat(info?.centres, t.stCentres),
            const SizedBox(width: 8),
            stat(info?.teachings, t.stTeachings),
            const SizedBox(width: 8),
            stat(info?.languages, t.stLanguages),
          ],
        ),
        const SizedBox(height: 14),
        JcfSettingsGroup(
          children: [
            if ((info?.storyUrl ?? '').isNotEmpty)
              JcfSettingsRow(
                title: t.stOurStory,
                onTap: () => launcher.openLink(info!.storyUrl),
              ),
            JcfSettingsRow(
              key: const ValueKey('st-our-centres'),
              title: t.stOurCentres,
              onTap: () => context.push('/centres'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-website'),
              title: t.stWebsite,
              onTap: () => launcher.openLink(
                (info?.website ?? '').isNotEmpty
                    ? info!.website
                    : findCentreUrl,
              ),
            ),
            for (final s in info?.social ?? const <SocialLink>[])
              JcfSettingsRow(
                title: s.name.isEmpty ? t.stFollowUs : s.name,
                onTap: () => launcher.openLink(s.url),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 21.13 Contact and support
// ---------------------------------------------------------------------------

/// "Monday to Friday" for consecutive days, else a list.
String officeDaysLabel(String locale, List<int> days) {
  if (days.isEmpty) return '';
  final sorted = [...days]..sort();
  // 2024-01-01 is a Monday.
  String name(int iso) =>
      DateFormat.EEEE(locale).format(DateTime(2024, 1, iso));
  final consecutive = sorted.last - sorted.first == sorted.length - 1;
  if (sorted.length > 2 && consecutive) {
    return '${name(sorted.first)} – ${name(sorted.last)}';
  }
  return sorted.map(name).join(', ');
}

String _clock(String locale, String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 0;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return DateFormat.jm(locale).format(DateTime(2024, 1, 1, h, m));
}

/// Contact and support (21.13, D-91): help first (common questions, report
/// a problem), then the quickest channel — WhatsApp, email, phone — as the
/// office set them, the member's own centre, and when the office answers.
/// Practice questions go to a teacher (guidance) instead.
class ContactSupportScreen extends ConsumerWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final async = ref.watch(supportInfoProvider);
    final launcher = ref.read(centreLauncherProvider);
    final info = async.asData?.value;

    Widget channel({
      required Key key,
      required IconData icon,
      required JcfTone tone,
      required String title,
      required String sub,
      required VoidCallback onTap,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: JcfCard(
        key: key,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: JcfListRow(
          leading: JcfIconTile(icon: icon, tone: tone, size: 44, rounded: true),
          title: title,
          subtitle: sub,
          showChevron: true,
        ),
      ),
    );

    return SettingsScaffold(
      title: t.stContactSupport,
      children: [
        const SizedBox(height: 4),
        JcfSettingsGroup(
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-faq'),
              icon: Icons.help_outline_rounded,
              title: t.stCommonQuestions,
              onTap: () => context.push('/settings/help/faq'),
            ),
            JcfSettingsRow(
              key: const ValueKey('st-report'),
              icon: Icons.flag_outlined,
              title: t.stateReportProblem,
              onTap: () =>
                  context.push(reportProblemRoute(screen: 'settings/support')),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 4, 8),
          child: Semantics(
            header: true,
            child: Text(
              t.stTalkToUs,
              style: JcfText.small.copyWith(
                color: JcfColors.ink500,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (info == null && !async.hasError)
          const AppLoadingState(
            rows: 3,
            children: [
              JcfSkeleton(height: 64, radius: JcfRadii.lg),
              JcfSkeleton(height: 64, radius: JcfRadii.lg),
            ],
          )
        else if (info == null)
          AppErrorState(
            compact: true,
            screen: 'settings/support',
            onRetry: () => ref.invalidate(supportInfoProvider),
          )
        else ...[
          if (info.whatsapp.isNotEmpty)
            channel(
              key: const ValueKey('st-whatsapp'),
              icon: Icons.chat_rounded,
              tone: JcfTone.green,
              title: t.stWhatsAppOffice,
              sub: t.stWhatsAppSub(info.whatsapp),
              onTap: () => launcher.openLink(
                'https://wa.me/${info.whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}',
              ),
            ),
          if (info.email.isNotEmpty)
            channel(
              key: const ValueKey('st-email'),
              icon: Icons.mail_outline_rounded,
              tone: JcfTone.blue,
              title: t.stEmailSupport,
              sub: t.stEmailSub(info.email),
              onTap: () => launcher.email(info.email),
            ),
          if (info.phone.isNotEmpty)
            channel(
              key: const ValueKey('st-call'),
              icon: Icons.call_outlined,
              tone: JcfTone.teal,
              title: t.stCallOffice,
              sub: t.stCallSub(info.phone),
              onTap: () => launcher.call(info.phone),
            ),
          if (info.centre != null)
            channel(
              key: const ValueKey('st-centre'),
              icon: Icons.place_outlined,
              tone: JcfTone.purple,
              title: t.stContactYourCentre,
              sub: info.centre!.name,
              onTap: () => context.push('/centres/${info.centre!.id}'),
            ),
          if (!info.hasChannels && info.centre == null)
            JcfNote(child: Text(t.stNoChannels)),
          const SizedBox(height: 6),
          JcfNote(
            child: Text(
              t.stOfficeHours(
                officeDaysLabel(locale, info.officeDays),
                _clock(locale, info.opens),
                _clock(locale, info.closes),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        JcfNote(
          icon: Icons.self_improvement_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.stAskTeacherNote),
              TextButton(
                key: const ValueKey('st-ask-teacher'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => context.push('/guidance'),
                child: Text(t.stAskTeacher),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 21.14 App version
// ---------------------------------------------------------------------------

/// The phone's system, for "Copy details for support". A seam for tests.
@immutable
class DeviceDetails {
  const DeviceDetails({required this.system, required this.systemVersion});
  final String system;
  final String systemVersion;
}

final deviceDetailsProvider = Provider<DeviceDetails>((ref) {
  try {
    return DeviceDetails(
      system: Platform.operatingSystem,
      systemVersion: Platform.operatingSystemVersion,
    );
  } catch (_) {
    return const DeviceDetails(system: '', systemVersion: '');
  }
});

/// What support needs, and nothing personal: version and build, the
/// phone's system and version, and the app language. No name, email,
/// phone number or account id (21.14, D-332).
String supportDetailsText({
  required String version,
  required String build,
  required DeviceDetails device,
  required String language,
}) {
  final v = version.isEmpty ? 'dev' : version;
  return [
    'Jan Cosmic Foundation $v${build.isEmpty ? '' : ' ($build)'}',
    [device.system, device.systemVersion].where((s) => s.isNotEmpty).join(' '),
    'Language: $language',
  ].where((s) => s.isNotEmpty).join('\n');
}

/// App version (21.14): the version from the build, "Copy details for
/// support" (no personal data), and the open-source licences — Flutter's
/// licence page, which includes the font licences main.dart registers.
class AppVersionScreen extends ConsumerWidget {
  const AppVersionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final version = appVersion.isEmpty ? '–' : appVersion;
    final label = appBuildNumber.isEmpty
        ? t.stVersionLabel(version)
        : t.stVersionBuildLabel(version, appBuildNumber);
    return SettingsScaffold(
      title: t.stAppVersion,
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: JcfShadows.s1,
            ),
            alignment: Alignment.center,
            child: const ExcludeSemantics(child: JcfLogo(size: 56)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t.stFoundationName,
          textAlign: TextAlign.center,
          style: JcfText.h3,
        ),
        Text(
          label,
          key: const ValueKey('st-version-label'),
          textAlign: TextAlign.center,
          style: JcfText.small,
        ),
        const SizedBox(height: 16),
        JcfCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.stWhatsNew, style: JcfText.eyebrow),
              const SizedBox(height: 6),
              Text(t.stWhatsNewBody, style: JcfText.small),
            ],
          ),
        ),
        const SizedBox(height: 12),
        JcfSettingsGroup(
          children: [
            JcfSettingsRow(
              key: const ValueKey('st-copy-details'),
              title: t.stCopyDetails,
              trailing: const Icon(
                Icons.copy_rounded,
                size: 20,
                color: JcfColors.blue600,
              ),
              onTap: () async {
                final text = supportDetailsText(
                  version: appVersion,
                  build: appBuildNumber,
                  device: ref.read(deviceDetailsProvider),
                  language: Localizations.localeOf(context).toLanguageTag(),
                );
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) settingsSnack(context, t.stDetailsCopied);
              },
            ),
            JcfSettingsRow(
              key: const ValueKey('st-licences'),
              title: t.stLicences,
              onTap: () => showLicensePage(
                context: context,
                applicationName: t.stFoundationName,
                applicationVersion: label,
                applicationIcon: const Padding(
                  padding: EdgeInsets.all(8),
                  child: JcfLogo(size: 48),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          t.stCopiedDetailsNote,
          textAlign: TextAlign.center,
          style: JcfText.meta,
        ),
      ],
    );
  }
}
