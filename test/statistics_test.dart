import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/stats/presentation/statistics_screen.dart';
import 'package:mygymapp/features/stats/presentation/widgets/history_chart.dart';
import 'package:mygymapp/features/stats/presentation/widgets/history_row.dart';
import 'package:mygymapp/shared/storage/domain/app_data.dart';
import 'package:mygymapp/shared/storage/presentation/providers/photo_providers.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

Future<AppData Function()> _pumpStats(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
        photoDirectoryProvider.overrideWith((ref) async => Directory.systemTemp),
      ],
      child: const MyGymApp(home: Scaffold(body: StatisticsScreen())),
    ),
  );
  await tester.pumpAndSettle();
  final container =
      ProviderScope.containerOf(tester.element(find.byType(StatisticsScreen)));
  return () => container.read(appDataProvider).requireValue;
}

String? _selected(WidgetTester tester) =>
    tester.widget<HistoryChart>(find.byType(HistoryChart)).selectedId;

void main() {
  testWidgets('weight: History tap selects the point; add, modify, remove',
      (tester) async {
    final data = await _pumpStats(tester);
    final before = data().weightEntries.length;
    expect(find.byTooltip('Add weight'), findsNothing); // only the arrow

    await tester.tap(find.byTooltip('Open weight'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(HistoryRow).first);
    await tester.pumpAndSettle();
    expect(_selected(tester), data().weightEntries.last.id);

    await tester.tap(find.byTooltip('Add weight'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '71,5');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(data().weightEntries.length, before + 1);

    await tester.longPress(find.byType(HistoryRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modify'));
    await tester.pumpAndSettle();
    expect(find.text('Modify weight'), findsOneWidget);
    // Modify also offers the optional height of this record.
    expect(find.text('Height in cm (optional)'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '69');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(data().profile.weightKg, 69);

    await tester.longPress(find.byType(HistoryRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove')); // confirmation
    await tester.pumpAndSettle();
    expect(data().weightEntries.length, before);
  });

  testWidgets('exercise: date field, no bodyweight note, tap syncs chart',
      (tester) async {
    final data = await _pumpStats(tester);
    await tester.tap(find.text('Dips'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(HistoryRow).first);
    await tester.pumpAndSettle();
    final latestDips = data()
        .records
        .where((r) => r.exerciseName == 'Dips')
        .reduce((a, b) => a.date.isAfter(b.date) ? a : b);
    expect(_selected(tester), latestDips.id);

    await tester.tap(find.byTooltip('Add record'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
    expect(find.textContaining('bodyweight'), findsNothing);
  });
}
