import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Theme for the warm "sunlit scrapbook" design.
/// Fraunces for display, Quicksand for UI, Caveat for handwritten notes.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blush,
        primary: AppColors.ink,
        onPrimary: AppColors.paper,
        secondary: AppColors.blushDeep,
        onSecondary: Colors.white,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
      ),
    );

    final body = GoogleFonts.quicksandTextTheme(base.textTheme);
    final display = GoogleFonts.frauncesTextTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.paper,
      splashFactory: InkSparkle.splashFactory,
      iconTheme: const IconThemeData(color: AppColors.ink),
      dividerTheme: const DividerThemeData(color: AppColors.paperLine),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.ink,
        selectionColor: AppColors.blush.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.blushDeep,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.paper,
        headerBackgroundColor: AppColors.ink,
        headerForegroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        todayForegroundColor:
            const WidgetStatePropertyAll(AppColors.blushDeep),
        todayBorder: const BorderSide(color: AppColors.blushDeep),
      ),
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
              height: 1.5,
            ),
            bodyMedium: body.bodyMedium?.copyWith(
              color: AppColors.ink,
              height: 1.5,
            ),
            bodySmall: body.bodySmall?.copyWith(
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          )
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.paper,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          textStyle: GoogleFonts.quicksand(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.paperLine),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          textStyle: GoogleFonts.quicksand(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.inkSoft,
          textStyle: GoogleFonts.quicksand(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        contentTextStyle: const TextStyle(color: AppColors.paper),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.blushDeep,
      ),
    );
  }
}
