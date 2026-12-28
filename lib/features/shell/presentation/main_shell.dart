import 'package:flutter/material.dart';

import '../../account/presentation/account_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../stats/presentation/statistics_screen.dart';
import '../../timer/presentation/timer_screen.dart';
import 'widgets/app_bottom_bar.dart';

/// Root of the app after onboarding: 4 tabs + bottom bar.
/// Tabs live in an IndexedStack, so each one keeps its state when you switch.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back from another tab returns to Home before leaving the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        // Pages run behind the translucent navigation bar.
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            TimerScreen(),
            StatisticsScreen(),
            AccountScreen(),
          ],
        ),
        bottomNavigationBar: AppBottomBar(
          index: _index,
          onChanged: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
