import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF101A29);
  static const gold = Color(0xFFE9C89F);
  static const muted = Color(0xFFBAC4D2);
}

abstract final class AppTheme {
  static final light = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.ink,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      surface: Color(0xFF18283B),
      onSurface: Colors.white,
      error: Color(0xFFFF8B8B),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xFF1C2A3B),
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}
