import 'package:flutter/material.dart';
import '../../../../core/l10n/app_strings.dart';

/// Large round text button. [primary] is ink (Start / Pause / Resume), the
/// other one is dark gray (Quit / Reset / Lap). No colors, by design.
class TimerButton extends StatelessWidget {
  const TimerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  static const double size = 96;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    final background = primary
        ? theme.colorScheme.primary
        : (dark ? const Color(0xFF3A3A3D) : const Color(0xFF4A4A4F));
    final foreground = primary
        ? theme.colorScheme.onPrimary
        : const Color(0xFFD6D6D9);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: Text(
                  context.tr(label),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One centered button, or two spread apart.
class TimerButtonRow extends StatelessWidget {
  const TimerButtonRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: children,
        ),
      ),
    );
  }
}
