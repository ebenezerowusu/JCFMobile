import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

export 'tokens.dart';
export 'typography.dart';

/// The app theme, built from the Design Foundations tokens so stock
/// Material widgets (buttons, fields, chips, switches, sheets) already
/// look like the canvas before any screen styles them.
class JcfTheme {
  JcfTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: JcfColors.blue600,
      brightness: Brightness.light,
    ).copyWith(
      primary: JcfColors.blue600,
      onPrimary: Colors.white,
      primaryContainer: JcfColors.sky100,
      onPrimaryContainer: JcfColors.blue800,
      secondary: JcfColors.blue700,
      onSecondary: Colors.white,
      tertiary: JcfColors.gold,
      error: JcfColors.rose,
      onError: Colors.white,
      surface: JcfColors.white,
      onSurface: JcfColors.ink900,
      onSurfaceVariant: JcfColors.ink500,
      outline: JcfColors.line,
      outlineVariant: JcfColors.line,
      surfaceContainerLowest: JcfColors.white,
      surfaceContainerLow: JcfColors.sky25,
      surfaceContainer: JcfColors.sky50,
      surfaceContainerHigh: JcfColors.sky100,
      surfaceContainerHighest: JcfColors.sky100,
    );

    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(JcfRadii.md)),
    );
    const buttonSize = Size(64, 52);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 22);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: JcfTypography.bodyFamily,
      textTheme: JcfText.textTheme(),
      scaffoldBackgroundColor: JcfColors.sky25,
      dividerTheme: const DividerThemeData(
        color: JcfColors.line,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: JcfColors.sky25,
        foregroundColor: JcfColors.ink900,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: JcfText.appBar,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: JcfColors.blue600,
          foregroundColor: Colors.white,
          disabledBackgroundColor: JcfColors.blue600.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: JcfText.button,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: JcfColors.blue600,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: JcfText.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: JcfColors.white,
          foregroundColor: JcfColors.blue700,
          side: const BorderSide(color: JcfColors.blue600, width: 1.6),
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: JcfText.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: JcfColors.blue700,
          minimumSize: const Size(48, 44),
          textStyle: JcfText.button.copyWith(fontSize: 15),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: JcfColors.ink900,
          minimumSize: const Size(44, 44),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: JcfColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        hintStyle: JcfText.body.copyWith(color: JcfColors.ink400),
        labelStyle: JcfText.small.copyWith(
            color: JcfColors.ink900, fontWeight: FontWeight.w600),
        border: _fieldBorder(JcfColors.line),
        enabledBorder: _fieldBorder(JcfColors.line),
        focusedBorder: _fieldBorder(JcfColors.blue600),
        errorBorder: _fieldBorder(JcfColors.rose),
        focusedErrorBorder: _fieldBorder(JcfColors.rose),
        errorStyle: JcfText.small.copyWith(color: JcfColors.rose),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: JcfColors.white,
        selectedColor: JcfColors.blue600,
        disabledColor: JcfColors.sky50,
        side: const BorderSide(color: JcfColors.line),
        shape: const StadiumBorder(),
        labelStyle: JcfText.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: JcfColors.ink700),
        secondaryLabelStyle: JcfText.body.copyWith(
            fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        showCheckmark: false,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? JcfColors.blue600
                : const Color(0xFFCFD8E8)),
        trackOutlineColor:
            const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: JcfColors.blue600,
        linearTrackColor: JcfColors.sky100,
        circularTrackColor: JcfColors.sky100,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: JcfColors.white,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: JcfColors.white,
        showDragHandle: true,
        dragHandleColor: JcfColors.sky200,
        dragHandleSize: Size(40, 4),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(JcfRadii.xl)),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: JcfColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(JcfRadii.lg)),
        ),
        titleTextStyle: JcfText.h2,
        contentTextStyle: JcfText.body,
      ),
      cardTheme: const CardThemeData(
        color: JcfColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(JcfRadii.lg)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: JcfColors.ink900,
        contentTextStyle: JcfText.small.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(JcfRadii.sm)),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: JcfColors.ink500,
        titleTextStyle: JcfText.title,
        subtitleTextStyle: JcfText.small,
        minVerticalPadding: 14,
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(JcfRadii.md)),
        borderSide: BorderSide(color: color, width: 1.5),
      );
}
