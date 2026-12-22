import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/progress_ring.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../providers/timer_providers.dart';
import 'time_format.dart';
import 'timer_button.dart';
import 'wheel_picker.dart';

const List<int> _presets = [30, 60, 120];

class CountdownView extends ConsumerWidget {
  const CountdownView({super.key, required this.advanced});

  final bool advanced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(countdownProvider);
    final notifier = ref.read(countdownProvider.notifier);
    final idle = state.status == TimerStatus.idle;
    final ringSize = math.min(MediaQuery.sizeOf(context).width - 112, 260.0);

    final ring = ProgressRing(
      size: idle && !advanced ? ringSize - 20 : ringSize,
      strokeWidth: 16,
      progress: state.progress,
      child: _RingLabel(state: state, advanced: advanced),
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (idle && advanced) ...[
              _Pickers(state: state, onChanged: notifier.setDuration),
              const SizedBox(height: 16),
              _Presets(state: state, onSelected: notifier.setDuration),
              const SizedBox(height: 16),
              _Options(state: state),
            ] else
              ring,
            if (idle && !advanced) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () =>
                        notifier.setDuration(state.durationSeconds - 15),
                    child: const Text('−15s'),
                  ),
                  const SizedBox(width: 8),
                  _Presets(state: state, onSelected: notifier.setDuration),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () =>
                        notifier.setDuration(state.durationSeconds + 15),
                    child: const Text('+15s'),
                  ),
                ],
              ),
            ],
            if (!idle && advanced) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: state.status == TimerStatus.finished
                    ? null
                    : () => notifier.addSeconds(15),
                child: const Text('+15 s'),
              ),
            ],
            const SizedBox(height: 32),
            _buttons(state, notifier),
          ],
        ),
      ),
    );
  }

  Widget _buttons(CountdownState state, CountdownNotifier notifier) {
    void start() => notifier.start(repeat: advanced);
    final quit = TimerButton(
      label: advanced ? 'Quit' : 'Reset',
      onPressed: notifier.quit,
    );

    return TimerButtonRow(
      children: switch (state.status) {
        TimerStatus.idle => [
            TimerButton(
              label: 'Start',
              primary: true,
              onPressed: state.totalMs == 0 ? null : start,
            ),
          ],
        TimerStatus.running => [
            quit,
            TimerButton(label: 'Pause', primary: true, onPressed: notifier.pause),
          ],
        TimerStatus.paused => [
            quit,
            TimerButton(label: 'Resume', primary: true, onPressed: notifier.resume),
          ],
        TimerStatus.finished => [
            quit,
            TimerButton(label: 'Restart', primary: true, onPressed: start),
          ],
      },
    );
  }
}

class _RingLabel extends StatelessWidget {
  const _RingLabel({required this.state, required this.advanced});

  final CountdownState state;
  final bool advanced;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = switch (state.status) {
      TimerStatus.finished => "Time's up",
      TimerStatus.paused => 'Paused',
      _ => null,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatCountdown(state.remainingMs),
          style: const TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w700,
            fontFeatures: tabularFigures,
          ),
        ),
        if (advanced && state.totalSets > 1)
          Text(
            'Set ${state.currentSet} of ${state.totalSets}',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        if (note != null)
          Text(note, style: TextStyle(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

class _Pickers extends StatelessWidget {
  const _Pickers({required this.state, required this.onChanged});

  final CountdownState state;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final minutes = state.durationSeconds ~/ 60;
    final seconds = state.durationSeconds % 60;

    Widget label(String text) => SizedBox(
          width: 96,
          child: Center(
            child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [label('Minutes'), const SizedBox(width: 24), label('Seconds')],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WheelPicker(
              count: 60,
              value: minutes,
              onChanged: (m) => onChanged(m * 60 + seconds),
            ),
            const SizedBox(
              width: 24,
              child: Center(
                child: Text(
                  ':',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            WheelPicker(
              count: 60,
              value: seconds,
              onChanged: (s) => onChanged(minutes * 60 + s),
            ),
          ],
        ),
      ],
    );
  }
}

class _Presets extends StatelessWidget {
  const _Presets({required this.state, required this.onSelected});

  final CountdownState state;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final seconds in _presets)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => onSelected(seconds),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: ShapeDecoration(
                  color: state.durationSeconds == seconds
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: state.durationSeconds == seconds
                        ? scheme.onPrimary
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Advanced options: repeated sets and vibration.
class _Options extends ConsumerWidget {
  const _Options({required this.state});

  final CountdownState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final vibration =
        ref.watch(userProfileProvider.select((p) => p.timerVibration));
    final notifier = ref.read(countdownProvider.notifier);

    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: Text('Sets')),
              IconButton(
                tooltip: 'Fewer sets',
                onPressed: state.sets > 1
                    ? () => notifier.setSets(state.sets - 1)
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Text(
                '${state.sets}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              IconButton(
                tooltip: 'More sets',
                onPressed: state.sets < 10
                    ? () => notifier.setSets(state.sets + 1)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          Row(
            children: [
              const Expanded(child: Text('Vibration')),
              Switch(
                value: vibration,
                onChanged: (v) => ref
                    .read(appDataProvider.notifier)
                    .updateProfile((p) => p.copyWith(timerVibration: v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
