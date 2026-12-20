import 'package:flutter/material.dart';

/// Responsive breakpoints and sizing helpers used across the app.
class AppLayout {
  AppLayout._();

  static const double compactMax = 600;
  static const double expandedMin = 1024;
  static const double contentMaxWidth = 1200;

  static double screenWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isCompact(BuildContext context) =>
      screenWidth(context) < compactMax;

  static bool isMedium(BuildContext context) {
    final w = screenWidth(context);
    return w >= compactMax && w < expandedMin;
  }

  static bool isExpanded(BuildContext context) =>
      screenWidth(context) >= expandedMin;

  /// Below this width the gallery uses a FAB and a compact top bar.
  static bool usesFloatingAdd(BuildContext context) =>
      screenWidth(context) < 720;

  /// Gutter that keeps content centered at [contentMaxWidth].
  static double sidePadding(BuildContext context) {
    final w = screenWidth(context);
    final base = w < compactMax ? 20.0 : 32.0;
    final centered = (w - contentMaxWidth) / 2;
    return centered > base ? centered : base;
  }

  static int gridColumns(double width) {
    if (width >= 1100) return 3;
    if (width >= 600) return 2;
    return 1;
  }
}
