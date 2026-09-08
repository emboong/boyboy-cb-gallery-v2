import 'package:flutter/material.dart';

/// Responsive breakpoints and sizing helpers used across the app.
class AppLayout {
  AppLayout._();

  static const double compactMax = 600;
  static const double expandedMin = 1024;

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

  static double horizontalPadding(BuildContext context) =>
      isCompact(context) ? 16 : 24;

  static int gridColumns(double width) {
    if (width >= expandedMin) return 3;
    if (width >= compactMax) return 2;
    return 1;
  }
}
