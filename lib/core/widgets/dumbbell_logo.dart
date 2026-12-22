import 'dart:math' as math;

import 'package:flutter/material.dart';

/// App logo: a vector dumbbell, drawn at 45 degrees by default.
///
/// The geometry matches the launcher icon (`tool/generate_icons.py`), so the
/// in-app logo and the app icon are always consistent.
class DumbbellLogo extends StatelessWidget {
  const DumbbellLogo({
    super.key,
    this.size = 120,
    this.angle = defaultAngle,
    this.color,
  });

  /// 45 degrees counter-clockwise: the dumbbell rises to the right ("/").
  static const double defaultAngle = -math.pi / 4;

  /// Shared by the loading screen and the welcome screen.
  static const String heroTag = 'app_logo';

  final double size;

  /// Rotation in radians (0 = horizontal).
  final double angle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: DumbbellPainter(
          angle: angle,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class DumbbellPainter extends CustomPainter {
  const DumbbellPainter({required this.angle, required this.color});

  final double angle;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // 1 unit = total length of the dumbbell. At 45 degrees it fills ~91% of
    // the box.
    final u = size.shortestSide * 1.08;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(angle);

    void bar(double x0, double x1, double halfHeight, double radius) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          x0 * u,
          -halfHeight * u,
          x1 * u,
          halfHeight * u,
          Radius.circular(radius * u),
        ),
        paint,
      );
    }

    bar(-0.23, 0.23, 0.054, 0); // handle

    // Mirrored on both sides: big plate, medium plate, thin tip.
    for (final side in const [1.0, -1.0]) {
      void plate(double x0, double x1, double halfHeight, double radius) => bar(
            math.min(x0 * side, x1 * side),
            math.max(x0 * side, x1 * side),
            halfHeight,
            radius,
          );
      plate(0.208, 0.322, 0.283, 0.057);
      plate(0.346, 0.438, 0.184, 0.046);
      plate(0.466, 0.500, 0.074, 0.017);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(DumbbellPainter old) =>
      old.angle != angle || old.color != color;
}
