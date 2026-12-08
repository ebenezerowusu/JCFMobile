import 'package:go_router/go_router.dart';

import 'guidance_detail_screen.dart';
import 'guidance_models.dart';
import 'guidance_new_screen.dart';
import 'guidance_screens.dart';

/// Guidance requests (design 12). Fixed paths before `/guidance/:id`.
String? _badId(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null ? '/guidance' : null;

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final guidanceRoutes = <RouteBase>[
  GoRoute(path: '/guidance', builder: (_, _) => const GuidanceHomeScreen()),
  GoRoute(
    path: '/guidance/new',
    builder: (_, state) => GuidanceNewScreen(
      followUp: state.extra is GuidanceRequest
          ? state.extra as GuidanceRequest
          : null,
    ),
  ),
  GoRoute(path: '/guidance/mine', builder: (_, _) => const MyGuidanceScreen()),
  GoRoute(
    path: '/guidance/:id',
    redirect: (_, state) => _badId(state),
    builder: (_, state) => GuidanceDetailScreen(requestId: _id(state)),
    routes: [
      GoRoute(
        path: 'sent',
        builder: (_, state) => GuidanceSentScreen(
          requestId: _id(state),
          initial: state.extra is GuidanceRequest
              ? state.extra as GuidanceRequest
              : null,
        ),
      ),
    ],
  ),
];
