import 'package:flutter/material.dart';

/// A rounded Material surface wrapped in a [Hero]. Used on both ends of the
/// "card -> full screen" transition. The in-flight widget is just the
/// morphing surface (color + corner radius), so no content can overflow
/// while the size changes.
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.tag,
    required this.child,
    this.borderRadius = cardRadius,
    this.color,
    this.bordered = true,
  });

  static const double cardRadius = 24;

  final Object tag;
  final Widget child;
  final double borderRadius;
  final Color? color;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Hero(
      tag: tag,
      flightShuttleBuilder: _shuttle,
      child: Material(
        color: color ?? scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: bordered
              ? BorderSide(color: scheme.outlineVariant)
              : BorderSide.none,
        ),
        child: child,
      ),
    );
  }

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final theme = Theme.of(flightContext);
    final card = theme.colorScheme.surface;
    final page = theme.scaffoldBackgroundColor;
    final border = theme.colorScheme.outlineVariant;
    final push = direction == HeroFlightDirection.push;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // 0 = card, 1 = full screen page.
        final t = push ? animation.value : 1 - animation.value;
        return Material(
          color: Color.lerp(card, page, t),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(cardRadius * (1 - t)),
            side: BorderSide(color: Color.lerp(border, Colors.transparent, t)!),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}
