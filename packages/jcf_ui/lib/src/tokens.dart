import 'package:flutter/material.dart';

/// Design Foundations — colour tokens.
///
/// The source of truth is the "Foundations" page of the JCF App design
/// canvas (design system v1, `jcf.css`). Names follow the canvas so a
/// value can be checked against it at a glance: `sky25` is `--sky-25`.
class JcfColors {
  JcfColors._();

  // --- Sky (light surfaces) ----------------------------------------------
  static const sky25 = Color(0xFFF7FAFF); // screen background
  static const sky50 = Color(0xFFF0F5FE); // info panels, selected rows
  static const sky100 = Color(0xFFE4EEFD); // soft fills, tiles, tracks
  static const sky200 = Color(0xFFCFE0FB);
  static const sky300 = Color(0xFFA9C6F5);

  // --- Blue (action) -------------------------------------------------------
  static const blue500 = Color(0xFF3B78F2);
  static const blue600 = Color(0xFF2E6BF0); // primary actions, focus
  static const blue700 = Color(0xFF1F55D0); // links, eyebrows, active tab
  static const blue800 = Color(0xFF173FA0);

  // --- Cosmic (brand darks: splash, heroes, update screen) -----------------
  static const cosmic900 = Color(0xFF060E4A);
  static const cosmic800 = Color(0xFF0B1C6E);
  static const cosmic600 = Color(0xFF1230B4);

  // --- Ink (text) ------------------------------------------------------------
  static const ink900 = Color(0xFF0B1B4D); // headings, primary text
  static const ink700 = Color(0xFF2A3A66); // body on cards, chip labels
  static const ink500 = Color(0xFF4D5B80); // body, supporting text
  static const ink400 = Color(0xFF66739A); // meta, inactive tabs

  // --- Neutrals --------------------------------------------------------------
  static const line = Color(0xFFDCE6F7); // borders, dividers
  static const white = Color(0xFFFFFFFF);

  // --- Semantic --------------------------------------------------------------
  static const orange = Color(0xFFE07B12);
  static const orange50 = Color(0xFFFFF1E2);
  static const warnInk = Color(0xFF9A4A00);
  static const green = Color(0xFF1E8E50);
  static const green50 = Color(0xFFE3F5EA);
  static const greenInk = Color(0xFF14683A);
  static const purple = Color(0xFF6C4CD0);
  static const purple50 = Color(0xFFEFEAFD);
  static const purpleInk = Color(0xFF4B2FA8);
  static const teal = Color(0xFF0F8FB3);
  static const teal50 = Color(0xFFE0F4FA);
  static const rose = Color(0xFFD23C4E);
  static const rose50 = Color(0xFFFDE7EA);
  static const gold = Color(0xFFC98A12);
  static const gold50 = Color(0xFFFDF3DC);
  static const live = Color(0xFFE0262D);

  // --- Legacy names ------------------------------------------------------
  // The pre-canvas palette, kept as aliases of their canvas equivalents so
  // existing screens move to the new look without a mass rename. Prefer
  // the canvas names above in new code.
  static const skyPrimary = blue600;
  static const skySurface = sky50;
  static const inkOnLight = ink900;
  static const cosmicDeep = cosmic900;
  static const cosmicBlue = cosmic600;
  static const heroNavy = cosmic800;
  static const pageCream = sky25;
  static const headingInk = ink900;
  static const bodyText = ink700;
  static const mutedText = ink400;
  static const articleLink = blue700;
}

/// Corner radii (canvas `--r-*`).
class JcfRadii {
  JcfRadii._();

  static const sm = 12.0; // tiles, small thumbs
  static const md = 16.0; // buttons, fields, info panels
  static const lg = 20.0; // cards
  static const xl = 28.0; // sheets
  static const pill = 999.0; // chips, badges, small buttons
}

/// Elevation (canvas `--shadow-*`). Two soft layers rather than Material
/// elevation, which reads grey on the light sky background.
class JcfShadows {
  JcfShadows._();

  /// Cards and floating controls.
  static const s1 = [
    BoxShadow(color: Color(0x0F0B1B4D), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x120B1B4D), blurRadius: 20, offset: Offset(0, 6)),
  ];

  /// Dialogs, raised media and illustration bubbles.
  static const s2 = [
    BoxShadow(color: Color(0x290B1B4D), blurRadius: 44, offset: Offset(0, 18)),
  ];

  /// The primary button's coloured glow.
  static const primary = [
    BoxShadow(color: Color(0x472E6BF0), blurRadius: 20, offset: Offset(0, 8)),
  ];

  /// Sheets, cast upwards.
  static const sheet = [
    BoxShadow(
        color: Color(0x1F0B1B4D), blurRadius: 40, offset: Offset(0, -10)),
  ];
}

/// Spacing used across screens.
class JcfSpacing {
  JcfSpacing._();

  /// Side margin of a screen (canvas `.pad`).
  static const gutter = 20.0;

  /// The smallest tap target (accessibility).
  static const minTap = 48.0;
}
