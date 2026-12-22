import 'package:flutter/material.dart';

/// Cross-fades between children (give each one a distinct `key`) while the
/// height animates smoothly to the new child's height.
///
/// The outgoing child is taken out of the layout, so the size starts changing
/// immediately instead of waiting for the fade to finish.
class SmoothSwitcher extends StatelessWidget {
  const SmoothSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 360),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: (duration.inMilliseconds * 0.75).round()),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: _layout,
        transitionBuilder: _transition,
        child: child,
      ),
    );
  }

  static Widget _layout(Widget? current, List<Widget> previous) {
    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.topCenter,
      children: [
        for (final p in previous)
          Positioned(key: p.key, top: 0, left: 0, right: 0, child: p),
        if (current != null) current,
      ],
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.015), end: Offset.zero)
            .animate(animation),
        child: child,
      ),
    );
  }
}
