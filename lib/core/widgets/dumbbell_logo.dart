import 'dart:math' as math;

import 'package:flutter/material.dart';

/// App logo: a (rotated) dumbbell glyph, scaled to fit a square of [size].
class DumbbellLogo extends StatelessWidget {
  const DumbbellLogo({
    super.key,
    this.size = 120,
    this.angle = -math.pi / 4,
    this.color,
  });

  final double size;

  /// Rotation in radians.
  final double angle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        child: Transform.rotate(
          angle: angle,
          child: Icon(
            Icons.fitness_center,
            size: 100,
            color: color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
