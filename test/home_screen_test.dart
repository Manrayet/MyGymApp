import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/shell/presentation/main_shell.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  testWidgets('home shows today workout and opens the session', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
        ],
        child: const MyGymApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My schedule'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Push Day'), findsWidgets);

    // Tap the card: Hero expands it into the full-screen session.
    await tester.tap(find.text('Push Day').first);
    await tester.pumpAndSettle();

    expect(find.byType(ReorderableListView), findsOneWidget);
    expect(find.text('Bench Press'), findsWidgets);
  });
}
