import 'package:flutter/material.dart';

enum AppTransitionType {
  sharedAxisX,
  sharedAxisY,
  elevationFade,
  softZoom,
  roundedReveal,
  slideUp,
  iosParallax,
}

class AppPageTransitions {
  const AppPageTransitions._();

  static Route<T> buildRoute<T>({
    required Widget page,
    AppTransitionType type = AppTransitionType.sharedAxisX,
    Duration duration = const Duration(milliseconds: 280),
    Duration reverseDuration = const Duration(milliseconds: 240),
    Curve curve = Curves.easeOutCubic,
    Color? backgroundColor,
  }) {
    return PageRouteBuilder<T>(
      transitionDuration: duration,
      reverseTransitionDuration: reverseDuration,
      opaque: true,
      barrierColor: Colors.transparent,
      pageBuilder: (context, animation, secondaryAnimation) {
        final surface =
            backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
        return ColoredBox(color: surface, child: page);
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = animation.drive(CurveTween(curve: curve));

        return switch (type) {
          AppTransitionType.sharedAxisX => FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero),
              ),
              child: child,
            ),
          ),
          AppTransitionType.sharedAxisY => FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero),
              ),
              child: child,
            ),
          ),
          AppTransitionType.elevationFade => FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: curved.drive(Tween<double>(begin: 0.97, end: 1)),
              child: child,
            ),
          ),
          AppTransitionType.softZoom => FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero),
              ),
              child: ScaleTransition(
                scale: curved.drive(Tween<double>(begin: 0.94, end: 1)),
                child: child,
              ),
            ),
          ),
          AppTransitionType.roundedReveal => AnimatedBuilder(
            animation: curved,
            builder: (context, _) {
              final radius = (1 - curved.value) * 28;
              return FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: curved.drive(Tween<double>(begin: 0.98, end: 1)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: child,
                  ),
                ),
              );
            },
          ),
          AppTransitionType.slideUp => FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero),
              ),
              child: child,
            ),
          ),
          AppTransitionType.iosParallax => SlideTransition(
            position: secondaryAnimation
                .drive(CurveTween(curve: curve))
                .drive(
                  Tween<Offset>(
                    begin: Offset.zero,
                    end: const Offset(-0.22, 0),
                  ),
                ),
            child: SlideTransition(
              position: curved.drive(
                Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
              ),
              child: child,
            ),
          ),
        };
      },
    );
  }
}
