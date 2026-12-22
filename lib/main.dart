import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';
import 'shared/storage/presentation/providers/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload local data so the right theme is applied from the first frame.
  final container = ProviderContainer();
  await container.read(appDataProvider.future);

  runApp(
    UncontrolledProviderScope(
      container: container,
      // The loading screen then routes to onboarding or Home.
      child: const MyGymApp(home: SplashScreen()),
    ),
  );
}
