import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Theme factory for the cute "Sweet Moments" design.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blush,
        primary: AppColors.rose,
        onPrimary: Colors.white,
        secondary: AppColors.lavender,
        onSecondary: AppColors.ink,
        surface: AppColors.cream,
        onSurface: AppColors.ink,
      ),
    );

    final body = GoogleFonts.quicksandTextTheme(base.textTheme);
    final display = GoogleFonts.fredokaTextTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      splashFactory: InkSparkle.splashFactory,
      textTheme: body
          .copyWith(
            displayLarge: display.displayLarge,
            displayMedium: display.displayMedium,
            displaySmall: display.displaySmall,
            headlineLarge: display.headlineLarge,
            headlineMedium: display.headlineMedium,
            headlineSmall: display.headlineSmall,
            titleLarge:
                display.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            titleMedium: body.titleMedium?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
            bodyLarge: body.bodyLarge?.copyWith(
              color: AppColors.ink,
              height: 1.4,
            ),
            bodyMedium: body.bodyMedium?.copyWith(
              color: AppColors.ink,
              height: 1.4,
            ),
            bodySmall: body.bodySmall?.copyWith(
              color: AppColors.inkSoft,
              height: 1.4,
            ),
          )
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.rose,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.rose,
          side: BorderSide(color: AppColors.rose.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.rose,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentTextStyle: const TextStyle(color: Colors.white),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.rose,
      ),
    );
  }
}
