import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:mygymapp/shared/storage/data/seed_data.dart';
import 'package:mygymapp/shared/storage/domain/app_data.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

Future<void> _launch(WidgetTester tester, AppData data) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageRepositoryProvider.overrideWithValue(
          FakeStorageRepository(initial: data),
        ),
      ],
      child: const MyGymApp(home: SplashScreen()),
    ),
  );
  // The logo pulses forever: advance by hand until we have left the screen.
  await tester.pump(const Duration(milliseconds: 2000));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch goes to the welcome screen', (tester) async {
    await _launch(tester, SeedData.build());
    expect(find.textContaining('Fitness Journey'), findsOneWidget);
  });

  testWidgets('later launches go to Home', (tester) async {
    final seed = SeedData.build();
    await _launch(
      tester,
      seed.copyWith(profile: seed.profile.copyWith(onboardingCompleted: true)),
    );
    expect(find.text('My schedule'), findsOneWidget);
  });
}
