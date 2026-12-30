import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/account/presentation/account_screen.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:mygymapp/shared/storage/data/seed_data.dart';
import 'package:mygymapp/shared/storage/domain/backup_validator.dart';
import 'package:mygymapp/shared/storage/domain/retention.dart';
import 'package:mygymapp/shared/storage/presentation/providers/photo_providers.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  test('upcoming window ends on Sunday, plus the extra days', () {
    final wednesday = DateTime(2026, 12, 23);
    expect(upcomingWindowEnd(wednesday, 0), DateTime(2026, 12, 27));
    expect(upcomingWindowEnd(wednesday, 7), DateTime(2027, 1, 3));
  });

  test('retention removes only workouts older than the limit', () {
    final data = SeedData.build(now: DateTime(2026, 1, 10));
    final later = DateTime(2027, 1, 10);

    expect(Retention.apply(data, later).schedules, isEmpty);
    expect(Retention.expiredCount(data, 0, later), 0);
    expect(Retention.apply(data, DateTime(2026, 2, 1)), same(data));
  });

  test('backup validation accepts our files and rejects others', () {
    final data = SeedData.build();
    final raw = jsonEncode(data.toJson());
    expect(BackupValidator.parse(raw).schedules.length, data.schedules.length);

    expect(() => BackupValidator.parse('{"profile":{}}'), throwsFormatException);
    expect(() => BackupValidator.parse('not json'), throwsFormatException);

    final unsafe = data.copyWith(profile: data.profile.withAvatar('../x.json'));
    expect(
      () => BackupValidator.parse(jsonEncode(unsafe.toJson())),
      throwsFormatException,
    );
  });

  testWidgets('language changes live; new height keeps past BMI',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 7200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
          photoDirectoryProvider
              .overrideWith((ref) async => Directory.systemTemp),
        ],
        child: const MyGymApp(home: Scaffold(body: AccountScreen())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text('Preferenze'), findsOneWidget);

    final container =
        ProviderScope.containerOf(tester.element(find.byType(AccountScreen)));
    await container.read(appDataProvider.notifier).setHeight(180);
    final data = container.read(appDataProvider).requireValue;
    expect(data.profile.language, AppLanguage.it);
    expect(data.profile.heightCm, 180);
    expect(data.weightEntries.every((e) => e.heightCm == 170), isTrue);
  });

  testWidgets('vibration options hide when vibration is off', (tester) async {
    tester.view.physicalSize = const Size(1080, 7200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
          photoDirectoryProvider
              .overrideWith((ref) async => Directory.systemTemp),
        ],
        child: const MyGymApp(home: Scaffold(body: AccountScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pattern'), findsOneWidget);

    final toggle = find.widgetWithText(SwitchListTile, 'Vibration');
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Pattern'), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Pattern'), findsOneWidget);
  });
}
