import 'package:go_router/go_router.dart';

import 'consultation_booking_screen.dart';
import 'consultation_change_screens.dart';
import 'consultation_detail_screen.dart';
import 'consultation_models.dart';
import 'consultations_home_screen.dart';
import 'my_consultations_screen.dart';

/// Consultations (design 11). The fixed paths come before
/// `/consultations/:id` so they are not read as an id. `/appointments`,
/// the old entry point, lands on the home.
String? _badId(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') == null
    ? '/consultations'
    : null;

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

final consultationRoutes = <RouteBase>[
  GoRoute(path: '/appointments', redirect: (_, _) => '/consultations'),
  GoRoute(
    path: '/consultations',
    builder: (_, _) => const ConsultationsHomeScreen(),
  ),
  GoRoute(
    path: '/consultations/info',
    builder: (_, _) => const ConsultationInfoScreen(),
  ),
  GoRoute(
    path: '/consultations/book',
    builder: (_, state) => ConsultationBookingScreen(
      followUp: state.extra is Consultation
          ? state.extra as Consultation
          : null,
    ),
  ),
  GoRoute(
    path: '/consultations/mine',
    builder: (_, state) =>
        MyConsultationsScreen(past: state.uri.queryParameters['tab'] == 'past'),
  ),
  GoRoute(
    path: '/consultations/:id',
    redirect: (_, state) => _badId(state),
    builder: (_, state) => ConsultationDetailScreen(consultationId: _id(state)),
    routes: [
      GoRoute(
        path: 'sent',
        builder: (_, state) => ConsultationSentScreen(
          consultationId: _id(state),
          initial: state.extra is Consultation
              ? state.extra as Consultation
              : null,
        ),
      ),
      GoRoute(
        path: 'reschedule',
        builder: (_, state) =>
            ConsultationRescheduleScreen(consultationId: _id(state)),
      ),
      GoRoute(
        path: 'cancel',
        builder: (_, state) =>
            ConsultationCancelScreen(consultationId: _id(state)),
      ),
      GoRoute(
        path: 'join',
        builder: (_, state) =>
            ConsultationJoinScreen(consultationId: _id(state)),
      ),
    ],
  ),
];
