import 'package:flutter/material.dart';

/// Shared surfaces, so Home, Statistics and dialogs cannot drift apart.
extension AppSurfaces on ColorScheme {
  /// The gray of content cards and charts (light #EFEFEF, dark #232323).
  Color get cardFill => surfaceContainerHighest;
}
