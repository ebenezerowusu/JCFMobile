import 'package:flutter/material.dart';

import 'tokens.dart';

/// Font families (bundled by the app in `apps/mobile/assets/fonts`).
class JcfTypography {
  JcfTypography._();

  /// Display and headings (canvas `--f-display`).
  static const displayFamily = 'Plus Jakarta Sans';
  static const headingFamily = displayFamily;

  /// Body, labels and forms.
  static const bodyFamily = 'Inter';
}

/// The type scale (canvas `.display`, `.h1`–`.h3`, `.body`, `.small`,
/// `.meta`, `.eyebrow`, `.t-title`, `.link`).
///
/// Use these instead of hand-writing sizes, and `copyWith` for one-off
/// changes such as colour on a dark background.
class JcfText {
  JcfText._();

  static const display = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 34,
    height: 1.08,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.68, // -.02em
    color: JcfColors.ink900,
  );

  static const h1 = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.42, // -.015em
    color: JcfColors.ink900,
  );

  static const h2 = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 21,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: JcfColors.ink900,
  );

  static const h3 = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: JcfColors.ink900,
  );

  /// Card and list titles.
  static const title = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: JcfColors.ink900,
  );

  /// App bar title.
  static const appBar = TextStyle(
    fontFamily: JcfTypography.displayFamily,
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: JcfColors.ink900,
  );

  static const body = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontSize: 15,
    height: 1.5,
    color: JcfColors.ink500,
  );

  static const small = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontSize: 13,
    height: 1.45,
    color: JcfColors.ink500,
  );

  static const meta = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontSize: 12,
    height: 1.4,
    color: JcfColors.ink400,
  );

  /// Upper-case it in code (`text.toUpperCase()`), never in translations.
  static const eyebrow = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.07, // .18em
    color: JcfColors.blue700,
  );

  static const link = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontWeight: FontWeight.w600,
    color: JcfColors.blue700,
  );

  /// Button labels.
  static const button = TextStyle(
    fontFamily: JcfTypography.bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
  );

  /// The scale as a Material [TextTheme], so stock widgets use it too.
  static TextTheme textTheme() => const TextTheme(
        displayLarge: display,
        displayMedium: display,
        displaySmall: h1,
        headlineLarge: h1,
        headlineMedium: h1,
        headlineSmall: h2,
        titleLarge: appBar,
        titleMedium: h3,
        titleSmall: title,
        bodyLarge: body,
        bodyMedium: TextStyle(
          fontFamily: JcfTypography.bodyFamily,
          fontSize: 14,
          height: 1.45,
          color: JcfColors.ink700,
        ),
        bodySmall: small,
        labelLarge: TextStyle(
          fontFamily: JcfTypography.bodyFamily,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        labelMedium: TextStyle(
          fontFamily: JcfTypography.bodyFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          fontFamily: JcfTypography.bodyFamily,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      );
}
