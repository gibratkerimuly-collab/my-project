import 'package:flutter/material.dart';
import 'colors.dart';

/// Text styles from the Figma "Text styles" frame (Inter, 393 × 852 layout).
class WText {
  WText._();
  static const _f = 'Inter';

  /// Display 36/40 — uppercase hero headlines.
  static const display = TextStyle(
      fontFamily: _f, fontSize: 36, height: 40 / 36, fontWeight: FontWeight.w800,
      letterSpacing: -1.2, color: WColors.deepBlue);

  /// H1 28/34
  static const h1 = TextStyle(
      fontFamily: _f, fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w700,
      letterSpacing: -0.6, color: WColors.deepBlue);

  /// H2 22/28
  static const h2 = TextStyle(
      fontFamily: _f, fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700,
      letterSpacing: -0.3, color: WColors.deepBlue);

  /// H3 18/24
  static const h3 = TextStyle(
      fontFamily: _f, fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600,
      color: WColors.deepBlue);

  /// Body 15/22
  static const body = TextStyle(
      fontFamily: _f, fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400,
      color: WColors.deepBlue);

  static const bodyMuted = TextStyle(
      fontFamily: _f, fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400,
      color: WColors.muted);

  static const label = TextStyle(
      fontFamily: _f, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500,
      color: WColors.deepBlue);

  /// Caption 12/16 — uppercase overlines.
  static const caption = TextStyle(
      fontFamily: _f, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500,
      letterSpacing: 0.5, color: WColors.deepBlue);

  static const price = TextStyle(
      fontFamily: _f, fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700,
      color: WColors.coral);

  static const button = TextStyle(
      fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2);
}

ThemeData buildWayfaTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: WColors.coral,
    onPrimary: WColors.white,
    secondary: WColors.deepBlue,
    onSecondary: WColors.white,
    error: WColors.coral,
    onError: WColors.white,
    surface: WColors.white,
    onSurface: WColors.deepBlue,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: WColors.ivory,
    canvasColor: WColors.ivory,
    dividerColor: WColors.softGray,
    splashFactory: InkRipple.splashFactory,
    textTheme: const TextTheme(
      bodyMedium: WText.body,
      bodyLarge: WText.body,
      titleMedium: WText.h3,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(WColors.white),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? WColors.deepBlue : WColors.softGray),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: WColors.white,
      headerBackgroundColor: WColors.deepBlue,
      headerForegroundColor: WColors.white,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: WColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: WColors.deepBlue,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(fontFamily: 'Inter', color: WColors.white, fontSize: 14),
    ),
  );
}
