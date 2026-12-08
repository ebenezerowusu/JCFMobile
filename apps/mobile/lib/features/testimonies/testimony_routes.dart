import 'package:go_router/go_router.dart';

import 'testimony_screens.dart';

/// Testimonies (design 17). Fixed paths before `/testimonies/:id`.
String? _badId(GoRouterState state, String fallback) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null ? fallback : null;

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final testimonyRoutes = <RouteBase>[
  GoRoute(path: '/testimonies', builder: (_, _) => const TestimoniesScreen()),
  GoRoute(
    path: '/testimonies/new',
    builder: (_, _) => const TestimonyNewScreen(),
  ),
  GoRoute(
    path: '/testimonies/sent',
    builder: (_, _) => const TestimonySentScreen(),
  ),
  GoRoute(
    path: '/testimonies/mine',
    builder: (_, _) => const MyTestimoniesScreen(),
  ),
  GoRoute(
    path: '/testimonies/mine/:id',
    redirect: (_, state) => _badId(state, '/testimonies/mine'),
    builder: (_, state) => MyTestimonyScreen(testimonyId: _id(state)),
  ),
  GoRoute(
    path: '/testimonies/:id',
    redirect: (_, state) => _badId(state, '/testimonies'),
    builder: (_, state) => TestimonyDetailScreen(testimonyId: _id(state)),
  ),
];
