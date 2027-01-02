import 'package:flutter/foundation.dart';

/// App configuration. The JIVA API's `v1/` root; sign-in lives beside it
/// at `/_allauth/app/v1/`. Override at build time with:
///   flutter run --dart-define=API_BASE_URL=https://jiva-api-staging-ac9cdc84.up.railway.app/v1/
///
/// Defaults target a local backend: Android emulator reaches the host at
/// 10.0.2.2; use http://localhost:8000/v1/ for iOS simulator / desktop.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/v1/',
);

/// The build's marketing version (pubspec `version`, before the `+`).
/// Flutter passes it to every build as FLUTTER_BUILD_NAME, so no plugin is
/// needed to read it. Empty in tests, where nothing is sent.
const String appVersion = String.fromEnvironment('FLUTTER_BUILD_NAME');

/// 'ios' or 'android', for the store link and version check.
String get appPlatform => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 'ios',
  TargetPlatform.android => 'android',
  _ => defaultTargetPlatform.name,
};

/// The foundation's website for centres: since design 14, "Find a centre"
/// opens the in-app finder (D-95), and this is only its fallback when the
/// finder cannot load, and "Contact the foundation" (14.3). Override with
/// --dart-define=FIND_CENTRE_URL=...
const String findCentreUrl = String.fromEnvironment(
  'FIND_CENTRE_URL',
  defaultValue: 'https://www.jancosmicfoundation.org',
);

/// The build number (pubspec `version`, after the `+`), passed to every
/// build as FLUTTER_BUILD_NUMBER. Empty in tests.
const String appBuildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER');

/// Where a payment's checkout page sends the person back to: the app's own
/// link, which the in-app checkout recognises and closes on. JIVA accepts
/// only return addresses it lists (PAYMENT_RETURN_ORIGINS). Override with
/// --dart-define=PAYMENT_RETURN_URL=...
const String paymentReturnUrl = String.fromEnvironment(
  'PAYMENT_RETURN_URL',
  defaultValue: 'jiva://payments/return',
);
