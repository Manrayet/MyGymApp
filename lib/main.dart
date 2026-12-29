import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/timer_notifications.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';
import 'features/timer/presentation/timer_platform_sync.dart';
import 'shared/storage/presentation/providers/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload local data so the right theme is applied from the first frame.
  final container = ProviderContainer();
  await container.read(appDataProvider.future);

  try {
    await TimerNotifications.init();
  } catch (error) {
    debugPrint('Notifications unavailable: $error');
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TimerPlatformSync(
        child: MyGymApp(home: SplashScreen()),
      ),
    ),
  );
}
