import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/timer_providers.dart';
import 'time_format.dart';
import 'timer_button.dart';
import '../../../../core/l10n/app_strings.dart';

/// Essential stopwatch: big time, Start / Pause / Reset.
class StopwatchView extends ConsumerWidget {
  const StopwatchView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stopwatchProvider);
    final notifier = ref.read(stopwatchProvider.notifier);
    final reset = TimerButton(label: 'Reset', onPressed: notifier.reset);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: StopwatchDigits(ms: state.elapsedMs),
              ),
            ),
            const SizedBox(height: 72),
            TimerButtonRow(
              children: switch (state.status) {
                TimerStatus.running => [
                    reset,
                    TimerButton(
                      label: 'Pause',
                      primary: true,
                      onPressed: notifier.pause,
                    ),
                  ],
                TimerStatus.paused => [
                    reset,
                    TimerButton(
                      label: 'Resume',
                      primary: true,
                      onPressed: notifier.start,
                    ),
                  ],
                _ => [
                    TimerButton(
                      label: 'Start',
                      primary: true,
                      onPressed: notifier.start,
                    ),
                  ],
              },
            ),
            // Laps only come from the notification button.
            if (state.laps.isNotEmpty) ...[
              const SizedBox(height: 24),
              for (var i = state.laps.length - 1; i >= 0; i--)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 48, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${context.tr('Lap')} ${i + 1}'),
                      Text(
                        formatStopwatch(state.laps[i]),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "00 : 01 , 13" with tabular digits and two separators of identical width,
/// so ':' and ',' have exactly the same space on both sides.
class StopwatchDigits extends StatelessWidget {
  const StopwatchDigits({super.key, required this.ms});

  final int ms;

  static const double separatorWidth = 30;

  static const TextStyle _style = TextStyle(
    fontSize: 60,
    fontWeight: FontWeight.w700,
    // Flutter's equivalent of fontFeatureSettings: ['tnum'].
    fontFeatures: [FontFeature.enable('tnum')],
  );

  @override
  Widget build(BuildContext context) {
    String two(int v) => v.toString().padLeft(2, '0');

    Widget separator(String mark) => SizedBox(
          width: separatorWidth,
          child: Text(mark, textAlign: TextAlign.center, style: _style),
        );

    return Semantics(
      label: formatStopwatch(ms),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(two(ms ~/ 60000), style: _style),
          separator(':'),
          Text(two((ms ~/ 1000) % 60), style: _style),
          separator(','),
          Text(two((ms ~/ 10) % 100), style: _style),
        ],
      ),
    );
  }
}
