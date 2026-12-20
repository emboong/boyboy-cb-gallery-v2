import 'package:flutter/material.dart';

/// Warm "sunlit scrapbook" palette: paper, blush, butter and sage.
class AppColors {
  AppColors._();

  // Paper
  static const Color paper = Color(0xFFFFF9F2);
  static const Color paperDeep = Color(0xFFF6EBDD);
  static const Color paperLine = Color(0xFFEADCCB);

  // Sweet accents
  static const Color blush = Color(0xFFF3A6B8);
  static const Color blushDeep = Color(0xFFE8879E);
  static const Color butter = Color(0xFFF7DFA5);
  static const Color sage = Color(0xFFBFD8C2);
  static const Color lilac = Color(0xFFD9C7EA);

  // Ink
  static const Color ink = Color(0xFF5B3A45);
  static const Color inkSoft = Color(0xFF8A6A73);
  static const Color inkFaint = Color(0xFFB79FA6);

  static const List<Color> tapeColors = [butter, blush, sage, lilac];
  static const List<Color> accents = [blush, butter, sage, lilac];
}
