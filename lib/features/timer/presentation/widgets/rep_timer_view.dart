import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/progress_ring.dart';
import '../providers/timer_providers.dart';
import 'time_format.dart';
import 'timer_button.dart';

class RepTimerView extends ConsumerWidget {
  const RepTimerView({super.key, required this.advanced});

  final bool advanced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(repTimerProvider);
    final notifier = ref.read(repTimerProvider.notifier);
    final ringSize = math.min(
      MediaQuery.sizeOf(context).width - 140,
      advanced ? 200.0 : 260.0,
    );
    final quit = TimerButton(
      label: advanced ? 'Quit' : 'Stop',
      onPressed: notifier.quit,
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProgressRing(
              size: ringSize,
              progress: state.status == TimerStatus.idle ? 0 : state.depth,
              child: _RingLabel(state: state, advanced: advanced),
            ),
            if (advanced) ...[
              const SizedBox(height: 24),
              _Phases(state: state, notifier: notifier),
            ],
            const SizedBox(height: 32),
            TimerButtonRow(
              children: switch (state.status) {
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
                _ => [
                    TimerButton(
                      label: 'Start',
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

/// Simple: rep count. Advanced: seconds of the current phase + rep count.
class _RingLabel extends StatelessWidget {
  const _RingLabel({required this.state, required this.advanced});

  final RepTimerState state;
  final bool advanced;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    final idle = state.status == TimerStatus.idle;
    final phase = state.phase == RepPhase.eccentric ? 'DOWN' : 'UP';
    final showSeconds = advanced && !idle;
    final reps = state.reps == 1 ? '1 rep' : '${state.reps} reps';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!idle)
          Text(state.status == TimerStatus.paused ? 'PAUSED' : phase, style: muted),
        Text(
          showSeconds ? '${state.secondsLeft}' : '${state.reps}',
          style: TextStyle(
            fontSize: advanced ? 56 : 80,
            height: 1.1,
            fontWeight: FontWeight.w700,
            fontFeatures: tabularFigures,
          ),
        ),
        Text(showSeconds ? reps : 'reps', style: muted),
      ],
    );
  }
}

/// Eccentric / concentric rows with the animated dot.
class _Phases extends StatelessWidget {
  const _Phases({required this.state, required this.notifier});

  final RepTimerState state;
  final RepTimerNotifier notifier;

  static const double _row = 52;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final idle = state.status == TimerStatus.idle;

    Widget row(int seconds, String name, RepPhase phase, ValueChanged<int> set) {
      final active = !idle && state.phase == phase;

      return SizedBox(
        height: _row,
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    text: '$seconds sec ',
                    children: [
                      TextSpan(
                        text: '($name)',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ),
            if (idle) ...[
              IconButton(
                tooltip: 'Less $name time',
                visualDensity: VisualDensity.compact,
                onPressed: seconds > 1 ? () => set(seconds - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              IconButton(
                tooltip: 'More $name time',
                visualDensity: VisualDensity.compact,
                onPressed: seconds < 10 ? () => set(seconds + 1) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Row(
        children: [
          CustomPaint(
            size: const Size(24, _row * 2),
            painter: _TrackPainter(
              depth: state.depth,
              moving: !idle,
              ink: scheme.primary,
              background: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: [
                row(state.eccentricSeconds, 'Eccentric', RepPhase.eccentric,
                    notifier.setEccentric),
                row(state.concentricSeconds, 'Concentric', RepPhase.concentric,
                    notifier.setConcentric),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.depth,
    required this.moving,
    required this.ink,
    required this.background,
  });

  /// 0 = top node, 1 = bottom node.
  final double depth;
  final bool moving;
  final Color ink;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 8.0;
    final x = size.width / 2;
    final top = size.height / 4;
    final bottom = size.height * 3 / 4;

    final line = Paint()
      ..color = ink
      ..strokeWidth = 1.5;
    for (var y = top + radius + 3; y < bottom - radius - 3; y += 9) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 5), line);
    }

    final fill = Paint()..color = ink;
    final hollow = Paint()..color = background;
    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    void node(double y) {
      canvas
        ..drawCircle(Offset(x, y), radius, hollow)
        ..drawCircle(Offset(x, y), radius, outline);
    }

    node(top);
    node(bottom);
    // At rest the top node is filled; while running the dot travels.
    final y = moving ? top + (bottom - top) * depth : top;
    canvas.drawCircle(Offset(x, y), radius, fill);
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.depth != depth ||
      old.moving != moving ||
      old.ink != ink ||
      old.background != background;
}
