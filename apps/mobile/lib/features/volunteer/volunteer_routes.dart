import 'package:go_router/go_router.dart';

import 'volunteer_hours_screens.dart';
import 'volunteer_models.dart';
import 'volunteer_screens.dart';
import 'volunteer_shift_screens.dart';

/// Volunteering (design 16). Fixed paths before the `:id` ones.
String? _badId(GoRouterState state, String fallback) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null ? fallback : null;

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final volunteerRoutes = <RouteBase>[
  GoRoute(path: '/volunteer', builder: (_, _) => const VolunteerHomeScreen()),
  GoRoute(
    path: '/volunteer/opportunities',
    builder: (_, _) => const VolOpportunitiesScreen(),
  ),
  GoRoute(
    path: '/volunteer/opportunities/:id',
    redirect: (_, state) => _badId(state, '/volunteer/opportunities'),
    builder: (_, state) => VolOpportunityScreen(opportunityId: _id(state)),
    routes: [
      GoRoute(
        path: 'signup',
        builder: (_, state) => VolSignUpScreen(opportunityId: _id(state)),
      ),
      GoRoute(
        path: 'thanks',
        // Opened only right after signing up; a deep link has nothing to
        // thank for, so it shows the shifts instead.
        redirect: (_, state) =>
            state.extra is List<VolSignup> ? null : '/volunteer/shifts',
        builder: (_, state) =>
            VolThanksScreen(signups: state.extra as List<VolSignup>),
      ),
    ],
  ),
  GoRoute(
    path: '/volunteer/shifts',
    builder: (_, _) => const VolMyShiftsScreen(),
  ),
  GoRoute(
    path: '/volunteer/shifts/:id',
    redirect: (_, state) => _badId(state, '/volunteer/shifts'),
    builder: (_, state) => VolShiftScreen(signupId: _id(state)),
  ),
  GoRoute(path: '/volunteer/hours', builder: (_, _) => const VolHoursScreen()),
  GoRoute(
    path: '/volunteer/hours/log',
    builder: (_, _) => const VolLogHoursScreen(),
  ),
  GoRoute(
    path: '/volunteer/summary',
    builder: (_, state) => VolSummaryScreen(
      year: int.tryParse(state.uri.queryParameters['year'] ?? ''),
    ),
  ),
];
