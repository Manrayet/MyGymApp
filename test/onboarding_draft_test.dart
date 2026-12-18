import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appDataProvider.future);
  });

  test('switching unit back and forth keeps the value', () {
    final draft = container.read(onboardingDraftProvider.notifier);

    draft.setWeightUnit(WeightUnit.lbs);
    expect(container.read(onboardingDraftProvider).weightUnit, WeightUnit.lbs);

    draft.setWeightUnit(WeightUnit.kg);
    expect(container.read(onboardingDraftProvider).weightKg, closeTo(70, 0.001));
  });

  test('ft/in is edited as total inches and converted from cm', () {
    final draft = container.read(onboardingDraftProvider.notifier);

    draft.setHeightUnit(HeightUnit.ftIn); // 170 cm -> 67 in
    expect(container.read(onboardingDraftProvider).heightCm, closeTo(170.18, 0.01));

    draft.setHeightUnit(HeightUnit.cm);
    expect(container.read(onboardingDraftProvider).heightCm, closeTo(170, 0.001));
  });

  test('values typed in lbs and ft/in are stored as kg/cm and saved', () async {
    final draft = container.read(onboardingDraftProvider.notifier);

    draft.setWeightUnit(WeightUnit.lbs);
    draft.setWeightDisplay(154);
    draft.setHeightUnit(HeightUnit.ftIn);
    draft.setHeightDisplay(70);
    draft.setName('  Marco ');
    draft.setGoal(FitnessGoal.getStronger);

    expect(container.read(onboardingDraftProvider).weightKg, closeTo(69.85, 0.01));

    await draft.complete();

    final profile = container.read(appDataProvider).requireValue.profile;
    expect(profile.name, 'Marco');
    expect(profile.onboardingCompleted, isTrue);
    expect(profile.weightUnit, WeightUnit.lbs);
    expect(profile.weightKg, closeTo(69.85, 0.01));
    expect(profile.heightCm, closeTo(177.8, 0.01));
    expect(profile.goal, FitnessGoal.getStronger);
  });
}
