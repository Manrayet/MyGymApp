import 'package:flutter/material.dart';

import '../theme/app_surfaces.dart';

/// Rounded Material surface wrapped in a [Hero], used on both ends of the
/// "card -> full screen" transition.
///
/// While flying, the container morphs (size, corner radius, color, border) and
/// the content of the card cross-fades into the content of the page. Each
/// content keeps its own final size (cropped by the growing container), so
/// nothing is re-laid out or overflows during the animation.
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.tag,
    required this.child,
    this.borderRadius = cardRadius,
    this.color,
    this.bordered = false,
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
      // Straight path: Material's default arc looks like a bounce.
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      child: _HeroPayload(
        content: child,
        borderRadius: borderRadius,
        color: color ?? scheme.cardFill,
        borderColor: bordered ? scheme.outlineVariant : null,
      ),
    );
  }

  static Size _sizeOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size : Size.zero;
  }

  /// Lays [content] out at [size] and lets the parent crop it.
  static Widget _fixed(Widget content, Size size, Alignment alignment) {
    if (size == Size.zero) return content;
    return OverflowBox(
      alignment: alignment,
      minWidth: size.width,
      maxWidth: size.width,
      minHeight: size.height,
      maxHeight: size.height,
      child: content,
    );
  }

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final from = (fromHeroContext.widget as Hero).child;
    final to = (toHeroContext.widget as Hero).child;
    if (from is! _HeroPayload || to is! _HeroPayload) return to;

    final push = direction == HeroFlightDirection.push;
    final card = push ? from : to;
    final page = push ? to : from;
    final cardSize = _sizeOf(push ? fromHeroContext : toHeroContext);
    final pageSize = _sizeOf(push ? toHeroContext : fromHeroContext);

    const cardOut = Interval(0, 0.3);
    const pageIn = Interval(0.25, 0.75);

    double lerp(double a, double b, double t) => a + (b - a) * t;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // Flutter runs this animation 0 -> 1 on push and 1 -> 0 on pop, so it
        // already means "how open the page is". Opening and closing are
        // therefore exact mirrors.
        final open = animation.value;
        final border = Color.lerp(
          card.borderColor ?? Colors.transparent,
          page.borderColor ?? Colors.transparent,
          open,
        )!;

        return Material(
          color: Color.lerp(card.color, page.color, open),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              lerp(card.borderRadius, page.borderRadius, open),
            ),
            side: BorderSide(color: border),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Page content stays centered, so title and list do not drift.
              Opacity(
                opacity: pageIn.transform(open),
                child: RepaintBoundary(
                  child: _fixed(page.content, pageSize, Alignment.topCenter),
                ),
              ),
              Opacity(
                opacity: 1 - cardOut.transform(open),
                child: RepaintBoundary(
                  child: _fixed(card.content, cardSize, Alignment.topLeft),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroPayload extends StatelessWidget {
  const _HeroPayload({
    required this.content,
    required this.borderRadius,
    required this.color,
    required this.borderColor,
  });

  final Widget content;
  final double borderRadius;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor!),
      ),
      child: content,
    );
  }
}
