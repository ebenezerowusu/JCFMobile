import 'package:go_router/go_router.dart';

import '../settings/about_screens.dart';
import '../settings/privacy_screens.dart';
import 'support_screens.dart';

/// A short route-like name ("learn/continue"), never a full URL or ids.
String _screenName(String? raw) {
  final value = raw ?? '';
  return RegExp(r'^[a-z0-9/_-]{1,60}$').hasMatch(value) ? value : '';
}

/// Settings (design 21.9, 21.12–21.14) and help (22.18–22.20). The
/// settings home, language and notification permission keep their own
/// routes in router.dart.
final settingsSupportRoutes = <RouteBase>[
  GoRoute(
    path: '/settings/privacy',
    builder: (_, _) => const DataPrivacyScreen(),
  ),
  GoRoute(
    path: '/settings/privacy/delete-account',
    builder: (_, _) => const DeleteAccountScreen(),
  ),
  GoRoute(path: '/settings/about', builder: (_, _) => const AboutScreen()),
  GoRoute(
    path: '/settings/support',
    builder: (_, _) => const ContactSupportScreen(),
  ),
  GoRoute(
    path: '/settings/version',
    builder: (_, _) => const AppVersionScreen(),
  ),
  GoRoute(path: '/settings/help', builder: (_, _) => const HelpScreen()),
  GoRoute(
    path: '/settings/help/faq',
    builder: (_, state) =>
        FaqScreen(initialQuery: (state.uri.queryParameters['q'] ?? '').trim()),
  ),
  GoRoute(
    path: '/settings/help/report',
    builder: (_, state) => ReportProblemScreen(
      screen: _screenName(state.uri.queryParameters['screen']),
    ),
  ),
  GoRoute(
    path: '/settings/help/reports',
    builder: (_, _) => const MyReportsScreen(),
  ),
];
