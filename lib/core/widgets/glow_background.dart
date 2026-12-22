import 'package:flutter/material.dart';

/// Soft radial glow (loading + welcome screens).
/// Light theme: gray halo on off-white. Dark theme: lighter halo on graphite.
class GlowBackground extends StatelessWidget {
  const GlowBackground({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Alignment alignment;

  static const List<Color> _light = [
    Color(0xFFA9A9AC),
    Color(0xFFBDBDC0),
    Color(0xFFE0E0E3),
  ];
  static const List<Color> _dark = [
    Color(0xFF525252),
    Color(0xFF424242),
    Color(0xFF262626),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final halo = theme.brightness == Brightness.dark ? _dark : _light;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        gradient: RadialGradient(
          center: alignment,
          radius: 1,
          stops: const [0, 0.35, 0.7, 1],
          colors: [...halo, theme.scaffoldBackgroundColor],
        ),
      ),
      child: child,
    );
  }
}
