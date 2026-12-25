import 'package:flutter/material.dart';

/// Single source of truth for the app colors / shapes.
/// Change a color here and every screen follows.
class AppColors {
  static const primary = Color(0xFF6C63FF);
  static const secondary = Color(0xFF3F8EFC);
  static const background = Color(0xFFF6F5FF);
  static const fieldFill = Color(0xFFF1F1F6);
  static const error = Color(0xFFD32F2F);

  static const authGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );
}

class AppRadius {
  static const card = 24.0;
  static const field = 14.0;
  static const button = 14.0;
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
  );
}
