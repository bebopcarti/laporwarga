import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  static const display = 'Fraunces';
  static const body = 'PlusJakartaSans';
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.celadon).copyWith(
    primary: AppColors.celadon,
    onPrimary: Colors.white,
    secondary: AppColors.hinoki,
    onSecondary: AppColors.ink,
    surface: AppColors.porcelain,
    onSurface: AppColors.ink,
    error: const Color(0xFF914C43),
  );

  TextStyle display(double size) => TextStyle(
        fontFamily: AppFonts.display,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: 1.2,
      );
  TextStyle body(double size,
          [FontWeight weight = FontWeight.w400, Color color = AppColors.ink]) =>
      TextStyle(
          fontFamily: AppFonts.body,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: 1.45);

  OutlineInputBorder outline(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    scaffoldBackgroundColor: AppColors.mist,
    textTheme: TextTheme(
      displaySmall: display(30),
      headlineSmall: display(23),
      titleLarge: display(21),
      titleMedium: body(16, FontWeight.w700),
      titleSmall: body(14, FontWeight.w600),
      bodyLarge: body(16),
      bodyMedium: body(14),
      bodySmall: body(12.5, FontWeight.w500, AppColors.muted),
      labelLarge: body(14, FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.mist,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      titleTextStyle: display(20),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.porcelain,
      contentPadding: const EdgeInsets.all(16),
      border: outline(AppColors.border),
      enabledBorder: outline(AppColors.border),
      focusedBorder: outline(AppColors.celadon, 1.8),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        textStyle: body(14, FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.porcelain,
      selectedColor: AppColors.sage,
      side: const BorderSide(color: AppColors.border),
      labelStyle: body(13, FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
