import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/widgets/dumbbell_logo.dart';
import '../../../../core/widgets/glow_background.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../shell/presentation/main_shell.dart';
import 'welcome_screen.dart';

/// Loading screen shown at every launch: the 45 degree dumbbell pulses over
/// the glow, then cross-fades to the welcome screen (first launch) or Home.
///
/// The logo is fully visible from the first frame, at the same size as in the
/// native splash image, so there is no blink between the two.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  // value 0.5 = scale 1.0, matching the static native logo.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 0.5,
  );

  late final Animation<double> _scale = _pulse.drive(
    Tween<double>(begin: 0.96, end: 1.04)
        .chain(CurveTween(curve: Curves.easeInOut)),
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _glow.forward();
    _pulse.repeat(reverse: true);

    final onboarded =
        ref.read(appDataProvider).value?.profile.onboardingCompleted ?? false;
    _timer = Timer(Duration(milliseconds: onboarded ? 1200 : 1800), _goNext);
  }

  Future<void> _goNext() async {
    final data = await ref.read(appDataProvider.future);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      fadeRoute(
        data.profile.onboardingCompleted
            ? const MainShell()
            : const WelcomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _glow.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _glow,
            child: const GlowBackground(child: SizedBox.expand()),
          ),
          Center(
            child: ScaleTransition(
              scale: _scale,
              child: const Hero(
                tag: DumbbellLogo.heroTag,
                child: DumbbellLogo(size: 150),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
