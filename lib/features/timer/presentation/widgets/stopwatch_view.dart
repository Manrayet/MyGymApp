import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/timer_providers.dart';
import 'time_format.dart';
import 'timer_button.dart';

class StopwatchView extends ConsumerWidget {
  const StopwatchView({super.key, required this.advanced});

  final bool advanced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stopwatchProvider);
    final notifier = ref.read(stopwatchProvider.notifier);

    final time = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          formatStopwatch(state.elapsedMs),
          style: TextStyle(
            fontSize: advanced ? 52 : 60,
            fontWeight: FontWeight.w700,
            fontFeatures: tabularFigures,
          ),
        ),
      ),
    );

    final reset = TimerButton(label: 'Reset', onPressed: notifier.reset);
    final buttons = TimerButtonRow(
      children: switch (state.status) {
        TimerStatus.running => [
            if (advanced)
              TimerButton(label: 'Lap', onPressed: notifier.lap)
            else
              reset,
            TimerButton(label: 'Pause', primary: true, onPressed: notifier.pause),
          ],
        TimerStatus.paused => [
            reset,
            TimerButton(label: 'Resume', primary: true, onPressed: notifier.start),
          ],
        _ => [
            TimerButton(label: 'Start', primary: true, onPressed: notifier.start),
          ],
      },
    );

    if (!advanced) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [time, const SizedBox(height: 72), buttons],
          ),
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 24),
        time,
        const SizedBox(height: 24),
        buttons,
        const SizedBox(height: 16),
        Expanded(child: _LapList(state: state)),
      ],
    );
  }
}

class _LapList extends StatelessWidget {
  const _LapList({required this.state});

  final StopwatchState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final splits = state.splits;

    if (splits.isEmpty) {
      return Center(
        child: Text(
          'No laps yet',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    final sorted = [...splits]..sort();
    final ranked = splits.length >= 3 && sorted.first != sorted.last;
    final muted = TextStyle(
      color: scheme.onSurfaceVariant,
      fontFeatures: tabularFigures,
    );

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      itemCount: splits.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, row) {
        final i = splits.length - 1 - row; // newest first
        final tag = !ranked
            ? ''
            : splits[i] == sorted.first
                ? '  · fastest'
                : splits[i] == sorted.last
                    ? '  · slowest'
                    : '';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Lap ${i + 1}$tag',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text('+${formatStopwatch(splits[i])}', style: muted),
              const SizedBox(width: 16),
              Text(
                formatStopwatch(state.laps[i]),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
