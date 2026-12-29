import 'package:flutter/material.dart';

/// Shared surfaces, so Home, Statistics and dialogs cannot drift apart.
extension AppSurfaces on ColorScheme {
  /// The gray of content cards and charts (light #EFEFEF, dark #232323).
  Color get cardFill => surfaceContainerHighest;

  /// Only color of the app: destructive actions.
  Color get danger => brightness == Brightness.dark
      ? const Color(0xFFFF7B72)
      : const Color(0xFFC62828);
}
