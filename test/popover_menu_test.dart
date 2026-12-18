import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/shell/presentation/main_shell.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  testWidgets('3-dots popover opens and closes on outside tap', (tester) async {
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

    await tester.tap(find.byTooltip('Options').first);
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Duplicate / Schedule'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    // Tap on the barrier, far from the menu.
    await tester.tapAt(const Offset(10, 300));
    await tester.pumpAndSettle();

    expect(find.text('Duplicate / Schedule'), findsNothing);
  });
}
