import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/shell/presentation/main_shell.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  testWidgets('closing starts from the page content, not from the card',
      (tester) async {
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
    await tester.tap(find.text('Push Day').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));

    final pageLayer = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byType(ReorderableListView),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(pageLayer.opacity, greaterThan(0.9));

    await tester.pumpAndSettle();
    expect(find.byType(ReorderableListView), findsNothing);
  });
}
