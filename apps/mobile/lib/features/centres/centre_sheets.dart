import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'centre_finder_controller.dart';
import 'centre_models.dart';
import 'centre_services.dart';

void _failed(ScaffoldMessengerState messenger, AppLocalizations t) =>
    messenger.showSnackBar(SnackBar(content: Text(t.centreOpenFailed)));

/// The map apps offered on this platform: Apple Maps only on iPhone.
List<MapApp> mapAppsFor(TargetPlatform platform) => [
  MapApp.google,
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS)
    MapApp.apple,
  MapApp.waze,
];

String mapAppName(AppLocalizations t, MapApp app) => switch (app) {
  MapApp.google => t.centreGoogleMaps,
  MapApp.apple => t.centreAppleMaps,
  MapApp.waze => t.centreWaze,
};

/// Get directions (design 14.8): directions open in the map app the person
/// already uses; we don't build navigation. A remembered app ("Always use
/// this app") opens straight away.
Future<void> showDirections(
  BuildContext context,
  WidgetRef ref,
  Centre centre, {
  TargetPlatform? platform,
}) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final launcher = ref.read(centreLauncherProvider);
  final prefs = ref.read(centrePrefsProvider);
  final query = [
    centre.address,
    centre.city,
    centre.country,
  ].where((s) => s.isNotEmpty).join(', ');
  Future<void> go(MapApp app) async {
    final ok = await launcher.directions(
      app,
      latitude: centre.latitude,
      longitude: centre.longitude,
      query: query.isEmpty ? centre.name : query,
    );
    if (!ok) _failed(messenger, t);
  }

  final remembered = await prefs.preferredMapApp();
  if (remembered != null) {
    await go(remembered);
    return;
  }
  if (!context.mounted) return;
  var always = false;
  final apps = mapAppsFor(platform ?? defaultTargetPlatform);
  final picked = await showJcfSheet<MapApp>(
    context: context,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setSheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  t.centreDirectionsTo(centre.name),
                  style: JcfText.h2,
                ),
              ),
              if (query.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(query, style: JcfText.small),
              ],
              const SizedBox(height: 12),
              for (final app in apps)
                JcfListRow(
                  key: ValueKey('map-app-${app.name}'),
                  leading: JcfIconTile(
                    icon: Icons.map_outlined,
                    tone: switch (app) {
                      MapApp.google => JcfTone.green,
                      MapApp.apple => JcfTone.blue,
                      MapApp.waze => JcfTone.teal,
                    },
                    size: 40,
                    rounded: true,
                  ),
                  title: mapAppName(t, app),
                  showChevron: true,
                  onTap: () => Navigator.of(sheet).pop(app),
                ),
              if (query.isNotEmpty)
                JcfButton(
                  key: const ValueKey('copy-address'),
                  label: t.centreCopyAddress,
                  icon: Icons.copy_rounded,
                  variant: JcfButtonVariant.ghost,
                  onPressed: () async {
                    await ref.read(centreLauncherProvider).copy(query);
                    messenger.showSnackBar(
                      SnackBar(content: Text(t.centreAddressCopied)),
                    );
                  },
                ),
              CheckboxListTile(
                key: const ValueKey('always-use-app'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: always,
                onChanged: (v) => setSheet(() => always = v ?? false),
                title: Text(t.centreAlwaysUseApp, style: JcfText.body),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (picked == null) return;
  if (always) await prefs.setPreferredMapApp(picked);
  await go(picked);
}

/// Call the centre (design 14.9). Inside office hours the phone dials at
/// once; outside them a sheet warns and offers an email instead.
Future<void> callCentre(
  BuildContext context,
  WidgetRef ref,
  Centre centre,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final launcher = ref.read(centreLauncherProvider);
  Future<void> dial() async {
    if (!await launcher.call(centre.phone)) _failed(messenger, t);
  }

  final office = centre.office;
  if (office == null || office.openNow) {
    await dial();
    return;
  }
  final locale = Localizations.localeOf(context).toString();
  final next = office.nextOpen?.toLocal();
  final choice = await showJcfSheet<String>(
    context: context,
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: t.centreCallTitle(centre.name),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: JcfIconTile(
                  icon: Icons.schedule_rounded,
                  tone: JcfTone.orange,
                  rounded: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(t.centreCallTitle(centre.name), style: JcfText.h2),
              const SizedBox(height: 4),
              Text(centre.phone, style: JcfText.title),
              const SizedBox(height: 12),
              JcfNote(
                tone: JcfTone.orange,
                child: Text(
                  next == null
                      ? t.centreOfficeClosed
                      : t.centreOfficeClosedNext(
                          '${DateFormat.EEEE(locale).format(next)} '
                          '${DateFormat.jm(locale).format(next)}',
                        ),
                  style: JcfText.small,
                ),
              ),
              const SizedBox(height: 16),
              if (centre.email.isNotEmpty) ...[
                JcfButton(
                  key: const ValueKey('call-email-instead'),
                  label: t.centreEmailInstead,
                  onPressed: () => Navigator.of(sheet).pop('email'),
                ),
                const SizedBox(height: 8),
              ],
              JcfButton(
                key: const ValueKey('call-anyway'),
                label: t.centreCallAnyway,
                variant: JcfButtonVariant.outline,
                onPressed: () => Navigator.of(sheet).pop('call'),
              ),
              const SizedBox(height: 8),
              JcfButton(
                label: t.centreCancel,
                variant: JcfButtonVariant.ghost,
                onPressed: () => Navigator.of(sheet).pop(),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (choice == 'call') await dial();
  if (choice == 'email') {
    if (!await launcher.email(centre.email)) _failed(messenger, t);
  }
}

/// Follow or unfollow (14.5, 14.10; D-47). A guest is asked to sign in.
/// Returns the new state, or null when nothing changed.
Future<bool?> toggleCentreFollow(
  BuildContext context,
  WidgetRef ref,
  Centre centre,
) async {
  final t = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  if (!ref.read(isLoggedInProvider)) {
    messenger.showSnackBar(SnackBar(content: Text(t.centreFollowSignIn)));
    return null;
  }
  try {
    final now = await ref
        .read(centreRepositoryProvider)
        .setFollowing(centre.id, !centre.isFollowing);
    ref.invalidate(centreDetailProvider(centre.id));
    ref.invalidate(centreListProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          now ? t.centreFollowed(centre.name) : t.centreUnfollowed(centre.name),
        ),
      ),
    );
    return now;
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(t.genericError)));
    return null;
  }
}
