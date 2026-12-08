import 'package:go_router/go_router.dart';

import '../payments/payment_models.dart';

import 'my_registrations_screen.dart';
import 'receipt_screen.dart';
import 'registration_cards_screen.dart';
import 'registration_confirmation_screen.dart';
import 'registration_detail_screen.dart';
import 'registration_payment.dart';

/// My registrations under the Programs tab (7.24–7.28):
/// `/programs/registrations[?tab=past]`, `…/<reference>` and
/// `…/<reference>/receipt`. Listed before `:slug`, which would otherwise
/// take "registrations".
GoRoute myRegistrationsTabRoute() => GoRoute(
  path: 'registrations',
  builder: (_, state) => MyRegistrationsScreen(
    initialTab: state.uri.queryParameters['tab'] == 'past'
        ? RegistrationsTab.past
        : RegistrationsTab.upcoming,
  ),
  routes: [
    GoRoute(
      path: ':ref',
      builder: (_, state) =>
          RegistrationDetailScreen(reference: state.pathParameters['ref']!),
      routes: [
        GoRoute(
          path: 'receipt',
          builder: (_, state) =>
              ReceiptScreen(reference: state.pathParameters['ref']!),
        ),
      ],
    ),
  ],
);

/// The QR cards (7.23) above the tab bar: full screen, dark, for the gate.
/// A top-level route listed before the tab shell.
GoRoute registrationCardsTopRoute() => GoRoute(
  path: '/programs/registrations/:ref/cards',
  builder: (_, state) => RegistrationCardsScreen(
    reference: state.pathParameters['ref']!,
    person: int.tryParse(state.uri.queryParameters['person'] ?? ''),
  ),
);

/// Paying (7.17–7.21) and the confirmation (7.22) above the tab bar: full
/// screen. Top-level routes listed before the tab shell.
List<GoRoute> registrationPaymentTopRoutes() => [
  GoRoute(
    path: '/programs/registrations/:ref/pay',
    builder: (_, state) => RegistrationPayScreen(
      reference: state.pathParameters['ref']!,
      channel: PaymentChannel.fromWire(state.uri.queryParameters['channel']),
    ),
  ),
  GoRoute(
    path: '/programs/registrations/:ref/confirmed',
    builder: (_, state) =>
        RegistrationConfirmationScreen(reference: state.pathParameters['ref']!),
  ),
];
