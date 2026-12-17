import 'package:flutter/material.dart';

/// Strictly monochrome palette. No pure black (#000000) anywhere.
abstract final class AppColors {
  // Light
  static const lightBackground = Color(0xFFF9F9FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceHigh = Color(0xFFEFEFEF);
  static const lightOutline = Color(0xFF8A8A8A);
  static const lightOutlineVariant = Color(0xFFE2E2E2);
  static const lightInk = Color(0xFF121212);
  static const lightInkSecondary = Color(0xFF4D4D4D);

  // Dark (graphite)
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF181818);
  static const darkSurfaceHigh = Color(0xFF232323);
  static const darkOutline = Color(0xFF8C8C8C);
  static const darkOutlineVariant = Color(0xFF333333);
  static const darkInk = Color(0xFFF2F2F2);
  static const darkInkSecondary = Color(0xFFB3B3B3);

  /// Gray scale handy for charts (fl_chart): lightest -> darkest.
  static const chartGrays = <Color>[
    Color(0xFFE2E2E2),
    Color(0xFFBDBDBD),
    Color(0xFF8C8C8C),
    Color(0xFF5E5E5E),
    Color(0xFF2E2E2E),
  ];
}
