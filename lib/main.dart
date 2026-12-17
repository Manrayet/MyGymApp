import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';
import 'shared/storage/presentation/providers/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload local data so that:
  //  * the right theme is applied from the first frame (no flash);
  //  * we know synchronously whether onboarding must be shown.
  final container = ProviderContainer();
  final data = await container.read(appDataProvider.future);

  final Widget home = data.profile.onboardingCompleted
      ? const HomeScreen()
      : const SplashScreen(); // splash -> welcome -> onboarding steps

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: MyGymApp(home: home),
    ),
  );
}
