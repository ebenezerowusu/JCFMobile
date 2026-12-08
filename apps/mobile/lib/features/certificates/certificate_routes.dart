import 'package:go_router/go_router.dart';

import 'certificate_models.dart';
import 'certificate_screens.dart';
import 'verify_screens.dart';

/// Certificates under the Practice tab (6.19–6.21): `/practice/
/// certificates` and `/practice/certificates/<code>`.
GoRoute certificateTabRoute() => GoRoute(
  path: 'certificates',
  builder: (_, _) => const CertificatesScreen(),
  routes: [
    GoRoute(
      path: ':code',
      redirect: (_, state) =>
          findCertificateCode(state.pathParameters['code'] ?? '') == null
          ? certificatesRoute
          : null,
      builder: (_, state) => CertificateDetailScreen(
        code: findCertificateCode(state.pathParameters['code']!)!,
      ),
    ),
  ],
);

/// Verification above the tab bar (6.22): the scanner, and a result —
/// also what a `/verify/<code>` link opens. Public: no sign-in needed.
List<GoRoute> verifyRoutes() => [
  GoRoute(
    path: verifyScannerRoute,
    builder: (_, _) => const VerifyScannerScreen(),
  ),
  GoRoute(
    path: '/verify/:code',
    builder: (_, state) {
      final code = findCertificateCode(state.pathParameters['code'] ?? '');
      return code == null
          ? const VerifyScannerScreen()
          : VerifyResultScreen(code: code);
    },
  ),
];
