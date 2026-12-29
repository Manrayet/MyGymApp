import 'package:flutter/material.dart';

import '../../../../core/widgets/pill_toggle.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../providers/timer_providers.dart';
import '../../../../core/l10n/app_strings.dart';

String timerModeLabel(TimerMode mode) => switch (mode) {
      TimerMode.timer => 'Timer',
      TimerMode.stopwatch => 'Stopwatch',
      TimerMode.repTimer => 'Rep Timer',
    };

/// Tappable header of the Timer tab, in the style chosen in Account.
class TimerHeader extends StatelessWidget {
  const TimerHeader({
    super.key,
    required this.style,
    required this.selected,
    required this.onSelected,
  });

  final TimerHeaderStyle style;
  final TimerMode selected;
  final ValueChanged<TimerMode> onSelected;

  @override
  Widget build(BuildContext context) {
    if (style == TimerHeaderStyle.segmented) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: PillToggle<TimerMode>(
          expand: true,
          values: TimerMode.values,
          selected: selected,
          labelOf: (m) => context.tr(timerModeLabel(m)),
          onChanged: onSelected,
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 46,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final mode in TimerMode.values)
            Semantics(
              button: true,
              selected: mode == selected,
              label: timerModeLabel(mode),
              child: GestureDetector(
                key: ValueKey('timer-dot-${mode.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(mode),
                // Small dot, comfortable tap target.
                child: SizedBox(
                  width: 32,
                  height: 46,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: mode == selected
                            ? scheme.onSurface
                            : scheme.outlineVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
