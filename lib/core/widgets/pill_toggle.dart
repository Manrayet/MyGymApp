import 'package:flutter/material.dart';

/// High-contrast, monochrome segmented pill (e.g. kg | lbs).
///
/// [expand] makes the pill fill the available width with equal segments.
/// [enabled] = false dims it and ignores taps.
class PillToggle<T> extends StatelessWidget {
  const PillToggle({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.expand = false,
    this.enabled = true,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final bool expand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget segment(T value) {
      final isSelected = value == selected;
      final label = Text(
        labelOf(value),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      );

      return Semantics(
        button: true,
        selected: isSelected,
        label: labelOf(value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged(value) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: expand ? 4 : 18,
              vertical: 10,
            ),
            decoration: ShapeDecoration(
              color: isSelected ? scheme.primary : Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: expand
                ? Center(child: FittedBox(fit: BoxFit.scaleDown, child: label))
                : label,
          ),
        ),
      );
    }

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surface,
          shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final value in values)
                if (expand) Expanded(child: segment(value)) else segment(value),
            ],
          ),
        ),
      ),
    );
  }
}
