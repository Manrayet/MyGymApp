import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../providers/timer_providers.dart';
import 'duration_picker.dart';
import 'preset_dialog.dart';
import 'time_format.dart';
import 'timer_button.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Idle: Minutes : Seconds picker + quick presets. Running: progress ring.
class CountdownView extends ConsumerWidget {
  const CountdownView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(countdownProvider);
    final notifier = ref.read(countdownProvider.notifier);
    final ringSize = math.min(MediaQuery.sizeOf(context).width - 112, 260.0);
    final quit = TimerButton(label: 'Quit', onPressed: notifier.quit);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.status == TimerStatus.idle) ...[
              DurationPicker(
                large: true,
                seconds: state.durationSeconds,
                onChanged: notifier.setDuration,
              ),
              const SizedBox(height: 20),
              const _Presets(),
            ] else
              ProgressRing(
                size: ringSize,
                strokeWidth: 16,
                progress: state.progress,
                child: _RingLabel(state: state),
              ),
            const SizedBox(height: 40),
            TimerButtonRow(
              children: switch (state.status) {
                TimerStatus.idle => [
                    TimerButton(
                      label: 'Start',
                      primary: true,
                      onPressed: state.totalMs == 0 ? null : notifier.start,
                    ),
                  ],
                TimerStatus.running => [
                    quit,
                    TimerButton(
                      label: 'Pause',
                      primary: true,
                      onPressed: notifier.pause,
                    ),
                  ],
                TimerStatus.paused => [
                    quit,
                    TimerButton(
                      label: 'Resume',
                      primary: true,
                      onPressed: notifier.resume,
                    ),
                  ],
                TimerStatus.finished => [
                    quit,
                    TimerButton(
                      label: 'Restart',
                      primary: true,
                      onPressed: notifier.start,
                    ),
                  ],
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RingLabel extends StatelessWidget {
  const _RingLabel({required this.state});

  final CountdownState state;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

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
        if (state.status == TimerStatus.finished)
          Tr("Time's up", style: muted),
        if (state.status == TimerStatus.paused) Tr('Paused', style: muted),
      ],
    );
  }
}

/// Three quick presets saved in the JSON profile. Tap = use, long press = edit.
class _Presets extends ConsumerWidget {
  const _Presets();

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    List<int> presets,
    int index,
  ) async {
    Haptics.medium();
    // Read the notifiers before the await.
    final data = ref.read(appDataProvider.notifier);
    final timer = ref.read(countdownProvider.notifier);

    final seconds = await showPresetDialog(context, seconds: presets[index]);
    if (seconds == null) return;

    final updated = [...presets]..[index] = seconds;
    timer.setDuration(seconds);
    await data.updateProfile((p) => p.copyWith(timerPresets: updated));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final saved = ref.watch(userProfileProvider.select((p) => p.timerPresets));
    // Guard against a hand-edited or imported JSON file.
    final presets = saved.length == 3 ? saved : UserProfile.defaultTimerPresets;
    final selected =
        ref.watch(countdownProvider.select((s) => s.durationSeconds));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < presets.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Semantics(
              button: true,
              selected: selected == presets[i],
              onLongPressHint: context.tr('Edit preset'),
              child: GestureDetector(
                onTap: () => ref
                    .read(countdownProvider.notifier)
                    .setDuration(presets[i]),
                onLongPress: () => _edit(context, ref, presets, i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: ShapeDecoration(
                    color: selected == presets[i]
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    '${presets[i] ~/ 60}:${(presets[i] % 60).toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: tabularFigures,
                      color: selected == presets[i]
                          ? scheme.onPrimary
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
