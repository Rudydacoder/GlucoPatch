import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF8F9FB);
  static const Color primaryAccent = Color(0xFF2D60FF);
  static const Color success = Color(0xFF00C48C);
  static const Color warning = Color(0xFFFFBB38);
  static const Color danger = Color(0xFFFF4B4B);

  static const Color cardSurface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1C1E);
  static const Color textSecondary = Color(0xFF6C757D);

  static const List<Color> chartGradient = [
    Color(0xFF2D60FF),
    Color(0xFF00C48C),
  ];

  // Dark Mode Specifics
  static const Color darkBackgroundOuter = Color(0xFF0A0E14);
  static const Color darkBackgroundCenter = Color(0xFF151B26);
  static const Color darkCardSurface = Color(
    0xFF1E2530,
  ); // 0.6 opacity handled in UI if needed
  static const Color darkTextPrimary = Color(0xFFE0E6ED);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color neonCyan = Color(0xFF00F2FF);

  // Helper Methods
  static Color getSurface(bool isDark) =>
      isDark ? darkCardSurface.withOpacity(0.6) : cardSurface;
  static Color getTextPrimary(bool isDark) =>
      isDark ? darkTextPrimary : textPrimary;
  static Color getTextSecondary(bool isDark) =>
      isDark ? darkTextSecondary : textSecondary;
}
