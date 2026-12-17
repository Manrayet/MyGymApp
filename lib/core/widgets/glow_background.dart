import 'package:flutter/material.dart';

/// Soft gray radial glow on the scaffold background (splash / welcome).
class GlowBackground extends StatelessWidget {
  const GlowBackground({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final glow = Color.lerp(scheme.outlineVariant, scheme.outline, 0.35)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: alignment,
          radius: 0.95,
          colors: [glow, Theme.of(context).scaffoldBackgroundColor],
        ),
      ),
      child: child,
    );
  }
}
