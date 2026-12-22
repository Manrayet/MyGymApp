import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/pill_toggle.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import 'providers/timer_providers.dart';
import 'widgets/countdown_view.dart';
import 'widgets/rep_timer_view.dart';
import 'widgets/stopwatch_view.dart';

/// Timer tab: Timer | Stopwatch | Rep Timer, each with a Simple and an
/// Advanced view. Timers keep running when you switch mode, view or tab.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(timerModeProvider);
    final view = ref.watch(userProfileProvider.select((p) => p.timerView));
    final advanced = view == TimerViewMode.advanced;

    // A dot marks the modes that are running.
    final running = {
      TimerMode.timer: ref.watch(countdownProvider
          .select((s) => s.status == TimerStatus.running)),
      TimerMode.stopwatch: ref.watch(stopwatchProvider
          .select((s) => s.status == TimerStatus.running)),
      TimerMode.repTimer: ref.watch(repTimerProvider
          .select((s) => s.status == TimerStatus.running)),
    };

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: PillToggle<TimerMode>(
              expand: true,
              values: TimerMode.values,
              selected: mode,
              labelOf: (m) {
                final name = switch (m) {
                  TimerMode.timer => 'Timer',
                  TimerMode.stopwatch => 'Stopwatch',
                  TimerMode.repTimer => 'Rep Timer',
                };
                return running[m]! && m != mode ? '$name •' : name;
              },
              onChanged: ref.read(timerModeProvider.notifier).setMode,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Align(
              alignment: Alignment.centerRight,
              // Shortcut to the same preference found in Account.
              child: PillToggle<TimerViewMode>(
                values: TimerViewMode.values,
                selected: view,
                labelOf: (v) =>
                    v == TimerViewMode.simple ? 'Simple' : 'Advanced',
                onChanged: (v) => ref
                    .read(appDataProvider.notifier)
                    .updateProfile((p) => p.copyWith(timerView: v)),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: SizedBox.expand(
                key: ValueKey((mode, view)),
                child: switch (mode) {
                  TimerMode.timer => CountdownView(advanced: advanced),
                  TimerMode.stopwatch => StopwatchView(advanced: advanced),
                  TimerMode.repTimer => RepTimerView(advanced: advanced),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
