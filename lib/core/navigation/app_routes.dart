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

/// Route for the card -> full screen transition.
///
/// A scrim in the active theme's background color fades in behind the growing
/// [HeroSurface] (same curve as the Hero), and fades out on the way back, so
/// no blank or white page ever appears in between.
Route<T> containerRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = animation.drive(CurveTween(curve: Curves.fastOutSlowIn));
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: fade,
            child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          // Matters only when there is no Hero to fly (e.g. new workout).
          FadeTransition(opacity: fade, child: child),
        ],
      );
    },
  );
}

/// Uniform transition of the detail screens: short fade + rise + scale
/// (easeOutCubic) over a backdrop in the active theme's background color, so
/// there is never a flash or an abrupt change of surface.
Route<T> detailRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: curved,
            child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero),
              ),
              child: ScaleTransition(
                scale: curved.drive(Tween<double>(begin: 0.97, end: 1)),
                child: child,
              ),
            ),
          ),
        ],
      );
    },
  );
}
