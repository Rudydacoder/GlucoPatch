import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucopatch/core/constants/app_colors.dart';

class CyberTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primaryAccent,
      textTheme: GoogleFonts.interTextTheme(),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryAccent,
        background: AppColors.background,
        brightness: Brightness.light,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      // Transparent to allow ThemeScaffold gradient to show through
      scaffoldBackgroundColor: Colors.transparent,
      primaryColor: AppColors.primaryAccent,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: AppColors.darkTextPrimary,
        displayColor: AppColors.darkTextPrimary,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryAccent,
        background: Colors.transparent, // Important for radial gradient
        surface: AppColors.darkCardSurface,
        brightness: Brightness.dark,
      ),
    );
  }
}
