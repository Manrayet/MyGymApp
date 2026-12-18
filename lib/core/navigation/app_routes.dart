import 'package:flutter/material.dart';

/// Horizontal slide: the new page enters from the right while the previous
/// one drifts slightly to the left (parallax).
Route<T> slideRoute<T>(Widget page) {
  final enter = CurveTween(curve: Curves.easeOutCubic);
  final exit = CurveTween(curve: Curves.easeOutCubic);

  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .chain(enter)
            .animate(animation),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.25, 0),
          ).chain(exit).animate(secondaryAnimation),
          child: child,
        ),
      );
    },
  );
}

/// Cross-fade. Also used for Hero transitions (the Hero flies above the fade).
Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
