import 'package:flutter/material.dart';

/// Central palette for the "Sweet Moments" design system.
class AppColors {
  AppColors._();

  // Brand pinks
  static const Color blush = Color(0xFFFF8FAB);
  static const Color rose = Color(0xFFFF6EC7);
  static const Color peach = Color(0xFFFFB3CD);

  // Soft supporting colors
  static const Color lavender = Color(0xFFC7B8FF);
  static const Color lilac = Color(0xFFE9E2FF);
  static const Color mint = Color(0xFFBFF0DC);
  static const Color butter = Color(0xFFFFE7A8);

  // Surfaces
  static const Color cream = Color(0xFFFFF5F8);
  static const Color sheet = Color(0xFFFFFBFC);
  static const Color card = Color(0xFFFFFFFF);

  // Text
  static const Color ink = Color(0xFF5A3A4E);
  static const Color inkSoft = Color(0xFF93667E);
  static const Color inkFaint = Color(0xFFB99AA8);

  static const LinearGradient background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD9E8), Color(0xFFFFB3CD), Color(0xFFD8CCFF)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8FAB), Color(0xFFC7B8FF)],
  );

  static const List<Color> accents = [blush, lavender, mint, butter];
}
