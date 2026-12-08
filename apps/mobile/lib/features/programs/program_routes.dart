import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import 'program_discover_models.dart';
import 'program_finder_screen.dart';
import 'program_list_screen.dart';
import 'program_search_screen.dart';
import 'registration_wizard_screen.dart';

/// Programs discover under the Programs tab (7.2, 7.3, 7.5):
/// `/programs/search`, `/programs/find` and `/programs/browse?type=…`.
/// Listed before `:slug`, which would otherwise take these names.
List<GoRoute> programDiscoverRoutes() => [
  GoRoute(path: 'search', builder: (_, _) => const ProgramSearchScreen()),
  GoRoute(path: 'find', builder: (_, _) => const ProgramFinderScreen()),
  GoRoute(
    path: 'browse',
    builder: (_, state) => ProgramListScreen(
      key: ValueKey(state.uri.query),
      initial: ProgramQuery.fromParams(state.uri.queryParameters),
    ),
  ),
];

/// The registration wizard (7.8–7.16) above the tab bar: full screen.
/// A top-level route listed before the tab shell.
GoRoute registrationWizardTopRoute() => GoRoute(
  path: '/programs/:slug/register',
  builder: (_, state) =>
      RegistrationWizardScreen(slug: state.pathParameters['slug']!),
);
