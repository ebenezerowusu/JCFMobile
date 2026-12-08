import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'app/router.dart';
import 'core/locale_prefs.dart';
import 'features/alarm/alarm_controller.dart';
import 'features/alarm/alarm_scheduler.dart';
import 'features/downloads/download_controller.dart';
import 'features/engagement/notification_routes.dart';
import 'features/practice/practice_reminders.dart';
import 'features/player/media_engine.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();
  // Background teaching audio and its lock-screen controls (Learn phase
  // 2). A failure costs only the background session, never the app.
  try {
    await initBackgroundAudio();
  } catch (_) {}
  runApp(const ProviderScope(child: JcfApp()));
}

/// The bundled fonts are SIL Open Font License; the licence travels with
/// them and shows on the app's licences page.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Inter', 'assets/fonts/OFL-Inter.txt'),
      ('Plus Jakarta Sans', 'assets/fonts/OFL-PlusJakartaSans.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(file));
    }
  });
}

class JcfApp extends ConsumerStatefulWidget {
  const JcfApp({super.key});

  @override
  ConsumerState<JcfApp> createState() => _JcfAppState();
}

class _JcfAppState extends ConsumerState<JcfApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  NotificationTapRouter? _pushTaps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startServices());
  }

  /// Downloads pick up transfers that ran while the app was away, and an
  /// alarm that opened the app starts its chant (designs 5.19–5.21).
  Future<void> _startServices() async {
    ref.read(downloadControllerProvider.notifier).ensureLoaded().ignore();
    final launch = await ref
        .read(alarmControllerProvider.notifier)
        .start(_onAlarm);
    if (launch != null) _onAlarm(launch);
    await _listenForReminders();
    await _listenForPushTaps();
  }

  /// A tapped push (design 13) opens what it is about, through the
  /// allowlisted notification router — including the tap that launched
  /// the app from cold, which waits for the splash to hand over.
  Future<void> _listenForPushTaps() async {
    _pushTaps = NotificationTapRouter(
      ref.read(notificationTapSourceProvider),
      (route) => _afterStartup(() => appRouter.push(route)),
    );
    await _pushTaps!.start();
  }

  @override
  void dispose() {
    _pushTaps?.dispose();
    super.dispose();
  }

  /// A practice reminder (design 6.16) opens the Practice tab, whether
  /// tapped while the app runs or launching it.
  Future<void> _listenForReminders() async {
    final scheduler = ref.read(alarmSchedulerProvider);
    if (scheduler is! LocalNotificationsAlarmScheduler) return;
    void open(String payload) {
      final route = routeForNotificationPayload(payload);
      if (route != null) _afterStartup(() => appRouter.go(route));
    }

    scheduler.onOtherTap = open;
    try {
      final payload = await scheduler.otherLaunchPayload();
      if (payload != null) open(payload);
    } catch (_) {}
  }

  Future<void> _onAlarm(AlarmLaunch launch) async {
    final alarms = ref.read(alarmControllerProvider.notifier);
    if (!await alarms.handleLaunch(launch) || !mounted) return;
    _afterStartup(() {
      appRouter.push('/player/chant');
      final context = _messenger.currentContext;
      final snooze = ref.read(alarmControllerProvider).alarm?.snooze ?? false;
      if (context == null || !snooze) return;
      final t = AppLocalizations.of(context)!;
      _messenger.currentState?.showSnackBar(
        SnackBar(
          content: Text(t.alarmRinging),
          duration: const Duration(minutes: 2),
          action: SnackBarAction(
            label: t.alarmSnoozeAction,
            onPressed: () => alarms.snooze().ignore(),
          ),
        ),
      );
    });
  }

  /// Runs [then] once the splash and bootstrap have handed over, so the
  /// chant player is not replaced by the first route.
  void _afterStartup(VoidCallback then) {
    bool starting() {
      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      return path.isEmpty || path == '/splash';
    }

    if (!starting()) {
      then();
      return;
    }
    late VoidCallback listener;
    listener = () {
      if (starting()) return;
      appRouter.routerDelegate.removeListener(listener);
      then();
    };
    appRouter.routerDelegate.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(appLocaleProvider);
    return MaterialApp.router(
      title: 'JCF App',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      theme: JcfTheme.light(),
      locale: locale, // null -> follow the device locale
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
