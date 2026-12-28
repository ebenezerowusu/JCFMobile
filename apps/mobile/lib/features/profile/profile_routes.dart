import 'package:go_router/go_router.dart';

import 'activity_screens.dart';
import 'card_screens.dart';
import 'profile_models.dart' show ActivityItem;
import 'profile_screens.dart';

/// Profile & membership (design 20). Fixed paths before parameters.
final profileRoutes = <RouteBase>[
  GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
  GoRoute(
    path: '/profile/personal',
    builder: (_, _) => const PersonalInfoScreen(),
  ),
  GoRoute(
    path: '/profile/contact',
    builder: (_, _) => const ContactInfoScreen(),
  ),
  GoRoute(
    path: '/profile/contact/email',
    builder: (_, _) => const EmailChangeScreen(),
  ),
  GoRoute(
    path: '/profile/centre',
    builder: (_, _) => const PreferredCentreScreen(),
  ),
  GoRoute(
    path: '/profile/review',
    builder: (_, _) => const ReviewChangesScreen(),
  ),
  GoRoute(
    path: '/profile/changes',
    builder: (_, _) => const ProfileChangesScreen(),
  ),
  GoRoute(
    path: '/profile/status',
    builder: (_, _) => const MembershipStatusScreen(),
  ),
  GoRoute(
    path: '/profile/card',
    builder: (_, _) => const MembershipCardScreen(),
  ),
  GoRoute(
    path: '/profile/card/qr',
    builder: (_, _) => const MembershipQrScreen(),
  ),
  GoRoute(
    path: '/profile/card/full',
    builder: (_, _) => const FullScreenQrScreen(),
  ),
  GoRoute(
    path: '/profile/activity',
    builder: (_, _) => const MyActivityScreen(),
  ),
  GoRoute(
    path: '/profile/activity/:source/:id',
    redirect: (_, state) {
      final source = state.pathParameters['source'] ?? '';
      final ok =
          RegExp(r'^[a-z]{3,16}$').hasMatch(source) &&
          RegExp(
            r'^[A-Za-z0-9-]{1,40}$',
          ).hasMatch(state.pathParameters['id'] ?? '');
      return ok ? null : '/profile/activity';
    },
    builder: (_, state) => ActivityDetailScreen(
      source: state.pathParameters['source']!,
      id: state.pathParameters['id']!,
      initial: state.extra is ActivityItem ? state.extra as ActivityItem : null,
    ),
  ),
];
