import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/presentation/providers/profile_providers.dart';
import 'providers/timer_providers.dart';
import 'widgets/countdown_view.dart';
import 'widgets/rep_timer_view.dart';
import 'widgets/stopwatch_view.dart';
import 'widgets/timer_header.dart';

/// Timer tab: Timer | Stopwatch | Rep Timer as swipeable pages.
/// Timers keep running when you change page or tab.
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  late final PageController _pages =
      PageController(initialPage: ref.read(timerModeProvider).index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(TimerMode mode) {
    _pages.animateToPage(
      mode.index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(timerModeProvider);
    final header =
        ref.watch(userProfileProvider.select((p) => p.timerHeader));

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 12),
          TimerHeader(style: header, selected: mode, onSelected: _goTo),
          Expanded(
            child: PageView(
              controller: _pages,
              // The single source of truth follows the page (swipe or tap).
              onPageChanged: (i) => ref
                  .read(timerModeProvider.notifier)
                  .setMode(TimerMode.values[i]),
              // Same order as TimerMode.
              children: const [
                CountdownView(),
                StopwatchView(),
                RepTimerView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
