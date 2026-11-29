import 'package:flutter/material.dart';

/// All the colors of the "Ocean and sand" palette in one place.
class AppColors {
  static const Color ocean = Color(0xFF1E6091); // main color
  static const Color oceanDark = Color(0xFF174D75); // cards on blue headers
  static const Color sand = Color(0xFFF2C57C); // highlights
  static const Color sandLight = Color(0xFFFBEBCF);
  static const Color navy = Color(0xFF0B2239); // text
  static const Color background = Color(0xFFFBF7EF);
  static const Color border = Color(0xFFEAE2D2);
  static const Color muted = Color(0xFF4F5D6E);
  static const Color lightText = Color(0xFFD6E6F2); // text on blue
  static const Color error = Color(0xFFC62F22);
  static const Color success = Color(0xFF146B40);
  static const Color successBg = Color(0xFFE3F4EA);
  static const Color court = Color(0xFFF5E6C8);
  static const Color courtLine = Color(0xFFD8B678);
}

ThemeData buildTheme() {
  OutlineInputBorder border(Color color, [double width = 1.5]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.ocean,
      primary: AppColors.ocean,
      secondary: AppColors.sand,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ocean,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.ocean, 2),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 2),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ocean,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
